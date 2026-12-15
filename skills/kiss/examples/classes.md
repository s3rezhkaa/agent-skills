# Class Naming Examples

Drop technical suffixes (`Service`, `Repository`, `Manager`, `Orchestrator`, `Resolver`, `Request`, `Response`) wherever the framework does not force them. Name classes after their concrete role in A1 English.

## Example 1: Sending workspace invite emails (Java)

### Bad
```java
public class InvitationManager {
    // sends invite emails
}
```

### Good
```java
public class WorkspaceInviteEmailSender {
    // sends invite emails
}
```

**Why:** `WorkspaceInviteEmailSender` states the exact job and domain owner; `Manager` says nothing about what the class actually does.

---

## Example 2: Database access for invites (Java)

### Bad
```java
public class WorkspaceInviteRepository {
    // loads and saves workspace invites
}
```

### Good
```java
public class WorkspaceInviteStorage {
    // loads and saves workspace invites
}
```

**Why:** `Storage` is plain A1 English, whereas `Repository` is framework jargon (keep `Repository` only if a framework like Spring Data strictly requires it on an interface).

---

## Example 3: Input model for creating a project (Java)

### Bad
```java
public record CreateProjectRequest(
        String name,
        UUID workspaceId) {
}
```

### Good
```java
public record NewProjectInput(
        String name,
        UUID workspaceId) {
}
```

**Why:** `NewProjectInput` is plain English for data coming into a function or endpoint; `Request` is an HTTP transport word.

---

## Example 4: Importing ad reports (Java)

### Bad
```java
public class AdReportImportOrchestrator {
    // loads reports from ad platform and saves them
}
```

### Good
```java
public class AdReportImporter {
    // loads reports from ad platform and saves them
}
```

**Why:** `Orchestrator` is banned jargon; `AdReportImporter` is shorter and clearer.

---

## Example 5: Daily budget summary model (Python)

### Bad
```python
@dataclass
class BudgetContextData:
    daily_limit: Decimal
    spent_today: Decimal
```

### Good
```python
@dataclass
class DailyBudgetSummary:
    daily_limit: Decimal
    spent_today: Decimal
```

**Why:** `Context` and `Data` are empty filler words; `DailyBudgetSummary` tells you what the object holds.

---

## Example 6: Checking user permissions (TypeScript)

### Bad
```typescript
export class PermissionCriteriaResolver {
  // checks if user can edit a workspace
}
```

### Good
```typescript
export class UserRoleChecker {
  // checks if user can edit a workspace
}
```

**Why:** `UserRoleChecker` uses everyday words instead of `Criteria` and `Resolver`.
