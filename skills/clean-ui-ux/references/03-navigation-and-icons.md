# 03 — Navigation & Tree Ergonomics

## Primary rail

- When the secondary pane already shows labels, the primary rail is **icon-only**, `56–64px` wide.
- Top-to-bottom order: brand mark → primary workspace icon → user avatar → `1px` divider → monochrome tool icons.
- Only the active tool carries color or a filled background; the rest are one muted neutral (`#64748b`), `20px` icons.
- Every icon-only button needs `aria-label` and a tooltip. No icon without an accessible name.

```css
.rail { width: 60px; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 12px 0; border-right: 1px solid #e5e7eb; }
.rail-divider { width: 24px; height: 1px; margin: 8px 0; background: #e5e7eb; }
.rail-btn { width: 40px; height: 40px; display: grid; place-items: center; border-radius: 8px; color: #64748b; }
.rail-btn[aria-current="page"] { background: #f1f5f9; color: #0f172a; }
```

## Panel header controls

- Replace ambiguous `…` overflow buttons and generic grid icons with named actions: **Filter** and **Sidebar Toggle**.
- If an overflow menu is truly required, keep it last and give it an accessible name (`More actions`); never let it be the only control.
- Icon-only header buttons get `aria-label` and a matching `title`.

## Active row

- Flat neutral wash + bold text + plain right-aligned count. No pill around the count and no nested rounded boxes.

```css
.nav-row { display: flex; align-items: center; gap: 8px; height: 36px; padding: 0 12px; border-radius: 8px; color: #334155; }
.nav-row[aria-current="page"] { background: #f1f5f9; color: #0f172a; font-weight: 600; }
.nav-count { margin-left: auto; font-size: 12px; font-weight: 500; color: #64748b; font-variant-numeric: tabular-nums; }
```

## Tree

- Color-code icons by node type (project, folder, module, view) using a small semantic palette, not per-item random colors.
- Connect children with a thin vertical guide; branch rows end in a rounded stem (`border-left` + `border-bottom` + `border-bottom-left-radius`).

```css
.tree { list-style: none; margin: 0; padding: 0; }
.tree li { position: relative; }
.tree ul { position: relative; margin: 0 0 0 12px; padding-left: 16px; border-left: 1px solid #e5e7eb; }
.tree li::before { content: ""; position: absolute; left: 0; width: 12px; height: 18px; border-left: 1px solid #e5e7eb; border-bottom: 1px solid #e5e7eb; border-bottom-left-radius: 6px; }
.tree-icon[data-type="project"] { color: #2563eb; }
.tree-icon[data-type="module"]  { color: #7c3aed; }
.tree-icon[data-type="view"]    { color: #059669; }
```

## Before → After

| Before | After |
| --- | --- |
| `180px` labeled rail duplicating the secondary pane | `60px` icon rail; labels only in the secondary pane |
| `…` and grid icons in panel headers | `Filter` and `Sidebar Toggle` icon buttons with labels |
| Active row with a pill-shaped count inside a rounded row | Flat `#f1f5f9` wash, bold label, plain `tabular-nums` count |
| Tree items as an indented flat list | Semantic colored icons, vertical guide, rounded branch stems |
