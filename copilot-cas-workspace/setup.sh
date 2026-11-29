#!/usr/bin/env bash
#
# Sets up a CAS workspace folder (not itself a git repository):
#  * clones any missing repositories listed in repos.txt into it
#  * symlinks AGENTS.md (also as .github/copilot-instructions.md for Copilot in
#    JetBrains IDEs) and update-repos.sh into it, pointing at the workspace's
#    own clone of ap-tools, so updating that clone picks up the latest versions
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
  echo "Clones all CAS repositories into <workspace-dir> and symlinks AGENTS.md,"
  echo ".github/copilot-instructions.md and update-repos.sh into it."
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

mkdir -p "$WORKSPACE_DIR"
WORKSPACE_DIR="$(cd "$WORKSPACE_DIR" && pwd)"
echo "==> Workspace: $WORKSPACE_DIR"

if git -C "$WORKSPACE_DIR" rev-parse --is-inside-work-tree > /dev/null 2>&1; then
  echo "Warning: $WORKSPACE_DIR is inside a git repository. The workspace should be a plain folder."
fi

failures=()

while IFS= read -r repo || [ -n "$repo" ]; do
  repo="$(echo "$repo" | sed 's/#.*//' | xargs)"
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
done < "$SCRIPT_DIR/repos.txt"

# Links always point at the workspace's own clone of ap-tools, so the workspace is
# self-contained and independent of the ap-tools copy used to run this script.
LINK_SOURCE_DIR="hmpps-approved-premises-tools/copilot-cas-workspace"

link_into_workspace() {
  local name="$1"
  local dest_name="${2:-$1}"
  local dest="$WORKSPACE_DIR/$dest_name"
  # Relative to the link's folder, so the workspace can be moved
  local up
  up="$(dirname "$dest_name" | sed -e 's#^\.$##' -e 's#[^/][^/]*#..#g')"
  local src="${up:+$up/}$LINK_SOURCE_DIR/$name"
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

if [ -d "$WORKSPACE_DIR/$LINK_SOURCE_DIR" ]; then
  link_into_workspace AGENTS.md
  # Copilot Chat in JetBrains IDEs reads .github/copilot-instructions.md rather than AGENTS.md
  link_into_workspace AGENTS.md .github/copilot-instructions.md
  link_into_workspace update-repos.sh
else
  echo "==> $WORKSPACE_DIR/$LINK_SOURCE_DIR not found, skipping links (is the workspace's ap-tools clone on a branch that includes it?)"
  failures+=("workspace links")
fi

echo ""
echo "Start Copilot CLI (or another agent) from the workspace folder to work across all repositories:"
echo "  cd $WORKSPACE_DIR && copilot"
echo ""
echo "To use Copilot Chat in IntelliJ, use File > Open and select $WORKSPACE_DIR."
echo "See copilot-cas-workspace/README.md for details."
echo ""
echo "To stash local changes and switch every repository back to an up-to-date main:"
echo "  $WORKSPACE_DIR/update-repos.sh"

if [ ${#failures[@]} -gt 0 ]; then
  echo ""
  echo "The following could not be set up: ${failures[*]}"
  exit 1
fi
