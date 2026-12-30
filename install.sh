#!/usr/bin/env bash
# Install the canonical clean-ui-ux skill into the discovery paths of
# Claude Code, Codex, OpenCode, Antigravity, and OMP (Oh My Pi).
set -euo pipefail

# Resolve the script's own location even when invoked through a symlink.
SCRIPT_PATH="${BASH_SOURCE[0]}"
while [ -L "$SCRIPT_PATH" ]; do
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd -P)"
  SCRIPT_PATH="$(readlink "$SCRIPT_PATH")"
  case "$SCRIPT_PATH" in
    /*) ;;
    *) SCRIPT_PATH="$SCRIPT_DIR/$SCRIPT_PATH" ;;
  esac
done
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd -P)"
REPO_ROOT="$SCRIPT_DIR"
SRC="$REPO_ROOT/skills/clean-ui-ux"
if [ ! -f "$SRC/SKILL.md" ]; then
  printf 'error: canonical skill not found at %s\n' "$SRC" >&2
  exit 1
fi
SRC_REAL="$(cd "$SRC" && pwd -P)"
MARKER=".clean-ui-ux-origin"
ALL_AGENTS="claude codex opencode antigravity omp"

AGENTS=()
SCOPE="global"
TARGET=""
COPY=0
UNINSTALL=0
DRY_RUN=0
FORCE=0
ALL=0

usage() {
  cat <<'EOF'
clean-ui-ux installer

Usage:
  ./install.sh [options]

Options:
  --agent <name>    claude | codex | opencode | antigravity | omp | all
                    Repeatable. Default when omitted: all five agents.
  --all             Install for all five agents (same as --agent all).
  --scope <scope>   global (default) or project.
  --target <path>   Project root for --scope project (default: current directory).
  --copy            Copy the skill folder instead of symlinking it.
  --force           Replace an existing path this installer does not manage.
  --uninstall       Remove only symlinks / managed copies that point at this repo.
  --dry-run         Print planned actions without touching disk.
  -h, --help        Show this help.

Destinations:
  agent         project                               global
  claude        <target>/.claude/skills/clean-ui-ux    ~/.claude/skills/clean-ui-ux
  codex         <target>/.agents/skills/clean-ui-ux    ~/.agents/skills/clean-ui-ux
  opencode      <target>/.opencode/skills/clean-ui-ux  ~/.config/opencode/skills/clean-ui-ux
  antigravity   <target>/.agents/skills/clean-ui-ux    ~/.gemini/config/skills/clean-ui-ux
  omp           <target>/.omp/skills/clean-ui-ux       ~/.omp/agent/skills/clean-ui-ux

Notes:
  - Project scope deduplicates codex and antigravity onto <target>/.agents/skills/clean-ui-ux.
  - Existing paths that this installer does not manage are skipped unless --force is given.
  - --uninstall never removes paths it does not manage, even with --force.
  - Write access to every destination is checked before anything is changed; if one
    is not writable (for example a skills/ directory owned by root), the installer
    exits non-zero without modifying any destination.
EOF
}

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

need_value() {
  if [ "$#" -lt 2 ] || [ -z "$2" ]; then
    die "option $1 requires a value"
  fi
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --agent)
      need_value "$@"
      AGENTS[${#AGENTS[@]}]="$2"
      shift 2
      ;;
    --all)
      ALL=1
      shift
      ;;
    --scope)
      need_value "$@"
      SCOPE="$2"
      shift 2
      ;;
    --target)
      need_value "$@"
      TARGET="$2"
      shift 2
      ;;
    --copy)
      COPY=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    *)
      die "unknown option: $1 (try --help)"
      ;;
  esac
done
if [ "$#" -gt 0 ]; then
  die "unexpected argument: $1"
fi

case "$SCOPE" in
  project|global) ;;
  *) die "--scope must be 'project' or 'global' (got '$SCOPE')" ;;
esac

# Expand "all" / default to every agent, validate names.
REQUESTED=()
if [ "${#AGENTS[@]}" -eq 0 ] || [ "$ALL" -eq 1 ]; then
  for a in $ALL_AGENTS; do REQUESTED[${#REQUESTED[@]}]="$a"; done
else
  for a in "${AGENTS[@]}"; do
    if [ "$a" = "all" ]; then
      for b in $ALL_AGENTS; do REQUESTED[${#REQUESTED[@]}]="$b"; done
    else
      case " $ALL_AGENTS " in
        *" $a "*) REQUESTED[${#REQUESTED[@]}]="$a" ;;
        *) die "unknown agent '$a' (expected: claude, codex, opencode, antigravity, omp, all)" ;;
      esac
    fi
  done
fi
AGENTS=("${REQUESTED[@]+"${REQUESTED[@]}"}")

if [ "$SCOPE" = "global" ]; then
  if [ -n "$TARGET" ]; then
    die "--target is only valid with --scope project"
  fi
  if [ -z "${HOME:-}" ]; then
    die "HOME is not set; cannot resolve global install paths"
  fi
else
  if [ -z "$TARGET" ]; then
    TARGET="$PWD"
  fi
  if [ ! -d "$TARGET" ]; then
    die "target directory does not exist: $TARGET"
  fi
  TARGET="$(cd "$TARGET" && pwd -P)"
fi

dest_for() {
  local agent="$1"
  if [ "$SCOPE" = "global" ]; then
    case "$agent" in
      claude)      printf '%s\n' "$HOME/.claude/skills/clean-ui-ux" ;;
      codex)       printf '%s\n' "$HOME/.agents/skills/clean-ui-ux" ;;
      opencode)    printf '%s\n' "$HOME/.config/opencode/skills/clean-ui-ux" ;;
      antigravity) printf '%s\n' "$HOME/.gemini/config/skills/clean-ui-ux" ;;
      omp)         printf '%s\n' "$HOME/.omp/agent/skills/clean-ui-ux" ;;
    esac
  else
    case "$agent" in
      claude)      printf '%s\n' "$TARGET/.claude/skills/clean-ui-ux" ;;
      codex)       printf '%s\n' "$TARGET/.agents/skills/clean-ui-ux" ;;
      opencode)    printf '%s\n' "$TARGET/.opencode/skills/clean-ui-ux" ;;
      antigravity) printf '%s\n' "$TARGET/.agents/skills/clean-ui-ux" ;;
      omp)         printf '%s\n' "$TARGET/.omp/skills/clean-ui-ux" ;;
    esac
  fi
}

# Deduplicate destinations; remember every agent that maps to each one.
DEST_PATHS=()
DEST_AGENTS=()
add_dest() {
  local dest="$1" agent="$2" i=0
  while [ "$i" -lt "${#DEST_PATHS[@]}" ]; do
    if [ "${DEST_PATHS[$i]}" = "$dest" ]; then
      DEST_AGENTS[$i]="${DEST_AGENTS[$i]},$agent"
      return 0
    fi
    i=$((i + 1))
  done
  DEST_PATHS[$i]="$dest"
  DEST_AGENTS[$i]="$agent"
}

for agent in "${AGENTS[@]}"; do
  add_dest "$(dest_for "$agent")" "$agent"
done

is_our_symlink() {
  local path="$1" resolved
  [ -L "$path" ] || return 1
  resolved="$(cd "$path" 2>/dev/null && pwd -P)" || return 1
  [ "$resolved" = "$SRC_REAL" ]
}

is_managed_copy() {
  local path="$1" origin
  [ -d "$path" ] && [ ! -L "$path" ] || return 1
  [ -f "$path/$MARKER" ] || return 1
  origin="$(head -n 1 "$path/$MARKER" 2>/dev/null || true)"
  [ "$origin" = "$SRC_REAL" ]
}

is_dangling_symlink() {
  [ -L "$1" ] && [ ! -e "$1" ]
}

# True when an install would leave this destination untouched (foreign path, no --force).
would_skip_install() {
  local dest="$1"
  if [ -L "$dest" ]; then
    if is_our_symlink "$dest" || is_dangling_symlink "$dest" || [ "$FORCE" -eq 1 ]; then
      return 1
    fi
    return 0
  fi
  if [ -e "$dest" ]; then
    if is_managed_copy "$dest" || [ "$FORCE" -eq 1 ]; then
      return 1
    fi
    return 0
  fi
  return 1
}

# Nearest existing ancestor of a path (the directory the installer would write into).
writable_ancestor() {
  local p="$1"
  while [ ! -e "$p" ]; do
    if [ "$p" = "/" ] || [ "$p" = "." ] || [ -z "$p" ]; then
      break
    fi
    p="$(dirname "$p")"
  done
  printf '%s\n' "$p"
}

# Check write access for every destination that would actually change, before
# touching disk. Prevents a partial install when one skills/ directory is read-only.
preflight_permissions() {
  local problems=0 dest parent anc i=0

  while [ "$i" -lt "${#DEST_PATHS[@]}" ]; do
    dest="${DEST_PATHS[$i]}"
    if [ "$UNINSTALL" -eq 1 ]; then
      if ! is_our_symlink "$dest" && ! is_managed_copy "$dest"; then
        i=$((i + 1))
        continue
      fi
    elif would_skip_install "$dest"; then
      i=$((i + 1))
      continue
    fi
    parent="$(dirname "$dest")"
    anc="$(writable_ancestor "$parent")"
    if [ ! -d "$anc" ] || [ ! -w "$anc" ]; then
      warn "cannot write to $anc (needed for $dest)"
      problems=$((problems + 1))
    fi
    i=$((i + 1))
  done

  if [ "$problems" -gt 0 ]; then
    printf 'error: %d destination(s) are not writable; nothing was changed.\n' "$problems" >&2
    printf 'hint: fix ownership or permissions on the directories above, or install with --scope project --target <dir>.\n' >&2
    exit 1
  fi
  return 0
}

remove_path() {
  local dest="$1" reason="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    say "[dry-run] would remove $dest ($reason)"
    return 0
  fi
  if [ -L "$dest" ]; then
    if ! rm -f "$dest"; then
      warn "failed to remove symlink: $dest"
      return 1
    fi
  else
    if ! rm -rf "$dest"; then
      warn "failed to remove: $dest"
      return 1
    fi
  fi
  say "removed $dest ($reason)"
  return 0
}

install_one() {
  local dest="$1" labels="$2" existed=0

  if [ -L "$dest" ]; then
    if is_our_symlink "$dest"; then
      existed=1
      remove_path "$dest" "existing symlink to this repo" || return 1
    elif is_dangling_symlink "$dest"; then
      remove_path "$dest" "dangling symlink" || return 1
    elif [ "$FORCE" -eq 1 ]; then
      remove_path "$dest" "foreign symlink (--force)" || return 1
    else
      warn "$dest is a symlink not managed by this repo; skipping (use --force to replace)"
      return 0
    fi
  elif [ -e "$dest" ]; then
    if is_managed_copy "$dest"; then
      existed=1
      remove_path "$dest" "existing managed copy" || return 1
    elif [ "$FORCE" -eq 1 ]; then
      remove_path "$dest" "existing path (--force)" || return 1
    else
      warn "$dest exists and is not managed by this repo; skipping (use --force to replace)"
      return 0
    fi
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ "$COPY" -eq 1 ]; then
      say "[dry-run] would copy $SRC_REAL -> $dest ($labels)"
    else
      say "[dry-run] would symlink $dest -> $SRC_REAL ($labels)"
    fi
    return 0
  fi

  if ! mkdir -p "$(dirname "$dest")"; then
    warn "failed to create parent directory for $dest"
    return 1
  fi

  if [ "$COPY" -eq 1 ]; then
    if ! mkdir -p "$dest" || ! cp -R "$SRC_REAL/." "$dest/" || ! printf '%s\n' "$SRC_REAL" > "$dest/$MARKER"; then
      warn "failed to copy skill to $dest; removing partial copy"
      rm -rf "$dest" 2>/dev/null || true
      return 1
    fi
    if [ "$existed" -eq 1 ]; then
      say "updated copy: $dest ($labels)"
    else
      say "copied: $dest ($labels)"
    fi
  else
    if ! ln -s "$SRC_REAL" "$dest"; then
      warn "failed to create symlink: $dest"
      return 1
    fi
    if [ "$existed" -eq 1 ]; then
      say "updated symlink: $dest -> $SRC_REAL ($labels)"
    else
      say "symlinked: $dest -> $SRC_REAL ($labels)"
    fi
  fi
  return 0
}

uninstall_one() {
  local dest="$1" labels="$2"

  if [ -L "$dest" ]; then
    if is_our_symlink "$dest"; then
      remove_path "$dest" "symlink to this repo" || return 1
    elif is_dangling_symlink "$dest"; then
      say "skip: $dest is a dangling symlink not pointing at this repo ($labels)"
    else
      say "skip: $dest is a symlink managed elsewhere ($labels)"
    fi
  elif is_managed_copy "$dest"; then
    remove_path "$dest" "managed copy of this repo" || return 1
  elif [ -e "$dest" ]; then
    say "skip: $dest exists and is not managed by this repo ($labels)"
  else
    say "not installed: $dest ($labels)"
  fi
  return 0
}

print_invocation() {
  local agent
  say ""
  say "Invoke clean-ui-ux:"
  for agent in "${AGENTS[@]}"; do
    case "$agent" in
      claude)      say "  Claude Code  /clean-ui-ux                  (start a new session if it does not appear)" ;;
      codex)       say "  Codex        /skills or \$clean-ui-ux        (restart Codex if it does not appear)" ;;
      opencode)    say "  OpenCode     auto, or @clean-ui-ux (v2)    (reload or start a new session)" ;;
      antigravity) say "  Antigravity  auto, /clean-ui-ux, or /skills reload" ;;
      omp)         say "  OMP          /skill:clean-ui-ux            (restart omp if it does not appear)" ;;
    esac
  done
  say ""
  say "If any target above was skipped, resolve it and re-run."
}

preflight_permissions

FAILED=0
i=0
while [ "$i" -lt "${#DEST_PATHS[@]}" ]; do
  dest="${DEST_PATHS[$i]}"
  labels="${DEST_AGENTS[$i]}"
  if [ "$UNINSTALL" -eq 1 ]; then
    if ! uninstall_one "$dest" "$labels"; then
      FAILED=$((FAILED + 1))
    fi
  else
    if ! install_one "$dest" "$labels"; then
      FAILED=$((FAILED + 1))
    fi
  fi
  i=$((i + 1))
done

if [ "$FAILED" -gt 0 ]; then
  printf 'error: %d target(s) failed; see warnings above.\n' "$FAILED" >&2
fi

if [ "$UNINSTALL" -eq 0 ] && [ "$FAILED" -eq 0 ]; then
  print_invocation
fi

if [ "$FAILED" -gt 0 ]; then
  exit 1
fi
