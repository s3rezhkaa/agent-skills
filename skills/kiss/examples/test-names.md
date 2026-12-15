# Test Naming Examples

Use the formula `action_condition_expectedResult` plus a plain A1 English description (`@DisplayName`, docstring, or `it(...)` text) that a non-developer can immediately understand.

## Example 1: Duplicate invite check (Java)

### Bad
```java
@Test
void testSendInviteDuplicate() {
    // ...
}
```

### Good
```java
@Test
@DisplayName("Sending an invite to an email that already has an open invite returns a conflict error")
void sendWorkspaceInvite_whenEmailAlreadyInvited_returnsConflictError() {
    // ...
}
```

**Why:** `testSendInviteDuplicate` does not tell you what the code must actually do (ignore, resend, or fail); the good name states action, condition, and expected result.

---

## Example 2: Missing permission check (Java)

### Bad
```java
@Test
@DisplayName("Should throw AccessDeniedException for non-owner")
void shouldThrowWhenNotOwner() {
    // ...
}
```

### Good
```java
@Test
@DisplayName("Deleting a project as a regular member fails with access denied")
void deleteProject_whenUserIsNotOwner_throwsAccessDenied() {
    // ...
}
```

**Why:** Names the action (`deleteProject`), condition (`whenUserIsNotOwner`), and outcome (`throwsAccessDenied`) cleanly.

---

## Example 3: Expired token cleanup (Python)

### Bad
```python
def test_cleanup_1():
    """Test token cleanup."""
    ...
```

### Good
```python
def test_delete_old_login_tokens_when_token_is_older_than_30_days_removes_it():
    """Deletes login tokens that are older than 30 days and keeps recent ones."""
    ...
```

**Why:** Anyone reading the test report knows both the rule (30 days) and what is expected without opening the test file.

---

## Example 4: Empty report input (Python)

### Bad
```python
def test_empty_list():
    ...
```

### Good
```python
def test_sum_daily_spend_when_report_rows_are_empty_returns_zero():
    """Returns zero total spend when there are no report rows."""
    ...
```

**Why:** `test_empty_list` gives zero context about which function or rule is tested.

---

## Example 5: Invite button state on screen (Vitest / React)

### Bad
```typescript
it("handles submit error", () => {
  // ...
});
```

### Good
```typescript
it("shows an error message and keeps the email input when sending the invite fails", () => {
  // ...
});
```

**Why:** States the condition (`when sending the invite fails`) and both visible outcomes (`shows an error message` and `keeps the email input`).

---

## Example 6: Overly technical test description (Java)

### Bad
```java
@Test
@DisplayName("Invokes repository.findByStatusAndWorkspaceId and maps DTO list")
void testGetInvites() {
    // ...
}
```

### Good
```java
@Test
@DisplayName("Loading open workspace invites returns only invites that are still waiting")
void findOpenInvitesForWorkspace_whenAcceptedInvitesExist_returnsOnlyWaitingInvites() {
    // ...
}
```

**Why:** Tests describe business behavior for a human reader, not internal method calls like `repository.findByStatusAndWorkspaceId` or `DTO`.
