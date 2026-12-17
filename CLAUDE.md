# Claude Code

Configuration for Claude Code agents working in this repo.

## Agent skills

### Issue tracker

Issues and specs live as GitHub issues. See `docs/agents/issue-tracker.md`.

### Triage labels

Five canonical triage roles are mapped to labels. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context repo with `CONTEXT.md` at root and ADRs in `docs/adr/`. See `docs/agents/domain.md`.

## Fast feedback while developing

Compiling every fixture processor takes 6-10 minutes, so do not run `pnpm test` between iterations. Run a small, targeted set of fixtures instead. `pnpm test` (the full suite) is for CI and for when the code is settled.

1. List the `lib.js` functions you changed or created. For an internal helper (`branch`, `leaf`, `escape_html`...) trace its callers in `lib.js` and use those. For processor-level changes (`src/transform.xsl`), pick the functions the changed output calls.
2. Run `dev/smoke-test.sh <function>...`, e.g. `dev/smoke-test.sh number_roman test_variable value`. It refreshes `dev/test-suite-info.jsonl`, picks the best-fitting fixtures plus a few regression guards, builds them and runs them. If it reports that a function matches no fixture, redo step 1.
3. After changing what `src/transform.xsl` emits, or bumping `TEST_SUITE_REV`, commit the regenerated `dev/test-suite-info.jsonl`. A change to `lib.js` alone does not change it.
4. Once the code is settled, run the full `pnpm test`.
