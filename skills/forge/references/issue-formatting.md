# Issue Formatting `[CANONICAL]`

Project issues live on GitHub and are managed with `gh issue` (`gh issue list`, `gh issue view`, `gh issue create`, `gh issue edit`, `gh issue close`), never as `.md` backlog files in the repository.

> **Project override:** If the repository uses a different issue tracker or custom labels, follow the project's rules; otherwise use this format for the current GitHub repository.

Write every new issue in plain English: a short title that names the problem, labels for kind/status, and a body that a developer who was not in the conversation can act on. Acceptance criteria must be a verifiable checklist.

## When to create one

Create an issue for one follow-up on one subject: a bug, enhancement, refactoring, tech debt, documentation gap, or infrastructure task. Do not create an issue for work already done (use a diary entry) or for a large multi-phase task (use a spec).

## Commands

- **List open issues:** `gh issue list --state open --limit 100`
- **Read an issue:** `gh issue view <number>`
- **Create an issue:** `gh issue create --title "..." --body "..." --label <kind> [--label deferred] [--assignee <user>]`
- **Mark deferred / blocked:** `gh issue edit <number> --add-label deferred`
- **Close an issue:** `gh issue close <number> --comment "Fixed in PR #<pr>."` (add `--reason "not planned" --label wontfix` when closing without implementation)

## Labels

Every new issue gets at least one kind label (`bug`, `enhancement`, `documentation`, `question`, `help wanted`, `good first issue`). Add a status label when needed:

- `deferred` — postponed for later (do not pick up unless asked).
- `wontfix` — closed without implementation.
- `duplicate` / `invalid` — closed as duplicate or invalid.

## Title

- Say what is wrong or needed in under 70 characters.
- No kind prefix like `Bug:` or `[FEATURE]`; labels already say it.
- Bug title names the symptom; task title is an imperative.

## Body templates

### Bug

````markdown
## Description
One or two sentences: what breaks, for whom, how often.

## Steps to reproduce
1. ...
2. ...

## Expected behavior
...

## Actual behavior
`ErrorName` in `path/to/file.py:192`; ...

```text
<exact error or stack trace>
```

## Acceptance criteria
- [ ] A test reproduces the bug and fails before the fix.
- [ ] ...

## Related
- Found in ...
````

*(Leave out "Steps to reproduce" only if found by reading code; state that in Description and point to the line.)*

### Enhancement, refactoring, and other tasks

```markdown
## Summary
One or two sentences: what should change.

## Motivation
Why: the problem today, who it hurts, what it costs.

## Proposed solution
The approach at the level of behavior and contracts (not a file-by-file plan).

## Alternatives considered
Optional: the one other serious option and why not.

## Acceptance criteria
- [ ] ...
```
