# 01 — Grid, Alignment & Rhythm

## Rules

- **One reading axis per column.** Pick a left gutter for each column (for example `20px`) and align every heading, KPI label, card title, and row label in that column to it. No element gets its own indent.
- **One spacing scale.** Use a `4px` base unit with `8px` as the common step. Section gaps: `24–32px`. Card padding: `12–16px`. Row height: `32–40px`. Do not invent `14px`, `18px`, or `22px` gaps.
- **One card padding value.** Every card uses the same padding on all four sides (`16px` is a safe default).
- **KPI cards:** label + value left-aligned on the reading axis; icon or badge anchored top-right (`position: absolute; top: 12px; right: 12px` or flex `justify-content: space-between`). Never put the icon inline before the label.
- **Merge sibling status cards.** Three or more same-shape status cards become one horizontal strip, divided by `1px` lines, not floating boxes.
- **Baseline alignment.** Card titles in the same row share one line-height and one top offset, even when one title wraps.

## Tokens

```css
:root {
  --space-1: 4px;
  --space-2: 8px;
  --space-3: 12px;
  --space-4: 16px;
  --space-6: 24px;
  --space-8: 32px;
  --gutter: 20px;
  --row-h: 36px;
  --card-pad: 16px;
}
.dashboard { display: grid; gap: var(--space-6); padding: var(--space-6); }
.card { padding: var(--card-pad); }
```

## KPI card

```html
<div class="kpi">
  <div class="kpi-label">Active tickets</div>
  <div class="kpi-value">128</div>
  <svg class="kpi-icon" aria-hidden="true">…</svg>
</div>
```

```css
.kpi { position: relative; padding: var(--space-4); }
.kpi-label { margin: 0 0 var(--space-1); font-size: 13px; color: #64748b; }
.kpi-value { font-size: 28px; font-weight: 650; line-height: 1.1; font-variant-numeric: tabular-nums; }
.kpi-icon { position: absolute; top: var(--space-3); right: var(--space-3); width: 16px; height: 16px; color: #94a3b8; }
```

## Segmented status strip

Before: three to five cards with gaps and shadows, each repeating an icon and label.

```css
.status-strip { display: grid; grid-auto-flow: column; grid-auto-columns: 1fr; border: 1px solid #e5e7eb; border-radius: 12px; }
.status-strip > * { padding: var(--space-3) var(--space-4); }
.status-strip > * + * { border-left: 1px solid #e5e7eb; }
```

After: one strip, equal columns, labels on top, `tabular-nums` values below.

## Before → After

| Before | After |
| --- | --- |
| Section gaps `16 / 20 / 28 / 40px` mixed | `gap: 24px` (or `32px`) everywhere between sections |
| KPI icon before the label | Icon `16px`, top-right; label and value on the left axis |
| 4 status cards with `12px` gaps and shadows | 1 strip, `1px` dividers, no shadows |
| Card titles at different heights | Equal title line-height and top offset per row |
