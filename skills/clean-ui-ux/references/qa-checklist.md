# QA Checklist

Run before shipping any polish pass.

## Copy and data

- [ ] Zero spelling errors in nav items, headings, labels, tooltips, and empty states.
- [ ] No truncated labels where a fuller label fits; no `…` hiding a required action.
- [ ] No duplicate metrics: each count appears once, in the place it is acted on.
- [ ] Every number has a unit, timeframe, or label that makes it unambiguous.
- [ ] Dates use one format throughout; no placeholder or lorem text left behind.

## Contrast and color

- [ ] Body text ≥ `4.5:1` against its surface; large text (≥ `24px` or `19px` bold) ≥ `3:1`.
- [ ] Icon-only controls ≥ `3:1` against their background, with visible hover and focus states.
- [ ] Focus ring is visible on every interactive element (do not remove outlines without a replacement).
- [ ] Color is reserved for brand, active state, status, trend deltas, and chart series — not decorative fills.
- [ ] Status is never encoded by color alone (dot + label, or icon + text).

## Alignment and rhythm

- [ ] Section gaps are `24–32px`; card padding is `12–16px`; no stray `14px`/`18px`/`22px` gaps.
- [ ] Card titles, KPI labels, and row labels share one left reading axis per column.
- [ ] Nested radii follow outer ≥ inner ≥ pill/button.
- [ ] All sibling cards in a row share height, padding, and border treatment.
- [ ] `1px` dividers and hairlines are crisp on both light and dark surfaces.

## Typography and numerals

- [ ] `font-variant-numeric: tabular-nums` on every count, metric, percentage, date column, and aligned table number.
- [ ] One type scale: at most three sizes per screen region; identical roles use identical sizes and weights.
- [ ] Headings and labels are not clipped by fixed heights or `overflow: hidden`.

## Components

- [ ] Primary rail order: brand mark → workspace icon → avatar → divider → tools.
- [ ] Active row: flat wash, bold text, plain count; no pill-inside-pill.
- [ ] Header controls are named actions (`Filter`, `Sidebar Toggle`), not `…`/grid only.
- [ ] Trend deltas show direction and semantics (`↗ +3`), with accessible text.
- [ ] Progress rings hold one count each; items include due date and assignee initials.
- [ ] Charts expose their values in text and carry timeframe metadata.

## Required audit output

1. **Before/After table** — Element / screen · Before · After · Pass.
2. **Concrete CSS/spacing rules** — paste-ready declarations and tokens.
3. **QA catch list** — typos, duplicate metrics, contrast failures, alignment drift, missing `tabular-nums`.
