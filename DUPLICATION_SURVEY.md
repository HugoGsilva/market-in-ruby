# Duplication Survey (Phase 1.5)

Tooling: `npx fallow dupes` (frontend) + `npx jscpd` (frontend + `app/`).
Nothing merged or deleted in this step.

## Summary

| Area | Clones | Dup lines | Notes |
|---|---|---|---|
| Frontend JSX | 7 (jscpd) / 3 groups (fallow) | ~2.4–2.7% | UI loading/error patterns |
| Ruby `app/` | 1 | ~2% | low; mostly distinct controllers |

## Pairs (ranked)

### 1. Login ↔ Register form chrome — **structural coincidence**

- `frontend/src/pages/Login.jsx:42-62` ↔ `Register.jsx:79-100`
- `Login.jsx:87-102` ↔ `Register.jsx:193-208`
- Churn: both introduced together in early frontend commits and evolve as one feature surface, but copy is presentational (icons + card shell), not domain logic.
- Verdict: leave alone; abstracting a `AuthCard` is optional polish, not phase-2 module boundary work.

### 2. Library / Developer Games / Admin Genres loading spinner — **real duplication (phase 2 candidate)**

- `Library.jsx:40-57` ↔ `developer/Games.jsx:57-74` ↔ `admin/Genres.jsx:105-122`
- Same `Loader2` full-page spinner block.
- Churn: files co-change around admin/dev CRUD features (`bc82b29`, `b5685c3`).
- Verdict: **phase 2 candidate** — extract `FullPageSpinner` / `EmptyState`.

### 3. Admin Dashboard ↔ Admin Users header blocks — **shallow UI clone**

- `admin/Dashboard.jsx:74-87` ↔ `admin/Users.jsx:84-97`
- Verdict: low confidence; page headers, not modules.

### 4. Ruby — single jscpd clone (~28 lines)

- Low signal; likely shared controller patterns. Diagnosis only.

## Left alone on purpose

| Pair | Why |
|---|---|
| Login/Register shells | Presentational coincidence; domains (auth vs signup validation) should stay free to diverge |
| Price formatting helpers | Single module already (`utils/format.js`); no clone to merge |

## Phase 2 preview (max 5, not executed at YELLOW)

1. **Recommended:** `FullPageSpinner` + shared empty-state from Library/Games/Genres clones.
2. Optional: thin wrappers so pages use `usersAPI`/`libraryAPI`/`reviewsAPI` instead of raw `api` (also clears knip dead exports).
3. Auth layout shell for Login/Register (low priority).
