---
name: implement
description: >-
  Write clean, minimal, review-ready production code that passes linters and tests on the first pass.
  Use when implementing features or fixes (activated by Implementer in /forge, Step 3 of /forge-lite,
  or any production-code implementation task).
---

# Implement

Universal production-code implementation rules. Keep code simple, predictable, and review-ready so `/code-review` passes with minimal rounds.

**Project override rule:** If the repository defines its own code-style, architecture, or linter rules (`AGENTS.md`, `AGENTS.local.md`, or a project context skill), those supplement or override the defaults here.

---

## 1. Mandatory Self-Activation (First Step)

Before writing or editing any code:
1. Read and activate `kiss/SKILL.md`, `review/SKILL.md`, and all active global/project rules (`AGENTS.md`, `AGENTS.local.md`, and any project context/style skills) yourself — never rely on a coordinator summary.
2. List every activated/read skill and rule file at the very top of your report.

---

## 2. Scope, Minimal Implementation & Frozen Tests

- **Follow the spec strictly:** Replace Phase 2 contract stub bodies (or implement the agreed design) strictly according to the approved spec and Code-Shape Blueprint. Nothing extra: no speculative abstractions, no unrequested refactors.
- **Frozen Tests (never touch tests):** Never edit or add test files during implementation without explicit user permission. Always fit production code to the tests. If a frozen test blocks a clean fix or exposes a spec gap, **STOP** and report it to the coordinator instead of patching around it.
- **Zero workarounds for broken, legacy, or awkward contracts:** Never add fallback branches, optional/extra injections (e.g., `@Autowired(required = false)`), compatibility shims, or special-case bypasses. Fix broken callers, legacy wrappers, or awkward contracts cleanly at the source — or STOP and ask if a frozen test or external contract blocks it.

---

## 3. Folders, Files & Structure

- **One folder per business flow or feature:** Keep everything a flow needs together. Put code shared across flows in a topic-named folder, never generic `utils/`, `common/`, `misc/`, `core/`, or `helpers/`.
- **One file, one role:** Name each file after what is inside so a reader can pick it from a list without opening it. Split files by distinct responsibility, not arbitrary line counts.
- **Consistent naming patterns:** Keep file and role naming patterns consistent per service/module (and aligned with `kiss` unless project rules specify framework suffixes), and never reuse one suffix for two different roles.
- **Keep service maps true:** If a service or module maintains a README/map of flows and files, update it in the same change when adding, moving, or renaming files.

---

## 4. Docstrings & Comments

- **Plain English docstrings:** Where the language or project linter expects doc comments, write them on every new or changed file, class, interface, record, enum, method, function, constructor, field, constant, and test.
  - First line: one clear sentence with the subject stating what it really does today.
  - Add inputs, outputs, skipped/raised cases, side effects, and limits only when not obvious from the names.
  - Never write generated filler ("Handles the processing of...") or leave stale docstrings.
- **Comments explain *why*, never *what*:** Add an inline comment only before a non-obvious business branch, concurrency invariant, security check, performance trade-off, or legacy/regression context.

---

## 5. Errors, Logs & Security

- **Safe user-facing errors:** Never expose SQL, stack traces, tokens, prompts, or raw request bodies to users or external models. Log technical details internally and return a safe message.
- **Never swallow errors silently:** Catch only specific errors you can genuinely handle; let unexpected errors propagate to the global error handler.
- **Structured English logs:** Use the project's logging helper with a clear flow name, event name, short message, and safe context IDs. Never log secrets, tokens, passwords, or personal data.
- **Localization & language:** Route user-facing UI strings through the project's localization mechanism. Keep code, comments, logs, and technical docs in English.
- **Zero hardcoded secrets:** Keys, passwords, and connection strings come from environment variables or a secret manager.

---

## 6. Contracts & Boundaries

- **Validate at boundaries, trust inside:** Parse and validate untrusted inputs (HTTP requests, queue messages, external API responses) at system boundaries; keep internal domain logic clean without defensive `null` checks everywhere.
- **Text contracts:** Treat queue names, URLs, log event names, JSON/DTO field names, database columns, and AI tool names/docstrings/schemas as public contracts — change them only together with every reader.
- **Typed configuration:** Pass settings as typed objects, never as runtime string-key lookups (`getattr`, `globals`, or untyped string maps).

---

## 7. Stack-Specific Engineering Defaults

Apply these universal defaults unless overridden by project rules:

- **Java / Spring:**
  - Use constructor injection; default services to `@Transactional(readOnly = true)` and mark write methods `@Transactional`.
  - Never hold a DB transaction open across external network calls (short read tx → external call → short write tx). Remember `@Transactional` does not trigger on same-class self-calls.
  - Use `FetchType.LAZY` on JPA relations; avoid `Optional.get()`, `var`, wildcard imports, inline FQNs, and `@SuppressWarnings`.
  - Keep long-running work async (validate → save prepared state → publish message → return).
  - Never edit already-applied DB migrations; always inspect the schema snapshot or migrations before writing SQL.
- **Python:**
  - Use strict modern type hints (`X | None`, `list[str]`, avoid `Any`).
  - Keep async I/O non-blocking (offload blocking calls to a thread).
  - Never silence type/lint checks (`# noqa`, `# type: ignore`, `# pyright: ignore`) without explicit permission.
  - Use typed boundary models (e.g., Pydantic), constructor dependency injection, and structured exception logging (`logger.exception` in `except`).
- **TypeScript / React:**
  - Use `import type` for type-only imports; `interface` for object shapes and `type` for unions; no `I`/`T` prefixes.
  - Never add inline ESLint disable comments without explicit permission.
  - Keep server data, app-wide state, and local UI state cleanly separated; throw when a context hook is used outside its provider.

---

## 8. Linters First, Then Green Tests & Coverage

1. **Run strict linters before tests:** Run the project's linter script or toolchain on touched files and fix every finding. Never silence linter rules without explicit user OK.
2. **Run tests with coverage:** Run the focused tests (and broader suite if project rules require it) until every frozen test is **GREEN**.
3. **100% branch/line coverage of new/changed logic:** Record exact commands, test counts, and coverage numbers. List any genuinely unreachable framework boilerplate explicitly (`file:line` + reason). If a real logic branch is uncovered, **STOP** and ask before touching frozen tests.

---

## 9. Mandatory Pre-Return Self-Review (`review` + `kiss`)

Before handing back to the coordinator (or finishing):
1. Inspect your full `git diff` **and 1-hop neighbors** against both `review/SKILL.md` (bugs, edge cases, transactions/concurrency, security, contracts, blast radius) and `kiss/SKILL.md` (A1 Stranger Test, flat control flow, ~30-line functions, zero workarounds/legacy, docstrings, unused imports/variables).
2. Fix every issue found and re-run linters and tests so they are green after the last edit.
3. Include a brief **`Self-check`** section in your return report stating what you checked and what you caught and fixed before returning.
