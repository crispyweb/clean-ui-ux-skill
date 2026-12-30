# Architecture

## One canonical skill, fanned out at install time

```text
skills/clean-ui-ux/          <- canonical source of truth (SKILL.md, references/, agents/openai.yaml)
        |
        |  install.sh (symlink by default, --copy optional)
        v
.claude/skills/  .agents/skills/  .opencode/skills/  .omp/skills/  ~/.gemini/config/skills/ ...
```

- **Why one source.** Five harnesses read the Agent Skills folder format but discover it from different roots. Keeping the text only in `skills/clean-ui-ux/` avoids five drifting copies and makes a single edit apply everywhere a symlink is used.
- **Why symlinks by default.** Updates in the repo are picked up at the next session with no reinstall. `--copy` exists for Windows setups, CI checkouts, or sandboxes where links are not preserved; copies carry a `.clean-ui-ux-origin` marker so the uninstaller can tell them apart from user-authored skills.
- **Why deduplication.** Codex and Antigravity share `.agents/skills/` in project scope. The installer keeps an ordered map of destination → agent labels, so that path is written once with both labels.
- **Why safety checks.** An existing non-symlink path or foreign symlink is never overwritten without `--force`; uninstall removes only symlinks resolving into this repo or copies with our marker. Unrelated skills are never touched. Before writing, the installer preflights every destination's nearest existing ancestor and aborts without changes if any is unwritable, so a root-owned skills folder cannot cause a half-finished install; unexpected per-target failures are collected and reported with a non-zero exit instead of stopping silently.
- **Why relative references.** `SKILL.md` links `references/*.md` with relative paths. Every harness resolves them against the skill directory, OMP additionally via `skill://clean-ui-ux/references/...`, and the validator checks both sides (every link exists, every reference file is linked).

## Progressive disclosure

`SKILL.md` stays short: frontmatter plus the five passes with their hard rules and one link per pass. Deeper detail lives in six focused references (`01`–`05` plus `qa-checklist.md`) loaded only when a pass or the final QA needs them. This keeps the always-loaded description and body small and the context cost predictable.

## Validation

`scripts/validate.sh` is the single gate:

- required files and canonical-only `skills/` layout;
- YAML frontmatter (PyYAML if present, fallback parser otherwise): `name`, description length and trigger coverage, no harness-specific keys;
- every linked reference exists and every reference is linked;
- `agents/openai.yaml` parses, `allow_implicit_invocation` is `true`, `default_prompt` mentions `$clean-ui-ux`, `short_description` is 25–64 characters;
- `bash -n` on both shell scripts, optional `shellcheck` and `pwsh` parse checks;
- `install.sh --dry-run` for all five agents in both scopes, dedupe assertion, copy and uninstall dry-runs, no disk writes;
- a sandboxed round-trip under a temporary `HOME` covering symlink install, copy install, idempotent reinstall, `--force`, foreign-directory protection, unwritable-destination preflight (no partial install), and uninstall leaving other skills intact.

## What is intentionally absent

No package manager, build step, CI config, Docker, or generated harness-specific copies. The repo is Markdown, YAML, and two small shell scripts.
