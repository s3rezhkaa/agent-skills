# Directory Structure Examples

Organize top-level code **by feature**, and inside each feature use the same predictable role subfolders (`web/`, `logic/`, `storage/`, `models/`). Avoid top-level technical-layer splits, 25-file flat dumps, and `common/utils/` buckets.

## Example 1: Feature-first vs top-level layer split (Java)

### Bad
```text
src/main/java/com/app/
  controllers/
    InviteController.java
    CampaignController.java
  services/
    InviteService.java
    CampaignService.java
  repositories/
    InviteRepository.java
    CampaignRepository.java
```

### Good
```text
src/main/java/com/app/
  invites/
    web/WorkspaceInviteController.java
    logic/WorkspaceInviteSender.java
    storage/WorkspaceInviteStorage.java
    models/NewWorkspaceInviteInput.java
  campaigns/
    web/CampaignController.java
    logic/CampaignBudgetUpdater.java
    storage/CampaignStorage.java
    models/CampaignSummary.java
```

**Why:** Everything about invites lives together under `invites/`, with the same 4 predictable subfolders (`web/`, `logic/`, `storage/`, `models/`) in every feature.

---

## Example 2: Predictable subfolders instead of a 20-file flat dump (Python)

### Bad
```text
invites/
  routes.py
  sender.py
  acceptor.py
  cleaner.py
  db.py
  queries.py
  schemas.py
  inputs.py
  errors.py
  email_builder.py
```

### Good
```text
invites/
  web/
    invite_routes.py
  logic/
    workspace_invite_sender.py
    workspace_invite_acceptor.py
    old_invite_cleaner.py
  storage/
    workspace_invite_storage.py
  models/
    workspace_invite.py
    new_workspace_invite_input.py
```

**Why:** Once a feature has ~10+ files, consistent role subfolders stop the folder from turning into a flat pile.

---

## Example 3: Frontend feature layout (React / TypeScript)

### Bad
```text
src/
  components/
    InviteModal.tsx
    CampaignRow.tsx
  hooks/
    useInviteForm.ts
    useCampaignList.ts
  api/
    inviteApi.ts
    campaignApi.ts
```

### Good
```text
src/
  features/
    invites/
      web/WorkspaceInviteWindow.tsx
      logic/useWorkspaceInviteForm.ts
      storage/workspaceInviteApi.ts
      models/WorkspaceInvite.ts
    campaigns/
      web/CampaignListPage.tsx
      logic/useCampaignList.ts
      storage/campaignApi.ts
      models/Campaign.ts
```

**Why:** Changing invites only touches `features/invites/` instead of hunting across `components/`, `hooks/`, and `api/`.

---

## Example 4: Keep feature-only code inside the feature, not in `shared/` (TypeScript)

### Bad
```text
src/
  shared/
    utils/
      formatCampaignStatus.ts
      calculateInviteExpiryDate.ts
  features/
    campaigns/
    invites/
```

### Good
```text
src/
  features/
    campaigns/
      logic/formatCampaignStatus.ts
    invites/
      logic/calculateInviteExpiryDate.ts
```

**Why:** `shared/` is only for code genuinely used by 2+ features; single-feature helpers belong inside their own feature.

---

## Example 5: Consistent subfolder names across sibling features (Python)

### Bad
```text
billing/
  api/
  domain/
  dal/
invoices/
  endpoints/
  services/
  repos/
```

### Good
```text
billing/
  web/
  logic/
  storage/
  models/
invoices/
  web/
  logic/
  storage/
  models/
```

**Why:** Using the exact same folder names (`web/`, `logic/`, `storage/`, `models/`) in every feature means you never guess whether persistence is in `dal/` or `repos/`.

---

## Example 6: Mirror source layout in tests (Java / Python / TypeScript)

### Bad
```text
tests/
  unit/
    test_misc_1.py
    test_invites_and_campaigns.py
```

### Good
```text
tests/
  invites/
    logic/test_workspace_invite_sender.py
    logic/test_workspace_invite_acceptor.py
  campaigns/
    logic/test_campaign_budget_updater.py
```

**Why:** When tests mirror the feature/role tree, finding the test for any file takes one second.
