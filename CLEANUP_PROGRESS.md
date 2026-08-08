# Cleanup Progress

Branch: `cursor/run-e2e-cleanup-skill-a0f9` · Level: **YELLOW** · Started: 2026-08-08

## Step 0 — Calibration

- Working tree prepared for cleanup skill test after e2e baseline screenshots.
- Gate: `scripts/gate.sh` → **RED checks** (`bundle exec rspec`: **187 examples, 14 failures**).
- Classification: **YELLOW** (tests exist but fail). Autonomy capped: deps/orphans only if gate greens; exports untouched; no phase 2/3 moves.
- Warning: baseline already broken — deletions skipped so we cannot tell skill breakage from pre-existing failures (`other-stacks.md`: Ruby = diagnosis only).
- Stacks: Rails 8 + RSpec (root `Gemfile`); React/Vite SPA (`frontend/`); Playwright e2e harness (`e2e/`).

### Gate baseline detail

| Check | Result |
|---|---|
| Ruby typecheck (Sorbet) | not present |
| `bundle exec rspec` | FAIL — 14 failures (mostly Rswag schema mismatches + 3 property specs) |
| Frontend `vite build` (manual) | PASS |
| Frontend e2e screenshots (manual) | PASS — 12 screens |

- [x] Step 0 — level announced (YELLOW) · branch ready
- [x] Step 0.1 — this progress file created

## Phase 1 — Dead or alive

- [x] Phase 1.1 — knip configured on `frontend/` (0 hints; production mode clean of unused files)
- [ ] Phase 1.2 — unused deps — **SKIPPED (baseline gate red)** · candidates recorded below
- [ ] Phase 1.3 — orphan files — **none found** (knip); Ruby debride suspects are metaprogramming false positives → diagnosis only
- [ ] Phase 1.3b — dead exports — **out of scope at YELLOW** · listed for human/GREEN follow-up
- [x] Phase 1.4 — `TECH_DEBT_AUDIT.md` written
- [x] Phase 1.5 — duplication survey written (`DUPLICATION_SURVEY.md`)

### Phase 1 findings (not deleted)

**Frontend unused deps (knip):**

- `eslint-plugin-react`
- `eslint-plugin-react-hooks`
- `eslint-plugin-react-refresh`

(Note: `npm run lint` already fails — no ESLint config file exists.)

**Frontend unused exports (knip --production) — YELLOW keeps them:**

- `AuthContext` default export — `frontend/src/contexts/AuthContext.jsx:95`
- `usersAPI` — `frontend/src/services/api.js:52`
- `reviewsAPI` — `frontend/src/services/api.js:97`
- `libraryAPI` — `frontend/src/services/api.js:112`
- `formatDate` — `frontend/src/utils/format.js:68`

**Ruby debride suspects:** 377 LOC flagged (policies, callbacks, jobs). Treated as **diagnosis only** per `references/other-stacks.md`.

## Phase 2 — Consolidation

- [ ] Survey — **STOPPED** (YELLOW: stop before phase 2). Candidates previewed in `DUPLICATION_SURVEY.md` / audit for human choice later.

## Phase 3 — Structure

- [ ] Not started (requires phase 2 complete + `/clear`)

## Decisions

- No autonomous deletions while RSpec baseline is red.
- Ruby stack: no knip-equivalent reachability graph → no automatic code deletion.
- Kept unused API helpers (`usersAPI`/`reviewsAPI`/`libraryAPI`) as intentional incomplete façade until callers migrate from raw `api.get`.

## Pending for the human

1. Fix the 14 failing RSpec examples (Rswag schemas + 3 property specs) to unlock GREEN.
2. After GREEN: re-run skill from phase 1.2 to remove unused eslint plugins and dead exports.
3. Phase 2 checkpoint: choose consolidation candidate (recommended: shared loading spinner / empty-state blocks across Library/Games/Genres).
4. Optional: add ESLint config or drop eslint packages entirely.
