# Commit Message Format `[CANONICAL]`

Never run `git commit` or `git push` yourself. Always propose the commit message for the user to run.

> **Project override:** If the repository defines its own commit convention, follow it; otherwise use this format.

## Format

Use a lowercase English description. The scope names the affected area (for example `ops`, `java`, `backend`, `frontend`, `python`, `ai`, `docs`, `tests`, `database`).

```text
type(scope): short lowercase english description

- point A
- point B
- point N
```

Common types:
- `feat`: new behavior or capability
- `fix`: bug fix
- `test`: red-test phase or test-only changes
- `refactor`: behavior-preserving code cleanup
- `docs`: documentation, specs, diary, or rules
- `chore`: tooling, config, or build maintenance

## Strict ban

Never add a `Co-Authored-By:` line or any other AI attribution line to a commit message or pull request description.
