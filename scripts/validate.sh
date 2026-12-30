#!/usr/bin/env bash
# Validate the clean-ui-ux repository: layout, frontmatter, links, sidecar YAML,
# shell syntax, installer dry-runs, and a sandboxed install/uninstall round-trip.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SKILL_DIR="$ROOT/skills/clean-ui-ux"
PASS=0
FAIL=0

say() { printf '%s\n' "$*"; }
ok() { PASS=$((PASS + 1)); say "ok   $*"; }
bad() { FAIL=$((FAIL + 1)); say "FAIL $*"; }
section() { say ""; say "== $* =="; }

section "Required files"
REQUIRED="README.md LICENSE .gitignore install.sh install.ps1 scripts/validate.sh docs/COMPATIBILITY.md docs/USAGE.md docs/ARCHITECTURE.md examples/tessera-dashboard-audit.md skills/clean-ui-ux/SKILL.md skills/clean-ui-ux/agents/openai.yaml skills/clean-ui-ux/references/01-grid-and-rhythm.md skills/clean-ui-ux/references/02-hierarchy-and-surfaces.md skills/clean-ui-ux/references/03-navigation-and-icons.md skills/clean-ui-ux/references/04-context-and-semantics.md skills/clean-ui-ux/references/05-data-visualization.md skills/clean-ui-ux/references/qa-checklist.md"
for f in $REQUIRED; do
  if [ -f "$ROOT/$f" ]; then
    ok "file: $f"
  else
    bad "missing file: $f"
  fi
done
if [ -x "$ROOT/install.sh" ]; then
  ok "install.sh is executable"
else
  bad "install.sh is not executable (run: chmod +x install.sh)"
fi
skill_dirs="$(ls -1 "$ROOT/skills" 2>/dev/null | grep -v '^\.' || true)"
if [ "$skill_dirs" = "clean-ui-ux" ]; then
  ok "skills/ contains only the canonical clean-ui-ux directory"
else
  bad "skills/ must contain only clean-ui-ux (found: ${skill_dirs:-none})"
fi

section "SKILL.md frontmatter, links, and Codex sidecar"
if command -v python3 >/dev/null 2>&1; then
  PY_RC=0
  if PY_OUT="$(python3 - "$SKILL_DIR" <<'PY'
import os
import re
import sys


def main():
    skill_dir = sys.argv[1]
    fails = []

    def ok(msg):
        print("ok   " + msg)

    def fail(msg):
        print("FAIL " + msg)
        fails.append(msg)

    md_path = os.path.join(skill_dir, "SKILL.md")
    try:
        with open(md_path, encoding="utf-8") as fh:
            text = fh.read()
    except OSError as exc:
        fail("SKILL.md unreadable: %s" % exc)
        return 1

    lines = text.splitlines()
    fm = {}
    fm_ok = False
    if not lines or lines[0].strip() != "---":
        fail("SKILL.md: first line must be '---'")
    else:
        end = None
        for i in range(1, len(lines)):
            if lines[i].strip() == "---":
                end = i
                break
        if end is None:
            fail("SKILL.md: frontmatter is not terminated by '---'")
        else:
            fm_ok = True
            fm_text = "\n".join(lines[1:end])
            try:
                import yaml  # type: ignore
                loaded = yaml.safe_load(fm_text)
                if isinstance(loaded, dict):
                    fm = loaded
                    ok("SKILL.md: frontmatter parses with PyYAML")
                else:
                    fm_ok = False
                    fail("SKILL.md: frontmatter must be a YAML mapping")
            except ImportError:
                for ln in lines[1:end]:
                    m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*?)\s*$", ln)
                    if m:
                        fm[m.group(1)] = m.group(2).strip("\"'")
                ok("SKILL.md: frontmatter parsed by fallback parser (PyYAML missing)")

    if fm_ok:
        name = fm.get("name")
        if name == "clean-ui-ux":
            ok("SKILL.md: name is 'clean-ui-ux'")
        else:
            fail("SKILL.md: name must be 'clean-ui-ux' (got %r)" % (name,))

        desc = fm.get("description")
        if not isinstance(desc, str) or not desc.strip():
            fail("SKILL.md: description is missing or empty")
        else:
            n = len(desc)
            if n <= 1024:
                ok("SKILL.md: description length %d <= 1024" % n)
            else:
                fail("SKILL.md: description is %d chars (limit 1024)" % n)
            low = desc.lower()
            wanted = [
                ("dashboard", "dashboard"),
                ("alignment", "alignment"),
                ("hierarchy", "hierarchy"),
                ("navigation", "navigation"),
                ("icon", "icon"),
                ("visuali", "visualization"),
                ("refactor", "refactor"),
            ]
            missing = [label for token, label in wanted if token not in low]
            if missing:
                fail("SKILL.md: description missing trigger topics: " + ", ".join(missing))
            else:
                ok("SKILL.md: description covers dashboards, alignment, hierarchy, navigation, icons, visualization, refactor")

        forbidden = ["allowed-tools", "context", "disable-model-invocation", "disableModelInvocation"]
        present = [k for k in forbidden if k in fm]
        if present:
            fail("SKILL.md: harness-specific keys in frontmatter: " + ", ".join(present))
        else:
            ok("SKILL.md: no harness-specific frontmatter keys")

    for n in range(1, 6):
        if re.search(r"^##\s+Pass %d\b" % n, text, flags=re.M):
            ok("SKILL.md: Pass %d section present" % n)
        else:
            fail("SKILL.md: missing '## Pass %d' section" % n)

    for phrase in ["Before/After table", "Concrete CSS/spacing rules", "QA catch list", "tabular-nums"]:
        if phrase in text:
            ok("SKILL.md: mentions '%s'" % phrase)
        else:
            fail("SKILL.md: missing required content '%s'" % phrase)

    linked = sorted(set(re.findall(r"references/[A-Za-z0-9._-]+\.md", text)))
    ref_dir = os.path.join(skill_dir, "references")
    disk = sorted(f for f in os.listdir(ref_dir) if f.endswith(".md")) if os.path.isdir(ref_dir) else []
    for rel in linked:
        if os.path.isfile(os.path.join(skill_dir, rel)):
            ok("SKILL.md: link target exists: " + rel)
        else:
            fail("SKILL.md: broken reference link: " + rel)
    for f in disk:
        if ("references/" + f) not in linked:
            fail("references/%s exists but is not linked from SKILL.md" % f)
    if disk and all(("references/" + f) in linked for f in disk):
        ok("all references/*.md files are linked from SKILL.md")

    sidecar = os.path.join(skill_dir, "agents", "openai.yaml")
    if not os.path.isfile(sidecar):
        fail("missing agents/openai.yaml")
    else:
        with open(sidecar, encoding="utf-8") as fh:
            ytext = fh.read()
        try:
            import yaml  # type: ignore
            data = yaml.safe_load(ytext)
            if not isinstance(data, dict):
                fail("agents/openai.yaml: top level must be a mapping")
            else:
                ok("agents/openai.yaml: valid YAML (PyYAML)")
                policy = data.get("policy")
                if isinstance(policy, dict) and policy.get("allow_implicit_invocation") is True:
                    ok("agents/openai.yaml: policy.allow_implicit_invocation is true")
                else:
                    fail("agents/openai.yaml: policy.allow_implicit_invocation must be true")
                iface = data.get("interface")
                if not isinstance(iface, dict):
                    fail("agents/openai.yaml: interface mapping is missing")
                else:
                    prompt = iface.get("default_prompt")
                    if isinstance(prompt, str) and "$clean-ui-ux" in prompt:
                        ok("agents/openai.yaml: default_prompt mentions $clean-ui-ux")
                    else:
                        fail("agents/openai.yaml: interface.default_prompt must mention $clean-ui-ux")
                    sd = iface.get("short_description")
                    if isinstance(sd, str) and 25 <= len(sd) <= 64:
                        ok("agents/openai.yaml: short_description length %d (25-64)" % len(sd))
                    else:
                        fail("agents/openai.yaml: interface.short_description must be 25-64 chars")
        except ImportError:
            for needle in ["interface:", "policy:", "allow_implicit_invocation: true"]:
                if needle in ytext:
                    ok("agents/openai.yaml: contains '%s' (basic check)" % needle)
                else:
                    fail("agents/openai.yaml: missing '%s' (basic check)" % needle)
        except Exception as exc:  # malformed YAML
            fail("agents/openai.yaml: invalid YAML: %s" % exc)

    return 1 if fails else 0


sys.exit(main())
PY
)"; then
    PY_RC=0
  else
    PY_RC=$?
  fi

  while IFS= read -r line; do
    case "$line" in
      "ok   "*) PASS=$((PASS + 1)); say "$line" ;;
      "FAIL "*) FAIL=$((FAIL + 1)); say "$line" ;;
      "") ;;
      *) say "$line" ;;
    esac
  done <<EOF
$PY_OUT
EOF
  if [ "$PY_RC" -ne 0 ] && ! printf '%s\n' "$PY_OUT" | grep -q '^FAIL '; then
    bad "python checks exited with status $PY_RC"
  fi
else
  say "note python3 not found; running basic fallback checks"
  if [ -f "$SKILL_DIR/SKILL.md" ] && [ "$(head -n 1 "$SKILL_DIR/SKILL.md")" = "---" ]; then
    ok "SKILL.md starts with a frontmatter delimiter"
  else
    bad "SKILL.md missing frontmatter"
  fi
  fm_name="$(awk 'NR==1{next} /^---$/{exit} /^name:/{sub(/^name:[[:space:]]*/, ""); print; exit}' "$SKILL_DIR/SKILL.md")"
  if [ "$fm_name" = "clean-ui-ux" ]; then
    ok "SKILL.md name is clean-ui-ux"
  else
    bad "SKILL.md name is not clean-ui-ux (got '${fm_name}')"
  fi
  fm_desc_len="$(awk 'NR==1{next} /^---$/{exit} /^description:/{sub(/^description:[[:space:]]*/, ""); print length($0); exit}' "$SKILL_DIR/SKILL.md")"
  if [ -n "$fm_desc_len" ] && [ "$fm_desc_len" -gt 0 ] && [ "$fm_desc_len" -le 1024 ]; then
    ok "SKILL.md description length ${fm_desc_len} <= 1024"
  else
    bad "SKILL.md description missing or over 1024 chars"
  fi
  for rel in $(grep -o 'references/[A-Za-z0-9._-]*\.md' "$SKILL_DIR/SKILL.md" | sort -u); do
    if [ -f "$SKILL_DIR/$rel" ]; then
      ok "reference exists: $rel"
    else
      bad "broken reference: $rel"
    fi
  done
  if grep -q 'allow_implicit_invocation: true' "$SKILL_DIR/agents/openai.yaml" 2>/dev/null; then
    ok "agents/openai.yaml basic check"
  else
    bad "agents/openai.yaml missing allow_implicit_invocation: true"
  fi
fi

section "Shell syntax and optional linters"
for script in "$ROOT/install.sh" "$ROOT/scripts/validate.sh"; do
  rel="${script#$ROOT/}"
  if bash -n "$script" 2>/dev/null; then
    ok "bash -n $rel"
  else
    bad "bash -n failed: $rel"
  fi
done
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck "$ROOT/install.sh" "$ROOT/scripts/validate.sh"; then
    ok "shellcheck clean"
  else
    bad "shellcheck reported issues"
  fi
else
  say "note shellcheck not installed; skipped"
fi
if command -v pwsh >/dev/null 2>&1; then
  if pwsh -NoProfile -Command '$e=$null; [void][System.Management.Automation.Language.Parser]::ParseFile($args[0], [ref]$null, [ref]$e); if ($e.Count -gt 0) { exit 1 }' "$ROOT/install.ps1" >/dev/null 2>&1; then
    ok "install.ps1 parses (pwsh)"
  else
    bad "install.ps1 failed to parse (pwsh)"
  fi
else
  say "note pwsh not installed; install.ps1 parse check skipped"
fi

section "install.sh --dry-run (5 agents x global/project)"
TMP_BASE="$(mktemp -d "${TMPDIR:-/tmp}/clean-ui-ux-validate.XXXXXX")"
trap 'rm -rf "$TMP_BASE"' EXIT
TMP_HOME="$TMP_BASE/home"
TMP_PROJ="$TMP_BASE/project"
mkdir -p "$TMP_HOME" "$TMP_PROJ"

dry_run_case() {
  local agent="$1" scope="$2" expect="$3" out rc
  if [ "$scope" = "global" ]; then
    if out="$(HOME="$TMP_HOME" "$ROOT/install.sh" --agent "$agent" --scope global --dry-run 2>&1)"; then
      rc=0
    else
      rc=$?
    fi
  else
    if out="$(HOME="$TMP_HOME" "$ROOT/install.sh" --agent "$agent" --scope project --target "$TMP_PROJ" --dry-run 2>&1)"; then
      rc=0
    else
      rc=$?
    fi
  fi
  if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q -- "$expect"; then
    ok "dry-run $scope $agent -> $expect"
  else
    bad "dry-run $scope $agent failed or did not mention '$expect' (exit $rc)"
  fi
}

for agent in claude codex opencode antigravity omp; do
  case "$agent" in
    claude)      g=".claude/skills/clean-ui-ux";              p=".claude/skills/clean-ui-ux" ;;
    codex)       g=".agents/skills/clean-ui-ux";              p=".agents/skills/clean-ui-ux" ;;
    opencode)    g=".config/opencode/skills/clean-ui-ux";     p=".opencode/skills/clean-ui-ux" ;;
    antigravity) g=".gemini/config/skills/clean-ui-ux";       p=".agents/skills/clean-ui-ux" ;;
    omp)         g=".omp/agent/skills/clean-ui-ux";           p=".omp/skills/clean-ui-ux" ;;
  esac
  dry_run_case "$agent" "global" "$g"
  dry_run_case "$agent" "project" "$p"
done

if out="$(HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope project --target "$TMP_PROJ" --dry-run 2>&1)"; then
  count="$(printf '%s\n' "$out" | grep -c 'would symlink .*\.agents/skills/clean-ui-ux' || true)"
  if [ "$count" = "1" ] && printf '%s\n' "$out" | grep -q 'codex,antigravity'; then
    ok "--all project scope dedupes .agents target once (codex,antigravity)"
  else
    bad "--all project scope did not dedupe .agents target (count=$count)"
  fi
else
  bad "--all --scope project --dry-run failed"
fi

if out="$(HOME="$TMP_HOME" "$ROOT/install.sh" --agent all --scope global --copy --dry-run 2>&1)" && printf '%s\n' "$out" | grep -q 'would copy'; then
  ok "--copy --dry-run plans copies for all agents"
else
  bad "--copy --dry-run failed"
fi

if out="$(HOME="$TMP_HOME" "$ROOT/install.sh" --agent all --scope global --uninstall --dry-run 2>&1)" && printf '%s\n' "$out" | grep -q 'not installed'; then
  ok "--uninstall --dry-run reports nothing installed"
else
  bad "--uninstall --dry-run failed"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --agent nope --dry-run >/dev/null 2>&1; then
  bad "unknown agent name was accepted"
else
  ok "unknown agent name is rejected"
fi
if HOME="$TMP_HOME" "$ROOT/install.sh" --scope global --target "$TMP_PROJ" --dry-run >/dev/null 2>&1; then
  bad "--target with global scope was accepted"
else
  ok "--target with global scope is rejected"
fi

if [ -z "$(ls -A "$TMP_HOME")" ] && [ -z "$(ls -A "$TMP_PROJ")" ]; then
  ok "dry-run wrote nothing to disk"
else
  bad "dry-run modified the filesystem"
fi

section "Sandbox install / uninstall round-trip"
mkdir -p "$TMP_HOME/.claude/skills/other-skill"
printf 'keep\n' > "$TMP_HOME/.claude/skills/other-skill/SKILL.md"

if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope global >/dev/null 2>&1; then
  ok "global symlink install for all agents"
else
  bad "global symlink install failed"
fi
ALL_LINKS_OK=1
for dest in "$TMP_HOME/.claude/skills/clean-ui-ux" "$TMP_HOME/.agents/skills/clean-ui-ux" "$TMP_HOME/.config/opencode/skills/clean-ui-ux" "$TMP_HOME/.gemini/config/skills/clean-ui-ux" "$TMP_HOME/.omp/agent/skills/clean-ui-ux"; do
  if [ ! -L "$dest" ] || [ ! -f "$dest/SKILL.md" ]; then
    ALL_LINKS_OK=0
    bad "missing symlink after global install: $dest"
  fi
done
if [ "$ALL_LINKS_OK" -eq 1 ]; then
  ok "all five global symlinks resolve to a skill containing SKILL.md"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --agent claude --scope global >/dev/null 2>&1 && [ -L "$TMP_HOME/.claude/skills/clean-ui-ux" ]; then
  ok "re-installing over our own symlink is idempotent"
else
  bad "re-installing over our own symlink failed"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope project --target "$TMP_PROJ" --copy >/dev/null 2>&1; then
  if [ -f "$TMP_PROJ/.claude/skills/clean-ui-ux/SKILL.md" ] && [ -f "$TMP_PROJ/.claude/skills/clean-ui-ux/.clean-ui-ux-origin" ] && [ ! -L "$TMP_PROJ/.claude/skills/clean-ui-ux" ]; then
    ok "project copy install writes a managed copy with marker"
  else
    bad "project copy install missing files or marker"
  fi
  if [ -f "$TMP_PROJ/.agents/skills/clean-ui-ux/SKILL.md" ] && [ -f "$TMP_PROJ/.agents/skills/clean-ui-ux/references/qa-checklist.md" ]; then
    ok "shared .agents project copy exists once with references"
  else
    bad "shared .agents project copy missing or incomplete"
  fi
else
  bad "project copy install failed"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope project --target "$TMP_PROJ" --copy >/dev/null 2>&1 && [ -f "$TMP_PROJ/.claude/skills/clean-ui-ux/.clean-ui-ux-origin" ]; then
  ok "re-installing over our own managed copy is idempotent"
else
  bad "re-installing over our own managed copy failed"
fi

if [ "$(id -u)" -eq 0 ]; then
  say "note running as root; unwritable-destination preflight test skipped"
else
  RO="$TMP_BASE/roproj"
  mkdir -p "$RO/.agents"
  chmod 555 "$RO/.agents"
  if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope project --target "$RO" >/dev/null 2>&1; then
    bad "installer succeeded despite an unwritable destination"
  else
    ok "preflight rejects an unwritable destination with a non-zero exit"
  fi
  if [ ! -e "$RO/.claude" ] && [ ! -e "$RO/.opencode" ] && [ ! -e "$RO/.omp" ]; then
    ok "preflight fails before touching any other destination (no partial install)"
  else
    bad "installer partially modified destinations before failing preflight"
  fi
  chmod 755 "$RO/.agents"
fi

FOREIGN="$TMP_BASE/foreign"
mkdir -p "$FOREIGN/.agents/skills/clean-ui-ux"
printf 'keep\n' > "$FOREIGN/.agents/skills/clean-ui-ux/SKILL.md"
if HOME="$TMP_HOME" "$ROOT/install.sh" --agent codex --scope project --target "$FOREIGN" >/dev/null 2>&1 && [ -f "$FOREIGN/.agents/skills/clean-ui-ux/SKILL.md" ] && [ ! -L "$FOREIGN/.agents/skills/clean-ui-ux" ]; then
  ok "existing non-symlink directory is preserved without --force"
else
  bad "existing non-symlink directory was overwritten without --force"
fi
if HOME="$TMP_HOME" "$ROOT/install.sh" --agent codex --scope project --target "$FOREIGN" --force >/dev/null 2>&1 && [ -L "$FOREIGN/.agents/skills/clean-ui-ux" ]; then
  ok "--force replaces an unmanaged path with our symlink"
else
  bad "--force did not replace an unmanaged path"
fi
HOME="$TMP_HOME" "$ROOT/install.sh" --agent codex --scope project --target "$FOREIGN" --uninstall >/dev/null 2>&1 || true

mkdir -p "$TMP_BASE/foreign2/.agents/skills/clean-ui-ux"
printf 'keep\n' > "$TMP_BASE/foreign2/.agents/skills/clean-ui-ux/SKILL.md"
HOME="$TMP_HOME" "$ROOT/install.sh" --agent codex --scope project --target "$TMP_BASE/foreign2" --uninstall >/dev/null 2>&1 || true
if [ -f "$TMP_BASE/foreign2/.agents/skills/clean-ui-ux/SKILL.md" ]; then
  ok "--uninstall never deletes an unmanaged directory"
else
  bad "--uninstall deleted an unmanaged directory"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope project --target "$TMP_PROJ" --uninstall >/dev/null 2>&1; then
  LEFTOVER=0
  for dest in "$TMP_PROJ/.claude/skills/clean-ui-ux" "$TMP_PROJ/.agents/skills/clean-ui-ux" "$TMP_PROJ/.opencode/skills/clean-ui-ux" "$TMP_PROJ/.omp/skills/clean-ui-ux"; do
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      LEFTOVER=1
    fi
  done
  if [ "$LEFTOVER" -eq 0 ]; then
    ok "project --uninstall removed all managed copies"
  else
    bad "project --uninstall left managed copies behind"
  fi
else
  bad "project --uninstall failed"
fi

if HOME="$TMP_HOME" "$ROOT/install.sh" --all --scope global --uninstall >/dev/null 2>&1; then
  LEFTOVER=0
  for dest in "$TMP_HOME/.claude/skills/clean-ui-ux" "$TMP_HOME/.agents/skills/clean-ui-ux" "$TMP_HOME/.config/opencode/skills/clean-ui-ux" "$TMP_HOME/.gemini/config/skills/clean-ui-ux" "$TMP_HOME/.omp/agent/skills/clean-ui-ux"; do
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      LEFTOVER=1
    fi
  done
  if [ "$LEFTOVER" -eq 0 ] && [ -f "$TMP_HOME/.claude/skills/other-skill/SKILL.md" ]; then
    ok "global --uninstall removed all managed symlinks and left other-skill untouched"
  else
    bad "global --uninstall left managed paths behind or touched other-skill"
  fi
else
  bad "global --uninstall failed"
fi

say ""
say "== summary: $PASS passed, $FAIL failed =="
if [ "$FAIL" -ne 0 ]; then
  exit 1
fi
