# Workspace setup

The CAS services are split across several repositories (the API, four CAS UIs and the SAS API and UI). This folder provides a quick way to clone them all into a single workspace folder, which is handy for day-to-day development and for AI coding agents (such as GitHub Copilot) that work best when they can see every repository at once.

* [AGENTS.md](AGENTS.md) – shared instructions for AI agents: repository map, how the UIs call the API, and conventions. Most agents (Copilot, Codex, Cursor and others) read `AGENTS.md` from the folder they are started in.
* [repos.txt](repos.txt) – the repositories that make up the workspace
* [setup.sh](setup.sh) – clones any missing repositories into the workspace folder and symlinks `AGENTS.md` into it

## Usage

```bash
./workspace-setup/setup.sh ~/dev/cas
```

This creates a plain folder (not a git repository) like:

```
~/dev/cas/
├── AGENTS.md -> <path-to-ap-tools>/workspace-setup/AGENTS.md
├── hmpps-approved-premises-api/
├── hmpps-approved-premises-ui/
└── ...
```

Options:

* `--ssh` – clone using SSH instead of HTTPS
* `--force` – replace an existing `AGENTS.md` in the workspace with the symlink

Existing clones are left untouched, so it is safe to point the script at a folder you already use. Re-run it at any time to pick up repositories newly added to `repos.txt`, or to fix the symlink if you move ap-tools.

To work across all repositories with Copilot CLI, start it from the workspace folder:

```bash
cd ~/dev/cas && copilot
```

## Updating the instructions

`AGENTS.md` is mastered in this repository. Because the workspace copy is a symlink, pulling ap-tools (`ap-tools start` does this automatically on `main` when `AP_TOOLS_DIR` is set) picks up the latest version. To suggest changes, edit [AGENTS.md](AGENTS.md) and raise a PR as normal.
