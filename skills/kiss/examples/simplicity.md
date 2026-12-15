# Simplicity Examples (No Over-Engineering)

Pick the simplest working code. Avoid premature abstractions, single-implementation interfaces, pass-through layers, patterns for 2 simple cases, and speculative options.

## Example 1: Accidental similarity in 2 places -> keep local until 3rd caller (TypeScript)

### Bad
```typescript
// shared/logic/formatTwoColumnRow.ts — extracted after only 2 uses with subtle differences
export function formatTwoColumnRow(left: string, right: string, uppercaseLeft: boolean): string {
  const formattedLeft = uppercaseLeft ? left.toUpperCase() : left;
  return `${formattedLeft}: ${right}`;
}
```

### Good
```typescript
// Inside invoices/logic/formatInvoiceSummary.ts
const invoiceLine = `${invoiceNumber.toUpperCase()}: ${formattedTotal}`;

// Inside campaigns/logic/formatCampaignSummary.ts
const campaignLine = `${campaignName}: ${formattedSpend}`;
```

**Why:** Two 1-line string formats that already differ slightly are simpler when kept local; extract a shared helper only on a 3rd real caller.

---

## Example 2: Shared business rule or permission check in 2 places -> extract on 2nd caller (Java)

### Bad
```java
// In WorkspaceInviteSender.java
if (!member.role().equals(WorkspaceRole.OWNER) && !member.role().equals(WorkspaceRole.ADMIN)) {
    throw new AccessDeniedException("Not allowed");
}

// Copied in WorkspaceMemberRemover.java
if (!member.role().equals(WorkspaceRole.OWNER)) { // drifted out of sync!
    throw new AccessDeniedException("Not allowed");
}
```

### Good
```java
// In WorkspaceAccessRules.java (shared between both callers)
public static void requireUserCanManageMembers(WorkspaceMember member) {
    boolean canManage = member.role() == WorkspaceRole.OWNER || member.role() == WorkspaceRole.ADMIN;
    if (!canManage) {
        throw new AccessDeniedException("Only owners and admins can manage members");
    }
}
```

**Why:** Unlike formatting, a permission rule duplicated in two places will drift and cause a security bug — extract it immediately on the 2nd caller.

---

## Example 3: Single-implementation interface -> single concrete class (Java)

### Bad
```java
public interface WorkspaceInviteEmailSender {
    void sendWorkspaceInviteEmail(WorkspaceInvite invite);
}

public class WorkspaceInviteEmailSenderImpl implements WorkspaceInviteEmailSender {
    @Override
    public void sendWorkspaceInviteEmail(WorkspaceInvite invite) {
        // ...
    }
}
```

### Good
```java
public class WorkspaceInviteEmailSender {
    public void sendWorkspaceInviteEmail(WorkspaceInvite invite) {
        // ...
    }
}
```

**Why:** An interface with one implementation adds two files and extra indirection for zero benefit. Add an interface only when a second real implementation exists.

---

## Example 4: Pass-through layer forwarding calls unchanged -> delete the middle layer (Java)

### Bad
```java
public class CampaignManager {
    private final CampaignStorage campaignStorage;

    public Campaign findCampaignById(UUID campaignId) {
        return campaignStorage.findCampaignById(campaignId);
    }

    public void deleteCampaignById(UUID campaignId) {
        campaignStorage.deleteCampaignById(campaignId);
    }
}
```

### Good
```java
// Callers use CampaignStorage directly when there is no extra business logic
Campaign campaign = campaignStorage.findCampaignById(campaignId);
```

**Why:** A class that only forwards calls without adding rules is dead weight.

---

## Example 5: Strategy pattern for 2 simple cases -> plain `if / else` (Python)

### Bad
```python
class ExportStrategy(Protocol):
    def export(self, rows: list[ReportRow]) -> bytes: ...

class CsvExportStrategy:
    def export(self, rows: list[ReportRow]) -> bytes: ...

class JsonExportStrategy:
    def export(self, rows: list[ReportRow]) -> bytes: ...

EXPORT_STRATEGIES = {"csv": CsvExportStrategy(), "json": JsonExportStrategy()}

def export_report(format_name: str, rows: list[ReportRow]) -> bytes:
    return EXPORT_STRATEGIES[format_name].export(rows)
```

### Good
```python
def export_report(format_name: str, rows: list[ReportRow]) -> bytes:
    if format_name == "csv":
        return build_csv_bytes(rows)
    if format_name == "json":
        return build_json_bytes(rows)
    raise ValueError(f"Unknown export format: {format_name}")
```

**Why:** Two branches do not need a protocol, two classes, and a dictionary lookup; two `if` statements are 6 lines and immediately readable.

---

## Example 6: Builder pattern for a 3-field object -> plain constructor / `record` (Java)

### Bad
```java
WorkspaceInvite invite = WorkspaceInvite.builder()
        .workspaceId(workspaceId)
        .email(email)
        .role(role)
        .build();
```

### Good
```java
WorkspaceInvite invite = new WorkspaceInvite(workspaceId, email, role);
```

**Why:** A 3-field `record` or constructor needs no builder class or `.build()` boilerplate.

---

## Example 7: Speculative options nobody asked for -> solve the actual requirement (Python)

### Bad
```python
def send_daily_summary(
    workspace_id: UUID,
    dry_run: bool = False,
    retry_count: int = 3,
    custom_template_path: str | None = None,
    include_archived: bool = False,
) -> None:
    # 40 lines handling options that have zero callers
    ...
```

### Good
```python
def send_daily_summary(workspace_id: UUID) -> None:
    summary = build_daily_summary(workspace_id)
    email_sender.send_daily_summary_email(workspace_id, summary)
```

**Why:** Every unused flag adds branches and tests for requirements that do not exist.

---

## Example 8: Compute a fact once instead of recomputing it downstream (TypeScript)

### Bad
```typescript
// Backend already knows if user can edit, but sends raw fields and UI recomputes it
const canEdit =
  workspace.ownerId === currentUser.id ||
  (currentUser.role === "admin" && !workspace.isArchived);
```

### Good
```typescript
// Backend computes canUserEdit once and returns it; UI reads the plain boolean
if (workspace.canUserEdit) {
  showEditButton();
}
```

**Why:** Recomputing the same rule in two layers guarantees they will eventually disagree.

---

## Example 9: Delete dead fallback branches instead of simplifying them (Java)

### Bad
```java
// Simplified version of a legacy branch for an old field that no caller sends anymore
String workspaceName = input.name() != null
        ? input.name()
        : input.legacyTitle() != null ? input.legacyTitle() : "Untitled";
```

### Good
```java
// Deleted legacyTitle completely after migrating all callers
String workspaceName = input.name();
```

**Why:** Do not polish legacy fallback code — delete it and fix any remaining callers.

---

## Example 10: Clear domain exceptions vs `sealed` Result wrappers (Java)

### Bad
```java
public sealed interface AcceptInviteResult permits Accepted, NotFound, Expired, AlreadyAccepted {}

public AcceptInviteResult acceptWorkspaceInvite(UUID inviteId, UUID userId) {
    Optional<WorkspaceInvite> foundInvite = inviteStorage.findInviteById(inviteId);
    if (foundInvite.isEmpty()) {
        return new NotFound();
    }

    WorkspaceInvite invite = foundInvite.get();
    if (invite.isExpired()) {
        return new Expired();
    }
    if (invite.isAccepted()) {
        return new AlreadyAccepted();
    }

    WorkspaceMember member = memberStorage.addMember(invite.workspaceId(), userId, invite.role());
    return new Accepted(member);
}
```

### Good
```java
public WorkspaceMember acceptWorkspaceInvite(UUID inviteId, UUID userId) {
    WorkspaceInvite invite = inviteStorage.findInviteById(inviteId)
            .orElseThrow(() -> new NotFoundException("Invite not found"));

    if (invite.isExpired()) {
        throw new InviteExpiredException("Invite has expired");
    }
    if (invite.isAccepted()) {
        throw new ConflictException("Invite was already accepted");
    }

    return memberStorage.addMember(invite.workspaceId(), userId, invite.role());
}
```

**Why:** Throwing clear domain exceptions and returning `WorkspaceMember` directly avoids `sealed` interfaces and four extra result classes.

---

## Example 11: Plain setters vs immutable `with...` copy methods (Java)

### Bad
```java
public Campaign updateCampaignBudget(Campaign campaign, BigDecimal newDailyBudget) {
    Campaign updatedCampaign = campaign.withDailyBudget(newDailyBudget);
    return campaignStorage.saveCampaign(updatedCampaign);
}
```

### Good
```java
public Campaign updateCampaignBudget(Campaign campaign, BigDecimal newDailyBudget) {
    campaign.setDailyBudget(newDailyBudget);
    return campaignStorage.saveCampaign(campaign);
}
```

**Why:** Plain setters like `setDailyBudget` are direct and familiar in Java without extra `with...` copy boilerplate.
