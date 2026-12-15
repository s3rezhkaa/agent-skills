# Spec Formatting `[CANONICAL]`

A spec says exactly what to build and how to check it. Someone who did not take part in the discussion can open it, read the status paragraph, follow the 8 fixed phases in order, and know at each step whether the result is right. If you cannot yet name the phases, the tests, and the done criteria, you do not have a spec yet: create an issue (`gh issue create`) for a future task or put partial thoughts in notes.

> **Project override:** If the repository defines its own spec formatting rules or spec directory, follow those; otherwise use this default format.

## Language

Write the whole spec in plain English: no mixed-language lines.

## File and frontmatter

Default path: `docs/specs/YYYY-MM-DD-<topic>-spec.md` (or the project's own specs directory).

```yaml
---
type: spec
created: YYYY-MM-DD
status: draft        # draft, ready, in-progress, completed, abandoned
tags: [spec, domain]
issues: []           # for example [#23]; empty list if none
branch:              # filled when the feature branch/worktree is created in Phase 1
---
```

## Status

| Status | Meaning | Who changes it |
|---|---|---|
| `draft` | Still being discussed in Phase 1. At least one decision is open. `branch` is filled once the worktree exists. | The Coordinator creates it. |
| `ready` | The user approved the spec (Stop-Gate #1). The Coordinator may start Phase 2. | Only after the user says so in chat. |
| `in-progress` | Phase 2 has started (baseline capture or red tests). | The Coordinator, when Phase 2 starts. |
| `completed` | Every Done Criteria line is true and has a row in `Evidence`, Phase 6 documentation audit + doc linter (if any) + `/code-review` and Phase 7 proof inspection (when applicable) are done, and `Completion` is filled. | The Coordinator, at the end of Phase 7 (or after Phase 6 `/code-review` when Phase 7 is `N/A: docs/rules-only`). |
| `abandoned` | Dropped on purpose. One line in `Completion` says why. | The Coordinator, after the user says so. |

An agent never starts Phase 2 from a `draft` spec. If a decision is open, ask the user one question at a time, write each resolved decision into the spec immediately, and only then ask for `ready` approval (Stop-Gate #1).

## Title and sections

The title is always `# Spec: <what changes, in plain words>`. Never `PRD:` or `Plan:`.

Use these top-level sections in order. Extra material (large file maps, rename tables, review evidence) goes to a companion file (see "Size and companion files").

| Section | What it answers |
|---|---|
| Status paragraph (quote block under the title) | Where the work stands now: the phase (and Stage, if multi-stage) that is done, what is next, what blocks it. Rewrite it after every phase. |
| `Problem` | What is wrong or missing now, seen from the user or business. Include evidence: a log line, an issue, or a user quote. |
| `Solution` | What the user gets after the work. Three to five sentences. |
| `User Impact` | What changes for the user, the operator, and the developer. One line each. |
| `Implementation Decisions` | Decisions that shape the code: module borders, contracts, schema or API changes. Each decision says what, why, and which alternative was rejected. |
| `Current-State Snapshot` | Exact current definitions and `file:line` pointers for affected layers (see "Pre-spec inspection"). |
| `Target Change Map` | Exact target files, a concrete **Code-Shape Blueprint** (new/modified classes, interfaces, method signatures, short pseudocode, concrete filled example objects/JSON payloads, and exact edit locations), schema/config edits, new tests, and existing tests covering the changed behavior. |
| `Testing Decisions` | Exact grouped 1-to-1 test list by area/stack (only touched areas) with `New / Update / Delete` status, per-group counts, total count, and test layer rationale (minimal mocking: prefer zero mocks, <=1% of test code). |
| `Phases` | The 8 fixed delivery phases below (with optional numbered Stages repeating Phases 2–4 for large single-PR tasks). |
| `Out of Scope` | What this spec does not cover on purpose, each item with a reason. |
| `Risks and Rollback` | What can go wrong (data, migrations, broad renames, LLM costs) and how to undo each step. Write "none, the change is only documentation" if true. |
| `Done Criteria` | Statements anyone can check: "all targeted tests pass", "old path appears nowhere in docs". |
| `Evidence` | Proof behind the claims in `Problem`, `Implementation Decisions`, and `Done Criteria`. See "Evidence". |
| `Todo List` | One checkbox per fixed phase (or per `Stage N — Phase 2/3/4` when multi-stage). |
| `Completion` | `Not completed yet.` until Phase 7 (or after Phase 6 `/code-review` for `docs/rules-only`). Then: date, PR number, test counts and coverage of changed files, `/code-review` loop counts (Phase 2, Phase 4, Phase 6), what was not done, follow-ups. |
| `Related notes` | Links to issues, companion files, and diary entries. |

## Phases (8 fixed delivery phases)

Every spec uses the same **8 fixed phases** in order so an agent never skips stop-gates, `/code-review` loops, runtime proof, doc audits, or final live verification. Never renumber or drop Phases 1–8.

| Phase | Name | Executor | What must happen |
|---|---|---|---|
| **Phase 1** | Workspace Init, Interview & Specification (**Stop-Gate #1**) | `Coordinator` | Create feature branch/worktree, inspect affected layers (for UI/E2E: start the worktree app upfront and inspect the live target screen with screenshot + DOM/accessibility roles; for DB changes: inspect `NOT NULL` columns and foreign-key references / delete order in the schema snapshot or migrations), complete the interview, fill `Current-State Snapshot`, `Target Change Map` (with **Code-Shape Blueprint**, structured blast-radius search across all test layers, and locked UI routes/supported-locale labels/`data-testid` or ARIA roles), `Testing Decisions` (exact grouped 1-to-1 test list), present the **Code-Shape Blueprint** and exact grouped test list in plain `bro` format (for Stage 1 if multi-stage), then **STOP** for approval (`draft` → `ready`). |
| **Phase 2** | Baseline Proof, Red Tests & Red-Test `/code-review` Loop (**Stop-Gate #2**) | `Test Writer subagent` → `/code-review` (2 fresh subagents via `Coordinator`) | Coordinator sets `ready` → `in-progress` and removes temporary UI preview scaffolding (for Stage 2+, presents Stage K's exact grouped test list in `bro` format for approval first). `Test Writer` self-activates `tdd` + `kiss` + `review` + active project rules (lists read files at top of report), captures `Before` baseline, adds minimal **contract stubs** (zero business logic) and required schema/entity contracts so all tests compile and run, reuses/extends `TEST_MATRIX.md` (`Shared Test Helpers`) if present, writes **strictly 1-to-1** the approved test list with valid-by-default fixtures and strong anti-cheat assertions, updates/deletes existing tests asserting old behavior, runs full existing test files of touched scopes + full test compile/typecheck + linters, runs every new/updated test at runtime → per-test RED failure table, and runs a pre-return `review` + `kiss` + 9-point red-test self-check before returning. Coordinator runs `/code-review` (9-point red-test checklist) until both reviewers return `Approve (0 findings)` while tests fail at runtime for the expected RED reason. **STOP** with per-test RED failure table + review verdict and propose `test(scope): ...` commit. Once RED is confirmed, **all test files are frozen**. |
| **Phase 3** | Minimal Implementation, Linters & Green Tests | `Implementer subagent` | `Implementer` self-activates `implement` + `kiss` + `review` + active project rules (lists read files at top of report), replaces Phase 2 contract stub bodies with the minimum implementation strictly defined by the spec (no workarounds for broken/legacy contracts, no edits to frozen test files), runs strict linters **before** tests and fixes every finding in touched files, runs focused tests (or full suite when required) with coverage until every frozen test is **GREEN** with 100% branch/line coverage of new/changed logic (listing any unreachable framework boilerplate explicitly), and runs a pre-return `review` + `kiss` self-check (including 1-hop neighbors) before returning. |
| **Phase 4** | Implementation `/code-review` Approval Loop | `/code-review` (2 fresh subagents via `Coordinator`) + `Implementer subagent` for fixes | Run the two-subagent `/code-review` loop over the current Stage diff (and full `git merge-base..HEAD` diff on single-stage or final Stage) with the approved spec as context until both reviewers return `Approve (0 findings)` on the same final state, with linters and tests green after the last edit. In multi-stage PRs, pause after Phase 4 to propose Stage `K`'s implementation commit before Stage `K+1` starts. |
| **Phase 5** | Runtime Verification & PR Proof | `Live Verifier subagent` | Start (or reuse) the app and verify the change end-to-end under `proof` (UI click-through, `curl`, DB `SELECT`/`EXPLAIN ANALYZE`, Before & After inspected screenshots, benchmarks, or runtime traces) outside git so `git status` stays clean. Keep the app/containers running and return exact artifact paths, URL, login credentials, and UI route. |
| **Phase 6** | Full Documentation Audit, Update & Docs `/code-review` Loop | `Doc Auditor subagent` → `/code-review` (2 fresh subagents via `Coordinator`) | Coordinator passes Phase 2–5 summary outputs. `Doc Auditor` builds a change inventory from the final diff, audits project docs (`Accurate / Stale / Incomplete / Obsolete`), fixes Stale/Incomplete docs, archives Obsolete content, writes new docs where needed, writes a diary entry if the project uses one, updates/closes related issues, updates Phase 1–6 checklist items, and runs doc linters if present. Coordinator runs `/code-review` over changed/new doc files until both return `Approve (0 findings)`. Record the audit table. |
| **Phase 7** | Live Self-Verification & Proof | `Coordinator` (re-invokes `Live Verifier` only if code changed after Phase 5) | Open and visually inspect every Phase 5 artifact under `proof`, confirm the running app/containers are still reachable with URL/credentials/route recorded, and re-run `Live Verifier` only if code or config changed after Phase 5. Set `status: completed`, check off Phase 7, and record Phase 6 `/code-review` loop count in `Completion`. Keep the app and containers running. |
| **Phase 8** | Final Handoff | `Coordinator` | Never run `git commit` or `git push`. Deliver a cold-re-entry recap with concrete proof, honest proof separation (unit vs full suite vs live vs production), `/code-review` loop counts and verdicts, Phase 6 doc audit table, next step (`/gate`), and proposed commit message as the final block. |

### Phase fields

Every phase heading (`### Phase N: <fixed name>` or `### Stage K (<name>) — Phase N: <fixed name>`) includes:

- **Executor:** who runs this phase (`Coordinator`, phase subagent, and/or `/code-review` 2 fresh subagents).
- **Goal:** one sentence.
- **Depends on:** `none` or the earlier phase/stage it needs.
- **Red test:** *(required for Phase 2)* the tests to add/update and the expected failure reason. For a pure refactor write GREEN pinning tests; for docs/rules-only write `N/A: docs/rules-only`.
- **Changes / Deliverables:** what this phase produces (code decisions, review verdict, proof artifacts, or updated docs).
- **Checks:** exact commands and expected results.

### Multi-stage tasks (one PR, repeating Phases 2–4)

Prefer splitting independent pieces into separate PRs and specs. When a large task **cannot** be split into separate PRs, keep **Phases 1–8 fixed** and divide execution into numbered **Stages** (`Stage 1 (<name>)`, `Stage 2 (<name>)`, …):

1. Run **Phase 1** once (full spec covering all Stages, Stop-Gate #1).
2. Repeat **Phase 2 → Phase 3 → Phase 4** for every Stage in order (presenting Stage `K`'s grouped test list in `bro` format before `Stage K — Phase 2` when `K >= 2`, keeping earlier Stages' tests frozen, and pausing after `Stage K — Phase 4` to propose Stage `K`'s implementation commit).
3. Run **Phase 5 → Phase 6 → Phase 7 → Phase 8** once at the end on the assembled change.

### Task-type carve-outs

- **Pure refactor (no behavior change):** Phase 2 writes or runs **GREEN** pinning tests before moving code (still pause at Stop-Gate #2 if new tests were added, and run the Phase 2 `/code-review` loop).
- **Docs/rules-only changes (no code behavior):** keep all 8 headings in `## Phases`, mark code-only phases (Phases 2–5 and Phase 7) as `N/A: docs/rules-only`, execute Phase 1, Phase 6, and Phase 8 in full, and set `status: completed` + fill `Completion` right after Phase 6's docs `/code-review` loop passes.

## Pre-spec inspection

Before asking for approval (Stop-Gate #1), inspect every layer the task touches:

- Read the relevant code, DB schema/migrations, API/DTOs, UI components, and config/queues. For UI/E2E tasks, start the worktree app upfront in Phase 1 and inspect the live target screen directly (screenshot + real DOM/accessibility roles and navigation). For DB changes, record `NOT NULL` columns and foreign-key references / delete order from the project schema snapshot or migrations.
- Record exact current definitions (`file:line` pointers, table columns, types, constraints, endpoint shapes, UI routes/states) in `Current-State Snapshot` — strictly for affected layers.
- List exact target edits in `Target Change Map`. Follow existing-file-first test placement (check `TEST_MATRIX.md` if present) and reuse `Shared Test Helpers`.
- **Code-Shape Blueprint (required inside `Target Change Map` for all code tasks; `N/A: docs/rules-only` otherwise):**
  - New classes, interfaces, types, enums, DTOs, or components to add (exact names and roles).
  - New or changed methods/functions with their signatures.
  - Short pseudocode (5–15 lines) for each key method or flow.
  - Concrete filled example objects / JSON payloads for each key variant or state, plus resulting interface shapes.
  - Exact edit locations (`file:line` or symbol) for every modified file.
  Move long blueprints to a companion `-manifest.md` file if the spec grows past ~150 lines.
- **Discover existing tests upfront (structured blast-radius search):** search all relevant test layers by every touched touchpoint (endpoints, routes, screens, shared components, DB tables/columns, enums, DTOs, queues, translation keys) and record every affected existing test as `file + test name + action (update / delete)` (or explicit `0 affected`). For UI/E2E tasks, lock exact routes, localized labels/keys, and stable `data-testid` or exact ARIA roles.

## While the work runs

After each phase (or Stage phase), update the same spec: tick the checkbox in `Todo List`, add the phase's proof to `Evidence`, rewrite the status paragraph, and update any decision that changed (with the reason).

## Evidence

`Evidence` is a table with three columns: `Claim`, `Proof`, `Date`. One row per claim:

- **A command you ran** and its real result with numbers.
- **Something you read:** `file:line`, log line, issue/PR number, or diary link.
- **Something you saw:** screenshot or live check with viewport/environment.

Rules:
- A `draft` spec may have evidence for `Problem` only (`Nothing run yet.` for the rest).
- A Done Criteria line is ticked only when its row exists in `Evidence`.
- Unverified claims are written as `not checked` with the reason, never hidden.
- Another agent's report is not proof; verify it yourself.

## Size and companion files

Keep the spec readable in one sitting. If it grows past ~150 lines, move long file maps, rename tables, or detailed review logs to `YYYY-MM-DD-<topic>-manifest.md` (or `-verification.md`) in the same folder and link it from `Related notes`.

## Template

```markdown
---
type: spec
created: YYYY-MM-DD
status: draft
tags: [spec, domain]
issues: []
branch:
---

# Spec: Name

> **Status:** Phase 1 in progress (draft). Next: Stop-Gate #1 approval, then Phase 2. Blocked by: approval.

## Problem
## Solution
## User Impact
## Implementation Decisions
## Current-State Snapshot
## Target Change Map
## Testing Decisions
## Phases
### Phase 1: Workspace Init, Interview & Specification (Stop-Gate #1)
**Executor:** Coordinator
**Goal:** ...
**Depends on:** none
**Changes / Deliverables:** ...
**Checks:** Spec approved (`status: ready`).

### Phase 2: Baseline Proof, Red Tests & Red-Test `/code-review` Loop (Stop-Gate #2)
**Executor:** Test Writer subagent (`tdd` + `kiss` + `review` self-activated + pre-return self-check) → `/code-review` (2 fresh subagents via Coordinator)
**Goal:** ...
**Depends on:** Phase 1 (`status: ready`)
**Red test:** ...
**Changes / Deliverables:** ...
**Checks:** Read-files list + pre-return `review` + `kiss` + 9-point red-test self-check; linters on touched tests/stubs → 0 findings; full test compile/typecheck + touched scope test files pass or fail only at expected RED lines → per-test RED failure table; `/code-review` (9-point red-test checklist) → `Approve (0 findings)`; Stop-Gate #2 commit (`test(scope): ...`).

### Phase 3: Minimal Implementation, Linters & Green Tests
**Executor:** Implementer subagent (`implement` + `kiss` + `review` self-activated + pre-return self-check)
**Goal:** ...
**Depends on:** Phase 2 (frozen tests committed)
**Changes / Deliverables:** ...
**Checks:** Read-files list + pre-return `review` + `kiss` self-check (including 1-hop neighbors); strict linters → 0 findings; focused tests + coverage → all GREEN, 100% branch/line coverage of new/changed logic.

### Phase 4: Implementation `/code-review` Approval Loop
**Executor:** `/code-review` (2 fresh subagents via Coordinator) + Implementer subagent for fixes
**Goal:** ...
**Depends on:** Phase 3
**Changes / Deliverables:** Route all confirmed findings to Implementer without editing frozen tests or spec.
**Checks:** `/code-review` on Stage / full diff → `Approve (0 findings)` from both subagents; linters and tests GREEN after last edit.

### Phase 5: Runtime Verification & PR Proof
**Executor:** Live Verifier subagent
**Goal:** ...
**Depends on:** Phase 4
**Changes / Deliverables:** Live verification artifacts outside git; app kept running with URL, credentials, and route.
**Checks:** ...

### Phase 6: Full Documentation Audit, Update & Docs `/code-review` Loop
**Executor:** Doc Auditor subagent → `/code-review` (2 fresh subagents via Coordinator)
**Goal:** ...
**Depends on:** Phase 5
**Changes / Deliverables:** Diff change inventory, docs audit (`Accurate / Stale / Incomplete / Obsolete`), updated/new docs, diary entry (if used), issue updates, Phase 1–6 checklist updated, audit table.
**Checks:** Doc linters (if any) → 0 findings; docs `/code-review` → `Approve (0 findings)` from both subagents.

### Phase 7: Live Self-Verification & Proof
**Executor:** Coordinator (re-invokes Live Verifier only if code changed after Phase 5)
**Goal:** Inspect every Phase 5 artifact under `proof`, confirm the running app is reachable, and finalize spec `status: completed`.
**Depends on:** Phase 6
**Changes / Deliverables:** Inspected Phase 5/7 proof recorded in `Evidence`, spec set to `status: completed`, `Completion` filled; app kept running.
**Checks:** All Phase 5/7 artifacts inspected with zero unexplained discrepancies; app still reachable.

### Phase 8: Final Handoff
**Executor:** Coordinator
**Goal:** Deliver cold-re-entry recap, concrete proof, all `/code-review` loop counts, doc audit table, and proposed commit message (no commit/push).
**Depends on:** Phase 7
**Changes / Deliverables:** Final handoff reply ready for commit and `/gate`.
**Checks:** No uncommitted junk; every Done Criteria line backed in `Evidence`.

## Out of Scope
## Risks and Rollback
## Done Criteria
## Evidence
| Claim | Proof | Date |
|---|---|---|
## Todo List
- [ ] Phase 1: Workspace Init, Interview & Specification (Stop-Gate #1)
- [ ] Phase 2: Baseline Proof, Red Tests & Red-Test `/code-review` Loop (Stop-Gate #2)
- [ ] Phase 3: Minimal Implementation, Linters & Green Tests
- [ ] Phase 4: Implementation `/code-review` Approval Loop
- [ ] Phase 5: Runtime Verification & PR Proof
- [ ] Phase 6: Full Documentation Audit, Update & Docs `/code-review` Loop
- [ ] Phase 7: Live Self-Verification & Proof
- [ ] Phase 8: Final Handoff
## Completion
Not completed yet.
## Related notes
```

## Not allowed

- Replacing `Implementation Decisions` with a raw file list without explaining decisions and tradeoffs.
- Vague checks: "handle errors", "add tests", "make sure it works".
- `TBD`, "later", or an `Open Questions` section in a `ready` spec.
- A `Checks` line without a command or verifiable verdict, or a Phase 2 `Red test` line without the expected failure.
- Renumbering or dropping any of the 8 fixed phases (use `N/A: <reason>` only for valid task-type carve-outs).
- Skipping any of the three `/code-review` loops or the Phase 6 documentation audit.
- A ticked `Done Criteria` line with no row in `Evidence`.
- Starting Phase 2 before `status: ready`, or without presenting and getting approval for the exact grouped 1-to-1 test list in `bro` format.
- Accepting compile, typecheck, DI/DB startup, or Arrange failures as valid RED in Phase 2, putting business logic into Phase 2 contract stubs, or omitting the per-test RED failure table at Stop-Gate #2.
