# Copilot CAS workspace

The CAS services are split across several repositories (the API, four CAS UIs, the SAS API and UI, and ap-tools itself). This folder provides a quick way to clone them all into a single workspace folder, which is handy for day-to-day development and for AI coding agents (such as GitHub Copilot) that work best when they can see every repository at once.

* [AGENTS.md](AGENTS.md) – shared instructions for AI agents: repository map, how the UIs call the API, and conventions. Most agents (Copilot, Codex, Cursor and others) read `AGENTS.md` from the folder they are started in.
* [repos.txt](repos.txt) – the repositories that make up the workspace
* [setup.sh](setup.sh) – clones any missing repositories into the workspace folder and symlinks `AGENTS.md` (also as `.github/copilot-instructions.md`, for Copilot Chat in IntelliJ) and `update-repos.sh` into it
* [update-repos.sh](update-repos.sh) – stashes local changes in every repository in the workspace and switches each back to an up-to-date `main`

## Usage

```bash
./copilot-cas-workspace/setup.sh ~/dev/cas
```

This creates a plain folder (not a git repository) like:

```
~/dev/cas/
├── .github/
│   └── copilot-instructions.md -> <path-to-ap-tools>/copilot-cas-workspace/AGENTS.md
├── AGENTS.md -> <path-to-ap-tools>/copilot-cas-workspace/AGENTS.md
├── update-repos.sh -> <path-to-ap-tools>/copilot-cas-workspace/update-repos.sh
├── hmpps-approved-premises-api/
├── hmpps-approved-premises-ui/
└── ...
```

Options:

* `--ssh` – clone using SSH instead of HTTPS
* `--force` – replace existing files at those paths in the workspace with symlinks

Existing clones are left untouched, so it is safe to point the script at a folder you already use. Re-run it at any time to pick up repositories newly added to `repos.txt`, or to fix the symlinks if you move ap-tools.

The workspace includes ap-tools itself, and the symlinks point at whichever copy of ap-tools you ran `setup.sh` from. To keep a single copy, either run the script from an ap-tools clone that is already in the workspace, or re-run it from the workspace's copy with `--force` (the script reminds you if needed).

To work across all repositories with Copilot CLI, start it from the workspace folder:

```bash
cd ~/dev/cas && copilot
```

## Using the workspace in IntelliJ

Open the whole workspace as a single IntelliJ project so you can browse and edit every repository side by side:

1. **File > Open** and select the workspace folder (e.g. `~/dev/cas`), or run `idea ~/dev/cas` if you have the command-line launcher. IntelliJ creates a `.idea` folder in the workspace; as the workspace is not a git repository, this is never committed.
2. **Git** – IntelliJ detects each repository as a separate VCS root. If you see an "Unregistered VCS roots detected" notification, click **Add roots** (or use **Settings > Version Control > Directory Mappings**). The Git branch widget then shows and switches branches per repository.
3. **Gradle (Kotlin) projects** – for `hmpps-approved-premises-api` and `hmpps-single-accommodation-service-api`, accept the "Gradle build scripts found" prompt, or right-click the project's `build.gradle.kts` and choose **Link Gradle Project**. Set the JDK as described in each project's README.
4. **Node (UI) projects** – run `npm ci` in each UI you work on. Set the Node interpreter in **Settings > Languages & Frameworks > Node.js** if IntelliJ doesn't pick it up.

### Copilot Chat in IntelliJ

Copilot Chat in JetBrains IDEs does not read `AGENTS.md`. It reads the project's `.github/copilot-instructions.md` (see [GitHub's custom instructions support table](https://docs.github.com/en/copilot/reference/custom-instructions-support)), so `setup.sh` links that path in the workspace to the same shared `AGENTS.md`. With the workspace open as your project, Copilot Chat picks up the shared instructions and can work across all repositories.

To check the instructions are being used, expand the **References** list on a Copilot Chat response: `.github/copilot-instructions.md` should be listed. You can also see and manage them under **Settings > Tools > GitHub Copilot > Customizations**.

Copilot CLI also works well from IntelliJ's built-in terminal (it opens in the workspace folder) – run `copilot`. It reads both files but ignores the duplicate.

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

`AGENTS.md` and `update-repos.sh` are mastered in this repository. Because the workspace copies (including `.github/copilot-instructions.md`) are symlinks, pulling ap-tools (`ap-tools start` does this automatically on `main` when `AP_TOOLS_DIR` is set) picks up the latest version. To suggest changes, edit the files here and raise a PR as normal.
