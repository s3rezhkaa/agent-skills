# Diary Formatting `[CANONICAL]`

A diary entry tells a reader who was not there what changed in one work session, why, and how we know it works. Someone who opens it in three months should be able to answer three questions without reading the code: what was the problem, what changed, and what is still open.

> **Project override:** If the repository defines its own diary formatting rules or diary folder, follow those; otherwise use this default format when the project keeps a diary.

## Language

Write the whole entry in plain English (A2–B1).

## When to write one

Write an entry after every finished piece of work that changed files: a feature, a bug fix, a refactoring, a review, a deploy, or a rule change. Skip it for a plain question or a typo fix.

## File

- Default path: `docs/diary/YYYY-MM-DD-short-topic.md` (or the project's own diary folder), with the topic in lowercase kebab-case English.
- Do not maintain a shared index file (dates in file names sort entries and avoid merge conflicts across branches).

## Sections

Use these sections in order. Leave out a section that has nothing to say instead of writing "none".

| Section | What it holds |
|---|---|
| `# <emoji> Topic [STATUS]` | One line. Emoji from the table below; status `[STABLE]`, `[BETA]`, or `[EXPERIMENTAL]`. |
| `**Date:**` | `YYYY-MM-DD` |
| `**Maturity Score:**` | `N/10` and one sentence: why this score, and why not 10. |
| `**Context:**` | Why the work started: the problem, who asked, what was wrong before. One short paragraph. |
| `**What changed:**` | A `Before / After` table for changed behavior, or a short list grouped by area. |
| `**Key files:**` | Paths from the repo root, grouped by area. More than 10 lines go inside `<details>`. |
| `**Evidence:**` | Proof behind every claim the entry makes. One line per claim: `claim — proof`. Nothing you did not read or run. |
| `**Open points:**` | Postponed work, known limits, links to issues. Optional. |
| `**Related notes:**` | Links to the spec, feature doc, earlier entries, or issue `#<number>`. Only links that resolve. |

| Work | Emoji |
|---|---|
| Feature | ✨ |
| Bug fix | 🔧 |
| Refactoring | 🔄 |
| Tests | 🧪 |
| Security | 🔒 |
| UI | 🎨 |
| Performance | ⚡ |
| Architecture | 🏗️ |
| Docs and rules | 📝 |
| Ops, deploy | 🚀 |

## Evidence

Every claim in the entry has a proof in `**Evidence:**` (`claim — proof`):

- **A command you ran** and its real result: `pytest tests/unit/scripts -q` → 2 passed (1 failed before the fix).
- **Something you read:** file and line, log line, issue or PR number, or link to an earlier entry.
- **Something you saw:** screenshot or live check, with viewport or environment.

Rules:
- Write real numbers (`885 passed, 2 skipped`), not "tests pass".
- Unverified claims stay in the entry as `not checked` with the reason.
- A claim from another agent or session is not proof; verify it yourself or write `not checked`.
