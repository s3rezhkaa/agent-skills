# Code Flow Examples

Use boring, readable control flow. A 1-step `map` or list comprehension is fine; anything with 2+ steps or a condition belongs in a plain `for` loop. Break up tangled boolean expressions and nested ternaries, and handle every variant explicitly.

## Example 1: 1-step map / list comprehension is fine (Python & TypeScript)

### Bad
```python
user_ids = []
for user in active_users:
    user_ids.append(user.id)
```

### Good
```python
user_ids = [user.id for user in active_users]
```

```typescript
const userIds = activeUsers.map((user) => user.id);
```

**Why:** When you only pick one field from each item with no condition, a 1-step comprehension or `.map()` is short and immediately clear.

---

## Example 2: 2+ steps or a condition -> plain `for` loop (Java)

### Bad
```java
List<String> activeEmails = members.stream()
        .filter(member -> member.isActive() && !member.isBlocked())
        .map(member -> member.email().trim().toLowerCase())
        .distinct()
        .toList();
```

### Good
```java
List<String> activeEmails = new ArrayList<>();
for (WorkspaceMember member : members) {
    if (!member.isActive() || member.isBlocked()) {
        continue;
    }

    String cleanEmail = member.email().trim().toLowerCase();
    if (!activeEmails.contains(cleanEmail)) {
        activeEmails.add(cleanEmail);
    }
}
```

**Why:** A multi-step stream with filtering, transforming, and deduplicating hides control flow; a plain `for` loop reads top-to-bottom and is easy to debug.

---

## Example 3: Tangled boolean expression -> separate named booleans (TypeScript)

### Bad
```typescript
if (
  (user.role === "owner" || (user.role === "admin" && !workspace.isLocked)) &&
  (invite.status === "open" || invite.daysLeft > 0)
) {
  allowCancelInvite();
}
```

### Good
```typescript
const userCanManageInvites =
  user.role === "owner" || (user.role === "admin" && !workspace.isLocked);
const inviteIsStillOpen = invite.status === "open" || invite.daysLeft > 0;

if (userCanManageInvites && inviteIsStillOpen) {
  allowCancelInvite();
}
```

**Why:** Naming each half of the condition turns a puzzle into two plain facts.

---

## Example 4: Nested ternary -> plain `if / else` (TypeScript / React)

### Bad
```typescript
const statusLabel = isExpired
  ? "Expired"
  : isAccepted
    ? "Joined"
    : hasError
      ? "Failed"
      : "Waiting";
```

### Good
```typescript
function getInviteStatusLabel(invite: WorkspaceInvite): string {
  if (invite.isExpired) {
    return "Expired";
  }
  if (invite.isAccepted) {
    return "Joined";
  }
  if (invite.hasError) {
    return "Failed";
  }
  return "Waiting";
}
```

**Why:** Plain `if` returns are easy to scan and edit without counting `?` and `:` pairs.

---

## Example 5: Explicit variants and loud failure on unknown values (Python)

### Bad
```python
def get_daily_limit_for_plan(plan_name: str) -> int:
    limits = {"free": 100, "pro": 1000}
    return limits.get(plan_name, 100)
```

### Good
```python
def get_daily_limit_for_plan(plan_name: str) -> int:
    if plan_name == "free":
        return 100
    if plan_name == "pro":
        return 1000
    raise ValueError(f"Unknown plan: {plan_name}")
```

**Why:** Silently falling back to `"free"` hides bugs when a new plan like `"enterprise"` is added; explicit branches fail loudly on unknown values.

---

## Example 6: Condition + transform in Python -> plain `for` loop

### Bad
```python
overdue_totals = [
    invoice.total for invoice in invoices if invoice.is_unpaid and invoice.days_late > 7
]
```

### Good
```python
overdue_totals: list[Decimal] = []
for invoice in invoices:
    if invoice.is_unpaid and invoice.days_late > 7:
        overdue_totals.append(invoice.total)
```

**Why:** As soon as a comprehension has an `if` filter, a plain `for` loop is easier to read and extend.

---

## Example 7: Short linear Java `Optional` chain vs manual `isEmpty()` + `.get()`

### Bad
```java
public String loadActiveWorkspaceName(UUID workspaceId) {
    Optional<Workspace> foundWorkspace = workspaceStorage.findWorkspaceById(workspaceId);
    if (foundWorkspace.isEmpty()) {
        throw new IllegalStateException("Workspace not found");
    }

    Workspace workspace = foundWorkspace.get();
    if (workspace.isArchived()) {
        throw new IllegalStateException("Workspace is archived");
    }

    return workspace.name();
}
```

### Good
```java
public String loadActiveWorkspaceName(UUID workspaceId) {
    return workspaceStorage.findWorkspaceById(workspaceId)
            .filter(workspace -> !workspace.isArchived())
            .map(Workspace::name)
            .orElseThrow(() -> new IllegalStateException("Active workspace not found"));
}
```

**Why:** A short, linear `.filter().map().orElseThrow()` chain in 4 lines is cleaner than manually unwrapping `Optional` with `.isEmpty()` and `.get()`.

---

## Example 8: Plain `if` chain inside the function vs separate lookup dict (Python)

### Bad
```python
STATUS_LABELS = {
    "open": "Waiting for reply",
    "accepted": "Joined",
    "declined": "Declined",
    "expired": "Expired",
}


def get_invite_status_label(status: str) -> str:
    if status not in STATUS_LABELS:
        raise ValueError(f"Unknown invite status: {status}")
    return STATUS_LABELS[status]
```

### Good
```python
def get_invite_status_label(status: str) -> str:
    if status == "open":
        return "Waiting for reply"
    if status == "accepted":
        return "Joined"
    if status == "declined":
        return "Declined"
    if status == "expired":
        return "Expired"
    raise ValueError(f"Unknown invite status: {status}")
```

**Why:** For 4–5 fixed values, a plain `if` chain keeps all rules right inside the function without jumping up to a separate dictionary constant.

---

## Example 9: One operation per line with named local variables (Java)

### Bad
```java
public BigDecimal calculateFinalInvoiceTotal(Invoice invoice, BigDecimal taxPercent) {
    BigDecimal afterDiscount = invoice.subtotal().subtract(invoice.discountAmount());
    BigDecimal taxAmount = afterDiscount.multiply(taxPercent);
    return afterDiscount.add(taxAmount);
}
```

### Good
```java
public BigDecimal calculateFinalInvoiceTotal(Invoice invoice, BigDecimal taxPercent) {
    BigDecimal subtotal = invoice.subtotal();
    BigDecimal discountAmount = invoice.discountAmount();
    BigDecimal discountedSubtotal = subtotal.subtract(discountAmount);
    BigDecimal taxAmount = discountedSubtotal.multiply(taxPercent);
    BigDecimal finalTotal = discountedSubtotal.add(taxAmount);
    return finalTotal;
}
```

**Why:** Putting every field and step into its own named variable makes the calculation easy to scan and inspect line-by-line in a debugger.
