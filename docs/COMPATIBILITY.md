# Compatibility

One canonical skill in `skills/clean-ui-ux/` is installed by `install.sh` (or `install.ps1`) into each harness's discovery path. The skill text is never duplicated by hand.

## Discovery paths

| Agent | Project path | Global path | Invocation |
| --- | --- | --- | --- |
| Claude Code | `.claude/skills/clean-ui-ux` | `~/.claude/skills/clean-ui-ux` | `/clean-ui-ux` |
| Codex | `.agents/skills/clean-ui-ux` | `~/.agents/skills/clean-ui-ux` | `/skills`, or `$clean-ui-ux` |
| OpenCode | `.opencode/skills/clean-ui-ux` | `~/.config/opencode/skills/clean-ui-ux` | `@clean-ui-ux` |
| Antigravity | `.agents/skills/clean-ui-ux` | `~/.gemini/config/skills/clean-ui-ux` | automatic, or `/skills reload` |
| OMP (Oh My Pi) | `.omp/skills/clean-ui-ux` | `~/.omp/agent/skills/clean-ui-ux` | `/skill:clean-ui-ux` |

Installer details:

- Default scope is `global`; default agents are all five; default mode is symlink to `skills/clean-ui-ux/` in this repo.
- Project scope deduplicates Codex and Antigravity onto `<target>/.agents/skills/clean-ui-ux`.
- `--copy` copies the folder and writes a `.clean-ui-ux-origin` marker so the copy can later be identified as managed.
- Harness fallbacks: OpenCode also reads `.claude/skills/` and `.agents/skills/`; OMP also reads project `.agents/skills/`, `.claude/skills/`, and `.opencode/skills/` (OMP native `.omp/skills` and `~/.omp/agent/skills` outrank those). Antigravity's legacy `.agent/skills/` (singular) is not installed by default; use `--target`-relative manual linking only if you run an older build.

## Frontmatter constraints

The canonical `SKILL.md` frontmatter contains only:

```yaml
name: clean-ui-ux
description: ...   # <= 1024 characters
```

- `name` is lowercase-hyphenated and matches the folder name, as required by Claude Code, Codex, OpenCode, Antigravity, and OMP.
- `description` is kept at or below **1024 characters** (the tightest native limit across the five, enforced by Codex, OpenCode, Antigravity, and OMP native discovery) and carries trigger phrases for dashboards, layout alignment, visual hierarchy, navigation, iconography, and data visualization.
- OMP's native `.omp` provider and `omp-plugins` scan with `requireDescription: true`, so `description` must be non-empty; the body and `references/` are still discovered from `.omp/skills` and `~/.omp/agent/skills`.
- Body links use relative paths (`references/01-grid-and-rhythm.md`, …). OMP also resolves the same files through `skill://clean-ui-ux/references/01-grid-and-rhythm.md` (for example via the `read` tool or `omp read`).

### Harness-specific keys deliberately kept out of `SKILL.md`

Do **not** add these to the canonical `SKILL.md`; they are not portable and some harnesses reject unknown/malformed frontmatter. If you need them, keep them in a harness-local copy or the Codex sidecar:

| Key | Harness | Effect |
| --- | --- | --- |
| `allowed-tools` | Claude Code | Restricts tools while the skill is active. |
| `context: fork` | Claude Code | Runs the skill in a forked subagent context. |
| `disable-model-invocation: true` | Claude Code (OMP reads it as `disableModelInvocation`) | Removes automatic invocation; user-only. |
| `hide: true`, `enabled: false`, `globs`, `alwaysApply` | OMP | OMP metadata for visibility/filtering; not automatic invocation controls. |

### Codex sidecar: `agents/openai.yaml`

`skills/clean-ui-ux/agents/openai.yaml` is Codex-only UI and policy metadata:

```yaml
interface:
  display_name: "Clean UI/UX"
  short_description: "Audit and polish dashboard UI in 5 passes"   # 25-64 chars
  brand_color: "#2563EB"
  default_prompt: "Use $clean-ui-ux to ..."                         # must mention $clean-ui-ux

policy:
  allow_implicit_invocation: true                                   # Codex may auto-select the skill
```

String values are quoted and keys unquoted. Codex reads `policy.allow_implicit_invocation` (default `true`); set it to `false` there if you want explicit-only invocation, rather than putting `disable-model-invocation` in `SKILL.md`.

## Precedence and collisions

- **Same skill via several roots.** Installing `--all` in project scope writes `.agents/skills/clean-ui-ux` once, because Codex and Antigravity share it. OpenCode and OMP can still see that copy through their fallback providers; identical copies are deduplicated (OMP collapses identical bodies, and both harnesses keep one canonical entry for a given name). Avoid installing the same scope twice through different flags into fallback dirs.
- **Project vs global.** Precedence rules differ between harnesses (and OMP ranks providers: native `.omp` > Claude > agents/Codex > OpenCode). If you need one deterministic version, install only one scope or uninstall the other.
- **Name collisions with other skills.** OMP namespaces differing same-named skills (`<namespace>/clean-ui-ux`) rather than dropping them; Codex can list both in the picker. Rename the folder and `name:` only if you fork this skill under a new name.
- **Updates.** With symlink installs, edits in this repo take effect on the next session. With `--copy`, re-run the installer (it replaces its own managed copy) after pulling changes.

## Uninstall

```bash
./install.sh --all --uninstall                       # global
./install.sh --all --scope project --target /app --uninstall
./install.sh --all --uninstall --dry-run             # preview
```

`./install.ps1 -All -Uninstall` mirrors this on Windows.

The uninstaller removes only:

- symlinks whose resolved target is this repo's `skills/clean-ui-ux/`;
- directories carrying `.clean-ui-ux-origin` with this repo's source path.

It skips (and reports) foreign symlinks, unmanaged directories, and unrelated skills, even with `--force`. It does not prune empty parent directories such as `~/.agents/skills/`; remove those by hand if nothing else uses them.
