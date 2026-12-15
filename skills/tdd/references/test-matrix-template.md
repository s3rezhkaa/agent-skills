# TEST_MATRIX.md Template `[CANONICAL]`

Use `TEST_MATRIX.md` inside each stack's test root (for example `tests/TEST_MATRIX.md` or `tests/e2e/TEST_MATRIX.md`) so every agent knows where tests belong, which shared helpers already exist, and which infrastructure traps to avoid.

## Recommended sections

```markdown
# Test Matrix (<Stack / Layer>)

## Rules for adding and updating tests

- Add new tests to the existing scope file below by priority.
- Create a new test file only for a genuinely new feature or scope (named `<feature> + level`), or with a written justification in the spec.
- Update this matrix whenever a test file or shared helper is added, renamed, or removed.

## Common pitfalls

- **<Actionable rule title>:** <concrete fix, helper, or constraint>.

## Shared Test Helpers

| Helper | Location | Purpose & Key Constraints |
|---|---|---|
| `signInAsUser` | `helpers/auth.ts` | Signs in through UI/API; requires seeded user. |

## Scope Map

| Scope / Feature | Test File | Boundary (Unit / IT / E2E) | Notes |
|---|---|---|---|
| Auth | `auth/auth.test.ts` | Integration | Covers login, refresh, lockout. |
```
