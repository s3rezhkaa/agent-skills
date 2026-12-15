---
name: gate
description: >-
  Universal delivery gate for worktree branches: agree on per-stack test scope and PR proof,
  push through no-mistakes (primary) or standard Git + gh PR (fallback), attach Verification
  proof to the GitHub PR, and clean up worktree and branch bookmarks after PR creation.
  Use when asked for /gate, $gate, or to push a branch through the gate.
---

# Slash Gate

Deliver committed work from a feature branch and worktree through the verification gate and open a verified GitHub PR with `Verification proof`.

> **Project override:** If the current repository defines its own `.agents/skills/gate/SKILL.md`, project-specific gate scripts, or `AGENTS.md` / `AGENTS.local.md` gate rules, read and follow those project commands and playbooks on top of this workflow.

## Preconditions

Run `git branch --show-current` and `git status --short --branch` first.
- Stop before pushing if there is no current branch or if the branch is `main` (or the repository's default branch).
- The gate validates **committed** changes. The user makes commits and explicitly approves the push.

Checklist:
- [ ] For non-docs changes, ask the user which `Verification proof` they want (1–3 task-matched options, recommended first), then collect it before pushing and keep temporary image files until the PR comment is verified.
- [ ] Agree on the exact per-stack test scope (touched stacks: full suites and/or specific test lists, or `none`), run any agreed local E2E specs before push, get explicit push approval, run the delivery mode below, and watch until the PR opens.
- [ ] Post and verify the `Verification proof` comment in the PR (unless docs/rules only), then clean up scratch files, gate bookmarks, and the worktree.

## Worktree development

Applies to all development work (fixes, features, refactors):

- **Every fix and every feature gets its own new branch and worktree.** Never write code directly on `main` or another shared branch.
- **Ask before creating a branch or worktree** (unless explicitly authorized by `/forge` or `/forge-lite`). State the branch name and base branch, then wait for OK.
- **Use the project's worktree script if one exists** (because plain `git worktree add` may skip `.env` or `.worktreeinclude` setup); otherwise use `git worktree add`.
- **Never run a worktree backend against a shared database.** Use the project's isolated worktree dev setup, and start paid LLM/external services only when the task needs them.

## Delivery modes

Auto-detect the repository's mode before agreeing on the push command:
- **Mode 1 — `no-mistakes` (Primary / Default):** active whenever `.no-mistakes.yaml` exists at the repo root or `git remote | grep -qx no-mistakes` succeeds.
- **Mode 2 — Standard Git + GitHub PR (Fallback):** used when `no-mistakes` is not configured in the repository.

### Step 1 — Agree on test scope and PR proof (both modes)

Before pushing, propose the commit message (if uncommitted) and ask concisely for:
1. **Per-stack test scope** — never reduce this to a binary `targeted` vs `full` toggle. Propose a concrete starting recommendation across all touched stacks in the repository (for example: backend unit/IT, Python, frontend unit/component tests, Playwright E2E) and let the user adjust each stack independently (`targeted` with exact classes/files, `full`, or `none`). Note that Playwright E2E **runs locally in the worktree before push**, and the `no-mistakes` test agent is forbidden from running Playwright E2E itself.
2. **`Verification proof` format** (skip for docs/rules-only changes; confirm briefly if already collected earlier in the session) — propose 1–3 concrete options matching what changed (see [references/pr-proof-matrix.md](references/pr-proof-matrix.md)), recommended first.

Collect the agreed proof and run any agreed local Playwright E2E specs before pushing. Note: `no-mistakes` "untested" rows count only checks its own agent ran and must never be faked; summarize pre-push live/E2E proof in the push intent, and at the test gate propose an approval reason naming the collected proof so it is saved in the run and PR.

---

### Mode 1: `no-mistakes` pipeline (Primary)

1. **Push only after explicit OK.** The `no-mistakes.intent` option must be **base64-encoded** (plain text fails with `illegal base64 data`). Add `-o no-mistakes.skip=ci` **only** when the repository's `.no-mistakes.yaml` or rules specify skipping CI on PR branches:

   ```sh
   GATE_BRANCH=$(git branch --show-current)
   INTENT="<goal of the change>. Test scope: <per-stack summary>. <pre-push live/E2E proof summary>."
   git push -o "no-mistakes.intent=$(printf '%s' "$INTENT" | base64 | tr -d '\n')" no-mistakes "$GATE_BRANCH"
   ```

   Never push `main` this way, and never push directly to `origin` when `no-mistakes` is configured. Confirm the push output prints `Pipeline started` (if not, check `notify-push.log` inside the local `no-mistakes` remote repository).

2. **Watch the run:**
   - Run the project's watch script if one exists, otherwise run `bash <gate-skill-dir>/scripts/watch-gate-run.sh` from the branch's worktree (or inspect manually with `no-mistakes axi status` and `no-mistakes axi logs --step <step> --full`).
   - Read **every** line of watch/status output, not just the last one. Pass 2-minute progress updates to the user in one short line when a step runs long. On repeated status errors (exit 1), check `no-mistakes daemon status`.
   - Note: a parked run still reports `status: running` at the top level — always check the `gate:` block for `status: awaiting_approval`.
   - **Quiet steps (3+ minutes with no output):** distinguish `"Waiting for tests"` (a test process is actively running — keep watching) from `"The agent may be stuck"` (no test process — inspect `no-mistakes axi logs --step <step> --full` and child processes immediately, then report to the user).
   - If the run stops for a decision, translate every finding and question into the user's conversation language and wait. Never approve, fix, or skip a gate finding on your own. A `"review coverage is incomplete"` gate with `0` findings usually means many deleted or renamed files; explain that and recommend an option, letting the user decide.
   - At the test gate, propose an approval reason that names the collected pre-push proof so it is recorded in the run and PR.

3. **If a run is cancelled (`no-mistakes axi abort` after explicit OK):**
   - Check `branch_sync` in `no-mistakes axi status`; if `next_action` is `recover_custody`, run `no-mistakes axi sync --recover` first.
   - Delete the gate bookmark (`git branch -dr no-mistakes/<branch>`) and any local `no-mistakes*` tags (`git tag -l 'no-mistakes*'`). Leave the gate repo itself alone.
   - Fix, propose commit message, and push again (a cancelled run cannot be resumed).

4. **Post-PR cleanup (right after PR opens):**
   - First post and verify the `Verification proof` comment on the PR (see [references/pr-proof-matrix.md](references/pr-proof-matrix.md)).
   - Verify local `HEAD` is on `origin/<branch>` (`git fetch origin <branch>` then `git merge-base --is-ancestor HEAD origin/<branch>`).
   - Remove the worktree (using the project's cleanup script with `</dev/null` if one exists, otherwise `git worktree remove <path>`), delete the local branch (`git branch -D <branch>`), and delete the gate bookmark (`git branch -dr no-mistakes/<branch>`). Confirm `git branch -r | grep no-mistakes/` prints nothing.
   - **Never fetch from the gate** (`git fetch no-mistakes` or `git fetch --all`), and never fetch or delete `no-mistakes-abandoned/*` tags or branches inside the gate repository (`no-mistakes` owns them as safety copies).

---

### Mode 2: Standard Git + GitHub PR (Fallback)

Use this mode only when the repository does not use `no-mistakes`:

1. Run the agreed tests and strict linters locally, confirm `/code-review` returned `Approve (0 findings)`, and collect the agreed `Verification proof`.
2. Get explicit push approval, then push to `origin`:
   ```sh
   GATE_BRANCH=$(git branch --show-current)
   git push -u origin "$GATE_BRANCH"
   ```
3. Open (or update) the PR via `gh pr create` (without any AI attribution lines).
4. Post and verify the `Verification proof` comment on the PR (see [references/pr-proof-matrix.md](references/pr-proof-matrix.md)).
5. Clean up temporary scratch files and, if the user wants, remove the local worktree once merged.

---

## Updating an open PR branch

Merge `main` (or base branch) instead of rebasing so pushed commits are never rewritten, and keep the same branch name so the same PR updates (never close and reopen it):
1. Update `main` in the main checkout (`git pull --ff-only`).
2. In a worktree on the PR branch, run `git merge main`, resolve conflicts, propose commit, and push through the active mode above.
3. Only if a branch was rebased anyway and `no-mistakes` refuses the push as `non-fast-forward`, add `--force-with-lease=<branch>:<old commit>` (the PR branch commit on `origin` before the rebase).
