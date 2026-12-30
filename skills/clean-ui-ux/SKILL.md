---
name: clean-ui-ux
description: Audit and polish SaaS dashboards, admin panels, and data-heavy web UIs through a strict 5-pass workflow. Use when asked to clean up, polish, or refactor an interface; fix layout alignment, spacing rhythm, or visual hierarchy; simplify navigation, side rails, tabs, or trees; replace ambiguous icons or semantic signals; or turn plain charts into actionable data visualization.
---

# Clean UI/UX

Run these five passes in order on a dashboard, workspace shell, or data-heavy web UI. Make surgical changes: keep the stack, component APIs, routing, and copy unless a fix requires otherwise.

## Pass 1 — Grid, Alignment & Rhythm

- Snap every column, sidebar group, header, and card title to shared vertical reading axes.
- Use one spacing rhythm: `4px`/`8px` base unit, `24–32px` section gaps, `12–16px` internal padding.
- Left-align KPI text on one axis and move KPI icons to the top-right corner.
- Merge 3+ sibling status cards into one segmented horizontal strip with `1px` vertical dividers.
- Details: [references/01-grid-and-rhythm.md](references/01-grid-and-rhythm.md)

## Pass 2 — Hierarchy & Surface Discipline

- De-emphasize secondary and sidebar CTAs: solid dark fills → outlined or ghost buttons.
- Harmonize nested border radii: outer ≥ inner ≥ pill/button.
- Prefer `1px` hairline borders and flat neutral surfaces over heavy shadows.
- Use a low-opacity dot grid or diagonal hatch (`<10%`) only behind key visuals.
- Details: [references/02-hierarchy-and-surfaces.md](references/02-hierarchy-and-surfaces.md)

## Pass 3 — Navigation & Tree Ergonomics

- Slim the primary rail to icon-only: brand mark, workspace icon, avatar, divider, monochrome tools. Keep text labels in the secondary pane.
- Replace ambiguous header icons (`…`, grid) with Filter + Sidebar Toggle.
- Style the active row as a flat wash with bold text and a plain `tabular-nums` count — no pill-inside-pill.
- In trees, pair color-coded semantic icons with thin vertical guides and rounded branch stems.
- Details: [references/03-navigation-and-icons.md](references/03-navigation-and-icons.md)

## Pass 4 — Context, Tabs & Semantics

- Replace single-word headers with breadcrumbs (`Workspace / View`): muted parent, bold active segment.
- Give sub-tabs compact leading icons and a bottom active underline.
- Add lightweight `(i)` info affordances beside metric titles that need a definition.
- Show trend deltas as green/semantic directional signals (`↗ +3`), not monochrome chips.
- Fold duplicated status counts inside circular progress rings; pair items with due dates and assignee initial avatars.
- Details: [references/04-context-and-semantics.md](references/04-context-and-semantics.md)

## Pass 5 — Actionable Data Visualization

- Replace plain grayscale charts with capacity/progress cards that state their timeframe.
- Lead with one hero metric and unit; mark % and exact values with thin callout stems.
- Use a segmented rounded progress bar over a subtle hatched empty track, plus a compact dot legend.
- Details: [references/05-data-visualization.md](references/05-data-visualization.md)

## Mandatory QA output

End every audit with these three sections, in this order:

1. **Before/After table** — one row per finding: element/screen, before, after, pass.
2. **Concrete CSS/spacing rules** — the actual tokens and declarations to apply (for example `gap: 24px`, `border-radius: 12px`, `font-variant-numeric: tabular-nums`).
3. **QA catch list** — typos, duplicate metrics, contrast failures, misalignment, missing `tabular-nums`.

Run [references/qa-checklist.md](references/qa-checklist.md) before shipping.
