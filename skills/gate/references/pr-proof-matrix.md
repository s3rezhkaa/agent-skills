# PR Verification Proof Matrix `[CANONICAL]`

Attach concrete proof directly to the PR comment (`Verification proof`). Choose the proof format by **what changed for the user or the system**, not by which folder was edited.

> **Project override:** If the repository defines its own PR proof playbook, asset-upload script, or live UI playbook, follow those; otherwise use these defaults together with [live-ui-screenshots.md](../../proof/references/live-ui-screenshots.md).

## Proof by change type

| Change type | Proof to attach in the PR comment |
|---|---|
| Visible in UI (frontend changes, or backend/fixture/API/status changes rendered on screen) | Screenshots from the real app; **Before & After** side-by-side when changing an existing screen or its data |
| Performance / optimization | **Before & After** measurement table across load levels/input sizes (p50/p90/p99 latency, throughput/error rate, memory/CPU, query count, bundle size) with the exact command **plus** an inspected **Excalidraw Before & After chart PNG** (`excalidraw-diagram`, `fontFamily: 5` Excalifont for Cyrillic — not an ad-hoc HTML chart) rendered from the real measured numbers |
| AI service and prompts | Eval/grader pass rate or score **Before & After**, or side-by-side agent output on a real test case |
| Database migrations | Post-migration schema or query output (`\d`, `SELECT` before/after backfill, `EXPLAIN ANALYZE` for new indexes), plus passing project schema-snapshot and migration-order checks if present |
| Backend bug, API, auth/security, or contract without UI | Failing-before (red) and passing-after (green) test output **plus** live runtime trace where applicable: `curl` status/headers/JSON, role × action access matrix, DB `SELECT` or Redis `TTL`/`EXISTS` before/after, failure/concurrency repro (e.g., stopped dependency → `503`, parallel burst → `200`/`409`/`429`), or mail-catcher output for email logic |
| Queues, jobs, and infra (queues, schedulers, Nginx, Docker, scripts) | Config check (`nginx -t`, `docker compose config`), queue counts (`ready`/`dlq`) before/after, and triggered worker/job logs |
| Pure refactor (no behavior change) | Invariant proof: test counts before/after and confirmation (empty contract diff) that external API/queue/DB schemas did not change |
| Docs or rules only (no behavior) | Skip this section |

**Visual clarity with Excalidraw:** for any non-docs PR where a visual makes `Verification proof` clearer than plain text alone (charts, diagrams, flows, state comparisons, or explanatory sketches), attach an inspected **Excalidraw PNG** (`excalidraw-diagram`) alongside the real runtime proof.

## Before and After rule

When modifying an existing screen, displayed data, or performance metric, include both **Before** and **After** in one table in the PR comment. Take **Before** from the screenshot or measurement supplied in the task prompt, or capture it on the base branch before editing. If **Before** was not captured beforehand, state that explicitly in one line instead of silently omitting it.

## Live UI capture & PR comment steps

1. **Capture before push (when live UI screenshots are needed):**
   - Read [live-ui-screenshots.md](../../proof/references/live-ui-screenshots.md) and any project-specific UI screenshot playbook before writing a Playwright script.
   - Start the isolated worktree app using the project's dev scripts (or local dev command), trigger and screenshot every changed state, action, toast, modal, error, or multi-step flow at the exact moment it is visible (`scrollIntoViewIfNeeded()`).
   - For layout, design, or text changes, also capture responsive widths (e.g., `375` and `1440` px), light/dark themes, and supported locales where texts changed; for narrow behavior fixes without layout edits, focus on the states that prove the change.
   - Open and visually inspect every PNG (`read_file`) before upload; retake any shot that missed the target.
   - Save temporary scripts and PNGs outside git (scratchpad or `/tmp/`) and keep them until the PR comment is verified.
2. **After the PR opens:**
   - Post one comment titled `Verification proof` using `gh pr comment "$PR_NUMBER" --body "$PROOF_COMMENT"`.
   - For images (screenshots, benchmark charts, Excalidraw PNGs): upload them to the `pr-assets` branch using the project's PR-asset script if one exists, otherwise run `bash <gate-skill-dir>/scripts/upload-pr-assets.sh "$PR_NUMBER" "$PNG_1" ...`, paste the returned `![...](...?raw=true)` links into `$PROOF_COMMENT`, and verify the posted comment with `gh pr view "$PR_NUMBER" --comments`. Text, tables, and logs go directly in `$PROOF_COMMENT`.
3. **Verify and clean up:**
   - Confirm the `Verification proof` comment and any inline images render cleanly on the PR.
   - Delete temporary scratch scripts and PNGs only after verification succeeds.
