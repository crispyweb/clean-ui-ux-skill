# clean-ui-ux

[![License: MIT](https://img.shields.io/badge/license-MIT-2563EB?style=flat-square)](LICENSE)
[![Agent Skills format](https://img.shields.io/badge/format-Agent%20Skills%20SKILL.md-0f172a?style=flat-square)](https://agentskills.io)
[![Agents: Claude Code, Codex, OpenCode, Antigravity, OMP](https://img.shields.io/badge/agents-Claude%20Code%20%7C%20Codex%20%7C%20OpenCode%20%7C%20Antigravity%20%7C%20OMP-059669?style=flat-square)](docs/COMPATIBILITY.md)
[![Installer: install.sh](https://img.shields.io/badge/installer-install.sh-334155?style=flat-square&logo=gnubash&logoColor=white)](#install)

Turn cluttered SaaS dashboards, admin panels, and data-heavy web UIs into clean, calm, actionable interfaces. `clean-ui-ux` is one Agent Skill that runs five ordered passes over your UI and ends every audit with a Before/After table, paste-ready CSS rules, and a QA catch list. A single folder in `skills/clean-ui-ux/` installs into Claude Code, Codex, OpenCode, Antigravity, and OMP (Oh My Pi).

## Table of contents

- [What it does](#what-it-does)
- [Install](#install)
- [Invocation](#invocation)
- [The five passes](#the-five-passes)
- [Use it in a prompt](#use-it-in-a-prompt)
- [What’s inside](#whats-inside)
- [Compatibility](#compatibility)
- [Contributing](#contributing)
- [License](#license)

## What it does

You point the skill at a dashboard file, route, or screenshot. The agent walks through the five passes in order, keeping your stack and component APIs as they are. Each finding gets an exact CSS or Tailwind change, and the run closes with the same three sections every time.

| Output section | What it contains |
| --- | --- |
| Before/After table | One row per finding: `Element / screen`, `Before`, `After`, `Pass` |
| Concrete CSS/spacing rules | Paste-ready declarations and tokens, such as `gap: 24px` and `font-variant-numeric: tabular-nums` |
| QA catch list | Typos, duplicate metrics, contrast failures, alignment drift, and missing `tabular-nums` |

```mermaid
flowchart LR
  A[Your dashboard, file, or screenshot] --> P1[1 Grid and rhythm]
  P1 --> P2[2 Hierarchy and surfaces]
  P2 --> P3[3 Navigation and icons]
  P3 --> P4[4 Context and semantics]
  P4 --> P5[5 Actionable data visualization]
  P5 --> O[Before/After table · CSS rules · QA catch list]
```

The [Tessera dashboard audit](examples/tessera-dashboard-audit.md) is a complete worked example. Here is a three-row excerpt from its final table:

| Element / screen | Before | After | Pass |
| --- | --- | --- | --- |
| Primary rail | `180px` labeled rail | `60px` icon-only rail in fixed order | 3 |
| Active row | Pill-inside-pill count | Flat wash, bold label, plain `tabular-nums` count | 3 |
| Capacity chart | 12-bar gray columns, no timeframe | Capacity card with `240h` hero, `149h` and `62%` callout stems, hatched track, dot legend | 5 |

## Install

Clone the repo and run the installer. It defaults to all five agents, global scope, and symlinks back to `skills/clean-ui-ux/`:

```bash
git clone https://github.com/crispyweb/clean-ui-ux-skill.git
cd clean-ui-ux-skill
./install.sh            # all five agents, global scope, symlinks
./install.sh --dry-run  # print the plan without touching disk
```

Before it writes anything, the installer checks that each destination it plans to change is writable. If a skills folder is read-only (for example, owned by `root`), the installer exits non-zero and leaves every destination untouched, so you never get a half-finished install.

Add `--scope project --target ./your_app` to any command below to install into one project instead of globally. Project scope deduplicates Codex and Antigravity onto `./your_app/.agents/skills/clean-ui-ux`.

| Agent | Global install |
| --- | --- |
| Claude Code | `./install.sh --agent claude` |
| Codex | `./install.sh --agent codex` |
| OpenCode | `./install.sh --agent opencode` |
| Antigravity | `./install.sh --agent antigravity` |
| OMP (Oh My Pi) | `./install.sh --agent omp` |

### Install options

| Flag | Effect |
| --- | --- |
| `--agent` | Install for `claude`, `codex`, `opencode`, `antigravity`, `omp`, or `all`. Repeatable. Defaults to all five |
| `--all` | Same as `--agent all` |
| `--scope` | `global` installs into your home directory; `project` installs under `--target`. Defaults to `global` |
| `--target` | Project root for `--scope project`. Defaults to the current directory; invalid with global scope |
| `--copy` | Copy the folder instead of symlinking it. Safe on Windows and in CI checkouts |
| `--force` | Replace a path the installer does not manage. Unmanaged paths are skipped without it |
| `--uninstall` | Remove only symlinks and marked copies that point at this repo |
| `--dry-run` | Print the planned actions without writing |
| `--help` | Show usage |

### Windows (PowerShell)

`install.ps1` mirrors the same behaviour and flags:

```powershell
./install.ps1 -All
./install.ps1 -Agent claude,codex -Scope project -Target ./your_app
./install.ps1 -All -Copy
```

It accepts `-Agent`, `-All`, `-Scope`, `-Target`, `-Copy`, `-Force`, `-Uninstall`, `-DryRun`, and `-Help`.

### Install with the skills CLI

The repo follows the `skills/<name>/SKILL.md` layout that the open-source [skills CLI](https://skills.sh) scans, so you can hand it to whichever agents that CLI supports:

```bash
npx skills add crispyweb/clean-ui-ux-skill --skill clean-ui-ux
npx skills add crispyweb/clean-ui-ux-skill --skill clean-ui-ux -g  # global
```

`./install.sh` adds the shared `.agents` target, the write-access preflight, and the guarded uninstaller on top.

### Uninstall

```bash
./install.sh --all --uninstall                       # global
./install.sh --all --uninstall --dry-run             # preview
./install.sh --all --scope project --target ./your_app --uninstall
```

The uninstaller removes only symlinks that resolve into this repo and copies carrying the `.clean-ui-ux-origin` marker. It reports and skips everything else, even with `--force`.

## Invocation

| Agent | How to invoke |
| --- | --- |
| Claude Code | `/clean-ui-ux` |
| Codex | `/skills` then pick `clean-ui-ux`, or `$clean-ui-ux` |
| OpenCode | Automatic from the description; `@clean-ui-ux` on v2+ (v1 loads the skill through its `skill` tool) |
| Antigravity | Automatic from the description, `/clean-ui-ux`, or `/skills reload` |
| OMP (Oh My Pi) | `/skill:clean-ui-ux` (references also resolve as `skill://clean-ui-ux/references/qa-checklist.md`) |

Start a new session if the skill does not show up right away. OpenCode can take a few seconds after server start before it lists skills.

## The five passes

1. **Grid, alignment, and rhythm**: shared reading axes, a `4/8px` base with `24–32px` section gaps and `12–16px` padding, KPI icons pinned top-right, sibling status cards merged into one strip with `1px` dividers
2. **Hierarchy and surface discipline**: secondary calls to action demoted to outlined or ghost, outer ≥ inner ≥ pill radii, hairline borders over shadows, `<10%` dot grid or hatch only behind key visuals
3. **Navigation and tree ergonomics**: icon-only primary rail (brand, workspace, avatar, divider, tools), Filter and Sidebar Toggle instead of `…` or grid icons, flat active row with a `tabular-nums` count, semantic tree icons with vertical guides and rounded stems
4. **Context, tabs, and semantics**: `Workspace / View` breadcrumbs, icon plus underline sub-tabs, `(i)` info affordances, green directional deltas (`↗ +3`), counts folded into progress rings with due dates and initial avatars
5. **Actionable data visualization**: capacity cards with a timeframe, one hero metric with its unit, `%` and exact-value callout stems, a segmented rounded bar over a hatched empty track, and a compact dot legend

Each pass links to a focused reference file under [`skills/clean-ui-ux/references/`](skills/clean-ui-ux/references/) that the agent loads only when it runs that pass.

## Use it in a prompt

```text
Use clean-ui-ux to audit src/pages/dashboard.tsx end to end.
Run all five passes in order and keep the stack and component APIs as they are.
For each finding give the exact CSS or Tailwind change, then finish with the
mandatory Before/After table, concrete CSS/spacing rules, and QA catch list.
```

More prompts for single-pass reviews, token refactors, and pull-request checks live in [docs/USAGE.md](docs/USAGE.md).

## What’s inside

```text
skills/clean-ui-ux/
├── SKILL.md                     # five passes, hard rules, required output
├── agents/
│   └── openai.yaml              # Codex sidecar: display name, prompt, policy
└── references/
    ├── 01-grid-and-rhythm.md
    ├── 02-hierarchy-and-surfaces.md
    ├── 03-navigation-and-icons.md
    ├── 04-context-and-semantics.md
    ├── 05-data-visualization.md
    └── qa-checklist.md
```

| Path | Purpose |
| --- | --- |
| [`skills/clean-ui-ux/`](skills/clean-ui-ux/) | Canonical skill. Frontmatter holds only `name` and `description` so every harness reads it |
| [`install.sh`](install.sh) / [`install.ps1`](install.ps1) | Install, update, and uninstall the skill for all five agents |
| [`scripts/validate.sh`](scripts/validate.sh) | Repo checks: layout, frontmatter, links, sidecar, shell syntax, dry-runs, sandbox round-trip |
| [`docs/COMPATIBILITY.md`](docs/COMPATIBILITY.md) | Discovery paths per agent, frontmatter limits, precedence, uninstall rules |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Why one canonical skill, symlink versus copy, and progressive disclosure |
| [`examples/tessera-dashboard-audit.md`](examples/tessera-dashboard-audit.md) | Full 5-pass audit with Before/After table, CSS, and QA catch list |

## Compatibility

| Agent | Project path | Global path |
| --- | --- | --- |
| Claude Code | `.claude/skills/clean-ui-ux` | `~/.claude/skills/clean-ui-ux` |
| Codex | `.agents/skills/clean-ui-ux` | `~/.agents/skills/clean-ui-ux` |
| OpenCode | `.opencode/skills/clean-ui-ux` | `~/.config/opencode/skills/clean-ui-ux` |
| Antigravity | `.agents/skills/clean-ui-ux` | `~/.gemini/config/skills/clean-ui-ux` |
| OMP (Oh My Pi) | `.omp/skills/clean-ui-ux` | `~/.omp/agent/skills/clean-ui-ux` |

The canonical `SKILL.md` keeps `description` under 1024 characters, which is the tightest limit across the five harnesses. Harness-specific keys stay out of `SKILL.md`; Codex-only metadata lives in `agents/openai.yaml`.

<details>
<summary>Symlinks, precedence, and duplicate visibility</summary>

- **Updates:** symlink installs pick up repo edits on the next session. Re-run the installer after pulling changes when you used `--copy`.
- **Precedence:** Claude Code ranks personal above project; OpenCode and OMP rank project above global. Install one scope if you need a deterministic version.
- **Fallback roots:** OpenCode also reads `.claude/skills` and `.agents/skills`; OMP also reads project `.claude/skills`, `.agents/skills`, and `.opencode/skills`. Harnesses deduplicate identical skills, so the skill lists once.
- **OpenCode symlinks:** some v2 releases and Windows builds skip skill directories behind symlinks. Re-run with `--copy` if the skill does not appear.

See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for the full precedence table and per-harness notes.

</details>

## Contributing

Issues and pull requests are welcome at [github.com/crispyweb/clean-ui-ux-skill](https://github.com/crispyweb/clean-ui-ux-skill/issues). Before you open a PR, run the validator:

```bash
./scripts/validate.sh
```

It checks the repo layout, `SKILL.md` frontmatter and reference links, `agents/openai.yaml`, `bash -n` on both shell scripts, dry-runs for all five agents in both scopes, and a sandboxed install/uninstall round-trip. The `shellcheck` and `pwsh` checks run when those tools are installed and are skipped otherwise. If you change `install.sh`, mirror the change in `install.ps1`.

## License

MIT licensed. See [LICENSE](LICENSE).
