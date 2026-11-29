#!/usr/bin/env bash
#
# Sets up a multi-repository CAS workspace for AI coding agents (e.g. GitHub Copilot):
#  * clones any missing repositories listed in repos.txt as siblings of ap-tools
#  * symlinks AGENTS.md into the workspace root so it stays in sync with ap-tools
#
# Usage: ap-tools workspace setup [--ssh] [--force] [--dir <workspace-dir>]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
AP_TOOLS_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE_DIR="$(cd "$AP_TOOLS_ROOT/.." && pwd)"
GITHUB_ORG="ministryofjustice"
USE_SSH=false
FORCE=false

usage() {
  echo "Usage: ap-tools workspace setup [options]"
  echo ""
  echo "Clones all CAS repositories into a single workspace directory and links AGENTS.md"
  echo "into its root so Copilot (and other agents) can work across all of them."
  echo ""
  echo "Options:"
  echo "  --dir <path>  Workspace directory (default: parent of ap-tools, $WORKSPACE_DIR)"
  echo "  --ssh         Clone using SSH instead of HTTPS"
  echo "  --force       Replace an existing AGENTS.md in the workspace with the symlink"
  echo "  --help        Show this help"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dir) WORKSPACE_DIR="$2"; shift 2 ;;
    --ssh) USE_SSH=true; shift ;;
    --force) FORCE=true; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Unknown option $1"; usage; exit 1 ;;
  esac
done

mkdir -p "$WORKSPACE_DIR"
WORKSPACE_DIR="$(cd "$WORKSPACE_DIR" && pwd)"
echo "==> Workspace: $WORKSPACE_DIR"

failures=()

while IFS= read -r repo || [ -n "$repo" ]; do
  repo="$(echo "$repo" | sed 's/#.*//' | xargs)"
  [ -z "$repo" ] && continue

  target="$WORKSPACE_DIR/$repo"
  if [ -d "$target/.git" ]; then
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

agents_src="$SCRIPT_DIR/AGENTS.md"
agents_dest="$WORKSPACE_DIR/AGENTS.md"
if [ -L "$agents_dest" ] && [ "$(readlink "$agents_dest")" = "$agents_src" ]; then
  echo "==> AGENTS.md already linked"
elif [ -e "$agents_dest" ] && [ "$FORCE" != true ]; then
  echo "==> $agents_dest already exists, leaving it alone (use --force to replace it with a symlink)"
else
  ln -sfn "$agents_src" "$agents_dest"
  echo "==> Linked $agents_dest -> $agents_src"
fi

echo ""
echo "Suggested environment variables for ap-tools (add to ~/.zshrc if not already set):"
echo "  export AP_TOOLS_DIR=$WORKSPACE_DIR/hmpps-approved-premises-tools"
echo "  export LOCAL_CAS_API_PATH=$WORKSPACE_DIR/hmpps-approved-premises-api"
echo "  export LOCAL_CAS1_UI_PATH=$WORKSPACE_DIR/hmpps-approved-premises-ui"
echo "  export LOCAL_CAS2_UI_PATH=$WORKSPACE_DIR/hmpps-community-accommodation-tier-2-ui"
echo "  export LOCAL_CAS2V2_UI_PATH=$WORKSPACE_DIR/hmpps-community-accommodation-tier-2-bail-ui"
echo "  export LOCAL_CAS3_UI_PATH=$WORKSPACE_DIR/hmpps-temporary-accommodation-ui"
echo ""
echo "Start Copilot from the workspace root to work across all repositories:"
echo "  cd $WORKSPACE_DIR && copilot"

if [ ${#failures[@]} -gt 0 ]; then
  echo ""
  echo "The following repositories could not be set up: ${failures[*]}"
  exit 1
fi
