#!/usr/bin/env sh
set -eu

SKILL_NAME="design-patterns"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills/$SKILL_NAME"

SCOPE="global"
PROJECT_DIR=""
TARGET="agents"
USE_SYMLINK=0
UNINSTALL=0
DRY_RUN=0

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Install or uninstall the "$SKILL_NAME" Agent Skill for AI coding agents.

Options:
  --global                Install in user home directory (default)
  --project <dir>         Install into a specific project workspace directory
  --target <agent>        Target agent directory:
                            agents (default: .agents/skills — universal standard)
                            claude, cursor, codex, gemini, copilot, windsurf, all
  --symlink               Create a symlink instead of copying files
  --uninstall             Remove the installed skill from target location(s)
  --dry-run               Print actions without modifying the filesystem
  -h, --help              Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --global)
      SCOPE="global"
      shift
      ;;
    --project)
      SCOPE="project"
      if [ $# -lt 2 ]; then
        echo "Error: --project requires a directory path" >&2
        exit 1
      fi
      PROJECT_DIR="$2"
      shift 2
      ;;
    --target)
      if [ $# -lt 2 ]; then
        echo "Error: --target requires an agent name" >&2
        exit 1
      fi
      TARGET="$2"
      shift 2
      ;;
    --symlink)
      USE_SYMLINK=1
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
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [ "$UNINSTALL" -eq 0 ] && [ ! -f "$SOURCE_DIR/SKILL.md" ]; then
  echo "Error: Skill source not found at $SOURCE_DIR/SKILL.md" >&2
  exit 1
fi

if [ "$SCOPE" = "project" ] && [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: Project directory does not exist: $PROJECT_DIR" >&2
  exit 1
fi

SEEN_PATHS="|"

already_seen() {
  case "$SEEN_PATHS" in
    *"|$1|"*) return 0 ;;
    *) SEEN_PATHS="${SEEN_PATHS}$1|"; return 1 ;;
  esac
}

apply_to() {
  dest_base="$1"
  dest="$dest_base/$SKILL_NAME"

  if already_seen "$dest"; then
    return 0
  fi

  if [ "$UNINSTALL" -eq 1 ]; then
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] Would remove $dest"
      else
        rm -rf "$dest"
        echo "Removed  $dest"
      fi
    else
      echo "Skipped  $dest (not installed)"
    fi
    return 0
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ "$USE_SYMLINK" -eq 1 ]; then
      echo "[dry-run] Would link   $dest -> $SOURCE_DIR"
    else
      echo "[dry-run] Would copy   $dest"
    fi
    return 0
  fi

  mkdir -p "$dest_base"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    rm -rf "$dest"
  fi
  if [ "$USE_SYMLINK" -eq 1 ]; then
    ln -s "$SOURCE_DIR" "$dest"
    echo "Linked   $dest -> $SOURCE_DIR"
  else
    cp -R "$SOURCE_DIR" "$dest"
    echo "Copied   $dest"
  fi
}

resolve_targets() {
  if [ "$TARGET" = "all" ]; then
    echo "agents claude cursor codex gemini copilot windsurf"
  else
    echo "$TARGET"
  fi
}

for t in $(resolve_targets); do
  if [ "$SCOPE" = "global" ]; then
    case "$t" in
      agents)   apply_to "$HOME/.agents/skills" ;;
      claude)   apply_to "$HOME/.claude/skills" ;;
      cursor)   apply_to "$HOME/.cursor/skills" ;;
      codex)    apply_to "$HOME/.codex/skills" ;;
      gemini)   apply_to "$HOME/.gemini/skills" ;;
      copilot)  apply_to "$HOME/.copilot/skills" ;;
      windsurf) apply_to "$HOME/.codeium/windsurf/skills" ;;
      *)
        echo "Error: Unknown target '$t'" >&2
        exit 1
        ;;
    esac
  else
    case "$t" in
      agents)   apply_to "$PROJECT_DIR/.agents/skills" ;;
      claude)   apply_to "$PROJECT_DIR/.claude/skills" ;;
      cursor)   apply_to "$PROJECT_DIR/.cursor/skills" ;;
      codex)    apply_to "$PROJECT_DIR/.agents/skills" ;;
      gemini)   apply_to "$PROJECT_DIR/.gemini/skills" ;;
      copilot)  apply_to "$PROJECT_DIR/.github/skills" ;;
      windsurf) apply_to "$PROJECT_DIR/.windsurf/skills" ;;
      *)
        echo "Error: Unknown target '$t'" >&2
        exit 1
        ;;
    esac
  fi
done

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run complete."
elif [ "$UNINSTALL" -eq 1 ]; then
  echo "Done! Skill '$SKILL_NAME' uninstalled."
else
  echo "Done! Skill '$SKILL_NAME' installed."
fi
