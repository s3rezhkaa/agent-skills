---
name: forge-lite
description: >-
  Lightweight TDD engineering playbook for small, clear tasks (1-3 production files, bugfixes, small UI tweaks):
  worktree isolation, red tests with Stop-Gate #2 (frozen tests), minimal implementation with strict linters,
  /code-review loop, concise proof, and diary update. Use only when explicitly invoked (/forge-lite or $forge-lite).
---

# Forge Lite

Lightweight profile of [forge](../forge/SKILL.md) for small, well-defined tasks (typically 1–3 production files: bugfixes, localized UI/text fixes, or small behavior tweaks) with no DB schema migrations, security/auth changes, or new architecture.

**Invocation rule:** Run this playbook **only** when the user explicitly invokes it (`/forge-lite` or `$forge-lite`). Follow all 5 steps in order without silent shortcuts.

**Escalation rule:** If exploration reveals that the task touches DB migrations, auth/security, `>3` production files (excluding tests, i18n translations, and diary entries), or unclear architecture, **STOP** and ask the user to switch to full `/forge`.

**Shared rules (apply from [forge](../forge/SKILL.md) without duplication):**
- **Project override:** If the current repository defines its own project-specific rules, scripts, or skills, those supplement or override these defaults.
- **Zero-improvisation & `proof`:** Never invent decisions or cite unverified facts (`forge` top rules).
- **Worktree isolation:** Never edit `main`; create/use a feature worktree (using the project's worktree script if one exists, otherwise `git worktree add`).
- **Zero workarounds:** Fix broken contracts at the source (`forge` Phase 3, item 2).
- **Frozen Tests (always enforced):** Once RED output is confirmed (even if the user explicitly waives the Stop-Gate #2 commit pause), never edit or add test files without separate explicit user permission.
- **Never commit or push:** Never run `git commit` or `git push`.

---

## Workflow (5 Steps, Single Agent)

### 1. Explore & Plan (No Spec File, No Stop-Gate #1)
- Read the relevant files and sibling callers first (`forge` Phase 0).
- Invoking `/forge-lite` with a task description explicitly authorizes creating the new feature branch and worktree right away (ask only if the base branch or target repository is genuinely ambiguous).
- Skip creating a spec file (`docs/specs/` or project specs dir) and skip `grill-me` unless there is genuine ambiguity — if a single decision is unclear, ask one concise question. Otherwise run a structured blast-radius search across all test layers by every touched touchpoint (endpoints, routes, screens, shared components, tables/columns, enums, DTOs, translation keys) to find any existing tests asserting old behavior. For UI/E2E changes, start the worktree app upfront (keep it running through Step 5, restarting only the changed service — backend or frontend — after edits), inspect the live target screen (screenshot + real DOM/accessibility roles, accessible names, and click-through navigation), and lock exact routes, localized labels for every supported locale, and stable `data-testid` or exact ARIA roles for new elements. State a 3–5 line plan naming the public test seam(s) and affected existing tests, and proceed straight to red tests (invoking `/forge-lite` waives `tdd`'s pre-test seam confirmation pause, deferring seam and test approval to Stop-Gate #2).

### 2. Red Tests + STOP-GATE #2 (Frozen Tests)
- **Task-type carve-outs (`forge` Phase 2):** for a pure refactor (no behavior change), write/run **GREEN** pinning tests before moving code (still pause at Stop-Gate #2 if new tests were added); for docs/rules-only changes, skip red tests, Stop-Gate #2, code-only checks in Step 3, and live-app checks in Step 5 — run doc/vault linters and a single `/code-review` loop over the doc diff in Step 4.
- Capture `Before` evidence if changing an existing UI screen or metric.
- Create minimal **contract stubs** (exact names/signatures + "not implemented", zero logic) and any needed schema migrations/entity fields so every new and updated test compiles, typechecks, and executes at runtime (no compile/typecheck/setup RED).
- Write failing red tests with valid-by-default fixtures covering all branches and edge cases of the fix (`tdd` + `kiss`, existing-file-first placement, strong anti-cheat assertions banning shallow `200 OK`-only or `isNotNull`-only checks, and cohesive full-journey E2E tests), check `TEST_MATRIX.md` → `Shared Test Helpers` first if present (see [the test matrix template](../tdd/references/test-matrix-template.md)) and reuse existing helpers (or extend/create a shared helper if a reusable setup step is missing, updating `TEST_MATRIX.md`; never hand-write raw SQL `INSERT`s without checking the project schema snapshot or migrations for `NOT NULL` columns, constraints, and foreign-key references / delete order), and update every affected existing test from Step 1's blast-radius search. For UI/Playwright E2E changes, always scope locators to their owning container (dialog, form, row, section, or `data-testid`), verify existing selectors match **exactly 1** element on the live screen and every assertion is feasible, write the full target flow upfront, and run Playwright E2E / Vitest Browser Mode so existing precondition steps pass and each test fails specifically on the first new/changed element, route, or assertion.
- Run **full existing test files of every touched scope/module** plus full test compilation/typecheck (`test-compile`, `tsc --noEmit`, or `pytest --collect-only`) and strict/static linters on touched test files and contract stubs so stale mocks, missed old tests, and lint errors are caught before tests freeze.
- Run every new and updated test (zero skipped) and confirm each fails at runtime for the expected **RED** reason. (Skip the red-test `/code-review` loop here; the user reviews the red tests directly at Stop-Gate #2.)
- **STOP-GATE #2:** Present a short plain-language bullet list (3–6 bullets) of the covered scenarios, show the **per-test RED failure table** (`Test name` → `Exact failing line / reason`), and propose a `test(scope): ...` commit (covering tests + contract stubs). When `open_git_workbench` is available (in Antigravity), call it with `{ "repoPath": "<active-worktree-path>", "commitMessage": "<proposed test(scope): ... commit message>" }`. Once RED is confirmed, **test files are FROZEN** (stub bodies are replaced in Step 3); do not write production logic until the user commits and gives OK.

### 3. Minimal Implementation, Linters, and Green Tests
- Activate and follow `implement` together with `kiss` (`forge` Phase 3): replace Phase 2 contract stub bodies with the minimum fix without touching frozen test files, run strict linters **before** tests (using the project's linter script or toolchain), run focused tests with coverage until every frozen test is **GREEN**, and run `implement`'s pre-return `review` + `kiss` self-check before Step 4 `/code-review`.

### 4. `/code-review` Approval Loop
- Run `/code-review` (`review` + `kiss`/rules) on the full task diff until both subagents return `Approve (0 findings)` with linters and tests green after the last edit (respecting the Frozen Tests guard above).

### 5. Runtime Proof, Diary, and Handoff
- Collect concrete `proof` for the change (Before/After screenshot for UI, or `curl`/DB/command trace for backend) and inspect every artifact (`forge` Phase 5 & 7, scoped to the small change). Keep the app running if started.
- Update only directly affected docs, add a diary entry if the project uses one (following project rules or [diary-formatting.md](../forge/references/diary-formatting.md)), and run project doc/vault linters when present. Skip the separate docs `/code-review` loop.
- Deliver the `forge` Phase 8 handoff: cold-re-entry recap, `proof`, `/code-review` verdict, `/gate` (or `/no-mistakes`) next step, call `open_git_workbench` with `{ "repoPath": "<active-worktree-path>", "commitMessage": "<proposed commit message>" }` when available in Antigravity, and include the proposed commit message ([commit-format.md](../forge/references/commit-format.md)) as the final block.
