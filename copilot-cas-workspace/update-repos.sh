#!/usr/bin/env bash
#
# For every git repository directly inside the workspace folder:
#  * stashes any local changes (including untracked files)
#  * switches to the default branch (usually main)
#  * fast-forwards it to the latest version from origin
#
# Run via the symlink in your workspace (./update-repos.sh), or pass the
# workspace folder explicitly: copilot-cas-workspace/update-repos.sh <workspace-dir>

set -uo pipefail

usage() {
  echo "Usage: $0 [workspace-dir]"
  echo ""
  echo "Stashes local changes in each repository in the workspace, switches to the"
  echo "default branch and pulls the latest changes. Defaults to the folder containing"
  echo "this script (i.e. the workspace, when run via its symlink)."
}

case "${1:-}" in
  --help|-h) usage; exit 0 ;;
esac

if [ $# -gt 1 ]; then
  usage
  exit 1
fi

# Deliberately not resolving symlinks: when run via the workspace symlink,
# the workspace is the folder containing the link.
WORKSPACE_DIR="${1:-$(dirname "$0")}"
if ! WORKSPACE_DIR="$(cd "$WORKSPACE_DIR" 2>/dev/null && pwd)" || [ -z "$WORKSPACE_DIR" ]; then
  echo "Workspace folder '${1:-$(dirname "$0")}' does not exist or cannot be entered"
  exit 1
fi

if [ -z "${1:-}" ] && [ -f "$WORKSPACE_DIR/setup.sh" ] && [ -f "$WORKSPACE_DIR/../repositories.csv" ]; then
  echo "This looks like the ap-tools copilot-cas-workspace folder, not a workspace."
  echo "Run the symlinked copy in your workspace, or pass the workspace folder as an argument."
  exit 1
fi

echo "==> Workspace: $WORKSPACE_DIR"

updated=()
stashed=()
failures=()

for dir in "$WORKSPACE_DIR"/*/; do
  dir="${dir%/}"
  repo="$(basename "$dir")"
  [ -e "$dir/.git" ] || continue

  echo ""
  echo "--> $repo"

  git_dir="$(git -C "$dir" rev-parse --git-dir)"
  case "$git_dir" in /*) ;; *) git_dir="$dir/$git_dir" ;; esac
  if [ -d "$git_dir/rebase-merge" ] || [ -d "$git_dir/rebase-apply" ] || [ -f "$git_dir/MERGE_HEAD" ] || [ -f "$git_dir/CHERRY_PICK_HEAD" ]; then
    echo "    ✗ rebase, merge or cherry-pick in progress, skipping"
    failures+=("$repo")
    continue
  fi

  if ! git -C "$dir" fetch --quiet --prune origin; then
    echo "    ✗ fetch failed"
    failures+=("$repo")
    continue
  fi

  default_branch="$(git -C "$dir" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
  default_branch="${default_branch:-main}"
  current_branch="$(git -C "$dir" rev-parse --abbrev-ref HEAD)"

  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    message="update-repos: $current_branch $(date '+%Y-%m-%d %H:%M:%S')"
    if git -C "$dir" stash push --quiet --include-untracked -m "$message"; then
      echo "    stashed local changes as \"$message\""
      stashed+=("$repo")
    else
      echo "    ✗ stash failed"
      failures+=("$repo")
      continue
    fi
  fi

  if [ "$current_branch" != "$default_branch" ]; then
    if ! git -C "$dir" checkout --quiet "$default_branch"; then
      echo "    ✗ could not switch from $current_branch to $default_branch"
      failures+=("$repo")
      continue
    fi
    echo "    switched from $current_branch to $default_branch"
  fi

  if git -C "$dir" merge --quiet --ff-only "origin/$default_branch" 2>/dev/null; then
    echo "    ✓ $default_branch is up to date"
    updated+=("$repo")
  else
    echo "    ✗ could not fast-forward $default_branch to origin/$default_branch (local commits?)"
    failures+=("$repo")
  fi
done

echo ""
echo "==> Updated: ${#updated[@]} repositories"
if [ ${#stashed[@]} -gt 0 ]; then
  echo "==> Stashed changes in: ${stashed[*]} (restore with 'git stash pop' on the original branch)"
fi
if [ ${#failures[@]} -gt 0 ]; then
  echo "==> Failed: ${failures[*]}"
  exit 1
fi
