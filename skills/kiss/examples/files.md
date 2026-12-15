# File Naming Examples

Name every file after its exact job in plain A1 English. Drop technical suffixes (`Service`, `Repository`, `Processor`, `Handler`, `Helper`, `Popup`, `Widget`) unless the framework strictly requires them.

## Example 1: Token cleanup job (Java)

### Bad
```text
TokenProcessor.java
```

### Good
```text
OldLoginTokenCleaner.java
```

**Why:** `OldLoginTokenCleaner` tells you which tokens it touches and what it does with them, without the vague `Processor` suffix.

---

## Example 2: Saving a new recommendation (Java)

### Bad
```text
RecommendationCandidateSaveService.java
```

### Good
```text
NewRecommendationSaver.java
```

**Why:** Replaces jargon (`Candidate`) and a generic `Service` suffix with plain words for the actual role.

---

## Example 3: Reading chat recommendation history (Java)

### Bad
```text
RecommendationQueryService.java
```

### Good
```text
ChatRecommendationHistoryReader.java
```

**Why:** Names the exact source (`Chat`) and action (`Reader`) instead of `QueryService`.

---

## Example 4: Order discount rules (Python)

### Bad
```text
helpers.py
```

### Good
```text
order_discount_rules.py
```

**Why:** A file named `helpers.py` hides what is inside and invites unrelated functions over time.

---

## Example 5: Invite modal window (React / TypeScript)

### Bad
```text
InvitePopup.tsx
```

### Good
```text
WorkspaceInviteWindow.tsx
```

**Why:** `WorkspaceInviteWindow` names the owner (`Workspace`) and uses `Window` instead of the banned `Popup` word.

---

## Example 6: Daily spend chart (React / TypeScript)

### Bad
```text
StatsWidget.tsx
```

### Good
```text
DailySpendChart.tsx
```

**Why:** `DailySpendChart` describes what the user sees on screen instead of generic `StatsWidget`.

---

## Example 7: Keep single-component `Props` in the component file (React / TypeScript)

### Bad
```tsx
// models/OpenInvitesCardProps.ts
export interface OpenInvitesCardProps {
  invites: WorkspaceInvite[];
  onCancelInvite: (inviteId: string) => void;
}

// web/OpenInvitesCard.tsx
import { OpenInvitesCardProps } from "../models/OpenInvitesCardProps";

export function OpenInvitesCard({ invites, onCancelInvite }: OpenInvitesCardProps) {
  // ...
}
```

### Good
```tsx
// web/OpenInvitesCard.tsx
export interface OpenInvitesCardProps {
  invites: WorkspaceInvite[];
  onCancelInvite: (inviteId: string) => void;
}

export function OpenInvitesCard({ invites, onCancelInvite }: OpenInvitesCardProps) {
  // ...
}
```

**Why:** Props used by only one component belong at the top of that component's file; keep `models/` for shared domain types like `WorkspaceInvite`.

---

## Example 8: Put business numbers as `UPPER_CASE` constants at the top of the file (Python)

### Bad
```python
def create_workspace_invite(workspace_id: UUID, email: str, role: str) -> WorkspaceInvite:
    invite_valid_days = 7
    expires_at = datetime.now(UTC) + timedelta(days=invite_valid_days)
    return WorkspaceInvite(
        id=uuid4(),
        workspace_id=workspace_id,
        email=email,
        role=role,
        expires_at=expires_at,
    )
```

### Good
```python
INVITE_VALID_DAYS = 7


def create_workspace_invite(workspace_id: UUID, email: str, role: str) -> WorkspaceInvite:
    expires_at = datetime.now(UTC) + timedelta(days=INVITE_VALID_DAYS)
    return WorkspaceInvite(
        id=uuid4(),
        workspace_id=workspace_id,
        email=email,
        role=role,
        expires_at=expires_at,
    )
```

**Why:** Putting business limits like `INVITE_VALID_DAYS = 7` at the top of the file keeps all module rules visible in one place, even if used only once.
