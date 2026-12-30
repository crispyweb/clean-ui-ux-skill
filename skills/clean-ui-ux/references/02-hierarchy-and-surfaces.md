# 02 — Hierarchy & Surface Discipline

## Rules

- **One primary action per view.** It may keep a solid fill. Secondary CTAs, sidebar buttons (`+ New item`), and filter buttons become outlined or ghost.
- **Radius order:** outer container ≥ inner card ≥ button/pill. A `16px` shell holds `12px` cards holding `8px` buttons. Reserve `999px` for standalone circular avatars or status dots; controls nested inside cards stay at or below the inner radius.
- **Borders over shadows.** Use a `1px` hairline border (`#e5e7eb` on white, `rgba(255,255,255,.08)` on dark). If elevation is needed, cap it at `0 1px 2px rgba(0,0,0,.06)`.
- **Neutral surfaces.** Page background, sidebar, and cards differ by one neutral step each (`#f8fafc`, `#ffffff`, `#f1f5f9`). Color is reserved for state, not decoration.
- **Texture budget.** A dot grid or diagonal hatch at `<10%` opacity is allowed only behind the hero visual or a KPI card corner — never the whole page.

## Tokens

```css
:root {
  --radius-shell: 16px;
  --radius-card: 12px;
  --radius-control: 8px;
  --border: 1px solid #e5e7eb;
  --surface-page: #f8fafc;
  --surface-card: #ffffff;
  --surface-subtle: #f1f5f9;
  --shadow-hairline: 0 1px 2px rgba(0, 0, 0, .06);
}
```

## Button hierarchy

```css
.btn-primary { background: #0f172a; color: #fff; border: 1px solid #0f172a; border-radius: var(--radius-control); padding: 8px 12px; font-weight: 600; }
.btn-secondary { background: #fff; color: #0f172a; border: var(--border); border-radius: var(--radius-control); padding: 8px 12px; }
.btn-ghost { background: transparent; color: #334155; border: 0; border-radius: var(--radius-control); padding: 8px 10px; }
.btn-ghost:hover { background: var(--surface-subtle); }
```

Give the primary button a solid fill only once per view. In a sidebar, `+ New item` should be `btn-secondary` or `btn-ghost`.

## Allowed texture

```css
.hero-dots {
  background-image: radial-gradient(rgba(15, 23, 42, .08) 1px, transparent 1px);
  background-size: 16px 16px;
  /* mask so it fades: */
  -webkit-mask-image: linear-gradient(180deg, #000, transparent);
  mask-image: linear-gradient(180deg, #000, transparent);
}
.hatch {
  background-image: repeating-linear-gradient(45deg, rgba(15, 23, 42, .06) 0 1px, transparent 1px 8px);
}
```

Both stay under 10% alpha. Do not combine dots and hatch on the same surface.

## Before → After

| Before | After |
| --- | --- |
| Solid dark `+ New item` in sidebar | `btn-ghost` with hover wash; solid fill reserved for the view's primary action |
| Card `8px` radius inside `20px` shell with `6px` button | `16px` shell → `12px` card → `8px` button |
| Drop shadows on every card | `border: 1px solid #e5e7eb`, shadow removed or hairline |
| Dot pattern across the page body | Dots clipped to the hero card corner at 8% opacity |
