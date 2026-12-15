---
name: proof
description: >-
  Require primary evidence for every claim, conclusion, and paragraph in the reply.
  Use when the user asks for "/proof", "prove it", "show evidence", "with proof",
  or demands verified facts backed by code quotes, command outputs, screenshots, or primary web sources.
---

# Proof

Zero trust in memory, guesses, or paraphrased summaries. Every factual claim, conclusion, or paragraph in your response must be backed by a primary artifact observed directly in this session.

## Core Rule

1. **Never answer from memory.** Do not claim how code works, what a command returned, what a UI shows, or what external docs say unless you read or ran it in this session.
2. **Attach proof to each claim.** Put the supporting evidence directly next to the sentence or paragraph it backs, not as a vague list at the end.
3. **Never hide gaps.** If a claim cannot be verified in this session, mark it explicitly as `[UNVERIFIED]` and state what is missing (no runtime access, blocked URL, unrun check). Never blend unverified guesses into verified statements.

## Evidence Required by Topic

### 1. Code, Architecture, and Config
- Give the exact file path and line range (`path/to/file#L10-L25`).
- Read the surrounding function or block first, then include a short **verbatim quote** of the exact lines that prove the behavior.
- For historical reasons ("why was it changed"), cite the commit hash, PR, or diary/spec entry and quote the relevant diff or note.

### 2. Runtime Behavior, Bugs, APIs, Benchmarks, and Tests
- State the exact command you ran and paste a **fresh, unedited excerpt** of its output (exit code, test counts, HTTP response, DB row, or log line).
- For fixes and bugs, show failing-before and passing-after evidence when reproducible, or name the exact check you ran.
- For non-UI backend, security, data, or async changes, prefer live runtime traces over "tests passed" alone: live HTTP `curl` trace (status, key headers like `Retry-After`/`Set-Cookie`, JSON body) or role × action access matrix; DB `SELECT` before/after, `EXPLAIN ANALYZE` for indexes, or Redis `TTL`/`EXISTS`; failure/concurrency repro (e.g., stopped dependency → `503`, parallel burst → `200`/`409`/`429`); or queue/worker logs and local mail-catcher output (such as MailHog) for email logic.
- For performance or load benchmarks, test across multiple load levels / input sizes and attach the exact command, a `Before / After` metrics table (p50/p90/p99 latency, throughput/error rate, memory/CPU, query counts where relevant), and an inspected **Excalidraw `Before / After` chart PNG** (`excalidraw-diagram`, `fontFamily: 5` Excalifont for Cyrillic — not an ad-hoc HTML chart) rendered from the real measured numbers.
- Whenever a visual makes the proof clearer than plain text alone (charts, diagrams, flows, state comparisons, or explanatory sketches), attach an inspected **Excalidraw PNG** (`excalidraw-diagram`, `fontFamily: 5` Excalifont for Cyrillic — not an ad-hoc HTML visual) **alongside** real logs/traces/numbers (at the agent's judgment; visuals complement primary runtime proof and never replace it).
- Before drawing any chart, diagram, flow, or visual proof, read [the visual proof examples](references/visual-proofs.md) and open the reference images in `references/examples/` to match their overall drawing style (clean layout, clear hierarchy, concise labels, accent highlights, and key annotations like values, `%` deltas, or threshold lines). Light or dark background is fine — pick whichever stays cleanest and most readable.

### 3. UI and Visual State
- Before writing a Playwright/browser capture script, read [the live UI screenshot rules](references/live-ui-screenshots.md) and any project-specific UI playbook or E2E helpers (`tests/e2e/helpers/`). Never guess auth keys, API endpoints, field names, or DOM selectors.
- Capture screenshots of the **exact target state** (after scrolling into view, clicking, triggering the toast/modal/error, or opening the relevant screen).
- **Video demos (optional, via `capture` plugin):** When the user asks for video proof, or when an interactive flow/animation is clearer in motion than static screenshots, record a `.webm` demo using `capture-demo-video` (`capture.mjs` + Playwright) and edit/render it with `create-demo-video` (`cirro`). Keep setup/login outside the recording (or mask sensitive data), launch `chrome-headless-shell` at an even viewport (such as `1280×720`, since full headless Chrome can produce odd heights that `cirro` rejects), and save outputs outside git.
- **Inspect every visual artifact yourself** before citing or attaching it: open every saved screenshot directly, and for any rendered video extract key frames (start, main action, final outcome) with `ffmpeg` and view them to verify the target outcome actually succeeded. Never claim success from a script exit code alone.
- **Keep the app running after collecting proof:** when you start an application, dev server, or isolated containers to gather runtime or UI evidence, **leave them running** after capturing the initial proof. Do not shut them down automatically at the end of the task — the user may inspect the app or ask for extra screenshots or follow-up checks, and restarting from scratch wastes time. Include the running URL (and login/route details if relevant), and stop the app or containers only when the user explicitly asks to stop or clean up.

### 4. Web Research, Libraries, Versions, and External Facts
- Link the **primary source** directly (official documentation, GitHub repo/release, RFC, or original author's post), not a secondary blog or redirect summary.
- **Read the target page itself** (via extract/fetch), never rely only on a search snippet.
- Quote the exact sentence, version, API signature, limit, or number from the page. If sources disagree, cite both URLs and state which one you trust and why.

## What Does NOT Count as Proof

- A `grep` or search match without reading the actual code/page context.
- A screenshot you generated or saved without opening and viewing it, or a rendered video whose key frames (especially the final outcome frame) you did not extract and inspect.
- "It compiles" or "lint passed" as proof that runtime behavior works.
- Stale logs, results from an earlier session, or another agent's unverified claim.
- Extrapolated timings, counts, versions, or API fields you did not directly observe.

## Reply Format

1. **Direct answer first**, in plain language, with inline proof on every claim (`file:line` + quote, command + output, inspected screenshot, or primary URL + quote).
2. **Unverified (only if applicable):** a short separate list of anything you could not verify in this session and why.
