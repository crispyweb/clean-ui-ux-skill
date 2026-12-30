# clean-ui-ux-skill

A single canonical Agent Skill for turning cluttered SaaS dashboards, admin panels, and data-heavy web UIs into clean, calm, actionable interfaces. It runs five ordered passes — grid and rhythm, hierarchy and surfaces, navigation and icons, context and semantics, actionable data visualization — and ends every audit with a Before/After table, concrete CSS/spacing rules, and a QA catch list. One source of truth in `skills/clean-ui-ux/` works with Claude Code, Codex, OpenCode, Antigravity, and OMP (Oh My Pi).

## Quick install

```bash
git clone <this-repo-url> clean-ui-ux-skill && cd clean-ui-ux-skill
./install.sh                      # all 5 agents, global scope, symlinks
./install.sh --dry-run            # preview without touching disk
```

`--agent` defaults to all five agents; `--scope` defaults to `global` (symlink mode).

| Agent | Global | Project |
| --- | --- | --- |
| Claude Code | `./install.sh --agent claude` | `./install.sh --agent claude --scope project --target /path/to/app` |
| Codex | `./install.sh --agent codex` | `./install.sh --agent codex --scope project --target /path/to/app` |
| OpenCode | `./install.sh --agent opencode` | `./install.sh --agent opencode --scope project --target /path/to/app` |
| Antigravity | `./install.sh --agent antigravity` | `./install.sh --agent antigravity --scope project --target /path/to/app` |
| OMP (Oh My Pi) | `./install.sh --agent omp` | `./install.sh --agent omp --scope project --target /path/to/app` |

Other flags: `--copy` (copy instead of symlink), `--force` (replace a path the installer does not manage), `--uninstall` (remove only symlinks/managed copies pointing at this repo), `--all`, `--dry-run`, `--help`. Windows PowerShell: `./install.ps1 -All` (same flags: `-Agent`, `-Scope`, `-Target`, `-Copy`, `-Force`, `-Uninstall`, `-DryRun`).

Installed somewhere else? Re-run `./install.sh --all` from the repo to refresh links, or `./install.sh --all --uninstall` to remove them.

## Invocation

| Agent | How to invoke |
| --- | --- |
| Claude Code | `/clean-ui-ux` |
| Codex | `/skills` then pick `clean-ui-ux`, or `$clean-ui-ux` |
| OpenCode | `@clean-ui-ux` |
| Antigravity | Automatic from the description, or `/skills reload` |
| OMP (Oh My Pi) | `/skill:clean-ui-ux` (references also resolve as `skill://clean-ui-ux/references/...`) |

## The five passes

1. **Grid, Alignment & Rhythm** — shared reading axes; `4/8px` base with `24–32px` section gaps and `12–16px` padding; KPI icons top-right; sibling status cards merged into one strip with `1px` dividers.
2. **Hierarchy & Surface Discipline** — secondary CTAs demoted to outlined/ghost; outer ≥ inner ≥ pill radii; hairline borders over shadows; `<10%` dot grid or hatch only behind key visuals.
3. **Navigation & Tree Ergonomics** — icon-only primary rail (brand, workspace, avatar, divider, tools); Filter + Sidebar Toggle instead of `…`/grid; flat active row with `tabular-nums` count; semantic tree icons with vertical guides and rounded stems.
4. **Context, Tabs & Semantics** — `Workspace / View` breadcrumbs; icon + underline sub-tabs; `(i)` info affordances; green directional deltas (`↗ +3`); counts folded into progress rings with due dates and initial avatars.
5. **Actionable Data Visualization** — capacity/progress cards with timeframe, one hero metric + unit, `%` and exact-value callout stems, segmented rounded bar over a hatched empty track, compact dot legend.

## Docs

- [docs/USAGE.md](docs/USAGE.md) — copy-paste prompts for audits, nav passes, token refactors, and PR reviews.
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — discovery paths, frontmatter limits, sidecar, precedence, uninstall.
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — why one canonical skill, symlink/copy fan-out, and progressive disclosure.
- [examples/tessera-dashboard-audit.md](examples/tessera-dashboard-audit.md) — complete 5-pass before/after audit.
- [scripts/validate.sh](scripts/validate.sh) — layout, frontmatter, link, syntax, dry-run, and sandbox install checks.

MIT licensed. See [LICENSE](LICENSE).
