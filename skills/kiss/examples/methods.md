# Method Naming and Parameters Examples

Method names must be **maximally self-contained** (`action + subject + condition/owner`), even when the class or parameter repeats part of the name. Pass up to 4 parameters directly; group 5+ parameters (or two adjacent parameters of the same type) into a simple input object.

## Example 1: Self-contained method name even inside a specific class (Java)

### Bad
```java
public class WorkspaceInviteStorage {
    public List<WorkspaceInvite> findOpen(UUID workspaceId) {
        // ...
    }
}
```

### Good
```java
public class WorkspaceInviteStorage {
    public List<WorkspaceInvite> findOpenInvitesForWorkspace(UUID workspaceId) {
        // ...
    }
}
```

**Why:** Even though the class is `WorkspaceInviteStorage` and the parameter is `workspaceId`, the full method name `findOpenInvitesForWorkspace` is clear on its own at every call site.

---

## Example 2: Action + subject + owner instead of vague verb (Python)

### Bad
```python
def process(user_id: UUID) -> None:
    # deletes old login tokens for user
    ...
```

### Good
```python
def delete_all_login_tokens_for_user(user_id: UUID) -> None:
    # deletes old login tokens for user
    ...
```

**Why:** `process` hides what happens; `delete_all_login_tokens_for_user` states the exact action, target, and owner.

---

## Example 3: Self-contained UI action name (TypeScript)

### Bad
```typescript
export function handleSubmit(email: string, role: WorkspaceRole): Promise<void> {
  // sends workspace invite
}
```

### Good
```typescript
export function sendWorkspaceInvite(email: string, role: WorkspaceRole): Promise<void> {
  // sends workspace invite
}
```

**Why:** `handleSubmit` only describes a UI event; `sendWorkspaceInvite` describes the real action.

---

## Example 4: Up to 4 different parameters stay direct (Java)

### Bad
```java
public record SendInviteInput(UUID workspaceId, String email, WorkspaceRole role) {
}

public void sendWorkspaceInvite(SendInviteInput input) {
    // ...
}
```

### Good
```java
public void sendWorkspaceInvite(UUID workspaceId, String email, WorkspaceRole role) {
    // ...
}
```

**Why:** Three parameters of distinct types do not need an extra wrapper record; passing them directly is simpler.

---

## Example 5: Two adjacent parameters of the same type -> group into input object (Java)

### Bad
```java
public void moveCampaignToWorkspace(UUID campaignId, UUID sourceWorkspaceId, UUID targetWorkspaceId) {
    // easy for caller to swap sourceWorkspaceId and targetWorkspaceId
}
```

### Good
```java
public record MoveCampaignInput(
        UUID campaignId,
        UUID sourceWorkspaceId,
        UUID targetWorkspaceId) {
}

public void moveCampaignToWorkspace(MoveCampaignInput input) {
    // named fields prevent swapping UUIDs
}
```

**Why:** Three `UUID` parameters next to each other are easy to pass in the wrong order; a simple `record` makes every field explicit.

---

## Example 6: 5+ parameters -> group into a simple dataclass (Python)

### Bad
```python
def create_ad_report(
    workspace_id: UUID,
    campaign_id: UUID,
    start_date: date,
    end_date: date,
    currency: str,
    include_clicks: bool,
) -> AdReport:
    ...
```

### Good
```python
@dataclass
class NewAdReportInput:
    workspace_id: UUID
    campaign_id: UUID
    start_date: date
    end_date: date
    currency: str
    include_clicks: bool


def create_ad_report(report_input: NewAdReportInput) -> AdReport:
    ...
```

**Why:** Six parameters make calls hard to read and easy to misalign; a plain dataclass keeps the signature clean.

---

## Example 7: Python keyword arguments for 3+ parameters or raw literals

### Bad
```python
invite = create_workspace_invite(workspace.id, user_email, "member", 7)
```

### Good
```python
invite = create_workspace_invite(
    workspace_id=workspace.id,
    email=user_email,
    role="member",
    days_valid=7,
)
```

**Why:** With 3+ parameters or raw values like `"member"` and `7`, keyword arguments show what each value means without checking the function definition.
