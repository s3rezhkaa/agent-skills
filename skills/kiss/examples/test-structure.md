# Test Structure Examples

Keep each test short (around 3–5 lines). Put baseline objects and default mocks in `@BeforeEach` / pytest fixtures / `beforeEach`, and override **only** the one input or mock behavior that differs in that test. Do not hide assertions inside custom helper methods.

## Example 1: Short test overriding only what changes (Java)

### Bad
```java
@Test
void sendWorkspaceInvite_whenEmailAlreadyInvited_throwsConflict() {
    UUID workspaceId = UUID.randomUUID();
    String email = "alex@example.com";
    Workspace workspace = new Workspace(workspaceId, "Acme", false);
    WorkspaceMember owner = new WorkspaceMember(UUID.randomUUID(), workspaceId, "owner@example.com", WorkspaceRole.OWNER);
    when(workspaceStorage.findWorkspaceById(workspaceId)).thenReturn(Optional.of(workspace));
    when(memberStorage.findMember(workspaceId, owner.userId())).thenReturn(Optional.of(owner));
    when(inviteStorage.existsOpenInvite(workspaceId, email)).thenReturn(true);

    assertThrows(ConflictException.class,
            () -> inviteSender.sendWorkspaceInvite(workspaceId, email, WorkspaceRole.MEMBER));
}
```

### Good
```java
@BeforeEach
void setUp() {
    when(workspaceStorage.findWorkspaceById(WORKSPACE_ID)).thenReturn(Optional.of(ACTIVE_WORKSPACE));
    when(memberStorage.findMember(WORKSPACE_ID, OWNER_ID)).thenReturn(Optional.of(OWNER_MEMBER));
    when(inviteStorage.existsOpenInvite(WORKSPACE_ID, TARGET_EMAIL)).thenReturn(false);
}

@Test
void sendWorkspaceInvite_whenEmailAlreadyInvited_throwsConflict() {
    when(inviteStorage.existsOpenInvite(WORKSPACE_ID, TARGET_EMAIL)).thenReturn(true);

    assertThrows(ConflictException.class,
            () -> inviteSender.sendWorkspaceInvite(WORKSPACE_ID, TARGET_EMAIL, WorkspaceRole.MEMBER));
}
```

**Why:** The baseline happy setup lives in `@BeforeEach`, so the test highlights the exact single difference (`existsOpenInvite` is `true`) in 3 lines.

---

## Example 2: Visible assertions instead of hidden assertion helpers (Java)

### Bad
```java
@Test
void acceptInvite_whenInviteIsOpen_addsMemberAndMarksAccepted() {
    WorkspaceInvite result = inviteAcceptor.acceptInvite(INVITE_ID, USER_ID);
    assertInviteAcceptedProperly(result, INVITE_ID, USER_ID);
}
```

### Good
```java
@Test
void acceptInvite_whenInviteIsOpen_addsMemberAndMarksAccepted() {
    WorkspaceInvite acceptedInvite = inviteAcceptor.acceptInvite(INVITE_ID, USER_ID);

    assertTrue(acceptedInvite.isAccepted());
    verify(memberStorage).addMember(WORKSPACE_ID, USER_ID, WorkspaceRole.MEMBER);
}
```

**Why:** Reading the test shows immediately what must be true; hiding `assert` and `verify` inside `assertInviteAcceptedProperly` forces the reader to jump away.

---

## Example 3: Shared baseline fixture in Python (pytest)

### Bad
```python
def test_apply_discount_when_promo_code_is_missing_keeps_full_total():
    order = Order(id=uuid4(), workspace_id=uuid4(), currency="USD", total=Decimal("100"))
    discount_storage = FakeDiscountStorage(active_discounts={"SAVE20": Decimal("20")})
    result = apply_discount(order, promo_code=None, discount_storage=discount_storage)
    assert result == Decimal("100")


def test_apply_discount_when_promo_code_is_valid_subtracts_amount():
    order = Order(id=uuid4(), workspace_id=uuid4(), currency="USD", total=Decimal("100"))
    discount_storage = FakeDiscountStorage(active_discounts={"SAVE20": Decimal("20")})
    result = apply_discount(order, promo_code="SAVE20", discount_storage=discount_storage)
    assert result == Decimal("80")
```

### Good
```python
@pytest.fixture
def sample_order() -> Order:
    return Order(id=uuid4(), workspace_id=uuid4(), currency="USD", total=Decimal("100"))


@pytest.fixture
def discount_storage() -> FakeDiscountStorage:
    return FakeDiscountStorage(active_discounts={"SAVE20": Decimal("20")})


def test_apply_discount_when_promo_code_is_missing_keeps_full_total(sample_order, discount_storage):
    final_total = apply_discount(sample_order, promo_code=None, discount_storage=discount_storage)
    assert final_total == Decimal("100")


def test_apply_discount_when_promo_code_is_valid_subtracts_amount(sample_order, discount_storage):
    final_total = apply_discount(sample_order, promo_code="SAVE20", discount_storage=discount_storage)
    assert final_total == Decimal("80")
```

**Why:** Shared fixtures keep every test down to 2–3 lines focused purely on the changed input (`promo_code`) and expected result.

---

## Example 4: One test checks one behavior (Java)

### Bad
```java
@Test
void testInviteFlow() {
    assertThrows(ConflictException.class, () -> inviteSender.sendWorkspaceInvite(WORKSPACE_ID, EXISTING_EMAIL, WorkspaceRole.MEMBER));
    WorkspaceInvite created = inviteSender.sendWorkspaceInvite(WORKSPACE_ID, NEW_EMAIL, WorkspaceRole.MEMBER);
    assertNotNull(created);
    inviteAcceptor.acceptInvite(created.id(), NEW_USER_ID);
    assertTrue(memberStorage.exists(WORKSPACE_ID, NEW_USER_ID));
}
```

### Good
```java
@Test
void sendWorkspaceInvite_whenEmailAlreadyInvited_throwsConflict() {
    when(inviteStorage.existsOpenInvite(WORKSPACE_ID, TARGET_EMAIL)).thenReturn(true);

    assertThrows(ConflictException.class,
            () -> inviteSender.sendWorkspaceInvite(WORKSPACE_ID, TARGET_EMAIL, WorkspaceRole.MEMBER));
}

@Test
void sendWorkspaceInvite_whenEmailIsNew_savesAndEmailsInvite() {
    WorkspaceInvite createdInvite = inviteSender.sendWorkspaceInvite(WORKSPACE_ID, TARGET_EMAIL, WorkspaceRole.MEMBER);

    assertEquals(TARGET_EMAIL, createdInvite.email());
    verify(emailSender).sendWorkspaceInviteEmail(createdInvite);
}
```

**Why:** When `testInviteFlow` fails, you have to debug which step broke; separate 3-line tests pinpoint the exact broken rule.

---

## Example 5: Clean UI test with `beforeEach` baseline (Vitest)

### Bad
```typescript
it("shows error when invite fails", async () => {
  const user = userEvent.setup();
  vi.mocked(api.loadWorkspace).mockResolvedValue({ id: "w1", name: "Acme" });
  vi.mocked(api.sendWorkspaceInvite).mockRejectedValue(new Error("Server error"));
  render(<WorkspaceInviteWindow workspaceId="w1" />);
  await user.type(screen.getByLabelText("Email"), "alex@example.com");
  await user.click(screen.getByRole("button", { name: "Send invite" }));
  expect(await screen.findByText("Could not send invite")).toBeInTheDocument();
});
```

### Good
```typescript
beforeEach(() => {
  vi.mocked(api.loadWorkspace).mockResolvedValue({ id: "w1", name: "Acme" });
  vi.mocked(api.sendWorkspaceInvite).mockResolvedValue(undefined);
});

it("shows an error message when sending the invite fails", async () => {
  vi.mocked(api.sendWorkspaceInvite).mockRejectedValue(new Error("Server error"));
  render(<WorkspaceInviteWindow workspaceId="w1" />);

  await fillEmailAndClickSend("alex@example.com");

  expect(await screen.findByText("Could not send invite")).toBeInTheDocument();
});
```

**Why:** Baseline workspace loading stays in `beforeEach`, and the UI action helper keeps the test readable in 4 lines without hiding the assertion.

---

## Example 6: Never test deleted or legacy behavior (Python)

### Bad
```python
def test_parse_report_ignores_removed_v1_legacy_flag():
    raw_row = {"clicks": 10, "legacy_v1_mode": True}
    parsed = parse_report_row(raw_row)
    assert parsed.clicks == 10
```

### Good
```python
def test_parse_report_row_when_clicks_are_present_reads_clicks():
    raw_row = {"clicks": 10}
    parsed = parse_report_row(raw_row)
    assert parsed.clicks == 10
```

**Why:** Tests must describe only the current live contract, never keep old retired flags or legacy branches alive.

---

## Example 7: Separate `@Test` methods vs `@ParameterizedTest` (Java)

### Bad
```java
@ParameterizedTest
@NullAndEmptySource
@ValueSource(strings = {"   ", "\t"})
@DisplayName("Creating a project with blank name fails")
void createProject_whenNameIsBlank_throwsValidationError(String invalidName) {
    assertThrows(ValidationException.class,
            () -> projectCreator.createProject(WORKSPACE_ID, invalidName));
}
```

### Good
```java
@Test
@DisplayName("Creating a project with null name fails")
void createProject_whenNameIsNull_throwsValidationError() {
    assertThrows(ValidationException.class,
            () -> projectCreator.createProject(WORKSPACE_ID, null));
}

@Test
@DisplayName("Creating a project with empty name fails")
void createProject_whenNameIsEmpty_throwsValidationError() {
    assertThrows(ValidationException.class,
            () -> projectCreator.createProject(WORKSPACE_ID, ""));
}

@Test
@DisplayName("Creating a project with spaces only fails")
void createProject_whenNameHasOnlySpaces_throwsValidationError() {
    assertThrows(ValidationException.class,
            () -> projectCreator.createProject(WORKSPACE_ID, "   "));
}
```

**Why:** Separate `@Test` methods are easier to read and let you run or debug one specific case directly in the IDE.

---

## Example 8: Group large test classes by method with `@Nested` (Java)

### Bad
```java
class WorkspaceInviteSenderUnitTest {
    @BeforeEach
    void setUp() { /* ... */ }

    @Test
    void sendWorkspaceInvite_whenEmailIsNew_savesAndEmailsInvite() { /* ... */ }

    @Test
    void sendWorkspaceInvite_whenEmailAlreadyInvited_throwsConflict() { /* ... */ }

    @Test
    void cancelWorkspaceInvite_whenInviteIsOpen_marksCancelled() { /* ... */ }
}
```

### Good
```java
class WorkspaceInviteSenderUnitTest {
    @BeforeEach
    void setUp() { /* ... */ }

    @Nested
    @DisplayName("sendWorkspaceInvite")
    class SendWorkspaceInviteTests {
        @Test
        void sendWorkspaceInvite_whenEmailIsNew_savesAndEmailsInvite() { /* ... */ }

        @Test
        void sendWorkspaceInvite_whenEmailAlreadyInvited_throwsConflict() { /* ... */ }
    }

    @Nested
    @DisplayName("cancelWorkspaceInvite")
    class CancelWorkspaceInviteTests {
        @Test
        void cancelWorkspaceInvite_whenInviteIsOpen_marksCancelled() { /* ... */ }
    }
}
```

**Why:** Grouping by method with `@Nested` (or `describe` in Vitest) keeps a 10+ test file and its IDE test tree clearly organized.

---

## Example 9: Simple in-memory Fake vs `MagicMock` (Python / pytest)

### Bad
```python
def test_send_workspace_invite_when_email_is_new_saves_invite():
    invite_storage = MagicMock()
    invite_storage.exists_open_invite.return_value = False
    invite_storage.save_invite.side_effect = lambda invite: invite

    created = send_workspace_invite(
        workspace_id=WORKSPACE_ID,
        email="alex@example.com",
        storage=invite_storage,
    )

    invite_storage.save_invite.assert_called_once_with(created)
```

### Good
```python
class FakeInviteStorage:
    def __init__(self, existing_emails: set[str] | None = None):
        self.existing_emails = existing_emails or set()
        self.saved_invites: list[WorkspaceInvite] = []

    def exists_open_invite(self, workspace_id: UUID, email: str) -> bool:
        return email in self.existing_emails

    def save_invite(self, invite: WorkspaceInvite) -> WorkspaceInvite:
        self.saved_invites.append(invite)
        return invite


def test_send_workspace_invite_when_email_is_new_saves_invite(invite_storage):
    created = send_workspace_invite(
        workspace_id=WORKSPACE_ID,
        email="alex@example.com",
        storage=invite_storage,
    )
    assert invite_storage.saved_invites == [created]
```

**Why:** A plain in-memory Fake reads like normal Python without `return_value` / `side_effect` magic and checks the real saved state.

---

## Example 10: Query React elements by role and visible text vs `data-testid` (Vitest)

### Bad
```tsx
it("shows an error message when cancelling an invite fails", async () => {
  vi.mocked(workspaceInviteApi.cancelInvite).mockRejectedValue(new Error("Server error"));
  render(<OpenInvitesCard invites={[OPEN_INVITE]} onCancelInvite={handleCancel} />);

  await userEvent.click(screen.getByTestId("cancel-invite-button"));

  expect(await screen.findByTestId("cancel-invite-error")).toBeInTheDocument();
});
```

### Good
```tsx
it("shows an error message when cancelling an invite fails", async () => {
  vi.mocked(workspaceInviteApi.cancelInvite).mockRejectedValue(new Error("Server error"));
  render(<OpenInvitesCard invites={[OPEN_INVITE]} onCancelInvite={handleCancel} />);

  await userEvent.click(screen.getByRole("button", { name: "Cancel" }));

  expect(await screen.findByText("Could not cancel invite")).toBeInTheDocument();
});
```

**Why:** `getByRole` and `findByText` check what the user actually sees; use `data-testid` only when several identical elements have no unique text.
