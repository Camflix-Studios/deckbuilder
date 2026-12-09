# Contributing

## Workflow

1. Open or pick an issue (MVP epics are tracked in GitHub Projects).
2. Branch from main: feat/<short-name>, fix/<short-name>, balance/<name>.
3. PRs into main. Required: green tests workflow. One reviewer.
4. Keep balance changes as data edits in src/data/*.json, not code.

## Ground rules

- Scoring engine (src/core/) stays pure: no engine scene calls, no global RNG. Use state.rng for all randomness.
- Every new modifier ships with at least one unit test covering its hook.
- New hand types or hook points: update docs/scoring-engine.md in the same PR.
- All assets must be original or license-clean; record them in assets/LICENSES.md.

## Legal guardrails

Original names, art, card designs, modifier names, and scoring formulas only. Never reuse another game's expression (names, iconography, UI layout, exact rules text).
