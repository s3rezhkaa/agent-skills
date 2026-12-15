# Visual Proof Examples

Use `excalidraw-diagram` (`fontFamily: 5` Excalifont for Cyrillic). Either a light or dark background works as long as contrast and readability stay high.

These images show the **general drawing style** to aim for across any visual proof (charts, architecture or flow diagrams, state comparisons, explanatory sketches): clean layout, generous whitespace, minimal clutter, muted colors for baseline/context, bright accents for the key takeaway, and direct labels instead of dense legends.

Specific chart patterns you can also reuse directly:

- **Period-over-period growth / counts** → inspect `references/examples/bar-trend.jpg` (single-metric vertical bars, exact value above each bar, total in the corner, one clear takeaway title).
- **Before / After across several metrics** → inspect `references/examples/before-after-horizontal.jpg` (paired horizontal bars, muted gray for `before`, bright accent for `now`, `%` delta on the right, dotted threshold line like `one frame` or SLA target where relevant).
- **Before / After across load levels (benchmark style)** → inspect `references/examples/before-after-dark.jpg` (paired vertical bars per load tier, `%` speedup above the `after` bar, legend at top right, footnote clarifying the metric).
