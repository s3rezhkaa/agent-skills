# agent-skills

Reusable skills for AI coding agents (Claude Code, Codex, Antigravity, Cursor, and other `SKILL.md`-compatible tools).

## Included skills

| Skill | Purpose |
|---|---|
| [bro](skills/bro/SKILL.md) | Explain things in calm, plain everyday language without code noise or analogies, with compact concrete structure examples. |
| [code-review](skills/code-review/SKILL.md) | Run an iterative two-subagent code review loop (`/review` + rules/`/kiss`) until both return zero issues. |
| [excalidraw-diagram](skills/excalidraw-diagram/SKILL.md) | Create `.excalidraw` JSON diagrams that make visual arguments, with Playwright render-and-verify support. |
| [forge](skills/forge/SKILL.md) | Strict end-to-end TDD engineering playbook: interviews, spec stop-gate, frozen red tests, minimal implementation, two-agent review loops, proof, and doc audit. |
| [forge-lite](skills/forge-lite/SKILL.md) | Lightweight TDD engineering playbook for small, well-defined tasks (1–3 production files) with worktree isolation, frozen red tests, and review loop. |
| [gate](skills/gate/SKILL.md) | Universal delivery gate for worktree branches: test scope agreement, push through `no-mistakes` (or Git + `gh` PR fallback), PR `Verification proof`, and cleanup. |
| [grill-design](skills/grill-design/SKILL.md) | Run a one-question-at-a-time UI design interview, build three interactive variants inside the real app, and verify them across breakpoints. |
| [grill-me](skills/grill-me/SKILL.md) | Interview the user one question at a time about a plan or design until every branch of the decision tree is resolved. |
| [how](skills/how/SKILL.md) | Explain how a subsystem works with plain language, a Mermaid flow diagram, and a step-by-step code walkthrough. |
| [implement](skills/implement/SKILL.md) | Write clean, minimal, review-ready production code that passes linters and tests on the first pass. |
| [kiss](skills/kiss/SKILL.md) | Keep code flat, readable top-to-bottom, with plain A1-A2 English names and zero over-engineering. |
| [proof](skills/proof/SKILL.md) | Require primary evidence (`file:line` quotes, fresh command outputs, screenshots, primary docs) for every claim. |
| [review](skills/review/SKILL.md) | Thorough, evidence-based review of code changes, PRs, plans, or review feedback (scope, blast radius, tests, adversarial checks). |
| [tdd](skills/tdd/SKILL.md) | Test-driven development rules: red → green loop, valid-by-default fixtures, minimal mocking, and frozen red tests. |

## Integration with `no-mistakes`

Several workflow skills in this collection — in particular [`forge`](skills/forge/SKILL.md), [`forge-lite`](skills/forge-lite/SKILL.md), and [`gate`](skills/gate/SKILL.md) — are designed to work together with **[no-mistakes](https://github.com/kunchenguid/no-mistakes)**, an automated pre-push/PR validation gate (`git push no-mistakes` for automated review, tests, lint, PR creation, and CI monitoring).

> Note: `no-mistakes` is an independent upstream project by [`kunchenguid`](https://github.com/kunchenguid/no-mistakes) (not authored by this repository). `gate` uses `no-mistakes` as its primary delivery path and falls back to standard `git push` + `gh pr create` when `no-mistakes` is not configured.

## Upstream credits

- [`excalidraw-diagram`](skills/excalidraw-diagram/SKILL.md) is based on [coleam00/excalidraw-diagram-skill](https://github.com/coleam00/excalidraw-diagram-skill).

## Installation

### Copy or symlink into your agent's skills directory

Clone the repository once:

```bash
git clone https://github.com/s3rezhkaa/agent-skills.git
```

Then copy or symlink the skills you want into your agent's global or project skills folder:

- **Claude Code:** `~/.claude/skills/` (or `.claude/skills/` in a repo)
- **Codex CLI:** `~/.codex/skills/` (or `.agents/skills/` in a repo)
- **Antigravity:** `~/.gemini/antigravity/skills/` (or `.agents/skills/` in a repo)
- **Cursor:** `.cursor/skills/` or `.agents/skills/`

Example (symlink all skills into `~/.agents/skills/` or `~/.codex/skills/`):

```bash
for skill in /path/to/agent-skills/skills/*; do
  ln -s "$skill" ~/.agents/skills/"$(basename "$skill")"
done
```

### Optional: `excalidraw-diagram` renderer setup

To render and visually inspect `.excalidraw` diagrams as PNGs, install the Playwright renderer dependencies once:

```bash
cd /path/to/agent-skills/skills/excalidraw-diagram/references
uv sync
uv run playwright install chromium
```
