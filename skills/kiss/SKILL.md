---
name: kiss
description: >-
  Keep code elementary, flat, and readable top-to-bottom with plain A1 English names and zero over-engineering.
  Use when writing, refactoring, or simplifying code in any language so a beginner or non-developer can follow
  every name and the full flow without decoding abstractions.
---

# KISS (Keep It Simple, Stupid)

Write code that reads like a plain story from top to bottom. Anyone with basic A1 English and no background in the codebase should understand every name and the full flow without guessing.

**Applies to every language:** Java, Python, TypeScript/React, C#, SQL, shell scripts, and anything else. Only the casing convention changes (`camelCase`, `PascalCase`, `snake_case`), never the naming clarity.

**Core rule: write code ONLY from the simplest constructs.** Plain names, plain `if` and `for`, short functions, nothing clever. When a rule below doesn't cover a case, choose the simplest construct that works. The sections below are examples of this rule, not a complete list.

## 1. Strict A1 English & Zero Technical Terms (Zero Exceptions)

A name must say **what** the thing is or does in plain, everyday product/user language using basic A1 English words. This is a strict, blocking rule for **every** file, class, interface, method, field, variable, constant, parameter, and test in scope (both new and pre-existing).

- **The A1 Stranger Test (mandatory for every name):** Look at the name alone, without reading the code or doc comment, and ask: *"Would a person with A1 English and zero programming background immediately understand what this is or does?"* If they would have to guess, look up a word, or open the file to figure it out, the name **fails** and must be renamed.
- **Zero technical terms in names (strict rule):** Never use developer jargon, architecture patterns, or technical suffixes in class, file, method, or variable names.
  - **Classes & files:** Use plain everyday phrases (`SendWorkspaceInvite`, `SavedWorkspaceInvites`, `DailySpendChart`, `WorkspaceInviteWindow`, `CleanOldLogins`). Ban technical suffixes, metaphors, and vague nouns: `Service`, `Repository`, `Manager`, `Handler`, `Processor`, `Orchestrator`, `Adapter`, `Guard`, `Factory`, `Helper`, `Store`, `Sender`, `DTO`, `Entity`, `Payload`, `Envelope`, `Model`, `State`, `Request`, `Response`, `Facade`, `Registry`, `Coordinator`, `Dispatcher`, `Resolver`, `Context`, `Metadata`, `Criteria`, `Spec`, `Widget`, `Popup`, `Box`.
  - **Methods & functions:** Use plain everyday action verbs (`startReportInBackground`, `deleteOldUserLogins`, `makeCampaignRowsForScreen`, `findOpenInvitesForWorkspace`, `sumDailySpend`). Ban developer verbs: `enqueue`, `invalidate`, `persist`, `fetch`, `query`, `hydrate`, `serialize`, `dispatch`, `upsert`, `revoke`, `emit`, `map`, `resolve`, `process`, `handle`, `execute`, `compute`.
  - **Variables, fields & parameters:** Use plain user-facing descriptions (`newProjectValues`, `linkValidSeconds`, `campaignFromDatabase`, `errorMessageForUser`, `activeWorkspaceIds`, `triesLeft`, `isEditWindowOpen`). Ban developer words and placeholders: `payload`, `dto`, `ttl`, `entity`, `response`, `request`, `data`, `result`, `res`, `tmp`, `item`, `obj`, `x`, `list`, `flag`, `loading`, `err`, `ctx`, `cfg`.
- **The ONLY allowed exceptions:**
  1. Mandatory language or framework requirements that break code if changed (for example, React `use...` hook prefixes).
  2. Fixed external boundaries (public JSON API fields, existing database table/column names, third-party SDK types).
  3. Everyday words any non-developer already knows (`email`, `password`, `link`, `file`, `page`, `database`, `user`, `button`, `url`) plus exact product words visible in the UI (`workspace`, `campaign`, `project`, `invoice`, `recommendation`).
- **Functions / methods = action + subject (+ condition or result), always self-contained.** Keep the full name even when the class or parameter repeats part of the context (`findOpenInvitesForWorkspace(workspaceId)`, not `findOpen(workspaceId)`). Never bare nouns (`summary`, `report`, `orderItem`). Use one consistent verb across sibling operations in the same module or type (`load...`, `save...`, `make...`).
  - Java: `getInvites(id)` → `findOpenInvitesForWorkspace(workspaceId)`, `cleanup(userId)` → `deleteAllLoginsForUser(userId)`
  - Python: `fetch_data(cid)` → `load_new_search_queries(campaign_id)`, `compute(rows)` → `sum_daily_spend(report_rows)`
  - React / TS: `handleSubmit(d)` → `sendWorkspaceInvite(email, role)`, `formatVal(v)` → `formatPriceWithoutCents(amount)`
- **Rename modules, types, and files when scope grows:** if a file or type was named after one original case and now handles a second distinct one, rename it to match its real job instead of leaving a stale name behind.
- **IDs name their owner:** `projectId`, `campaign_id`, `userId` — never bare `id`, `pk`, `ref`.
- **Booleans read as yes/no questions:** `isDone`, `has_images`, `canEdit`, `shouldRetry`.
- **No abbreviations or shortened words:** `settings`, `campaign`, `message` — never `cfg`, `cmpgn`, `ctx`, `mgr`, `msg`. (Standard terms like `url`, `api`, `json`, `html`, `id` inside `userId` are fine.)
- **Plurals for collections, units when they matter:** `campaigns`, `user_ids`, `wait_seconds` — never `campaignList` or bare `timeout`.
- **Distinct names for distinct behaviors:** `make_query_for_a` / `make_query_for_b`, not one generic `make_query` hiding different cases.
- **Name the real purpose and full scope — never half the truth or a vague "get X":** Even if every word is simple English, a name fails if a reader still has to open the code to know *why* it exists or *what else* it returns. Match the full scope of what the function actually reads or does, and name the user/business purpose rather than the internal mechanism.
- **Keep sibling file names symmetric:** Files inside the same folder that handle steps of one flow must share one clear, symmetric naming pattern (same prefix + concrete role) instead of mismatched ad-hoc names.

## 2. Top-to-Bottom Linear Flow

- **Validate first, return early.** Check bad inputs and edge cases at the top of the function and return or throw immediately so the main path stays flat at shallow indentation.
- **Read in story order.** Organize each file/class from high-level to detail: constants and state → setup/constructor → public operations → private helpers.
- **One file, one job; group folders by clear role.** Name each file after what is inside, and never dump mixed roles (entry, core logic, safety/limits, process steps, observability) into one flat directory — split them into small role-named subfolders. Avoid dumping unrelated helpers into `utils/`, `common/`, or `helpers/`.
- **Business numbers at the top.** Put business limits and numbers (`INVITE_VALID_DAYS = 7`) as `UPPER_CASE` constants at the top of the file or class even when used in only one function.
- **Keep component-only `Props` in the component file.** Put a component's own `Props` interface at the top of its `.tsx` file; reserve `models/` for shared domain models.
- **No ping-pong or hidden control flow (strict rule):** Reading a function top-to-bottom must show everything that happens next. Ban indirect ping-pong anywhere: React `useEffect` chains syncing state, in-process event buses or `@EventListener` for direct synchronous steps, callback-to-callback ping-pong, or duplicate state flags kept in sync manually. Derive computed flags on the fly (`isEditWindowOpen = editingProjectId !== null`) and call sequential steps directly in the owning function or handler.
- **No secret side effects or silent mutations (strict rule):** Functions whose names say they read, check, find, or build (`is...`, `has...`, `find...`, `load...`, `check...`, `build...`, `format...`) must NEVER mutate input objects, hidden state, or the database. Any state change or write must be explicit in the function name and called directly in the main flow.

## 3. Boring Control Flow Over Clever Code

- **Prefer plain `if / else` and `for` loops.** Familiar, single-step idioms (`Optional.orElseThrow(...)`, a 1-step `.map(...)` or list comprehension like `[user.id for user in users]`, or a short 1-line ternary) are fine when the line reads immediately like a plain sentence without decoding. Anything with 2+ chained steps, a condition inside a chain (`filter` + `map`), nested comprehensions, `flatMap().orElse()`, nested ternaries, or dense one-liners must be a plain `for` loop or `if / else`.
- **One operation per line with named variables.** When calculating values step by step, put each field and intermediate result into its own plain-named local variable (`subtotal`, `discountAmount`, `discountedSubtotal`, `taxAmount`) instead of chaining calls on one line.
- **No tangled boolean expressions.** Never leave a condition that combines more than 2–3 checks or mixes `&&`, `||`, and `!` into one dense expression. First check whether the underlying state can be simplified into one clear field; otherwise split the condition into plain named booleans or separate early `if (...) return` checks.
- **Obvious beats short.** A clear 10-line `if / for` block is always better than a 2-line puzzle. For 4–5 fixed cases, prefer a plain `if` chain directly inside the function over a separate lookup dict above it.
- **Prefer positive allow-lists over negative exclusion lists.** Explicitly declare what *is* included or allowed for each mode/role instead of taking everything and subtracting an `excluded_*` list.
- **Show every variant explicitly.** Handle each case in a visible `if / elif / else` or `switch` branch and fail loudly on unknown values instead of hiding cases in a generic fallback.

## 4. Small Functions (~30 Lines) & Parameters

- Keep a clear 25–30 line function with 3–4 sequential steps as **one flat top-to-bottom function** separated by blank lines and short numbered step comments (`// 1. ...`, `// 2. ...`) so the reader does not jump across tiny 5-line private helpers.
- Keep small React components (~30–40 lines) flat with an early `if-return` for empty/loading states instead of JSX ternaries and single-use micro sub-components.
- Extract private helpers (`validateWorkspaceAccess`, `build_summary_rows`) only when a function grows past ~30–40 lines or a step inside has real complexity (nested loop or conditions).
- Do not extract 1–2 obvious lines into a pointless one-caller wrapper.
- **Parameters & calls:** Pass up to 4 parameters directly. When a function needs 5+ parameters, or has two adjacent parameters of the same type that are easy to swap (such as two `UUID`s), group them into a simple `record` / dataclass / input object (`NewWorkspaceInviteInput`). In Python, always use keyword arguments when calling a function with 3+ parameters or raw numbers/booleans (`days_valid=7`).

## 5. Simplest Solution First (No Over-Engineering)

- **Pick the simplest working way.** If 200 lines can be 50 clear lines, write 50. Throw clear domain exceptions instead of complex result-wrapper hierarchies, and mutate fields plainly instead of copy-boilerplate when immutability is not required.
- **Reuse the stack's libraries — delete custom re-implementations.** When a standard or already-installed library covers the job (client, schema validation, retries, parsing), use it directly and delete the custom implementation instead of maintaining a parallel wrapper.
- **No speculative abstractions & keep one story in one file:** No interfaces for a single implementation, no factories, patterns, or options nobody asked for. Do not smear one business flow across 3–5 single-caller middleman classes or files (`*Guard`, `*SyncService`, `*Helper`, `*Mapper`) that force jumping between files to follow one action. When a method needs to split for readability or linter limits (~30 lines), keep its private helpers right below the caller in the **same file** (book order) instead of creating single-caller wrapper classes. Share code into a separate file only when a second real caller needs it.
- **Clean up after your change.** Remove imports and variables your edit made unused, and delete replaced internal wrappers in the same change.
- **Explicit visibility, no unnecessary restrictions.** State clearly whether each type, function, or member is public/exported or internal/private instead of relying on implicit language defaults. Do not add extra locking or sealing modifiers to ordinary types unless preventing extension actually protects a real invariant.

## 6. Check Immediate Neighbors (1-Hop Context)

Do not treat the diff as an isolated island. Whenever touched code uses a class, variable, field, type, constant, or helper from an untouched file, open that source file (one hop out) and check its name and design against the rules above.

- **Fix every bad internal name at the source — no "too many files" excuse:** if a class, file, method, field, or variable in touched files or 1-hop neighbors fails the A1 Stranger Test or is over-complicated, rename or simplify it directly at the source and update all internal callers and tests in the same change, no matter how many files it touches. Never silently skip it, defer it as "wide rename", or hide it behind a local alias.
- **Only stop and ask on true external boundaries:** ask the user before changing a contract only when it would break a third-party/public API outside your control, a persistent database table/column name, or a frozen test. Internal contracts between parts of your own system (services, modules, layers, internal messages) are **not** frozen.

## 7. Simplify the Model, Not Just the Syntax

- **One field, one truth.** Never mix two meanings in one flag or field (for example, a real domain state and a display priority). If a field stops telling the plain truth, fix it at its source instead of adding a second overlapping flag or a local workaround helper next to it.
- **Compute each fact once.** If one layer already knows a fact, pass that clear result downstream. Do not make callers or views rebuild the same fact from several raw fields.
- **Zero workarounds for broken, legacy, or awkward contracts (strict rule):** Never add fallback branches, optional/extra injections (e.g., `@Autowired(required = false)`, extra constructors), compatibility shims, or special-case bypasses to work around a broken, legacy, poorly written, or inconvenient contract (in production code, callers, or tests). Always fix the underlying contract, callers, or legacy code/tests directly and cleanly at the source — even when it takes more time. If a frozen test or external contract prevents fixing it directly, stop and ask the user instead of shipping a crutch.
- **Only true external boundaries are frozen — audit internal contracts end-to-end (strict rule):** The "do not break external contracts" exception applies **only** to boundaries outside your control (third-party APIs/SDKs, public APIs for external consumers, and persistent database schemas). Internal contracts between parts of your own system (services, modules, layers, internal messages) are **not** frozen. For every field in a touched data model or internal message, trace whether it is actually read on the receiving side and whether it is duplicated at another level. Any unused or duplicated internal field is a blocking finding — delete it in the same change.
- **Validate and normalize once at the boundary — zero redundant checks inside (strict rule):** Perform null/blank checks, type validation, and normalization (trimming, filtering, coercion) **once at the entry boundary** (fail-fast). Inside business logic, never re-check what the type system or entry validator already guarantees: no redundant null/empty checks, no "just in case" default fallbacks, no dynamic attribute probing instead of direct field access, no repeated normalization of already-cleaned fields, and no hidden fallback lookups to backfill required fields. Keep absence checks **only** for fields that are genuinely optional by business meaning. If defensive code exists only to support incomplete test stubs, fix the tests to pass valid data and delete the defensive code.
- **Zero single-use wrappers and ceremony abstractions (strict rule):** Audit every helper function, wrapper type, single-field container, and interface/protocol in touched files by its real caller count. If it has only one real caller (or exists only for tests) and does not hide genuine complexity, delete it and use the value or type directly.
- **Zero legacy code (strictly forbidden).** Actively hunt for and delete legacy code across **full touched files** (not just changed lines): old wrappers, compatibility shims, fallback branches for removed shapes, deprecated fields, dead flags, and aliases kept for old callers. Migrate all callers to the new contract and delete the old one in the same change. Keep backwards compatibility only when the user explicitly asks for it.
- **Delete before you simplify.** Before rewriting a convoluted field, branch, or UI element, ask whether it is still needed at all. If a value is threaded through several layers for little real purpose, propose removing it instead of polishing it.
- **Fix the type, not a validator workaround (strict rule):** When a field has a strict domain type (for example, a number or enum instead of free text), change the field's type directly in the model/contract instead of keeping a loose type with a custom validator or parser next to it.
- **Keep generic layers provider-agnostic and locale-free (strict rule):** Shared models, helpers, and comments must not hardcode specific providers/integrations unless the logic truly depends on that provider, and must not hardcode user-facing text in a single language bypassing localization.
- **Keep parallel siblings consistent — one shared mechanism (strict rule):** When several sibling callers, branches, handlers, or flows do the same job (retries, schema validation, formatting, request shape), use one shared mechanism and one consistent shape across all of them. Never leave one caller running its own copy of a retry loop or a divergent field layout.

## 8. Strict Readability Gate (Code and Tests)

Apply this gate strictly to **all** code you write or review:

- **Mandatory A1 name audit (blocking):** Before finishing or approving, inspect **every** class name, file name, method name, field name, parameter, and variable in all touched files and 1-hop neighbors — including pre-existing names. Any name that a person with A1 English cannot understand without opening the code is a blocking finding. Flag and rename it even if it already existed before the diff or touches many callers.
- **The book test:** Read every file and function in scope and ask: *"Can a junior developer — or even a non-developer with A1 English — read this top-to-bottom like a plain set of instructions in a book, without decoding programming tricks?"*
- **Fix complexity early, do not patch around it:** If the answer is no, actively delete, simplify, or rewrite the confusing part — even if that takes more effort or requires updating internal contracts and callers now. Paying the cleanup cost today pays off every time the code is read later. Never settle for a local band-aid when the real model is tangled.
- **Tests must be just as plain and legacy-free:** Test names, descriptions, setup, and assertions must use basic A1 English so that even someone with basic English and no coding background can immediately read the test and understand **what it checks** and **what rule the code must follow**. Keep tests short (3–5 lines) with baseline data in `@BeforeEach` / fixtures, prefer separate `@Test` methods over `@ParameterizedTest`, group large test classes with `@Nested` / `describe`, prefer simple in-memory Fakes over `MagicMock` in Python, and query React elements by role/text scoped to their container (or use a locked `data-testid` when scoping containers or avoiding duplicate-element collisions). Avoid tangled test setups, cryptic mocks, or clever helpers that hide what is being tested. Never keep or add tests for removed behavior — including tests that only check that deleted fields, flags, or old paths are absent; tests must describe only the current live contract.

## 9. Docstrings, Style, and Examples

See [docstrings-and-style.md](references/docstrings-and-style.md) for A1–A2 docstring, error/log safety, and folder-structure rules, and [examples/](examples/) for concrete Bad vs Good comparisons across Java, Python, and TypeScript/React:

| Topic | File |
|---|---|
| Folder names | [folders.md](examples/folders.md) |
| File names | [files.md](examples/files.md) |
| Class names | [classes.md](examples/classes.md) |
| Method names & parameters | [methods.md](examples/methods.md) |
| Function structure | [functions.md](examples/functions.md) |
| Code flow (loops & conditions) | [code-flow.md](examples/code-flow.md) |
| Test names | [test-names.md](examples/test-names.md) |
| Test structure | [test-structure.md](examples/test-structure.md) |
| Directory structure | [directory-structure.md](examples/directory-structure.md) |
| Simplicity & avoiding over-engineering | [simplicity.md](examples/simplicity.md) |
