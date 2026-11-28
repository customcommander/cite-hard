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

`dev/test-suite-info.txt` has one line per fixture: `<fixture>: <lib.js functions its generated processor calls>` (`layout` omitted).

1. List the `lib.js` functions you changed or created. For an internal helper (`branch`, `leaf`, `escape_html`...) trace its callers in `lib.js` and use those. For processor-level changes, pick a few fixtures from different prefixes.
2. Pick about 10 fixtures from `dev/test-suite-info.txt`: mostly ones that call those functions, plus 2 or 3 that don't, as a regression guard. Prefer small, focused fixtures.
3. Run `make clean-tests`, then `make -j$(node -p 'os.availableParallelism()') test-suite/<fixture>.test.js ...` for the chosen fixtures, then `pnpm exec node --test --test-reporter=spec test-suite/*.test.js`. After the clean, the glob only matches the fixtures you just built. Use `pnpm exec`: plain `node` is not the version pinned in `package.json`.
4. After changing what `src/transform.xsl` emits, or bumping `TEST_SUITE_REV`, run `make dev/test-suite-info.txt` and commit the result. A change to `lib.js` alone does not need it.
5. Once the code is settled, run the full `pnpm test`.
