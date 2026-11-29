# CAS workspace for AI coding agents

The CAS services are split across several repositories (API, four CAS UIs, SAS API/UI and ap-tools). Agents such as GitHub Copilot work best when they can see all of them at once, along with some guidance on how they fit together.

This folder provides:

* [AGENTS.md](AGENTS.md) – cross-repository instructions (repository map, how the UIs call the API, conventions). Copilot, and most other agents, read `AGENTS.md` from the directory they are started in.
* [repos.txt](repos.txt) – the repositories that make up the workspace
* [setup.sh](setup.sh) – clones any missing repositories as siblings of ap-tools and symlinks `AGENTS.md` into the workspace root

## Usage

```bash
ap-tools workspace setup
```

By default the workspace is the parent directory of ap-tools, e.g.

```
cas/
├── AGENTS.md -> hmpps-approved-premises-tools/copilot-workspace/AGENTS.md
├── hmpps-approved-premises-api/
├── hmpps-approved-premises-tools/
├── hmpps-approved-premises-ui/
└── ...
```

Options:

* `--dir <path>` – use a different workspace directory
* `--ssh` – clone using SSH instead of HTTPS
* `--force` – replace an existing `AGENTS.md` in the workspace with the symlink

Existing clones are left untouched. Re-run the command at any time to pick up repositories newly added to `repos.txt`.

Then start Copilot from the workspace root:

```bash
cd <workspace-dir> && copilot
```

## Updating the instructions

Because `AGENTS.md` is symlinked, any changes merged here reach everyone the next time ap-tools is updated (`ap-tools start` pulls `main` automatically when `AP_TOOLS_DIR` is set). Edit [AGENTS.md](AGENTS.md) in this folder rather than the symlink's target in your workspace, and raise a PR as normal.
