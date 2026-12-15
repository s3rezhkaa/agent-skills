---
name: grill-design
description: >-
  Design pages, blocks, and components in the project's real frontend app.
  Use for new UI, redesigns, and design interviews. Reuse project components,
  design tokens, and existing screenshots, agree on the design one question
  at a time, then deliver three verified interactive variants.
---

# Grill Design

Create a screen that helps the user do their job and feels like part of the existing product. Use the real app shell, components, design tokens, and data states.

> **Project override:** If the current repository defines its own `.agents/skills/grill-design/`, frontend UI rules, or screenshot catalog, read and follow those on top of this skill.

## 1. Read and look before asking

1. Read the project's frontend UI rules and context skills (if present).
2. Open the project's screenshot catalog or existing UI reference screens (if present). Choose the closest screen by what the user needs to do. Open the actual images. Add a second reference if it shows another pattern you need, such as a table with a detail panel. Read long screenshots at a size where labels and spacing are clear.
3. Find the matching route and frontend components in the repository (feature directory, shared page/layout shell, shared UI primitives, and design tokens/styles). Check what existing components already support before proposing a new one.
4. Name the reference screens, which patterns they contribute, and which existing components the new page or block will reuse.

## 2. Interview like Grill Me

Interview me relentlessly about every aspect of this plan until we reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one-by-one. For each question, provide your recommended answer.

Ask the questions one at a time.

If a question can be answered by exploring the codebase, explore the codebase instead.

Give each question enough context to stand on its own and explain what the answer changes. Start with the user's goal and work through the content, actions, permissions, and states that affect it. Keep agreed choices and revisit dependent choices if an answer changes. Continue for as many turns as needed. End the interview when you and the user agree on the brief and on what the variants should explore.

## 3. Build one interactive review artifact

- For a new page, block, or element, show three distinct design variants. For a redesign, show the current interface as a baseline alongside the three proposed variants.
- Render the options in one interactive preview inside the real frontend app. For a block or element, place it in a realistic page so the user can see it in context. Use the actual app shell, components, tokens, and translations. Follow the project's shared UI and approval rules. The live preview is the review artifact.
- **Standalone scroll container:** When the app locks `html`, `body`, or `#root` with `overflow: hidden` or `position: fixed`, any standalone preview route mounted outside the main scroll shell MUST define its own vertical scroll container (for example, `h-dvh flex-1 overflow-y-auto`) so content below the fold is reachable.
- Give every variant working controls for supported themes (e.g., light and dark), supported locales, and desktop and mobile views. Make the preview itself responsive. Record the agreed desktop and mobile switch in the design brief. Keep both presets and make the layout adapt continuously as its width changes.
- Use the same realistic local demo data and a filled starting state across the variants. For a redesign, open the current interface with the same demo data and equivalent filter selections as the proposed variants. Select the required filters and show the content they reveal. If the real baseline forces its own theme, render it in a separate document inside the review artifact, such as an iframe, keeping its existing appearance while giving the proposed variants an independent theme. Make the controls work with demo data so the user can open and close cards, switch tabs, use filters, and try the other actions shown in the preview.
- In the artifact, explain what each option does differently, give a recommendation with a reason, and let the user choose or combine parts before implementing the final design.

## 4. Verify before handing over

1. Open the finished artifact in a browser. Use its variant, theme, locale, and device controls. Check the baseline and each variant in every supported locale at desktop and mobile sizes. Check all supported themes on the variants and on baselines that support them. If a baseline forces a single theme, verify it stays intact while switching themes still works on the proposed variants.
2. At each of `320`, `375`, `768`, `1024`, and `1440` px, check the layout and exercise every action shown on the baseline and on each variant. Confirm the expected result of each action with isolated demo data. Check the preview controls and the screen itself for clipped labels, overlap, page-wide horizontal overflow, and unreachable controls or content. Also verify **vertical scrolling** in a normal-height desktop/mobile viewport (e.g., `1280×720` and `375×667`) by scrolling down to the bottom of the preview (not just taking full-page screenshots) and confirming `scrollTop` advances and the lowest controls are reachable.
3. Resize the baseline and each variant between those widths. Where the layout or controls change, check the result and exercise the affected actions again.
4. Wait for charts to finish drawing before taking screenshots. Check that each chart shows its last data point. Fix problems and repeat the affected checks before handing over. Share a working link and a short record of the layout and action checks by screen and width, with the baseline listed alongside the variants. Include the themes and locales checked. If a required check is blocked, report the blocker and keep the artifact marked as incomplete.

## 5. Lock the approved design into the specification before cleanup

Immediately after the user approves a variant (or combination of variants and refinements) and **before** deleting any temporary preview files, lock the exact design in three concrete ways so implementation never drifts from what was approved:

- **Full visual & structural spec on disk:** record the complete approved design in the task's specification (`Implementation Decisions`, `Target Change Map`, and locked UI contracts):
  - **Layout and structure:** exact element order, container hierarchy, and which existing UI primitives are reused.
  - **Dimensions and responsiveness:** exact sizes, spacing, padding, border styles, radii, aspect ratios, text truncation/wrapping rules, and responsive behavior across `320`–`1440` px.
  - **Tokens, typography, icons, and motion:** exact theme tokens/colors (light and dark), font sizes/weights, icon names/sizes, and transitions.
  - **Interactive states and refinements:** every state (empty, pending/selected, saved, hover/drag-active, loading, error, disabled) plus every refinement agreed during preview review.
- **Preserve the exact approved JSX/CSS markup:** copy the approved variant's exact JSX/Tailwind markup into the spec (or a companion `-design.md` file) — or extract it directly into the target component before removing the temporary preview wrapper/route — so implementation wires real data and handlers onto the exact approved markup instead of rewriting it from memory.
- **Save approved reference screenshots:** keep screenshots of the approved variant (desktop + `320`/`375` px mobile, light/dark, and key states) in a scratch folder outside git and link their paths in the spec, so live verification after implementation compares the real screen side-by-side against the approved preview.

Never rely on chat memory or deleted preview code to reconstruct visual details during implementation.
