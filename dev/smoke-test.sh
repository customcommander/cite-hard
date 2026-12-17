#!/usr/bin/env bash
# Fast feedback: build and run a small, targeted set of fixtures instead of the full suite.
#
# Usage: dev/smoke-test.sh <lib.js function>...
#
# Candidates: fixtures calling at least one of the given functions, best fit first
# (score = number of given functions called, ties broken randomly). The top CANDIDATES are kept.
# Guards: GUARDS random fixtures calling none of them, as a regression guard.
set -euo pipefail

CANDIDATES=10
GUARDS=3

cd "$(dirname "$0")/.."

if [ $# -eq 0 ]; then
  echo "usage: dev/smoke-test.sh <lib.js function>..." >&2
  exit 2
fi

INFO=dev/test-suite-info.jsonl
make --no-print-directory -j"$(node -p 'os.availableParallelism()')" "$INFO"

funcs=$(printf '%s\n' "$@" | jq -R . | jq -s -c .)

unmatched=$(jq -s -r --argjson want "$funcs" '
  [.[].functions[]] | unique as $known
  | $want | map(select(. as $f | $known | index($f) | not)) | join(" ")' "$INFO")
if [ -n "$unmatched" ]; then
  echo "error: no fixture calls: $unmatched" >&2
  echo "Redo the analysis: check these names for typos and re-check which lib.js functions the change really affects" >&2
  echo "(a function that no generated processor calls cannot be smoke-tested)." >&2
  exit 1
fi

# One "score<TAB>random key<TAB>fixture" line per fixture (jq has no rand, awk supplies the key).
scored=$(jq -r --argjson want "$funcs" '
  "\([.functions[] | select(. as $f | $want | index($f))] | length)\t\(.fixture)"' "$INFO" \
  | awk -F'\t' -v OFS='\t' 'BEGIN { srand() } { print $1, rand(), $2 }')

selection=$(
  printf '%s\n' "$scored" | sort -t$'\t' -k1,1nr -k2,2 \
    | awk -F'\t' -v n="$CANDIDATES" '$1 > 0 && ++c <= n { print "candidate\t" $1 "\t" $3 }'
  printf '%s\n' "$scored" | sort -t$'\t' -k2,2 \
    | awk -F'\t' -v n="$GUARDS" '$1 == 0 && ++c <= n { print "guard\t0\t" $3 }'
)

echo "Selected fixtures:"
printf '%s\n' "$selection" | awk -F'\t' '{ printf "  %-9s score=%s  %s\n", $1, $2, $3 }'

targets=$(printf '%s\n' "$selection" | awk -F'\t' '{ print "test-suite/" $3 ".test.js" }')

make --no-print-directory clean-tests
# shellcheck disable=SC2086
make --no-print-directory -j"$(node -p 'os.availableParallelism()')" $targets

# `pnpm exec`: plain `node` is not the version pinned in package.json.
pnpm exec node --test --test-reporter=spec test-suite/*.test.js
