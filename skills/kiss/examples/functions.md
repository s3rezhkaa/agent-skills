# Function Structure Examples

Keep a clear 25–30 line function with 3–4 sequential steps as **one flat top-to-bottom function** separated by blank lines and short numbered step comments (`// 1. ...`, `// 2. ...`), so the reader does not jump across tiny 5-line private helpers. Validate early and return/throw early. Split into private helpers only when a function grows past ~30–40 lines or a step inside has real complexity.

## Example 1: Keep a clear 25-line 3-step function flat (Java)

### Bad
```java
public WorkspaceInvite sendWorkspaceInvite(UUID workspaceId, String email, WorkspaceRole role) {
    validateInviteIsAllowed(workspaceId, email);
    WorkspaceInvite invite = buildOpenInvite(workspaceId, email, role);
    return saveAndSendInvite(invite);
}

private void validateInviteIsAllowed(UUID workspaceId, String email) {
    if (inviteStorage.existsOpenInvite(workspaceId, email)) {
        throw new IllegalStateException("Invite already sent");
    }
}

private WorkspaceInvite buildOpenInvite(UUID workspaceId, String email, WorkspaceRole role) {
    Instant expiresAt = clock.instant().plus(7, ChronoUnit.DAYS);
    return new WorkspaceInvite(UUID.randomUUID(), workspaceId, email, role, expiresAt);
}

private WorkspaceInvite saveAndSendInvite(WorkspaceInvite invite) {
    WorkspaceInvite savedInvite = inviteStorage.saveInvite(invite);
    emailSender.sendWorkspaceInviteEmail(savedInvite);
    return savedInvite;
}
```

### Good
```java
public WorkspaceInvite sendWorkspaceInvite(UUID workspaceId, String email, WorkspaceRole role) {
    // 1. Check that no open invite exists for this email
    if (inviteStorage.existsOpenInvite(workspaceId, email)) {
        throw new IllegalStateException("Invite already sent");
    }

    // 2. Build a new invite valid for 7 days
    Instant expiresAt = clock.instant().plus(7, ChronoUnit.DAYS);
    WorkspaceInvite invite = new WorkspaceInvite(
            UUID.randomUUID(), workspaceId, email, role, expiresAt
    );

    // 3. Save invite and send email
    WorkspaceInvite savedInvite = inviteStorage.saveInvite(invite);
    emailSender.sendWorkspaceInviteEmail(savedInvite);
    return savedInvite;
}
```

**Why:** The whole flow is 12 lines; splitting it into three 3-line single-caller helpers forces the reader to jump up and down the file for nothing.

---

## Example 2: Validate early and return early instead of deep nesting (Python)

### Bad
```python
def apply_discount(order: Order, promo_code: str | None) -> Decimal:
    if order.total > 0:
        if promo_code is not None:
            discount = discount_storage.find_active_discount(promo_code)
            if discount is not None:
                return order.total - discount.amount
            else:
                return order.total
        else:
            return order.total
    else:
        return Decimal("0")
```

### Good
```python
def apply_discount(order: Order, promo_code: str | None) -> Decimal:
    if order.total <= 0:
        return Decimal("0")
    if promo_code is None:
        return order.total

    discount = discount_storage.find_active_discount(promo_code)
    if discount is None:
        return order.total

    return order.total - discount.amount
```

**Why:** Early returns keep every check at indentation level 1 and show the happy path at the bottom.

---

## Example 3: When splitting IS right — complex nested step inside a long function (Python)

### Bad
```python
def build_daily_campaign_report(campaign_id: UUID, days: list[date]) -> DailyReport:
    campaign = campaign_storage.find_campaign_by_id(campaign_id)
    if campaign is None:
        raise ValueError("Campaign not found")

    rows: list[DailyReportRow] = []
    for day in days:
        clicks = 0
        cost = Decimal("0")
        for event in event_storage.find_events_for_day(campaign_id, day):
            if event.is_valid and not event.is_bot:
                clicks += event.clicks
                if event.cost > 0:
                    cost += event.cost
        rows.append(DailyReportRow(day=day, clicks=clicks, cost=cost))

    total_cost = sum(row.cost for row in rows)
    return DailyReport(campaign_name=campaign.name, rows=rows, total_cost=total_cost)
```

### Good
```python
def build_daily_campaign_report(campaign_id: UUID, days: list[date]) -> DailyReport:
    campaign = campaign_storage.find_campaign_by_id(campaign_id)
    if campaign is None:
        raise ValueError("Campaign not found")

    rows = [summarize_day_for_campaign(campaign_id, day) for day in days]
    total_cost = sum(row.cost for row in rows)
    return DailyReport(campaign_name=campaign.name, rows=rows, total_cost=total_cost)


def summarize_day_for_campaign(campaign_id: UUID, day: date) -> DailyReportRow:
    clicks = 0
    cost = Decimal("0")

    for event in event_storage.find_events_for_day(campaign_id, day):
        if not event.is_valid or event.is_bot:
            continue
        clicks += event.clicks
        if event.cost > 0:
            cost += event.cost

    return DailyReportRow(day=day, clicks=clicks, cost=cost)
```

**Why:** Extracting `summarize_day_for_campaign` removes the nested loop with inner conditions, leaving the main function short and flat.

---

## Example 4: Story order inside a file (Java)

### Bad
```java
public class OldLoginTokenCleaner {
    private boolean isTokenExpired(LoginToken token, Instant cutoff) {
        return token.createdAt().isBefore(cutoff);
    }

    public int deleteExpiredTokens(Instant now) {
        Instant cutoff = now.minus(MAX_TOKEN_AGE);
        // ...
    }

    private static final Duration MAX_TOKEN_AGE = Duration.ofDays(30);
    private final LoginTokenStorage tokenStorage;

    public OldLoginTokenCleaner(LoginTokenStorage tokenStorage) {
        this.tokenStorage = tokenStorage;
    }
}
```

### Good
```java
public class OldLoginTokenCleaner {
    private static final Duration MAX_TOKEN_AGE = Duration.ofDays(30);

    private final LoginTokenStorage tokenStorage;

    public OldLoginTokenCleaner(LoginTokenStorage tokenStorage) {
        this.tokenStorage = tokenStorage;
    }

    public int deleteExpiredTokens(Instant now) {
        Instant cutoff = now.minus(MAX_TOKEN_AGE);
        // ...
    }

    private boolean isTokenExpired(LoginToken token, Instant cutoff) {
        return token.createdAt().isBefore(cutoff);
    }
}
```

**Why:** Constants → fields → constructor → public methods → private helpers reads like a book from top to bottom.

---

## Example 5: Flat async flow in frontend actions (TypeScript)

### Bad
```typescript
export async function saveWorkspaceName(workspaceId: string, newName: string): Promise<void> {
  const trimmedName = newName.trim();
  if (trimmedName.length > 0) {
    await updateWorkspaceNameOnServer(workspaceId, trimmedName).then(async () => {
      await refreshWorkspaceCache(workspaceId);
    });
  } else {
    throw new Error("Workspace name cannot be empty");
  }
}
```

### Good
```typescript
export async function saveWorkspaceName(workspaceId: string, newName: string): Promise<void> {
  const trimmedName = newName.trim();
  if (trimmedName.length === 0) {
    throw new Error("Workspace name cannot be empty");
  }

  await updateWorkspaceNameOnServer(workspaceId, trimmedName);
  await refreshWorkspaceCache(workspaceId);
}
```

**Why:** Checking the empty name first and awaiting each step sequentially removes the `.then()` nesting.

---

## Example 6: Do not hide a 1-line check in a private helper (Java)

### Bad
```java
public void deleteProject(UUID projectId, UUID userId) {
    checkUserIsOwner(projectId, userId);
    projectStorage.deleteProjectById(projectId);
}

private void checkUserIsOwner(UUID projectId, UUID userId) {
    if (!projectStorage.isProjectOwner(projectId, userId)) {
        throw new AccessDeniedException("Only owner can delete project");
    }
}
```

### Good
```java
public void deleteProject(UUID projectId, UUID userId) {
    if (!projectStorage.isProjectOwner(projectId, userId)) {
        throw new AccessDeniedException("Only owner can delete project");
    }

    projectStorage.deleteProjectById(projectId);
}
```

**Why:** A 3-line guard used once is clearer inline than hidden behind a single-caller private method.

---

## Example 7: Flat React component with early `if-return` vs JSX ternary + micro sub-component

### Bad
```tsx
export function OpenInvitesCard({ invites, onCancelInvite }: OpenInvitesCardProps) {
  return (
    <section className="rounded-lg border p-4">
      <h2 className="text-base font-medium">
        {invites.length === 0 ? "Open invites" : `Open invites (${invites.length})`}
      </h2>

      {invites.length === 0 ? (
        <p className="mt-2 text-sm text-muted-foreground">No open invites right now.</p>
      ) : (
        <ul className="mt-3 space-y-2">
          {invites.map((invite) => (
            <OpenInviteRow key={invite.id} invite={invite} onCancelInvite={onCancelInvite} />
          ))}
        </ul>
      )}
    </section>
  );
}

function OpenInviteRow({ invite, onCancelInvite }: OpenInviteRowProps) {
  return (
    <li className="flex items-center justify-between">
      <div>
        <p className="text-sm font-medium">{invite.email}</p>
        <p className="text-xs text-muted-foreground">{invite.role}</p>
      </div>
      <button type="button" onClick={() => onCancelInvite(invite.id)}>
        Cancel
      </button>
    </li>
  );
}
```

### Good
```tsx
export function OpenInvitesCard({ invites, onCancelInvite }: OpenInvitesCardProps) {
  if (invites.length === 0) {
    return (
      <section className="rounded-lg border p-4">
        <h2 className="text-base font-medium">Open invites</h2>
        <p className="mt-2 text-sm text-muted-foreground">No open invites right now.</p>
      </section>
    );
  }

  return (
    <section className="rounded-lg border p-4">
      <h2 className="text-base font-medium">Open invites ({invites.length})</h2>
      <ul className="mt-3 space-y-2">
        {invites.map((invite) => (
          <li key={invite.id} className="flex items-center justify-between">
            <div>
              <p className="text-sm font-medium">{invite.email}</p>
              <p className="text-xs text-muted-foreground">{invite.role}</p>
            </div>
            <button type="button" onClick={() => onCancelInvite(invite.id)}>
              Cancel
            </button>
          </li>
        ))}
      </ul>
    </section>
  );
}
```

**Why:** An early `if-return` for the empty state avoids JSX ternaries and keeps the whole 30-line component readable in one place without jumping to a single-use `OpenInviteRow`.

---

## Example 8: Short numbered step comments inside a flat multi-step function (Java)

### Bad
```java
public WorkspaceInvite sendWorkspaceInvite(UUID workspaceId, String email, WorkspaceRole role) {
    if (inviteStorage.existsOpenInvite(workspaceId, email)) {
        throw new ConflictException("Invite already sent");
    }
    Instant expiresAt = clock.instant().plus(7, ChronoUnit.DAYS);
    WorkspaceInvite invite = new WorkspaceInvite(UUID.randomUUID(), workspaceId, email, role, expiresAt);
    WorkspaceInvite savedInvite = inviteStorage.saveInvite(invite);
    emailSender.sendWorkspaceInviteEmail(savedInvite);
    return savedInvite;
}
```

### Good
```java
public WorkspaceInvite sendWorkspaceInvite(UUID workspaceId, String email, WorkspaceRole role) {
    // 1. Check that no open invite exists for this email
    if (inviteStorage.existsOpenInvite(workspaceId, email)) {
        throw new ConflictException("Invite already sent");
    }

    // 2. Build a new invite valid for 7 days
    Instant expiresAt = clock.instant().plus(7, ChronoUnit.DAYS);
    WorkspaceInvite invite = new WorkspaceInvite(UUID.randomUUID(), workspaceId, email, role, expiresAt);

    // 3. Save invite and send email
    WorkspaceInvite savedInvite = inviteStorage.saveInvite(invite);
    emailSender.sendWorkspaceInviteEmail(savedInvite);
    return savedInvite;
}
```

**Why:** Short numbered step comments (`// 1. ...`, `// 2. ...`) separated by blank lines let anyone scan the whole flow from top to bottom in two seconds.
