# Example audit — Tessera workspace dashboard

**Context:** Tessera is a React + Tailwind project workspace. Three columns: labeled primary rail (`180px`), project tree sidebar (`260px`), main canvas with a KPI row, status cards, a task list, and a bar chart. The audit below is a worked reference for the three-section output format. Numbers and CSS are illustrative.

## Pass 1 — Grid, Alignment & Rhythm

| Element | Before | After (Pass 1) |
| --- | --- | --- |
| Section gaps | `16px`, `20px`, `28px`, `40px` mixed across sections | One rhythm: `gap: 24px` between sections, `32px` before the chart region |
| Card padding | `10px 14px 18px` | `padding: 16px` on every card |
| KPI cards | Icon left of the label, text indented by icon width | Copy on the left gutter; `16px` icon pinned top-right |
| Status row | 4 separate cards with shadows and `12px` gaps | One segmented strip, equal columns, `1px` vertical dividers |
| Task list rows | `38px`, `44px`, `36px` heights | `height: 36px` for every row; title and meta share one baseline |

```css
.dashboard { display: grid; gap: 24px; padding: 24px; }
.card { padding: 16px; }
.status-strip { display: grid; grid-auto-flow: column; grid-auto-columns: 1fr; border: 1px solid #e5e7eb; border-radius: 12px; }
.status-strip > * + * { border-left: 1px solid #e5e7eb; }
```

## Pass 2 — Hierarchy & Surface Discipline

| Element | Before | After (Pass 2) |
| --- | --- | --- |
| Sidebar `+ New item` | Solid dark `#0f172a` fill, visually tied with the page's primary action | Ghost button: transparent, `#334155` text, `#f1f5f9` hover wash |
| Radii | Shell `8px`, cards `16px`, buttons `14px` | Shell `16px` → cards `12px` → buttons `8px` |
| Surfaces | `box-shadow: 0 8px 24px rgba(0,0,0,.12)` on all cards | `border: 1px solid #e5e7eb`; shadow removed |
| Background | Dot pattern across the full canvas | Dots clipped to the capacity card corner at `8%` alpha |

```css
.btn-ghost { background: transparent; color: #334155; border: 0; border-radius: 8px; padding: 8px 10px; }
.btn-ghost:hover { background: #f1f5f9; }
.hero-dots { background-image: radial-gradient(rgba(15, 23, 42, .08) 1px, transparent 1px); background-size: 16px 16px; mask-image: linear-gradient(180deg, #000, transparent); }
```

## Pass 3 — Navigation & Tree Ergonomics

| Element | Before | After (Pass 3) |
| --- | --- | --- |
| Primary rail | `180px` wide with icons + labels repeating the sidebar | `60px` icon-only rail: brand mark → workspace icon → avatar → divider → 4 monochrome tool icons, each `aria-label`ed |
| Panel header | `…` overflow and a 9-dot grid icon | `Filter` and `Sidebar Toggle` icon buttons with labels |
| Active row | Rounded row containing a rounded count pill | Flat `#f1f5f9` wash, bold label, plain `tabular-nums` count on the right |
| Project tree | Indented flat list, identical gray icons | Colored semantic icons (`#2563eb` project, `#7c3aed` module, `#059669` view), `1px` vertical guide, rounded branch stems |

```css
.rail { width: 60px; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 12px 0; border-right: 1px solid #e5e7eb; }
.nav-row[aria-current="page"] { background: #f1f5f9; color: #0f172a; font-weight: 600; }
.nav-count { margin-left: auto; font-size: 12px; color: #64748b; font-variant-numeric: tabular-nums; }
```

## Pass 4 — Context, Tabs & Semantics

| Element | Before | After (Pass 4) |
| --- | --- | --- |
| Page title | `Board` | Breadcrumb `Workspace / Board`: parent `#64748b`, current `#0f172a` semibold |
| Sub-tabs | Text-only, active tab a gray pill | `16px` leading icons + `2px` bottom underline on the active tab |
| Metric titles | `Velocity (?)` with no explanation | `14px` circled-`i` button, `aria-label="About Velocity"`, tooltip on hover/focus |
| Trend chips | `▲ 3` in gray | `↗ +3` in `#059669`; `↘ -2` in `#dc2626`; `→ 0` in `#64748b` |
| Status counts | `In progress 7` chip plus `7` in the progress ring | Count only inside the ring (`72%` center); chip removed |
| Task rows | Title + tag only | Title, due date (`Oct 24`, muted `12px`), assignee initials avatar (`JS`, `24px`, `1px` border, full name in `title`) |

## Pass 5 — Actionable Data Visualization

| Element | Before | After (Pass 5) |
| --- | --- | --- |
| Capacity chart | 12-bar gray column chart, no scale, no timeframe | Capacity card: header `Team capacity` + `Sprint 14 · 6 days left` |
| Hero metric | Three equally sized numbers (`149`, `240`, `62%`) | One hero: `240h team capacity`; `149h` and `62%` become callout stems |
| Bar | Flat `#94a3b8` progress bar, no empty track | Segmented rounded `#2563eb` bar over a hatched `#f1f5f9`/`#e2e8f0` track |
| Legend | Gray text list | Dot legend: Logged (`#2563eb`), Planned (`#94a3b8`), Free (`#e2e8f0`) |

## Mandatory QA output

### Before/After table

| # | Element / screen | Before | After | Pass |
| --- | --- | --- | --- | --- |
| 1 | Section gaps | `16/20/28/40px` mixed | `gap: 24px` (`32px` before chart region) | 1 |
| 2 | KPI cards | Icon left, indented copy | `16px` icon top-right; copy on left gutter | 1 |
| 3 | Status row | 4 shadowed cards, `12px` gaps | 1 strip, equal columns, `1px` dividers | 1 |
| 4 | Sidebar `+ New item` | Solid dark fill | Ghost button with `#f1f5f9` hover | 2 |
| 5 | Radii | `8px` shell / `16px` cards / `14px` buttons | `16px` / `12px` / `8px` | 2 |
| 6 | Card elevation | `0 8px 24px rgba(0,0,0,.12)` | `1px solid #e5e7eb` hairline | 2 |
| 7 | Background texture | Dots on full canvas | Dots on capacity card corner at `8%` | 2 |
| 8 | Primary rail | `180px` labeled rail | `60px` icon-only rail in fixed order | 3 |
| 9 | Panel header | `…` and grid icons | `Filter` + `Sidebar Toggle` | 3 |
| 10 | Active row | Pill-inside-pill count | Flat wash, bold label, plain count | 3 |
| 11 | Project tree | Flat indented list | Semantic icons, vertical guide, rounded stems | 3 |
| 12 | Page title | `Board` | `Workspace / Board` breadcrumb | 4 |
| 13 | Sub-tabs | Text + gray pill | Icon + `2px` underline | 4 |
| 14 | Trend chips | `▲ 3` gray | `↗ +3` green (`#059669`) | 4 |
| 15 | Status counts | Chip `7` + ring `7` | Ring only (`72%` center) | 4 |
| 16 | Task rows | Title + tag | Title + due date + initials avatar | 4 |
| 17 | Capacity chart | 12-bar gray columns | Capacity card: `240h`, `62%` / `149h` stems, hatched track, dot legend | 5 |

### Concrete CSS/spacing rules

```css
:root {
  --space-1: 4px;  --space-2: 8px;  --space-3: 12px;  --space-4: 16px;
  --space-6: 24px; --space-8: 32px; --row-h: 36px;    --card-pad: 16px;
  --radius-shell: 16px; --radius-card: 12px; --radius-control: 8px;
  --border: 1px solid #e5e7eb;
  --green: #059669; --red: #dc2626; --muted: #64748b; --ink: #0f172a;
}

.dashboard { display: grid; gap: var(--space-6); padding: var(--space-6); }
.card { padding: var(--card-pad); border: var(--border); border-radius: var(--radius-card); background: #fff; }
.rail { width: 60px; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 12px 0; border-right: var(--border); }
.kpi-icon { position: absolute; top: 12px; right: 12px; width: 16px; height: 16px; }
.nav-row[aria-current="page"] { background: #f1f5f9; color: var(--ink); font-weight: 600; }
.nav-count, .kpi-value, .delta, .capacity-hero, .stem, .ring-label { font-variant-numeric: tabular-nums; }
.tab[aria-selected="true"] { color: var(--ink); font-weight: 600; border-bottom: 2px solid var(--ink); }
.delta[data-dir="up"] { color: var(--green); }
.delta[data-dir="down"] { color: var(--red); }
.capacity-fill { border-radius: 999px; overflow: hidden; background: #2563eb; }
.capacity-fill::after { content: ""; position: absolute; inset: 0; background: repeating-linear-gradient(90deg, transparent 0 8px, #fff 8px 10px); opacity: .55; }
.capacity-track { border-radius: 999px; background: repeating-linear-gradient(45deg, #f1f5f9 0 4px, #e2e8f0 4px 5px); }
```

### QA catch list

- **Typo:** sidebar item `Progess` → `Progress`; tooltip `Ammount` was cut off and truncated to `Ammou…` (fixed with the tooltip rewrite).
- **Duplicate metric:** `In progress 7` appeared as a chip and again inside the ring; the chip was removed. `62%` and `149h` had appeared on three separate widgets; kept once as callout stems on the capacity card.
- **Contrast:** ghost button text `#94a3b8` on white was `2.6:1` → `#334155` (`10.3:1`). Inactive tab text `#94a3b8` → `#64748b` (`4.8:1`). Both `#059669` and `#dc2626` on white pass `4.5:1`.
- **Alignment:** the chart card title wrapped to two lines and pushed its baseline `12px` below the KPI cards in the same row; rows now use `align-items: start` with a fixed title line-height.
- **Tabular numerals:** added to nav counts, KPI values, deltas, capacity hero, stems, ring labels, and the due-date column (`font-variant-numeric: tabular-nums`) — the before state shifted digits on every live update.
- **Accessibility:** the 4 icon-only rail tools and 2 header buttons had no accessible names; added `aria-label` + tooltip. Progress bar now exposes `aria-label="149 of 240 hours logged, 62 percent"`.
- **Color-only status:** the capacity legend used only gray dots with no labels; the dot legend now pairs each color with text.
