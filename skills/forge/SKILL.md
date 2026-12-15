---
name: forge
description: >-
  Strict end-to-end engineering playbook: grill-me/grill-design interview, full spec stop-gate,
  TDD with red-test /code-review loop and frozen red tests, minimal implementation, /code-review loop until
  both subagents approve with zero findings, proof-backed verification, full documentation audit and update
  before the gate, and commit handoff. Use only
  when explicitly invoked (/forge, $forge, or "run the forge playbook").
---

# Forge

Strict, repeatable end-to-end workflow for delivering a task from idea to a verified, commit-ready change.

**Invocation rule:** Run this playbook **only** when the user explicitly invokes it (`/forge`, `$forge`, or asks to work by the playbook). Once started, follow every phase in order without silent shortcuts. A phase or stop-gate may be skipped **only** if the user explicitly waives it in the current request.

**Project override rule:** If the current repository defines its own project-specific rules, scripts, or skills (`AGENTS.md`, `AGENTS.local.md`, `.agents/skills/<name>/`, or local doc/spec formatting rules), those supplement or override the defaults here. Otherwise, use this skill's bundled `references/` out of the box.

**Zero-improvisation rule:** Never invent product decisions, scope additions, or silent workarounds on the user's behalf. When anything is unclear or ambiguous, stop and ask.

**Evidence rule (`proof`):** Apply the global `proof` skill across **every phase**. Zero claims from memory or guesses: back every claim about existing code, bugs, external docs, review findings, or completed work with primary evidence observed in this session (`file:line` + verbatim quote, fresh command/API/SQL/test output, inspected screenshot, or primary source URL). Mark anything not directly checked as `[UNVERIFIED]`.

**Execution model (Thin Coordinator + Fresh Subagents):**
- **Main agent = Coordinator / Architect:** Runs Phase 0–1 (exploration, `grill-me`/`grill-design`, living spec on disk, Stop-Gate #1), Phase 7 (artifact & live-state sign-off), and Phase 8 (final handoff); owns all `/code-review` loops and stop-gates; and verifies phase outputs by objective evidence (linter status, test counts/coverage, `0 findings` verdicts, and inspected `proof` artifacts) without bloating its own context with full file dumps or raw build logs.
- **Heavy phases run in fresh subagents** (one clean-context subagent with write/command tools per phase, or per Stage in multi-stage tasks):
  - **Phase 2:** `Test Writer` subagent
  - **Phase 3:** `Implementer` subagent
  - **Phase 5:** `Live Verifier` subagent
  - **Phase 6:** `Doc Auditor` subagent
- **Review-fix routing:** When any `/code-review` round (Phase 2, Phase 4, or Phase 6) returns `Revise`, the coordinator **never edits files directly** — it sends the confirmed findings back to the owning subagent (`Test Writer`, `Implementer`, or `Doc Auditor`, or a fresh one if its context is heavy) and then starts the next `/code-review` round.
- **Subagent handoff & return contract:**
  - *In:* Pass each subagent only: (1) worktree path and branch name, (2) path to the approved spec file on disk (single source of truth), (3) exact phase scope, required skill names, and any `Before` artifact paths from earlier phases, and (4) strict stop rules: if a subagent hits a spec gap or needs to edit a frozen test, it must **STOP immediately** and report back to the coordinator instead of improvising.
  - *Self-activation & pre-return self-check (`Test Writer` and `Implementer`):* Do **not** summarize or paraphrase skills on behalf of `Test Writer` or `Implementer`. Each of them must **self-activate** and read its required skills and active global/project rules (`AGENTS.md`, `AGENTS.local.md`, project context/style skills) as its first step, list every read skill/rule file at the top of its return report, and run a mandatory **pre-return self-check** against `review` + `kiss` (fixing anything found and re-running linters/tests before returning):
    - **`Test Writer` (Phase 2):** self-activates `tdd`, `kiss`, `review`, and active project rules; pre-return self-check covers `review` + `kiss` + the 9-point red-test checklist in `code-review/SKILL.md`.
    - **`Implementer` (Phase 3):** self-activates `implement`, `kiss`, `review`, and active project rules; pre-return self-check covers `review` + `kiss` (including 1-hop neighbors).
  - *Out:* Every subagent must return a compact structured summary: activated/read skill and rule files at the top (for `Test Writer` and `Implementer`), changed files, exact linter/test/coverage commands and results, a brief `Self-check` summary (for `Test Writer` and `Implementer`), exact paths to any scratch `Before`/`After` proof artifacts, running app URL/credentials/route if started, and any blockers or spec/test conflicts.
- **Fallback:** If subagents are unavailable in the current environment, execute the phases in-session and state clearly in the Phase 8 handoff that no independent phase subagents were available.
- **Note:** For small, clear tasks (1–3 production files, bugfixes, no new architecture or migrations), use `/forge-lite` instead.

---

## Phase 0 — Load Context, Rules, and Project Skills

1. Read the active global `AGENTS.md`.
2. If present in the repository, read the project `AGENTS.md` and `AGENTS.local.md`.
3. Auto-detect and load project-specific skills when present:
   - Project context skill (e.g., repository `.agents/skills/` context/architecture skill).
   - UI design skill (`grill-design` — use the project's override if present, otherwise [grill-design](../grill-design/SKILL.md)).
   - Delivery / gate skill (`gate` or `no-mistakes`) — note it for Phase 8 handoff.
   - Documentation map — note where the project keeps its docs (README files, `docs/`, API docs, runbooks, or a project vault) and its doc formatting rules, for the Phase 6 audit. If none are defined in the repository, use [references/documentation-formatting.md](references/documentation-formatting.md) and [references/diary-formatting.md](references/diary-formatting.md).
4. **Explore code and audit siblings first:**
   - Read the relevant files, existing DB schemas/columns, shared factories/components, and all sibling callers before asking questions or proposing designs. Never ask what can be verified from code, and never propose a new field/ID/abstraction before checking what already exists.
   - Surface every discovered sibling flow or shared caller during the interview so the user decides explicitly whether each belongs in scope or out of scope.

---

## Phase 1 — Workspace Init, Living Interview, and Specification (Stop-Gate #1)

1. **Immediate workspace and draft spec setup:**
   - Invoking `/forge` with a task description explicitly authorizes creating the new feature branch, worktree, and initial draft spec file right away (without waiting for Stop-Gate #1). Ask before creating them **only** if the base branch or target repository is genuinely ambiguous.
   - Immediately after Phase 0 exploration, create the feature branch and worktree using the project's worktree script if one exists, otherwise `git worktree add` — never edit `main`. Perform all further work inside this worktree.
   - Immediately create the initial spec file in the worktree using the project's specs directory if defined (or `docs/specs/YYYY-MM-DD-<topic>-spec.md` by default) with `status: draft`, the task goal, and confirmed code facts from Phase 0. Always keep the 8 fixed phases, subagent roles (`Test Writer`, `Implementer`, `Live Verifier`, `Doc Auditor`), stop-gates, and `/code-review` loops from [references/spec-formatting.md](references/spec-formatting.md); when the repository defines its own spec formatting rules, take the specs directory, frontmatter, and local documentation conventions from those project rules (see [references/spec-formatting.md](references/spec-formatting.md) for the full default template):
     - Goal, in-scope items, and explicit non-goals
     - Current-State Snapshot (affected layers only)
     - Agreed design decisions (track open items only while `draft`, and remove them before locking)
     - Contracts (data models, API shapes, UI states, migrations, config)
     - Corner cases and failure modes
     - Target Change Map (files, tests, and data/schema)
     - Public test seams and behavior / test scenario table (+ existing tests covering the changed behavior)
     - The 8 fixed Forge phases (for multi-stage tasks in one PR, repeat Phases 2–4 per Stage) and matching Todo List

2. **Interview relentlessly (`grill-me`) with live spec updates:**
   - Ask one question at a time, with a recommended answer and clear tradeoffs.
   - Explain architecture and tradeoffs in plain words using **one concrete user scenario** first (for example, "laptop + phone") instead of introducing several new IDs or concepts at once. Reuse existing fields and entities before proposing new ones.
   - Always separate **confirmed current code behavior** from **proposed design**, and **agreed decisions** from **open proposals**.
   - **Write decisions to the spec file as you go:** after each answered question or resolved decision-tree branch, immediately update the spec file on disk (move resolved items from Open Questions to Agreed Decisions, update Contracts, Non-goals, and Corner Cases). Do not wait until the end of the interview. If the session is long or context compacts, re-read the spec file on disk as the single source of truth instead of reconstructing decisions from chat.
   - Walk down every branch of the decision tree until every requirement, constraint, data/API contract, error path, and corner case is resolved.
   - If the task is large or has a risky foundation (for example, session revocation before 2FA, or a multi-module refactor), first propose splitting it into **independent, verifiable PRs/specs** (each running full Phases 1–8) before locking the spec.
   - **Multi-stage tasks in one PR (when splitting into separate PRs is not possible):**
     - If a large task must ship atomically in one PR (for example, schema + backend API in Stage 1, then frontend UI in Stage 2), keep **Phases 1–8 fixed** and split execution into numbered **Stages** (`Stage 1`, `Stage 2`, …).
     - Run `Phase 1` once, then repeat **`Phase 2 → Phase 3 → Phase 4`** for every Stage `N`. Each Stage gets its own red tests, red-test `/code-review`, Stop-Gate #2 commit + frozen tests, minimal implementation + linters + green tests, and implementation `/code-review` scoped to Stage `N`'s diff (keeping earlier Stages' tests frozen). Whenever another Stage follows, pause after Phase 4 to propose Stage `N`'s implementation commit before starting Stage `N+1`.
     - On the final Stage, Phase 4 also verifies the complete `git merge-base..HEAD` branch diff. Then run `Phase 5 → Phase 6 → Phase 7 → Phase 8` once on the assembled change, and record the Stage list in the spec's `Phases` and `Todo List`.
   - **Performance / load checks (conditional):** if the task touches a hot path, heavy SQL queries/indexes, batch imports, queues/workers, caching/Redis, concurrency/locking, or an explicit optimization, ask the user whether performance/load tests or a `Before / After` benchmark are needed (and agree on target volumes/thresholds) and record the answer in the spec.

3. **UI tasks (`grill-design`):**
   - If the task creates or modifies any UI page, block, or component, always run `grill-design` (project's override if present, otherwise the global [grill-design](../grill-design/SKILL.md)) alongside `grill-me` (real app reference screens, design questions, and interactive variants preview) directly in the already-created feature worktree.
   - Record every agreed UI/UX decision (layout, states, responsive rules, themes, i18n) into the spec file as you go.
   - Once the user picks the final design and approves Stop-Gate #1, remove any temporary preview scaffolding before moving into Phase 2.
   - Whenever you leave a local preview running for the user to inspect, always provide the **exact clickable URL, login credentials, and step-by-step UI route** to reach the screen/state.

4. **Inspect affected layers, snapshot current state, and finalize the Specification:**
   - **Current-State Snapshot (affected layers only):** before locking the spec, inspect every layer the task touches (code, migrations/DB schema, API/DTOs, UI screens/components, config/queues). For UI/E2E tasks, start the worktree app upfront in Phase 1 (keep it running through Phases 1–5, restarting only the changed service — backend or frontend — after edits) and inspect the live target screen (screenshot + real DOM/accessibility roles, accessible names, and click-through navigation) instead of guessing UI structure from source code. For backend/DB changes, record both `NOT NULL` columns and foreign-key references / transitive delete order from the project schema snapshot (if present) or migrations. Copy the exact relevant definitions into the spec (`file:line` pointers, table columns, types, constraints, current endpoint shapes, UI routes/states) so Phase 2 and Phase 3 need no re-discovery.
   - **Target Change Map (files, tests, and data):** list explicitly in the spec:
     - Existing files to modify (exact path + what changes).
     - New files to create (exact path/name following `kiss` + role).
     - **Test placement (existing-file-first) & shared helpers:** list the existing scope test file(s) where new tests will be added (check the stack's `TEST_MATRIX.md` if present; see [the test matrix template](../tdd/references/test-matrix-template.md)) and the existing shared helpers (`Shared Test Helpers`) to reuse instead of writing setup from scratch. Create a new test file **only** when implementing a genuinely new feature or scope (named after the feature + test level), or with an explicit written justification in the spec explaining why existing scope files cannot hold the tests. Update `TEST_MATRIX.md` whenever a test file or shared helper is added, renamed, or removed.
     - **Existing tests covering the changed behavior (structured blast-radius search):** search **all relevant test layers** (backend unit and integration — including HTTP API integration, frontend unit/component tests, Playwright E2E + layout/responsive checks if present) not just by feature name, but by **every touched touchpoint**: modified endpoints/URLs, routes, screens, shared components (sidebar/header/menus), DB tables/columns, enums, DTO/response shapes, queues, and translation keys. Record every searched touchpoint and every affected existing test as `file + test name + action (update to new behavior / delete)` (or explicit `0 affected`) so Phase 2 misses zero old assertions. For large mechanical changes touching dozens of tests (e.g., a field rename), list the affected files and the uniform update rule (or move the full list to a companion file) instead of bloating the spec.
     - Storage, schema, or config changes (exact tables, columns, migrations, env/config keys).
     - **Code-Shape Blueprint (required for all code tasks; `N/A: docs/rules-only` otherwise):** after all design decisions are closed, record concrete code-level shapes:
       - New classes, interfaces, types, enums, DTOs, or components to add (exact names and roles).
       - New or changed methods/functions with their signatures.
       - Short pseudocode (about 5–15 lines) for each key method or flow.
       - Concrete filled example objects / JSON payloads for each key variant or state, plus how modified interfaces/contracts look after the change.
       - **Locked UI contracts (required for any UI or E2E task):** exact routes, exact localized button/heading/label/error texts (for every supported locale) or translation keys, and stable `data-testid` or exact ARIA roles for new or changed interactive elements so Phase 2 UI/E2E tests match Phase 3 implementation without post-freeze edits.
       - Exact edit locations (`file:line` or symbol) where changes will be made.
   - **Test seams & scenarios:** complete the remaining sections on disk:
     1. Public test seams (observable behavior boundaries, never internal implementation details) and minimal mocking (prefer zero mocks; <=1% of test code).
     2. Complete behavior / test scenario list grouped by area/stack (e.g., `Playwright E2E`, `Vitest`, `Java`, `Python` — only touched areas), with `New / Update / Delete` status, exact per-group counts, and total count (100% of feature branches: happy paths, validations, error paths, edge cases) alongside the existing-test update/delete list above.
     3. Implementation checklist.

5. **STOP-GATE #1 (and pre-Phase 2 test list approval):**
   - **Mandatory Code-Shape Blueprint presentation (for all code tasks; skip for `docs/rules-only`):** after all design decisions are closed and the spec is finalized on disk, present the concrete **Code-Shape Blueprint** directly in chat (new classes/interfaces, methods with short pseudocode, concrete filled example objects/JSON payloads, resulting interface shapes, and exact edit locations) alongside the exact grouped test list in plain `bro` format. Showing concrete names, short pseudocode, and filled example objects is explicitly required for this blueprint even when `bro` mode is active for general chat prose and the test table.
   - **Mandatory exact test list in `bro` format:** Before Stop-Gate #1 approval (for single-stage tasks or Stage 1 of multi-stage tasks), present the **exact, complete list of tests** to be written, updated, or deleted — neither more nor fewer than will actually be written in Phase 2.
     - Group tests by area/stack (`Playwright E2E`, `Vitest`, `Java`, `Python` — only areas touched by the phase/stage), showing each test's status (`New / Update / Delete` / `Новый / Обновить / Удалить`), per-group count, and total count.
     - Use the 5-column table from [bro coverage review format](../bro/references/test-coverage-review.md) and follow `bro` rules: plain everyday words in the user's language; zero code snippets, file paths, function/class/table names unless asked; first sentence = the point; short and factual.
     - For **multi-stage tasks**: present Stage 1's exact grouped list at Stop-Gate #1, and before starting each subsequent `Stage K — Phase 2` (`K >= 2`), **STOP** and present Stage K's exact grouped test list in the same `bro` format for approval before launching `Test Writer`.
   - Present a brief cold-re-entry recap, the path to the finalized spec file on disk plus a concise summary of key decisions, contracts, and the Target Change Map, and the active worktree/branch name, then **STOP**.
   - Do not write tests or edit production code until the user gives explicit OK.

---

## Phase 2 — Baseline Proof and Red Tests (TDD + Stop-Gate #2)

After Stop-Gate #1 approval, the **coordinator** updates the spec file status from `draft` to the project's approved/ready status (`ready` in [references/spec-formatting.md](references/spec-formatting.md), or the project's own ready status), then sets it to `in-progress` when Phase 2 starts and removes any temporary UI preview scaffolding from Phase 1. Then delegate items 1–2 below to a fresh **`Test Writer` subagent** (passing worktree path, the now-approved spec path, and instructions to self-activate `tdd` + `kiss` + `review` + active project rules, list read files at the top of its report, and run a pre-return `review` + `kiss` + 9-point red-test self-check before returning), and run items 3–5 as coordinator.

1. **Capture `Before` baseline:**
   - For changes to an existing UI screen, displayed data, or performance metric, capture **`Before` baseline evidence** (inspected screenshots or measurements) *before* modifying production code, saving temporary files in a scratch folder outside git.
2. **Run the red-test phase (`tdd` + `kiss` + project testing rules):**
   - **Strict 1-to-1 test list:** `Test Writer` must write, update, and delete **strictly** the exact approved test list from Stop-Gate #1 (or the Stage K approval) — neither more, nor fewer. If `Test Writer` discovers a missing edge case or thinks a test should be added, removed, or merged, **STOP and ask the user** first.
   - **Minimal contract stubs & schema contracts (no compile/typecheck/setup RED):** Every new and updated test MUST compile, typecheck, and actually execute at runtime. Create minimal **contract stubs** for not-yet-implemented classes, interfaces, methods, DTOs, enums, or endpoints (exact names, types, signatures, and explicit "not implemented" error — zero business logic). When integration tests need new DB tables/columns, include the schema migration, regenerated schema snapshot (if used), and new entity fields so the DB/ORM boots cleanly. Compile errors, missing imports, DI/DB startup failures, or Arrange errors are broken tests, never valid RED.
   - **Valid-by-default fixtures (reuse or extend shared helpers; no ad-hoc raw SQL):** Check `TEST_MATRIX.md` → `Shared Test Helpers` first (if present) and reuse existing helpers instead of duplicating setup (users, sign-in, workspaces, projects, integrations, top-bar filters, page navigation, fixtures, or mocks); if a needed setup pattern is missing and potentially reusable, extend or create a shared helper and register it in `TEST_MATRIX.md`. Never hand-write raw SQL `INSERT`s from memory — read the DB schema (schema snapshot or migrations) first so every `NOT NULL` column, constraint, and foreign-key reference (`ON DELETE` / transitive delete order) is handled. Build domain fixtures using existing test factories/builders or by populating all required DB/domain fields plus every field the planned implementation (from the Code-Shape Blueprint) will read. Half-empty entities are allowed only in tests explicitly checking missing/null-field validation errors.
   - **Minimal mocking (prefer zero mocks, <=1% of test code):** use as few mocks as possible — aim for zero mocks, or at most ~1% of test code. Prefer real implementations, in-memory fakes/fixtures, or real test boundaries (Testcontainers, real DB/broker), mocking only external third-party/nondeterministic boundaries when impractical.
   - **E2E & UI red-phase execution:** Write each Playwright E2E and component/browser test completely upfront against the locked UI contract (routes, supported-locale labels, roles, `data-testid`) as if the new button/modal/page already exists, preferring cohesive full-journey E2E tests over fragmented single-step browser tests. Always scope UI locators to their owning container (dialog, form, row, section, or `data-testid`), verify existing selectors match **exactly 1** element on the live screen, and verify every assertion is feasible against live DOM/API/DB or the locked spec. Actually run Playwright E2E against the running worktree app and component/browser tests: every precondition step on existing UI must pass, and each test must fail specifically on the first new or changed UI element, route, or assertion.
   - Follow the global `tdd` skill (100% task coverage upfront, strong anti-cheat assertions banning shallow `200 OK`-only or `isNotNull`-only checks, updating/deleting every existing test from the spec's blast-radius list so old assertions turn RED immediately), the global `kiss` skill (plain A1–A2 names consistent with production code), and project testing rules.
   - Follow the existing-file-first test placement and `TEST_MATRIX.md` rules from Phase 1's `Target Change Map`.
   - Run **full existing test files of every touched scope/module** (not only new test methods) plus full test compilation/typecheck (`test-compile`, `tsc --noEmit`, or `pytest --collect-only`) and all strict/static linters on touched test files and contract stubs before `/code-review` and Stop-Gate #2 so stale mocks, missed old tests, and lint errors are caught before tests freeze.
   - **Forge task-type carve-outs:**
     - **Pure refactor (no behavior change):** write or run **GREEN** pinning tests before moving code (still pause at Stop-Gate #2 if new tests were added).
     - **Docs/rules-only changes (no code behavior):** skip red tests, Stop-Gate #2, code-only checks in Phases 3–4, and live-app verification in Phases 5 and 7; run project doc/vault linters and a single `/code-review` loop over the doc diff in Phase 6.
3. **Red-test `/code-review` approval loop (before Stop-Gate #2):**
   - Run the global `/code-review` skill (`code-review`) over the current Stage's diff (`git merge-base` to `HEAD` plus all staged, unstaged, and untracked files on single-stage or Stage 1 tasks; or the diff since Stage `N-1`'s commit on Stage `N`, keeping earlier Stages' frozen tests and code untouched), passing the approved spec path as context.
   - Both fresh subagents (`review` and `kiss` + rules) run in parallel in a loop until **both** return `Approve (0 findings)` on the exact same final state, verifying the 9-point red-test review checklist in [code-review](../code-review/SKILL.md): (a) runtime-only RED (no compile/typecheck/setup/Arrange failures) + per-test RED failure table, (b) zero business logic in contract stubs, (c) valid-by-default fixtures against DB/domain schema and planned reads, (d) independent blast-radius search confirming zero missed existing tests, (e) UI/E2E routes, selectors, and supported-locale texts match the locked spec contract with existing precondition steps passing, (f) shared test helper reuse from `TEST_MATRIX.md` (`Shared Test Helpers`) without duplicating existing setup, (g) full touched-scope existing test files and full test compile/typecheck ran so no missed old tests or stale mocks remain, (h) UI/E2E locators are container-scoped and verified unique (no duplicate-element traps) and every assertion is feasible against live DOM/API/DB or the locked spec, and (i) **strong anti-cheat assertions & full corner-case coverage** — reviewers explicitly challenge every test (*"Could a lazy or half-broken implementation fool this test?"*), rejecting weak `200 OK`-only / `isNotNull`-only checks and fragmented E2E tests that should be cohesive journeys.
   - Because the current Stage's tests are not frozen yet, route all confirmed real findings in the Stage diff back to the `Test Writer` subagent to fix, re-run linters, and re-confirm that every test still fails at runtime for the expected **RED** reason (or stays **GREEN** for pure-refactor pinning tests) after the last edit — expected runtime RED failures are the required state here, not a blocker for exiting the loop.
   - If a finding requires changing the approved spec, changing the approved 1-to-1 test count/list (adding, removing, or merging tests), or editing an earlier Stage's frozen test, **STOP and ask the user** first.
4. **STOP-GATE #2 (Red-test stop-gate):**
   - Per the global `tdd` skill's red-test stop-gate, **STOP**, provide a brief cold-re-entry recap, show the **per-test RED failure table** (`Test name` → `Exact failing line / reason`) from the real test run (zero skipped) plus the red-test `/code-review` loop count and final verdicts, and propose a commit message (`test(scope): ...`) covering the complete red-test set and contract stubs (together with the approved spec file, or separately if the user prefers).
   - When the `git-workbench` MCP tool `open_git_workbench` is available (in Antigravity), call it with `{ "repoPath": "<active-worktree-path>", "commitMessage": "<proposed test(scope): ... commit message>" }` so the user can review, stage, and commit directly in the side pane (still keep the proposed commit message block in chat as well).
   - Do not write production logic until the user reviews, commits, and gives explicit go-ahead (skip only if explicitly waived in the current request).
5. **Frozen Tests & Spec Guard (always enforced):**
   - Enforce the global `tdd` skill's **Frozen Tests** rule after Stop-Gate #2 — and **even if the user explicitly waives the commit pause**, all **test files** are still **FROZEN** immediately after runtime RED output is confirmed: never edit or add test files without separate explicit user permission (Phase 2 contract stub bodies are replaced with real implementation in Phase 3). If implementation or review uncovers a genuine test bug or required contract change, **STOP**, name the exact test/scenario and reason, and wait for permission — updating the spec first if behavior changes.

---

## Phase 3 — Minimal Implementation, Linters, and Green Tests

Delegate Phase 3 to a fresh **`Implementer` subagent** (passing worktree path, approved spec path, frozen-test rule, and instructions to self-activate `implement` + `kiss` + `review` + active project rules, list read files at the top of its report, and run a pre-return `review` + `kiss` self-check including 1-hop neighbors before returning). If Phase 4 `/code-review` returns findings, send fixes to the `Implementer` subagent (or a fresh one if its context is heavy).

1. Replace the Phase 2 contract stub bodies with the minimum implementation strictly defined by the specification — nothing extra, no speculative abstractions, no unrequested refactors, and no edits to frozen test files.
2. **Zero workarounds for broken, legacy, or awkward contracts (strict rule):** Never add fallback branches, optional/extra injections (e.g., `@Autowired(required = false)`, extra constructors), compatibility shims, or special-case bypasses in production code or tests just to accommodate a broken, legacy, poorly written, or inconvenient contract. Always fix the underlying contract, callers, or legacy code/tests directly and cleanly at the source — even when it takes more time. If fixing a broken or legacy test/contract conflicts with the Frozen Tests or Spec Guard rules, **STOP and ask the user** instead of adding a workaround.
3. Write clean code from the start following `kiss` (plain A1–A2 English names, flat linear `if`/`for` flow, ~30-line functions, no over-engineering) and project code-style / documentation rules.
4. Run the project's strict linters **before** running tests (using the project's linter script or toolchain) and fix every finding in touched files. Never silence linter rules (`# noqa`, `@SuppressWarnings`, `eslint-disable`) without explicit user OK.
5. Run the focused tests (and broader suite if project rules require it) with coverage enabled until every frozen test is **GREEN**. Verify **100% branch and line coverage** of the new/changed feature implementation (recording exact commands, test counts, and coverage numbers). If any line is genuinely unreachable boilerplate/framework plumbing that cannot be hit through public seams without brittle internal mocks, do **not** write a fake test — list those exact `file:line` gaps and explain why. If a real logic branch is uncovered, **STOP** and ask the user before adding a test (respecting the Frozen Tests rule).

---

## Phase 4 — `/code-review` Approval Loop

Run the global `/code-review` skill (`code-review`) over the current Stage's diff (and on single-stage tasks or the final Stage, over the complete `git merge-base` to `HEAD` diff plus uncommitted and untracked files), passing the approved spec path as context.

- Both fresh subagents (`review` and `kiss` + rules) run in parallel in a loop until **both** return `0` unresolved real findings on the exact same final state, with linters and relevant tests green after the last edit.
- **Frozen-test / spec guard:** if fixing any finding requires editing or adding a test or changing the spec, **STOP and ask the user** first.
- **Multi-stage handoff:** if another Stage follows in a multi-stage PR, **STOP** after Phase 4 passes and propose the current Stage's implementation commit so the user commits it before the next Stage's Phase 2 starts.

---

## Phase 5 — Runtime Verification and PR Proof

Delegate Phase 5 to a fresh **`Live Verifier` subagent** (passing worktree path, approved spec path, any `Before` artifact paths captured in Phase 2, and `proof` + `gate` live-UI rules) so all live checks (UI click-through, `curl`, DB `SELECT`/`EXPLAIN ANALYZE`, Before/After screenshots, and benchmarks) are executed and verified in one clean-context pass.

1. **Runtime / live verification, PR proof (`proof`), and cleanup:**
   - Collect concrete `proof` artifacts ready to attach to the PR:
     - For UI-visible changes: inspected Before & After screenshots.
     - **Optional demo video (`capture` plugin):** Screenshots remain the default; do not record video on every UI task automatically. When the user requests video proof, or when the change involves a multi-step UI flow, dialog sequence, or animation where motion proves the behavior better than stills, ask the user if they want a video (or record it directly if already requested) using `capture-demo-video` + `create-demo-video` per `proof` video rules.
     - For non-UI changes: live runtime traces per `proof` (HTTP/access-matrix, DB `SELECT`/`EXPLAIN ANALYZE`, Redis `TTL`, failure/concurrency repros, queue/worker logs, mail-catcher output such as MailHog, or red-before/green-after test output).
     - When a chart, diagram, flow, or sketch clarifies the proof alongside real runtime evidence: an inspected Excalidraw PNG via `excalidraw-diagram` following `proof` visual rules (not an ad-hoc HTML visual). Always open and inspect every image before citing or attaching it.
   - If performance/load tests or benchmarks were agreed in the spec, run them across multiple load levels, input sizes, or request counts. Record the exact command, a `Before / After` metrics table (p50, p90, p99 latency, throughput/error rate, memory/CPU, and query counts where relevant), and an inspected Excalidraw `Before / After` chart PNG rendered from the real measured numbers in a scratch folder outside git.
   - Keep temporary screenshots and Playwright scratch scripts **outside git** (so `git status` stays clean) and preserve them until the PR proof comment is uploaded and verified (for example, in `/gate`).
   - **Keep the app running after collecting verification proof:** do **not** stop the started application, dev servers, or isolated containers after Phase 5 (or during Phase 6/7/8 handoff). Leave them running so the user can inspect the live app or ask for additional screenshots or checks without waiting for a restart. Always include the **exact URL, login credentials, and UI navigation route** to see the changed state.
   - Stop isolated dev services/containers **only** when the user explicitly asks to stop/clean up (or during post-merge cleanup); when stopping them, verify that **both the worktree's containers AND their data volumes** are removed, without touching unrelated worktrees.
   - If live verification exposes a bug, return to Phase 3 and re-run Phase 4 (or stop and ask the user if the spec/tests must change).

---

## Phase 6 — Full Documentation Audit and Update (before the gate)

Delegate items 1–3 to a fresh **`Doc Auditor` subagent** (passing worktree path, approved spec path, `git merge-base` diff scope, Phase 2–5 summary outputs — test/coverage counts, `/code-review` loop counts, and Phase 5 proof paths — plus `stop-slop`, `humanizer`, `proof`, and project doc rules), then run item 4 (`/code-review`) as coordinator.

Run this phase on the **final, verified diff** (after Phase 5), so the docs describe what really ships. This phase is mandatory for every task type, including refactors and docs/rules-only changes. Skip it only if the user explicitly waives it in the current request.

1. **Build the change inventory from the diff:**
   - From the complete task diff (`git merge-base` to `HEAD` plus uncommitted and untracked files), list every user-visible or developer-visible fact the change adds, changes, or removes: features and UI behavior, API endpoints and payloads, DB tables/columns/migrations, config keys and env vars, queues/jobs/schedules, error codes and messages, CLI commands and scripts, permissions/roles, limits and defaults, renamed or deleted modules.
2. **Audit every existing doc that touches the inventory:**
   - Search the whole documentation map from Phase 0 (and project rule/skill files such as `AGENTS.md` and project skill references) for each inventory item: names, old names, endpoints, keys, and feature terms (`rg`/`grep`, not memory).
   - Classify each hit with `proof` (`file:line` + quote vs the code that proves it): **Accurate**, **Stale** (says something the code no longer does), **Incomplete** (misses new behavior), or **Obsolete** (describes removed behavior).
   - Also check cross-links: wikilinks or relative links to renamed/moved files must still resolve.
3. **Update or write the docs:**
   - Fix every Stale and Incomplete hit in place. Move or delete Obsolete content according to project rules (for example, `[ARCHIVED from file.md: date]`) instead of leaving two versions.
   - **New feature, endpoint, module, config, or workflow with no doc yet:** write a new doc in the place and format the project rules define, or use [references/documentation-formatting.md](references/documentation-formatting.md) when the project has no doc format. Describe purpose, how it works, contracts, config, failure modes, and how to operate/verify it — only what the code and spec confirm.
   - Apply project-mandatory docs (or [references/diary-formatting.md](references/diary-formatting.md) for diary entries when the project keeps one, and [references/issue-formatting.md](references/issue-formatting.md) when updating/closing GitHub Issues via `gh issue`).
   - Update the spec file's completed checklist items for Phases 1–6 (set `status: completed` after Phase 6 item 4 and Phase 7 pass, unless the project's own spec formatting rules explicitly require setting it in Phase 6).
   - Run project doc/vault linters when present and fix every finding in touched docs before item 4.
   - Keep one canonical definition per fact; point to it with project link/label conventions instead of copying it.
   - Write prose with `stop-slop` / `humanizer` rules (plain A1–B1 English, no filler) and keep every claim backed by code or runtime evidence. Mark anything not verified as `[UNVERIFIED]` or the project's placeholder label — never present a guess as fact.
4. **Docs `/code-review` approval loop:**
   Run the global `/code-review` skill (`code-review`) over the changed and newly created doc files (with the change inventory, audit table, approved spec, `stop-slop`, `humanizer`, `proof`, and project doc formatting rules in scope) until both subagents return `Approve (0 findings)` on the exact same final doc diff. Route any confirmed doc findings back to the `Doc Auditor` subagent to fix. If a fix needs a code, test, or spec change, **STOP and ask the user**.
5. **Stop rules:**
   - If the audit shows that code and spec disagree, or that docs describe behavior the user may have expected to keep, **STOP and ask** — never change code or tests here to match docs.
   - Docs-only edits in this phase don't re-open Phase 4. Any code change does: return to Phase 3/4.
6. **Audit table:** keep a short table (`doc file` → `Accurate / Updated / New / Archived` → one-line reason) for the final recap.

---

## Phase 7 — Live Self-Verification & Proof

**Mandatory `proof` skill:** Apply the global `proof` skill to verify every claim before handoff. Do not rely on summaries alone — every artifact cited in Phase 8 must be inspected directly, with any unchecked item explicitly marked `[UNVERIFIED]`.

1. **Inspect `Live Verifier` evidence:** Open and visually inspect every screenshot, extracted video key frame (if a demo `.webm` was captured), Excalidraw PNG, benchmark table, `curl` response, and DB query excerpt returned from Phase 5 to confirm they actually prove the spec requirements.
2. **Confirm live state:** Verify that the running application/containers left up by `Live Verifier` are still reachable and that the exact URL, login credentials, and UI navigation route are recorded for the user.
3. **Re-verify only if code changed after Phase 5:** Docs-only edits in Phase 6 do **not** require re-running `Live Verifier` (unless the project's own rules require a separate post-doc rerun). If any code or config changed after Phase 5 (or if any Phase 5 artifact is missing/unclear), send a targeted follow-up to `Live Verifier` (and re-run Phases 3–6 if a bug was fixed) before Phase 8. Keep the app and containers running for user inspection.
4. **Finalize spec status:** Once Phase 6 item 4 (`Approve`) and Phase 7 checks pass, ensure the spec file has `status: completed`, Phase 7 checked off, and the final Phase 6 `/code-review` loop count recorded.

---

## Phase 8 — Final Handoff

1. **Never commit or push:**
   - Never run `git commit` or `git push`.
2. **Final recap and handoff:**
   - Deliver a concise, cold-re-entry recap: project & branch, goal, spec path, changed files, key decisions, and any open issues.
   - **Attach concrete `proof` directly in the final reply** (not just "verified"): include links/paths to inspected Before & After screenshots, fresh command/log/API/SQL excerpts, benchmark tables, or red-before/green-after test output (plus changed-file coverage where project rules require it). Include the Phase 5/7 live verification results (`curl`, UI click-through, DB queries, and `proof` inspection) so the user can review everything before committing.
   - **Honest proof separation:** explicitly separate what was proven by unit/focused tests vs full suite vs live browser/runtime vs production/deployment. Always disclose any first-run failure or flake (never report a retried pass as clean green), and verify any pre-existing errors against the parent commit instead of guessing.
   - Include the `/code-review` loop counts and final verdicts (Phase 2 red tests and Phase 4 implementation — listed per Stage when the task used multi-stage Stages).
   - Include the Phase 6 documentation audit table plus the docs `/code-review` loop count and final verdicts.
   - If the project uses `gate` or `no-mistakes`, state as the single next step that once the user commits, they can run `/gate` (or `/no-mistakes`).
   - When the `git-workbench` MCP tool `open_git_workbench` is available (in Antigravity), call it with `{ "repoPath": "<active-worktree-path>", "commitMessage": "<proposed commit message>" }` so the user can review, stage, and commit directly in the side pane.
   - **Last block:** end with the proposed commit message following the project's format or [references/commit-format.md](references/commit-format.md) (never include `Co-Authored-By:` or AI attribution lines).
