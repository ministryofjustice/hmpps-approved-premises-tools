#!/usr/bin/env bash
#
# Sets up a CAS workspace folder (not itself a git repository):
#  * clones repositories selected in ../repositories.csv into it
#  * symlinks .github/copilot-instructions.md and update-repos.sh into it, pointing at the copy of ap-tools
#    this script is run from, so pulling that copy picks up the latest versions
#  * installs the sync-skills Copilot skill in the workspace
#
# Usage: copilot-cas-workspace/setup.sh <workspace-dir> [--ssh] [--force]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GITHUB_ORG="ministryofjustice"
WORKSPACE_DIR=""
USE_SSH=false
FORCE=false

usage() {
  echo "Usage: $0 <workspace-dir> [options]"
  echo ""
  echo "Clones all CAS repositories into <workspace-dir> and symlinks"
  echo ".github/copilot-instructions.md and update-repos.sh into it."
  echo "Also installs the sync-skills Copilot skill in the workspace."
  echo ""
  echo "Options:"
  echo "  --ssh     Clone using SSH instead of HTTPS"
  echo "  --force   Replace existing files at those paths in the workspace with symlinks"
  echo "  --help    Show this help"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --ssh) USE_SSH=true; shift ;;
    --force) FORCE=true; shift ;;
    --help|-h) usage; exit 0 ;;
    -*) echo "Unknown option $1"; usage; exit 1 ;;
    *)
      if [ -n "$WORKSPACE_DIR" ]; then
        echo "Only one workspace directory can be given"; usage; exit 1
      fi
      WORKSPACE_DIR="$1"; shift ;;
  esac
done

if [ -z "$WORKSPACE_DIR" ]; then
  usage
  exit 1
fi

. "$SCRIPT_DIR/../bin/utils/repositories.sh"
repositories="$(repositories_where include_in_copilot_workspace true)"

mkdir -p "$WORKSPACE_DIR"
WORKSPACE_DIR="$(cd "$WORKSPACE_DIR" && pwd)"
echo "==> Workspace: $WORKSPACE_DIR"

if git -C "$WORKSPACE_DIR" rev-parse --is-inside-work-tree > /dev/null 2>&1; then
  echo "Warning: $WORKSPACE_DIR is inside a git repository. The workspace should be a plain folder."
fi

failures=()

while IFS= read -r repo || [ -n "$repo" ]; do
  [ -z "$repo" ] && continue

  target="$WORKSPACE_DIR/$repo"
  # .git is a file rather than a directory for worktrees and --separate-git-dir clones
  if [ -e "$target/.git" ]; then
    echo "  ✓ $repo (already cloned)"
    continue
  fi
  if [ -e "$target" ]; then
    echo "  ✗ $repo ($target exists but is not a git repository, skipping)"
    failures+=("$repo")
    continue
  fi

  if [ "$USE_SSH" = true ]; then
    url="git@github.com:$GITHUB_ORG/$repo.git"
  else
    url="https://github.com/$GITHUB_ORG/$repo.git"
  fi

  echo "  ↓ cloning $repo"
  if ! git clone --quiet "$url" "$target"; then
    echo "  ✗ $repo (clone failed)"
    failures+=("$repo")
  fi
done <<< "$repositories"

link_into_workspace() {
  local name="$1"
  local dest_name="${2:-$1}"
  local src="$SCRIPT_DIR/$name"
  local dest="$WORKSPACE_DIR/$dest_name"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "==> $dest_name already linked"
  elif { [ -e "$dest" ] || [ -L "$dest" ]; } && [ "$FORCE" != true ]; then
    echo "==> $dest already exists, leaving it alone (use --force to replace it with a symlink)"
  else
    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"
    echo "==> Linked $dest_name -> $src"
  fi
}

link_into_workspace copilot-instructions.md .github/copilot-instructions.md
link_into_workspace update-repos.sh

skill_dir="$WORKSPACE_DIR/.github/skills/sync-skills"
skill_file="$skill_dir/SKILL.md"
skill_source="$SCRIPT_DIR/../.github/skills/sync-skills/SKILL.md"
if [ -L "$WORKSPACE_DIR/.github" ] || [ -L "$WORKSPACE_DIR/.github/skills" ] || [ -L "$skill_dir" ] || [ -L "$skill_file" ]; then
  echo "==> $skill_file has a symlink in its path, leaving it alone"
  failures+=(".github/skills/sync-skills")
elif [ -e "$skill_dir" ] && [ ! -d "$skill_dir" ]; then
  echo "==> $skill_dir is not a directory, leaving it alone"
  failures+=(".github/skills/sync-skills")
elif [ -e "$skill_file" ] && [ ! -f "$skill_file" ]; then
  echo "==> $skill_file is not a file, leaving it alone"
  failures+=(".github/skills/sync-skills")
elif [ -f "$skill_file" ] && cmp -s "$skill_source" "$skill_file"; then
  echo "==> .github/skills/sync-skills already current"
elif [ -e "$skill_file" ] && [ "$FORCE" != true ]; then
  echo "==> $skill_file differs, leaving it alone (use --force to replace it)"
  failures+=(".github/skills/sync-skills")
else
  mkdir -p "$skill_dir"
  cp "$skill_source" "$skill_file"
  echo "==> Installed .github/skills/sync-skills"
fi

echo ""
echo "Start Copilot CLI from the workspace folder to work across all repositories:"
echo "  cd $WORKSPACE_DIR && copilot"
echo ""
echo "To use Copilot Chat in IntelliJ, use File > Open and select $WORKSPACE_DIR."
echo "See copilot-cas-workspace/README.md for details."
echo ""
echo "To stash local changes and switch every repository back to an up-to-date main:"
echo "  $WORKSPACE_DIR/update-repos.sh"

if [ ${#failures[@]} -gt 0 ]; then
  echo ""
  echo "The following repositories could not be set up: ${failures[*]}"
  exit 1
fi
