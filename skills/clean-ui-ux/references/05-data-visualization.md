# 05 — Actionable Data Visualization

## Replace the chart when it only shows a shape

A plain single-series grayscale chart answers "it went up and down". A capacity/progress card answers "how much is left, and by when". Swap to the card when the data describes progress toward a known total.

## Card anatomy

1. **Header** — title left, timeframe metadata right (`Sprint 14 · 6 days left`, or a `This cycle` badge).
2. **Hero metric** — one large number with its unit (`240h` team capacity), `tabular-nums`, `font-weight: 650`.
3. **Callout stems** — thin vertical leaders from the bar to a `%` marker and an exact-value marker (`62%` above, `149h` below), so both readings are visible without a tooltip.
4. **Progress bar** — segmented rounded bar for the filled portion over a subtle hatched empty track; rounded ends on both.
5. **Dot legend** — three items max with `8px` dots: Logged, Planned, Free.

## Markup and styles

```html
<section class="capacity-card">
  <header class="capacity-head">
    <h3>Team capacity</h3>
    <span class="capacity-meta">Sprint 14 · 6 days left</span>
  </header>
  <p class="capacity-hero">240<span>h</span> <small>team capacity</small></p>
  <div class="capacity-bar" role="img" aria-label="149 of 240 hours logged, 62 percent">
    <div class="capacity-track"></div>
    <div class="capacity-fill" style="--p: 62"></div>
    <span class="stem stem-pct" style="left: 62%">62%</span>
    <span class="stem stem-val" style="left: 62%">149h</span>
  </div>
  <ul class="capacity-legend">
    <li><i style="--c:#2563eb"></i>Logged</li>
    <li><i style="--c:#94a3b8"></i>Planned</li>
    <li><i style="--c:#e2e8f0"></i>Free</li>
  </ul>
</section>
```

```css
.capacity-card { padding: 16px; border: 1px solid #e5e7eb; border-radius: 12px; background: #fff; }
.capacity-head { display: flex; justify-content: space-between; align-items: baseline; gap: 12px; }
.capacity-meta { font-size: 12px; color: #64748b; }
.capacity-hero { margin: 8px 0 20px; font-size: 32px; font-weight: 650; font-variant-numeric: tabular-nums; }
.capacity-hero span { font-size: 18px; font-weight: 500; color: #64748b; }
.capacity-hero small { font-size: 12px; font-weight: 500; color: #64748b; }

.capacity-bar { position: relative; height: 12px; margin: 28px 0 20px; }
.capacity-track { position: absolute; inset: 0; border-radius: 999px; background: repeating-linear-gradient(45deg, #f1f5f9 0 4px, #e2e8f0 4px 5px); }
.capacity-fill { position: absolute; top: 0; bottom: 0; left: 0; width: calc(var(--p) * 1%); border-radius: 999px; overflow: hidden; background: #2563eb; }
.capacity-fill::after { content: ""; position: absolute; inset: 0; background: repeating-linear-gradient(90deg, transparent 0 8px, #fff 8px 10px); opacity: .55; }

.stem { position: absolute; transform: translateX(-50%); font-size: 11px; font-weight: 600; font-variant-numeric: tabular-nums; white-space: nowrap; }
.stem::before { content: ""; position: absolute; left: 50%; width: 1px; background: currentColor; opacity: .35; }
.stem-pct { top: -20px; color: #0f172a; }
.stem-pct::before { top: 100%; height: 22px; }
.stem-val { bottom: -20px; color: #64748b; }
.stem-val::before { bottom: 100%; height: 22px; }

.capacity-legend { display: flex; gap: 16px; margin: 0; padding: 0; list-style: none; font-size: 12px; color: #475569; }
.capacity-legend i { display: inline-block; width: 8px; height: 8px; margin-right: 6px; border-radius: 50%; background: var(--c); }
```

## Rules

- One hero metric per card. Secondary numbers belong in callouts or the legend, not as a second big figure.
- Never encode status with grayscale alone; the legend dots carry the semantic colors.
- The bar always exposes the same numbers in text (`aria-label` or visible callouts).
- Segment width `≥ 8px`; labels `≥ 11px`.

## Before → After

| Before | After |
| --- | --- |
| 12-bar gray column chart with no scale | Capacity card: hero `240h`, `62%` / `149h` callout stems |
| Unlabeled progress bar | Segmented rounded bar with hatched empty track |
| Legend as gray text | Dot legend: Logged / Planned / Free |
| No timeframe | `Sprint 14 · 6 days left` in the header |
