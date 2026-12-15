# Universal Testing Principles `[CANONICAL]`

Stack-agnostic rules for documenting tests, handling async/time/randomness, reorganizing tests, and diagnosing failing tests.

> **Project override:** If the repository defines its own testing guide, follow that; otherwise apply these defaults alongside [SKILL.md](../SKILL.md).

## 1. Documenting test code

Test comments explain the contract, not repeat the code:
- **Top-level test container / suite:** short plain-English doc comment naming the production subject, the boundary crossed, external dependencies controlled, state created and how it is cleaned up, and why this level was chosen.
- **Test method / function:** document non-obvious conditions, race protection, security setup, or important side effects kept/forbidden (initial state, action, expected result).
- **Public / reusable test helpers:** always document inputs, created state, return value, side effects, and limits.

## 2. Async, time, and randomness

- Synchronize on observable state, an event, or a completed contract — never on an arbitrary `sleep` or fixed delay.
- Match timeouts to the real contract and explain non-default timeouts. Never fix a race condition by raising a timeout.
- Control time, randomness, IDs, and event order with deterministic fakes or injected clocks where they affect the result.
- Test retry, redelivery, and duplicate messages separately from the normal happy path.

## 3. Reorganizing scattered tests

- Reorganization changes where tests live and what they are called — never which scenarios are covered.
- Forbidden: deleting tests, weakening assertions, removing cases, or mixing independent product areas just to reduce file count.
- Before moving tests, build a manifest (source file/container, test case, subject, level, boundary, target container) so every case appears once and before/after counts match.

## 4. Working with a failing test

1. Read the full output; separate an assertion failure from an environment/setup error.
2. Identify whether the cause is production code, fixture, boundary, timing, or an external dependency.
3. Check whether the failure existed on the base commit before your changes.
4. Fix the root cause, never weaken an assertion to get a green run.
5. After fixing, rerun the focused check and the affected group.

## 5. Anti-patterns to reject

- One huge test container mixing unrelated product areas.
- Generic setup helpers that hide what the test is actually doing.
- Shallow `not null` / `200 OK`-only assertions when concrete fields or side effects matter.
- `sleep` instead of waiting for observable state.
- Shared mutable fixtures across tests without isolation.
- Production retry logic without tests for temporary failure and exhausted attempts.
