# 04 — Context, Tabs & Semantics

## Breadcrumb header

- Replace a single-word page title with `Workspace / View`.
- Parent segment: muted (`#64748b`), regular weight, rendered as a link. Current segment: `#0f172a`, semibold, `aria-current="page"`. Separator `/` at `#cbd5e1`.

```html
<nav class="crumbs" aria-label="Breadcrumb">
  <a href="/workspace">Workspace</a>
  <span class="crumbs-sep" aria-hidden="true">/</span>
  <span class="crumbs-current" aria-current="page">Sprint board</span>
</nav>
```

```css
.crumbs { display: flex; align-items: center; gap: 8px; font-size: 16px; }
.crumbs a { color: #64748b; text-decoration: none; }
.crumbs-current { color: #0f172a; font-weight: 600; }
```

## Sub-tabs

- Compact `16px` leading icons, text label, and a `2px` bottom underline on the active tab. No filled pill tabs.

```css
.tabs { display: flex; gap: 20px; border-bottom: 1px solid #e5e7eb; }
.tab { display: inline-flex; align-items: center; gap: 6px; padding: 10px 2px; color: #64748b; border-bottom: 2px solid transparent; margin-bottom: -1px; }
.tab[aria-selected="true"] { color: #0f172a; font-weight: 600; border-bottom-color: #0f172a; }
```

## Info affordances

- A `14px` circled-`i` icon button beside the metric title, `aria-label="About <metric>"`, revealed on hover/focus (`opacity` 0 → 1; keep it focusable and visible on keyboard focus).
- The information lives in a tooltip or popover; do not inline a paragraph under every metric.

## Trend deltas

- Directional + semantic: `↗ +3` in green (`#059669`), `↘ −2` in red (`#dc2626`), flat `→ 0` in muted neutral. Soft background chip is optional (`#ecfdf5`); monochrome chips are not.

```css
.delta { display: inline-flex; align-items: center; gap: 4px; font-size: 12px; font-weight: 600; font-variant-numeric: tabular-nums; }
.delta[data-dir="up"] { color: #059669; }
.delta[data-dir="down"] { color: #dc2626; }
.delta[data-dir="flat"] { color: #64748b; }
```

## Progress rings and item context

- One count per ring. If a status count appeared both in a chip and in a legend, keep the ring's count and delete the duplicate.
- Percent goes in the ring center (`tabular-nums`); `stroke-linecap: round`, rotate `-90deg`.

```html
<div class="ring" style="--p: 72">
  <svg viewBox="0 0 36 36" aria-hidden="true">
    <circle cx="18" cy="18" r="15.5" class="ring-track"/>
    <circle cx="18" cy="18" r="15.5" class="ring-fill" stroke-dasharray="97.4" stroke-dashoffset="27.3"/>
  </svg>
  <span class="ring-label">72%</span>
</div>
```

```css
.ring { position: relative; width: 44px; height: 44px; display: grid; place-items: center; }
.ring svg { position: absolute; inset: 0; transform: rotate(-90deg); }
.ring-track { fill: none; stroke: #e5e7eb; stroke-width: 4; }
.ring-fill { fill: none; stroke: #059669; stroke-width: 4; stroke-linecap: round; }
.ring-label { font-size: 11px; font-weight: 600; font-variant-numeric: tabular-nums; }
```

`stroke-dasharray` is the circumference `2πr ≈ 97.4`; `stroke-dashoffset = 97.4 × (1 − 0.72) ≈ 27.3`.

- Pair each tracked item with its due date (`Oct 24`, muted `12px`) and an assignee avatar rendered as initials (`JS`) in a `24px` circle with a `1px` border and `aria-label`/`title` of the full name. Never show dates or avatars without the other context needed to act.

## Before → After

| Before | After |
| --- | --- |
| H1 `Board` | `Workspace / Board` breadcrumb; parent muted, current bold |
| Text-only sub-tabs | `16px` leading icon + `2px` underline on active tab |
| Duplicate count chip and ring | Count only inside the ring; chip removed |
| `▲ 3` in gray | `↗ +3` in green `#059669` |
| Row with a title only | Title + due date + initial avatar |
