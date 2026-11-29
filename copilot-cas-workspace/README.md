# Copilot CAS workspace

The CAS services are split across several repositories (the API, four CAS UIs and the SAS API and UI). This folder provides a quick way to clone them all into a single workspace folder, which is handy for day-to-day development and for AI coding agents (such as GitHub Copilot) that work best when they can see every repository at once.

* [AGENTS.md](AGENTS.md) – shared instructions for AI agents: repository map, how the UIs call the API, and conventions. Most agents (Copilot, Codex, Cursor and others) read `AGENTS.md` from the folder they are started in.
* [repos.txt](repos.txt) – the repositories that make up the workspace
* [setup.sh](setup.sh) – clones any missing repositories into the workspace folder and symlinks `AGENTS.md` and `update-repos.sh` into it
* [update-repos.sh](update-repos.sh) – stashes local changes in every repository in the workspace and switches each back to an up-to-date `main`

## Usage

```bash
./copilot-cas-workspace/setup.sh ~/dev/cas
```

This creates a plain folder (not a git repository) like:

```
~/dev/cas/
├── AGENTS.md -> <path-to-ap-tools>/copilot-cas-workspace/AGENTS.md
├── update-repos.sh -> <path-to-ap-tools>/copilot-cas-workspace/update-repos.sh
├── hmpps-approved-premises-api/
├── hmpps-approved-premises-ui/
└── ...
```

Options:

* `--ssh` – clone using SSH instead of HTTPS
* `--force` – replace existing `AGENTS.md` / `update-repos.sh` files in the workspace with symlinks

Existing clones are left untouched, so it is safe to point the script at a folder you already use. Re-run it at any time to pick up repositories newly added to `repos.txt`, or to fix the symlinks if you move ap-tools.

To work across all repositories with Copilot CLI, start it from the workspace folder:

```bash
cd ~/dev/cas && copilot
```

## Updating all repositories

```bash
~/dev/cas/update-repos.sh
```

For every git repository in the workspace this:

1. stashes any local changes, including untracked files, with a message naming the original branch
2. switches to the default branch (usually `main`)
3. fast-forwards it to `origin`

Repositories with a rebase or merge in progress, or with local commits on `main`, are skipped and reported. Restore stashed work with `git stash list` and `git stash pop` on the original branch.

## Updating the instructions and scripts

`AGENTS.md` and `update-repos.sh` are mastered in this repository. Because the workspace copies are symlinks, pulling ap-tools (`ap-tools start` does this automatically on `main` when `AP_TOOLS_DIR` is set) picks up the latest version. To suggest changes, edit the files here and raise a PR as normal.
