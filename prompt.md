Build a standalone, production-ready repository named `clean-ui-ux-skill` containing a single canonical Agent Skill (`clean-ui-ux`) compatible with **Claude Code**, **Codex**, **OpenCode**, **Antigravity**, and **OMP (Oh My Pi)**.

No fluff, no filler marketing copy, no unrequested scaffolding, no AI slop. Keep every file concise, concrete, and directly usable.

### 1. Repository Structure
Create this exact layout (one canonical source of truth—never duplicate skill text manually across folders):

```text
clean-ui-ux-skill/
├── README.md
├── LICENSE                          # MIT
├── .gitignore
├── install.sh                       # Symlink (default) or --copy installer for all 5 agents
├── install.ps1                      # Windows PowerShell equivalent (optional if clean & tiny)
├── scripts/
│   └── validate.sh                  # Validates YAML frontmatter, lengths, links, and shell syntax
├── skills/
│   └── clean-ui-ux/
│       ├── SKILL.md                 # Canonical skill (strictly portable frontmatter)
│       ├── agents/
│       │   └── openai.yaml          # Codex sidecar (allow_implicit_invocation: true)
│       └── references/
│           ├── 01-grid-and-rhythm.md
│           ├── 02-hierarchy-and-surfaces.md
│           ├── 03-navigation-and-icons.md
│           ├── 04-context-and-semantics.md
│           ├── 05-data-visualization.md
│           └── qa-checklist.md
├── docs/
│   ├── COMPATIBILITY.md             # Exact paths, frontmatter limits, invocation syntax per agent
│   ├── USAGE.md                     # Practical prompts for auditing, refactoring, and reviewing UI
│   └── ARCHITECTURE.md              # Single-source layout & why sidecars/symlinks are used
└── examples/
    └── tessera-dashboard-audit.md   # Reference 5-pass before/after audit example
2. Canonical SKILL.md Requirements
YAML frontmatter MUST stay strictly portable across all 5 agents:

name: clean-ui-ux (lowercase-hyphenated, matches folder name)

description: under 1024 characters (required by Codex, OpenCode, Antigravity, OMP native). Write a crisp trigger-focused description covering dashboard polish, layout alignment, visual hierarchy, navigation cleanup, semantic iconography, and data visualization refactoring.

Do NOT put harness-specific keys (allowed-tools, context, disable-model-invocation) in the shared SKILL.md—document them in docs/COMPATIBILITY.md instead.

Body of SKILL.md:

Concise, imperative 5-pass workflow (no essays):

Grid, Alignment & Rhythm: shared vertical reading axes; consistent spacing rhythm (24–32px section gaps, 12–16px internal padding, 4px/8px base unit); move KPI icons top-right; merge 3+ sibling status cards into one segmented horizontal strip with 1px vertical dividers.

Hierarchy & Surface Discipline: de-emphasize secondary/sidebar CTAs from solid dark fills to outlined/ghost buttons; harmonize nested border radii (outer >= inner >= pill); hairline borders over heavy shadows; low-opacity dot grid / diagonal hatch (<10%) only behind key visuals.

Navigation & Tree Ergonomics: icon-only slim primary rail (brand mark, workspace icon, avatar, divider, monochrome tools); replace ambiguous header icons (.../grid) with Filter + Sidebar Toggle; flat active-row wash with bold text + plain tabular-nums count (no pill-inside-pill); color-coded semantic tree icons connected by thin vertical guides and rounded branch stems.

Context, Tabs & Semantics: breadcrumb header (Workspace / View); compact leading icons + bottom active underline on sub-tabs; lightweight (i) info affordances; green/semantic directional trend deltas (↗ +3); fold duplicated status counts inside circular progress rings paired with due dates and assignee initial avatars.

Actionable Data Visualization: replace plain grayscale charts with capacity/progress cards containing timeframe metadata, one hero metric with unit, % + exact value callout stems, segmented rounded progress bar over a subtle hatched empty track, and a compact dot legend.

Link each reference file with relative paths (references/01-grid-and-rhythm.md, etc.) so progressive disclosure works cleanly across harnesses (note in docs/COMPATIBILITY.md that OMP also resolves skill://clean-ui-ux/references/...).

Include a short mandatory QA output format: Before/After table, concrete CSS/spacing rules, QA catch list (typos, duplicate metrics, contrast, alignment, missing tabular-nums).

3. Five-Agent Compatibility & install.sh
Implement install.sh with clean CLI flags:

--agent <claude|codex|opencode|antigravity|omp|all> (default: prompt-free --all or require explicit flag; document default clearly)

--scope <project|global> (default: global)

--target <path> (optional project root when --scope project)

--copy (copy folder instead of symlink)

--uninstall (remove only symlinks/managed folders pointing to this repo; never delete unrelated skills)

--dry-run (print actions without touching disk)

Use these exact verified discovery paths:

Agent	Project Path	Global Path	Invocation
Claude Code	.claude/skills/clean-ui-ux	~/.claude/skills/clean-ui-ux	/clean-ui-ux
Codex	.agents/skills/clean-ui-ux	~/.agents/skills/clean-ui-ux	/skills or $clean-ui-ux
OpenCode	.opencode/skills/clean-ui-ux	~/.config/opencode/skills/clean-ui-ux	@clean-ui-ux (also reads .claude/skills/ & .agents/skills/)
Antigravity	.agents/skills/clean-ui-ux	~/.gemini/config/skills/clean-ui-ux	auto or /skills reload (legacy .agent/skills/ noted in docs)
OMP (Oh My Pi)	.omp/skills/clean-ui-ux	~/.omp/agent/skills/clean-ui-ux	/skill:clean-ui-ux (also reads .agents/skills/, .claude/skills/, .opencode/skills/)
Important edge cases to handle in install.sh:

Deduplicate targets when installing all (e.g., Codex and Antigravity share .agents/skills/clean-ui-ux in project scope).

Never overwrite an existing non-symlink directory unless --force is passed.

Print the exact invocation command and reload hint after install.

Use set -euo pipefail, POSIX-safe quoting, and shellcheck-clean Bash.

4. Documentation Standards
README.md: short 1-paragraph overview, quick install commands for each of the 5 agents (project & global), invocation table, 5-pass summary, link to docs/.

docs/COMPATIBILITY.md: exact discovery paths, frontmatter constraints (including <=1024 char description, Codex agents/openai.yaml sidecar, OMP requireDescription: true and skill:// URI notes), precedence/collision notes, and uninstall instructions.

docs/USAGE.md: 4 copy-paste prompts (full dashboard audit, targeted sidebar/nav pass, CSS/Tailwind token refactor, PR visual review) + expected output format.

docs/ARCHITECTURE.md: brief rationale for single-source skills/clean-ui-ux/ + symlink/copy fan-out + progressive disclosure via references/.

5. Validation & Verification
Create scripts/validate.sh that checks:

skills/clean-ui-ux/SKILL.md exists and has valid YAML frontmatter with name matching clean-ui-ux and non-empty description <= 1024 chars.

Every references/*.md file referenced in SKILL.md exists.

agents/openai.yaml is valid YAML (if python3/pyyaml exists, otherwise basic check).

bash -n install.sh scripts/validate.sh passes.

--dry-run works for all 5 agents in both global and project scopes.

Run scripts/validate.sh and show the output before finishing.

Do NOT initialize unnecessary build tools, npm packages, or Docker files. Pure Markdown, YAML, and minimal shell scripts only.