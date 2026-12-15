---
name: review
description: >-
  Thorough, evidence-based review of code changes, PRs, plans, or incoming review feedback.
  Covers scope, architecture, blast radius beyond the diff, code quality, tests, performance,
  adversarial stress-testing, and verification gates. Use for "review", "code review",
  "check this", "blast radius", "stress test this code", or receiving review feedback.
---

# Review

Thorough, evidence-based review grounded in the project's rules and real verification. **Do NOT modify production code during a review — the review is the deliverable.**

- **Reviewing changes, PRs, or plans:** follow Steps 1–6 below.
- **Receiving external review feedback:** follow `references/code-review-reception.md` first (verify against the codebase before implementing; push back with technical reasoning if wrong; no performative praise).
- **Evaluating completion claims:** apply `references/verification-before-completion.md` (no pass/fixed claims without fresh command output).

## Step 1 — Load Rules, Context, and Domain Skills

1. Read the active global and project `AGENTS.md` (and `AGENTS.local.md` or project context skills if present). These govern judgment.
2. Check installed skills (`.agents/skills/`, `~/.codex/skills/`, `~/.gemini/config/`) for any that match the touched stack (e.g., databases, Playwright, language guides) and consult them.
3. Determine scope from the user's message, branch diff (`git merge-base` to `HEAD` plus working tree), or referenced PR/plan. Ask only if genuinely ambiguous.

Auto-detect review workflow from context and change size:
- **SELF-REVIEW (code written in this session) or BIG CHANGE** (50+ lines, 3+ files, or architectural/cross-service change): spawn a **fresh read-only reviewer subagent** (`research` in Antigravity, `spawn_agent` in Codex, `Explore`/`Agent` in Claude Code) — or parallel subagents across areas for large diffs — that did not participate in writing the code. Give it only the scope/diff, task intent, and active rules (`AGENTS.md`, domain skills) so it inspects Steps 2–3 without author bias and returns concrete suspected issues, blast-radius risks, and testing gaps.
- **SMALL CHANGE in a fresh review-only session** (<50 lines changed, <3 files, no architectural shift, and not written in this session): inspect files directly in the main context.

## Step 2 — Blast Radius Beyond the Diff

Listing direct `grep` callers is not enough. Look for what symbol search misses:
- Wire/API contracts (HTTP JSON shapes, status codes, schema fields, backward compatibility).
- Database migrations, column types, indexes, locks, and existing data assumptions.
- Async boundaries (queues, retries, idempotency, consumer/producer version skew).
- Cache keys, feature flags, config defaults, and UI lifecycle/teardown order.
- Downstream callers 2–3 hops away.
- Upstream 1-hop dependencies: untouched helpers, validations, types, or shared state that the diff relies on (check for existing bugs, broken invariants, or duplicated logic in the same module).

For risky or subtle changes, name **the one key fact** the change's safety depends on and push verification as far as cheap: pointed `file:line` → step-by-step trace → actual test/script execution → live app reproduction. Mark anything unrun as unproven.

## Step 3 — Five-Part Assessment Pipeline

Work through all sections in order against the project's rules:

1. **Scope Check** (when reviewing against a plan or task): inspect `git diff --stat` and commits; flag out-of-scope edits or missing requirements.
2. **Architecture & Boundaries**: system design, boundary validation vs internal trust, coupling, shared mutable state/concurrency, security/auth/access control, blast radius. Audit internal contracts end-to-end (only third-party APIs, public external APIs, and persistent DB schemas are frozen; flag dead or duplicated fields in internal models/messages, divergent sibling flows/callers that duplicate a shared retry/validation/formatting mechanism, custom re-implementations where a stack library already covers the job, and provider-specific hardcoding in generic layers).
3. **Code Quality & Maintainability**: inspect **full touched files** (not just diff hunks) for naming clarity, shallow linear flow, module/function size, DRY violations, error handling, silent failures (swallowed exceptions or broad catch/fallback defaults hiding errors), missing edge cases, leftover legacy wrappers or bolted-on patches, redundant defensive checks after boundary validation (null/blank checks, "just in case" defaults, dynamic attribute probing, repeated normalization, or fallback lookups on fields guaranteed by entry validation or types), loose types patched with custom validators instead of fixing the type, single-use wrappers/abstractions, hardcoded single-locale user strings, and documentation accuracy (no stale paths, symbol names, or retired behavior). **Zero workarounds for broken, legacy, or awkward contracts (strict rule):** reject any fallback branch, optional/extra injection, extra convenience constructors, compatibility shim, or special-case bypass added just to accommodate a broken, legacy, poorly written, or inconvenient contract (in production code, callers, or tests); require fixing the contract, callers, or legacy code/tests cleanly at the source — even when it takes more time.
4. **Tests**: coverage gaps across unit/integration/E2E tests, missing failure modes and corner cases, **zero obsolete tests** (flag any remaining test asserting removed/legacy behavior or relying on incomplete stubs that force defensive shims in production code), and **honest behavior checks** — tests must verify the real intended behavior, never hide bugs or weaken/fit assertions just to stay green (no mocked tautologies or source-string grep tests). If the real expected behavior is ambiguous or underspecified, **stop guessing and ask the user** (use `grill-me` when several branches of behavior need alignment).
5. **Performance**: N+1 queries, missing indexes, unbounded fetches/memory growth, missing caching or blocking calls on hot paths.

## Step 4 — Adversarial Stress-Test (Optional / On Request)

When the user asks to *stress-test*, *interrogate*, *try to break*, or *find blind spots* in a high-risk diff (security, locking, migrations, concurrency):
- Spawn a separate read-only or isolated-worktree subagent with one brief: **break this change and prove each finding by running code** (failing test, repro script, or command output).
- Keep only findings proven by an actual run; report unverified suspicions separately as hypotheses.

## Step 5 — Verification Gate

Before stating that tests, lint, build, or fixes pass, or when verifying behavior, UI changes, or subagent findings:
- Apply `references/verification-before-completion.md`.
- When reviewer subagents return findings, the **main agent acts as verifier**: check each finding against the real code, drop false positives, and confirm real bugs or behavioral risks by running tests or live checks rather than forwarding unverified text claims as proven facts.
- **Every confirmed `Critical` or `Important` finding requires concrete proof:** a failing test, scratch reproduction script, API/SQL call, or log excerpt for logic/backend bugs; a real rendered screenshot for UI/layout issues; or a flow/architecture diagram (using the `excalidraw-diagram` skill when available, or Mermaid) when text alone cannot show the execution path or race clearly. Any suspected issue that cannot be reproduced at runtime must be separated out and labeled `Hypothesis (unverified at runtime)`.
- Run the relevant checks yourself (or inspect fresh, complete output from this session). Never extrapolate from partial runs, lint-only passes, or agent claims.
- Do not start the app separately for each finding. When the project has a local run setup and runtime verification is practical (strictly following project rules such as worktree isolation and never touching shared databases), start the app once, check the affected flows in a single batch, and attach concrete evidence (command output, logs, API responses, or screenshots).
- Alternatively, prove disputed logic by running existing tests or a temporary reproduction test/script in a scratch folder (do not leave edits in production files during a review).
- If starting the app or running a check is not possible or practical, state the gap and mark those items explicitly as `not verified in running app`.
- Explicitly separate **Verified findings** (backed by code read, test run, or live app evidence) from **Inferred risks** and **Testing gaps**.

## Step 6 — Output Format & Verdict

List findings first, ordered by severity, numbered (`1`, `2`, `3`...):

- **Severity:**
  - `Critical` (blocks acceptance): correctness bug, data loss, security/access flaw, missing tests for new behavior, breaking contract/migration.
  - `Important` (blocks acceptance): likely regression, edge-case gap, concurrency/performance risk, clear rule/architecture violation, or any violation of the strict full-file rules in Step 3 (dead/duplicated internal fields, redundant defensive checks after boundary validation, loose types patched with custom validators, single-use wrappers/abstractions, divergent sibling mechanisms, custom re-implementations of stack libraries, provider/locale hardcoding in generic layers, obsolete tests, or stale docs). Never downgrade these to `Minor` / `Accept with notes`.
  - `Minor` (optional cleanup): low-risk style or wording polish that does not violate any strict rule above.
- **Concrete evidence:** exact `file:line`, what breaks or violates which rule, and the concrete proof artifact (test/script/API/log output, screenshot, or diagram) — or an explicit `Hypothesis (unverified at runtime)` label if it could not be run.
- **Options (for Critical/Important tradeoffs):** give 2–3 concrete options (`A`, `B`, `C`, including "do nothing" where reasonable) with effort, risk, and a recommended option.
- **Blast radius summary:** state the key safety fact and how far it was verified (or unproven).

End with a **Verdict**:
- **Accept** — all checks pass, scope clean, tests present and verified. If there are no real issues, return **Accept** with zero findings; do not invent speculative `Minor` nitpicks just to look thorough.
- **Accept with notes** — only `Minor` items remain; list them briefly.
- **Revise** — any `Critical` or `Important` issue blocks acceptance; list exact required fixes.

Present all sections together and wait for user direction before making edits.
