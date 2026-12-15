# Live UI Screenshot Rules

Goal: capture verified UI screenshots in one script run with zero guesswork and no trial-and-error restarts.

## 1. Check project helpers and playbooks first

Before writing a scratch Playwright script:
1. Check if the repo already has a UI screenshot playbook or E2E helpers (`tests/e2e/helpers/`). Reuse their auth helpers, URLs, selectors, and seed accounts instead of inventing them.
2. Read exact UI strings from translation/i18n files or component source before writing `getByRole` / `getByText` locators.
3. Read exact API response shapes from controllers or E2E fixtures before querying IDs — never guess endpoint paths (`/demo/create`, etc.) or field names (`id` vs `projectId` vs `value`).

## 2. Browser launch from a scratchpad

A bare `import "playwright"` fails outside the frontend package. Import Playwright from the project's `node_modules` and close the browser in `finally`:

- Prefer `chromium.launch({ channel: "chrome", headless: true })`.
- If system Chrome is unavailable or Playwright complains about a missing browser revision, pass `executablePath` pointing to the installed binary in `~/Library/Caches/ms-playwright/` (or `<frontend>/node_modules/.bin/playwright`).

## 3. Authentication and state setup

- **Sign in through the real UI or reuse the project's E2E sign-in helper.** Do not guess `localStorage` keys (like `accessToken`) to bypass `/signin` — apps often require extra state or cookie/store initialization.
- **Use seeded accounts when available** instead of registering a new user through Turnstile/CAPTCHA + email verification.
- **Scope rate-limit headers to the backend only:** if local auth endpoints rate-limit by IP, inject `x-forwarded-for` via `page.route(`${backendUrl}/**`, ...)` — never `page.setExtraHTTPHeaders` globally (it leaks to third-party widgets like Cloudflare Turnstile).
- **Watch for per-user rate limits (429) on multi-page sweeps:** when one account visits many routes in a row (for example, passes across 15+ pages in multiple locales), authenticated endpoints may return `429` even with rotating `X-Forwarded-For`. Use separate accounts per pass or wait for the rate-limit window to reset, and assert that state changes (such as switched language) actually took effect before taking screenshots.
- **Email OTP extraction:** when reading a local mail catcher (such as MailHog) or HTML emails, strip quoted-printable soft breaks (`=\r?\n`), `=3D`, and HTML tags, and exclude CSS hex colors (`/(?<!#)\b(\d{6})\b/`) so `#123456` is never mistaken for a 6-digit code.

## 4. Zero-flake waiting and target data

- **Never use `waitUntil: "networkidle"`** when HMR, websockets, or Turnstile/analytics scripts stay open. Use `waitUntil: "domcontentloaded"` and wait on a concrete visible element (`waitFor({ state: "visible" })`).
- **Verify target seed data has rows:** do not assume the first workspace or first project has data for every screen. Check the API response (note whether `data` is an array or `{ items, totalElements }`) or pick the specific seeded entity that holds data for the target view.
- **Language & theme:** if the backend syncs user language on sign-in, set the user's language setting via API or switch it in the UI after mount; avoid `page.reload()` on Turnstile-protected pages.
- **Rare/error states:** use `page.route` to stub `500`/`429` responses and screenshot the real UI error handling.

## 5. Capture and inspect

1. Save temporary scripts and PNGs in the conversation scratch directory or `/tmp/`, never inside the git worktree.
2. Scroll target elements into view (`scrollIntoViewIfNeeded()`), trigger the exact state (modal, toast, error, empty state), and capture before transient UI disappears.
3. **Inspect every saved PNG** (`read_file`) to confirm the target state is visible, unclipped, and readable. Retake any shot that missed.
4. **Keep started dev servers/containers running** after capturing screenshots so the user can inspect the UI or request extra screenshots without a cold restart. Stop them (and clean up temporary scripts/PNGs) only when the user explicitly confirms they are done or asks to clean up.
