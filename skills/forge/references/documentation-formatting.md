# Documentation Formatting `[CANONICAL]`

Documentation describes how the system works **now**. A reader should find one place for each topic, trust that it matches the code, and see on the first screen what the thing does and where it lives.

> **Project override:** If the repository defines its own documentation structure, folders, or naming rules, follow those; otherwise use these defaults.

## Language

- **English only.** Titles, headings, table cells, lists, comments, and notes are written in English.
- **Exact quotes are the only exception.** A UI string, log line, or identifier that must stay exact goes in backticks or a quote block, with its English meaning next to it.
- **Plain language.** Short sentences, common words, active verbs. Explain a technical term in the same sentence the first time it appears (A2–B1 English).

## Two kinds of documents

| Kind | Default folder | Holds |
|---|---|---|
| Reference | `docs/architecture/` or `docs/` | One module or subsystem as a whole: architecture, API, database, operations. |
| Feature | `docs/features/` | One shipped feature or large cross-module capability. |

Small fixes, retry tuning, and prompt edits do not need a new feature document. They go to the diary (if used) and, if they change how a module works, to its reference document.

## What to do

1. **The feature already has a document:** update that document in place and add a row to its change history. Never create a second file about the same feature.
2. **A new feature:** create one document in the feature folder and link it from its parent reference document.
3. **A module changed how it works:** update its reference document.
4. **Canonical links:** keep one canonical definition per fact (`[CANONICAL]`); elsewhere point to it instead of copying. Move replaced content to an archive note (`[ARCHIVED from file.md: date]`) instead of keeping two live versions.

## Technical feature document template

```markdown
# ✨ Feature name [BETA]

**Last Updated:** YYYY-MM-DD
**Parent documents:** link to module reference doc(s)

## 📝 Description
What it does, for whom, and why. Two to five sentences, no implementation details.

## 📁 Key files
Paths from the repo root, grouped by area.

## 🏗️ Architecture
Parts and how they talk to each other. Include a Mermaid diagram when more than two parts take part.

## 🔌 API / 🗄️ Database / 🔗 Integrations
Only what the feature has: endpoints, tables and migrations, queues, external APIs.

## ⚠️ Limits
What does not work yet, known edge cases.

## 📜 Change history
| Date | Change |
|---|---|

## Related notes
Links to parent reference, diary entries, specs, and issues.
```

## Product / decision-workflow feature documents

Use this behavior-first format when a feature makes or suggests decisions for the user (recommendations, budget moves, alerts, scheduled analyses) so product, support, and business readers understand what the system does without reading code:

1. Short description.
2. What correct behavior looks like.
3. What the decision is based on: data sources in plain words.
4. Step by step: what happens from trigger to result.
5. Lifecycle and statuses.
6. What the user sees, and on which screen.
7. When the system must do nothing.
8. Limits of the current version.
9. What it gives the user.
10. Change history.

Rules for product feature docs:
- No code, method names, class names, or table names when plain words say the same thing.
- Explain math by its meaning and keep numbers with units/meaning ("after 72 hours a recommendation counts as stale").
- Always answer "when does the system stay quiet?".

## Before you finish

- Every path, class, and command in the document exists in the code now (verified, not remembered).
- Every internal link resolves.

## Not allowed

- Two documents about one feature.
- Future ideas described as if they already work.
- Empty sections or `TBD`. Remove a section that has nothing to say.
