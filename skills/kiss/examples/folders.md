# Folder Naming Examples

Group code by feature at the top level, then use consistent, predictable role subfolders (`web/`, `logic/`, `storage/`, `models/`). Never use abbreviations, jargon, or `utils/` dumping grounds.

## Example 1: Role subfolders inside a feature (Java)

### Bad
```text
invites/
  controllers/
  services/
  repositories/
  dto/
```

### Good
```text
invites/
  web/
  logic/
  storage/
  models/
```

**Why:** Everyday role words (`web/`, `logic/`, `storage/`, `models/`) stay clear without framework jargon like `dto` or `repositories`.

---

## Example 2: Feature-specific formatting helpers (TypeScript / React)

### Bad
```text
src/
  common/
    utils/
      helpers/
        formatInvoiceDate.ts
        formatInvoicePrice.ts
```

### Good
```text
src/
  invoices/
    logic/
      formatInvoiceDate.ts
      formatInvoicePrice.ts
```

**Why:** Helpers used only by one feature belong inside that feature, not in a shared `common/utils/helpers/` bucket.

---

## Example 3: Abbreviations in Python modules

### Bad
```text
app/
  processors/
    sq_ctx/
      loader.py
```

### Good
```text
app/
  search_query_reports/
    logic/
      search_query_report_loader.py
```

**Why:** Full A1 English words (`search_query_reports`) tell anyone what is inside without guessing what `sq_ctx` or `processors` means.

---

## Example 4: Frontend settings screens (React / TypeScript)

### Bad
```text
src/
  modules/
    ws-cfg-ui/
      SettingsView.tsx
```

### Good
```text
src/
  features/
    workspace-settings/
      web/
        WorkspaceSettingsPage.tsx
```

**Why:** `workspace-settings` is plain English; `ws-cfg-ui` forces every reader to decode three abbreviations.

---

## Example 5: Input checks folder (Python)

### Bad
```text
campaigns/
  payload_criteria_validators/
    campaign_validator.py
```

### Good
```text
campaigns/
  checks/
    campaign_input_checks.py
```

**Why:** `checks/` is simple A1 English; `payload_criteria_validators` stacks three heavy technical nouns.

---

## Example 6: Email sending code (Java)

### Bad
```text
notification/
  dispatch/
    mgr/
      InviteDispatcher.java
```

### Good
```text
mail/
  invite/
    WorkspaceInviteEmailSender.java
```

**Why:** `mail/invite/` names the real action and subject directly instead of abstract layers like `dispatch/mgr/`.
