# Docstrings and Code Style `[CANONICAL]`

Plain-English code documentation and text-contract rules that apply across Java, Python, TypeScript/React, C#, and shell scripts.

> **Project override:** If the repository defines its own style guide or linter rules, follow those; otherwise apply these defaults alongside [SKILL.md](../SKILL.md).

## 1. Docstrings and comments

Code documentation is in plain A1–A2 English. It says what the code **really** does today, in words a beginner understands. A docstring that describes an old version or sounds generated ("Handles the processing of...") is worse than none.

- **Docstrings / doc comments** (Javadoc, Python docstring, JSDoc, XML doc): write them on files, types (classes, interfaces, records, enums), functions/methods, fields, constants, and tests where the language or project linter expects them. Good names come first; the doc comment confirms the name and never replaces a bad one.
  - First line: one sentence saying what it does with its subject (`Save one Markdown file into the knowledge base, or update its row.`).
  - Add extra lines only when not obvious from the names: what inputs mean, what comes back, what is skipped/raised, side effects, and limits.
  - Test docstrings state the behavior proved (`Saving a project without a name returns a validation error.`).
- **Inline comments** explain **why**, never what the next line does: non-obvious business branches, invariants, concurrency, security, performance trade-offs, and regression context.

## 2. Errors, logs, and user-facing texts

- **Safe error messages:** never expose SQL, stack traces, secrets, tokens, prompts, or raw request bodies to users or external callers. Log technical details internally; show safe text to the user.
- **Never swallow errors silently:** catch only the specific error you can handle; let unexpected errors reach the boundary handler.
- **Structured logs in English:** include flow/event name, short message, and safe IDs (`project_id`, `run_id`). Never log secrets, tokens, or personal data.
- **No secrets in code or docs:** keys, passwords, and connection strings come from environment variables or a secret manager.

## 3. Contracts that look like text

Some strings are read by another system, so renaming them silently breaks callers: queue names, URLs, log event names, JSON/DTO field names, database columns, and AI tool names/docstrings/input fields. Change them only together with every reader.

Pass configuration as typed objects rather than dynamic string lookups (`getattr`, `globals`, raw string maps).

## 4. Folder and file discipline

- **One folder per flow or feature;** place shared code in topic-named folders, not generic `utils/`, `common/`, `misc/`, or `helpers/` catch-alls.
- **File name matches its role;** split files by job rather than line count when a file holds two unrelated responsibilities.
- **Tests mirror production paths** and keep shared fakes/helpers scoped to their area.
