# Usage

Paste a prompt, attach the relevant screen or file paths, and let the skill run its five passes in order. Replace the bracketed placeholders.

## 1. Full dashboard audit

```text
Use clean-ui-ux to audit [path/to/dashboard or attached screenshot] end to end.

Run all five passes in order: grid and rhythm, hierarchy and surfaces, navigation and icons, context and semantics, and actionable data visualization. Keep the stack and component APIs as they are. For each finding give the exact CSS or Tailwind change, then finish with the mandatory Before/After table, concrete CSS/spacing rules, and QA catch list.
```

## 2. Targeted sidebar / navigation pass

```text
Use clean-ui-ux, Pass 3 only, on the sidebar and header in [files or screenshot].

Collapse the labeled primary rail to an icon-only rail ordered brand mark -> workspace icon -> avatar -> divider -> monochrome tools. Replace the overflow (...) and grid icons in the panel header with Filter and Sidebar Toggle. Restyle the active row as a flat wash with bold text and a plain tabular-nums count (no pill-inside-pill). Give the project tree color-coded semantic icons, a 1px vertical guide, and rounded branch stems. Report each change in the Before/After table and list any contrast or accessible-name problems in the QA catch list.
```

## 3. CSS / Tailwind token refactor

```text
Use clean-ui-ux to replace ad-hoc spacing, radii, and shadows in [files] with tokens.

Create the 4px/8px spacing scale (24-32px section gaps, 12-16px card padding), nested radii (outer >= inner >= pill/button), and hairline borders from references/02-hierarchy-and-surfaces.md. Rewrite the components to use the tokens, keep visual output identical where it already complies, and list before/after token mappings plus the concrete CSS rules.
```

## 4. PR visual review

```text
Use clean-ui-ux's references/qa-checklist.md to review this pull request's UI diff: [diff or PR link].

Focus on visual regressions only: alignment drift, mixed spacing rhythm, broken radius nesting, improved/degraded contrast, missing tabular-nums on counts and metrics, duplicate status counts, ambiguous icons, and charts without timeframe or value labels. Report findings as a Before/After table; do not request changes that are purely stylistic preference.
```

## Expected output format

Every run ends with these three sections in order:

1. **Before/After table** — `Element / screen | Before | After | Pass`.
2. **Concrete CSS/spacing rules** — paste-ready declarations or tokens, for example `gap: 24px`, `border-radius: 12px`, `font-variant-numeric: tabular-nums`.
3. **QA catch list** — typos, duplicate metrics, contrast failures, misalignment, missing `tabular-nums`.

See [examples/tessera-dashboard-audit.md](../examples/tessera-dashboard-audit.md) for a complete worked example.
