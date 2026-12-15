---
name: code-review
description: >-
  Run an iterative two-subagent code review loop until both return zero
  issues: one deep /review subagent and one deep, wide rules + /kiss subagent.
  Activate when the user invokes /code-review, $code-review, or asks for
  a full two-agent review loop.
---

# Code Review Loop

Run two fresh, independent read-only subagents in parallel in a loop until **both** return `0` unresolved real findings on the exact same final state.

## Scope Discovery

1. Identify the review target:
   - The current branch diff (`git merge-base` to `HEAD`) plus all staged, unstaged, and untracked files — or the explicit files/commits/PR specified by the user.
2. Do **not** read, summarize, or paraphrase `review`, `kiss`, or project rules on behalf of the subagents. Each subagent activates and reads those skills and rules itself.

## Each Round

1. **Spawn two fresh, independent read-only subagents in parallel** (`research` in Antigravity, `spawn_agent` in Codex, `Explore`/`Agent` in Claude Code):
   - **Fresh every round:** never reuse or message a subagent from an earlier round. Each round starts with two brand-new subagents.
   - **Self-activation:** instruct each subagent to activate and read its required skills and all active global/project rules (`AGENTS.md`, `AGENTS.local.md`, project context/style skills) itself as its first step, and list the activated/read skill and rule files at the top of its report.
   - **Subagent 1 — Deep `/review`:**
     - Activates and follows `review` plus active project rules.
     - Reviews **both** the changes and the surrounding context as a whole: full touched files, surrounding architecture, data/control flow, callers and callees, contracts, concurrency/transactions, security, error handling, tests, performance, and potential bugs in the broader area — not just the diff hunks.
     - Overrides `review`'s standalone "wait for user direction before making edits" ending for this loop.
     - Returns numbered findings (`Critical`, `Important`, `Minor`) with `file:line` and concrete evidence, plus verdict: `Approve (0 findings)` or `Revise`.
   - **Subagent 2 — Deep & Wide Rules + `/kiss`:**
     - Activates and follows `kiss` plus all active global/project rules and code-style/naming standards.
     - Checks **both** the changed lines and the wider context around them: full enclosing functions/methods, types, public and internal contracts, neighboring callers, siblings, and related files — ensuring clarity, A1–A2 naming, flat control flow, simplicity, docstrings, and full rule compliance across the whole touched area, even in pre-existing parts of those symbols/contracts.
     - Returns numbered findings (`Critical`, `Important`, `Minor`) with `file:line` and concrete evidence, plus verdict: `Approve (0 findings)` or `Revise`.
   - **Scope boundary for unrelated legacy:** findings in touched files, enclosing symbols, contracts, neighbors, and surrounding architecture count toward `Revise` and must be resolved. Unrelated legacy issues in completely untouched modules are reported separately as `Out-of-scope / Follow-up` so they do not stall the loop, and the main agent offers to create a new issue for them at the end.
   - **Zero workarounds for broken, legacy, or awkward contracts (strict rule):** Both reviewers must flag (`Revise`) any fallback branch, optional/extra injection (e.g., optional/nullable wiring where a dependency is required, extra convenience constructors), compatibility shim, or special-case bypass added to accommodate a broken, legacy, poorly written, or inconvenient contract (in production code or tests). Never accept a crutch over fixing the contract cleanly at the source — even when it takes more time (stopping to ask the user if a frozen test or true external contract must be updated).
   - **Full-file audit for dead fields, redundant checks, and ceremony wrappers (strict rule):** Both reviewers must inspect **every touched file in full** (not just diff hunks) and flag (`Revise`) any of the following — even if pre-existing in those files:
     1. **Dead or duplicated internal fields:** any field in an internal model or inter-component/inter-service message that is never read on the receiving side or is duplicated across levels (only third-party APIs, public external APIs, and persistent DB schemas are frozen; internal contracts are not).
     2. **Redundant defensive checks after boundary validation:** any null/blank check, "just in case" default fallback, dynamic attribute probing, repeated trimming/normalization, or hidden fallback lookup on fields already guaranteed by entry validation or types (including defensive shims kept only for incomplete test stubs).
     3. **Single-use wrappers and dead abstractions:** any helper, single-field wrapper, or interface/protocol in touched files that has zero or one real caller (or is used only in tests) and adds indirection without hiding real complexity.
     4. **Type workarounds & custom re-implementations:** any loose field type patched with a custom validator/parser instead of fixing the field type directly, or custom boilerplate duplicating a standard/installed library already in the stack.
     5. **Divergent sibling callers/flows & hardcoded providers/locales:** any sibling caller or flow running its own copy of a shared mechanism (retries, validation, formatting, request shape) instead of using the single shared path, or generic layers/comments hardcoding specific providers or single-language user-facing strings.
     6. **Obsolete tests & stale documentation:** any test still asserting removed/legacy behavior, and any doc file referencing renamed/deleted paths, symbols, or retired behavior.
   - **Round 2+ context:** pass a short list of **already-settled items** (proven false positives with `file:line` proof and explicitly user-waived items from earlier rounds) so fresh subagents do not re-flag settled items.
   - *(Fallback: if subagents are unavailable in the current environment, run both checklists thoroughly in-session and state that no independent subagents were available.)*

### Red-test review checklist (when reviewing Phase 2 / red tests)

When the diff under review is a TDD red-test phase, **both** fresh reviewers must also check and flag `Revise` for any of the following:
1. **Runtime-only RED & per-test failure table:** Every new and updated test compiles, typechecks, and executes at runtime (zero compile/import/DI/DB-startup/Arrange failures), and the handoff includes a per-test RED failure table (`Test name` → `Exact failing line / reason`).
2. **Zero business logic in contract stubs:** Phase 2 contract stubs contain only names, types, signatures, and explicit "not implemented" errors (`UnsupportedOperationException` / `NotImplementedError` / `Error("Not implemented")`) — never working logic.
3. **Valid-by-default fixtures:** Every test fixture populates all required DB/domain fields plus every field the planned implementation (from the spec) will read, unless the test specifically verifies a missing/null-field validation error.
4. **Independent blast-radius search:** Each reviewer independently searches all test layers by every touched touchpoint (endpoints, routes, screens, shared components, DB tables/columns, enums, DTOs, queues, translation keys) and flags any missed existing test whose assertion will break after implementation.
5. **UI/Playwright E2E contract & precondition steps:** Every UI/Playwright E2E route, selector, and localized label (for every supported locale) matches the locked spec contract, and every existing-UI precondition step passes so failure happens specifically on the first new or changed element, route, or assertion.
6. **Shared test helper reuse & schema-checked SQL:** If the project uses `TEST_MATRIX.md` (see [test-matrix-template.md](../tdd/references/test-matrix-template.md)) or a DB schema snapshot, flag `Revise` if new or updated tests duplicate setup already provided in `TEST_MATRIX.md` (`Shared Test Helpers`), write one-off local setup that belongs in a shared helper, add/rename/remove a shared helper without updating `TEST_MATRIX.md`, or hand-write raw SQL `INSERT`s that bypass shared DB helpers or omit `NOT NULL` schema columns.
7. **Full touched-scope existing test files & compile/typecheck:** Verify that full existing test files of every touched module/scope and full test compilation/typecheck (`test-compile`, `tsc --noEmit`, or `pytest --collect-only`) ran before Stop-Gate #2 so stale mocks and missed existing tests surface before tests freeze.
8. **Scoped unique UI/E2E locators & assertion feasibility:** Verify UI/E2E locators are container-scoped (dialog, form, row, section, or `data-testid`) and unique (no duplicate-element traps), and every assertion is feasible against live DOM/API/DB or the locked spec contract.
9. **Strong anti-cheat assertions & full corner-case coverage:** Challenge every test (*"Could a lazy or half-broken implementation fool this test?"*), rejecting weak `200 OK`-only or `isNotNull`-only checks, fragmented E2E tests that should be cohesive journeys, and missing error/edge-case branches.

2. **Verify and Fix:**
   - Check every finding from both subagents against the real code.
   - Drop only proven false positives (record concrete `file:line` or runtime proof for why each is false).
   - Fix **every** confirmed real finding across all severities (`Critical`, `Important`, and `Minor`).
   - **Stop and ask the user** only if a fix requires changing a frozen test, altering an agreed external/API contract, or resolving a direct contradiction between the two reviewers that cannot be satisfied together.

3. **Re-run Checks and Next Round:**
   - After applying fixes, re-run the project linters and relevant tests until green.
   - Start the next round with two fresh subagents against the updated state.

## Exit Condition

- Do **not** stop the loop while either subagent reports unresolved real findings.
- Exit **only** when **both** subagents return `Approve (0 findings)` on the exact same final state (with linters and relevant tests green after the last edit).
- Present a concise summary: number of rounds, fixed findings by round, any proven false positives dropped, linter/test results, and the final `0 findings` verdict from both subagents.
- If any `Out-of-scope / Follow-up` findings were surfaced, list them briefly and offer to create a new issue for them (following the project's issue format/tracker if one exists).
