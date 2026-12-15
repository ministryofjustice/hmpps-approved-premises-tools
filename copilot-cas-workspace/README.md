# Copilot CAS workspace

The CAS services are split across several repositories (the API, four CAS UIs, the SAS API and UI, and ap-tools itself). This folder provides a quick way to clone them all into a single workspace folder, which is handy for day-to-day development and for AI coding agents (such as GitHub Copilot) that work best when they can see every repository at once.

* [copilot-instructions.md](copilot-instructions.md) – shared Copilot instructions: repository map, how the UIs call the API, and conventions. It is linked into the workspace as `.github/copilot-instructions.md`, which Copilot Chat in IntelliJ and VS Code, and Copilot CLI, all read.
* [repositories.csv](../repositories.csv) – the shared repository inventory; rows with `include_in_copilot_workspace` set to `true` make up the workspace
* [setup.sh](setup.sh) – clones any missing repositories into the workspace folder, symlinks `.github/copilot-instructions.md` and `update-repos.sh` into it, and installs `/sync-skills`
* [update-repos.sh](update-repos.sh) – stashes local changes in every repository in the workspace and switches each back to an up-to-date `main`

## Usage

Setup requires Git and `awk` (preinstalled on macOS and Linux).

```bash
./copilot-cas-workspace/setup.sh ~/dev/copilot-cas-workspace
```

This creates a plain folder (not a git repository) like:

```
~/dev/copilot-cas-workspace/
├── .github/
│   ├── copilot-instructions.md -> <path-to-ap-tools>/copilot-cas-workspace/copilot-instructions.md
│   └── skills/
│       └── sync-skills/
│           └── SKILL.md
├── update-repos.sh -> <path-to-ap-tools>/copilot-cas-workspace/update-repos.sh
├── hmpps-approved-premises-api/
├── hmpps-approved-premises-tools/
├── hmpps-approved-premises-ui/
└── ...
```

Options:

* `--ssh` – clone using SSH instead of HTTPS
* `--force` – replace existing files at those paths in the workspace with symlinks

Existing clones are left untouched, so it is safe to point the script at a folder you already use. Re-run it to pick up repositories marked `include_in_copilot_workspace=true` in `repositories.csv`. Removing that flag does not delete existing clones; `update-repos.sh` still operates on every Git repository present in the workspace.

`<path-to-ap-tools>` is the ap-tools copy you ran `setup.sh` from. The workspace also gets its own, separate clone of ap-tools to work on alongside the other repositories. Re-run the script with `--force` if you move or delete the original copy.

### Copilot skills

Setup installs `/sync-skills` in the workspace. Rerun setup and start a fresh
Copilot session to use it in an existing workspace. See [Shared Copilot skills](../README.md#shared-copilot-skills)
for how to add or update skills in each UI.

If the workspace's `/sync-skills` copy differs, setup leaves it alone. Review
the difference before using `--force` to replace it; this can also replace other
files at the setup paths.

If an earlier setup added `form-change` to the workspace, remove that copy once
the skill is in the UI repos to avoid duplicates. Leave other skills alone.

To work across all repositories with Copilot CLI, start it from the workspace folder:

```bash
cd ~/dev/copilot-cas-workspace && copilot
```

## Using the workspace in IntelliJ

Open the whole workspace as a single IntelliJ project so you can browse and edit every repository side by side:

1. **File > Open** and select the workspace folder (e.g. `~/dev/copilot-cas-workspace`), or run `idea ~/dev/copilot-cas-workspace` if you have the command-line launcher. IntelliJ creates a `.idea` folder in the workspace; as the workspace is not a git repository, this is never committed.
2. **Git** – IntelliJ detects each repository as a separate VCS root. If you see an "Unregistered VCS roots detected" notification, click **Add roots** (or use **Settings > Version Control > Directory Mappings**). The Git branch widget then shows and switches branches per repository.
3. **Gradle (Kotlin) projects** – for `hmpps-approved-premises-api` and `hmpps-single-accommodation-service-api`, accept the "Gradle build scripts found" prompt, or right-click the project's `build.gradle.kts` and choose **Link Gradle Project**. Set the JDK as described in each project's README.
4. **Node (UI) projects** – run `npm ci` in each UI you work on. Set the Node interpreter in **Settings > Languages & Frameworks > Node.js** if IntelliJ doesn't pick it up.

### Copilot Chat in IntelliJ

Copilot Chat in JetBrains IDEs reads the project's `.github/copilot-instructions.md` (see [GitHub's custom instructions support table](https://docs.github.com/en/copilot/reference/custom-instructions-support)), which `setup.sh` links to the shared instructions. With the workspace open as your project, Copilot Chat picks up the shared instructions and can work across all repositories.

To check the instructions are being used, expand the **References** list on a Copilot Chat response: `.github/copilot-instructions.md` should be listed. You can also see and manage them under **Settings > Tools > GitHub Copilot > Customizations**.

Copilot CLI also works well from IntelliJ's built-in terminal (it opens in the workspace folder) – run `copilot`.

## Updating all repositories

```bash
~/dev/copilot-cas-workspace/update-repos.sh
```

For every git repository in the workspace this:

1. stashes any local changes, including untracked files, with a message naming the original branch
2. switches to the default branch (usually `main`)
3. fast-forwards it to `origin`

Repositories with a rebase or merge in progress, or with local commits on `main`, are skipped and reported. Restore stashed work with `git stash list` and `git stash pop` on the original branch.

## Updating the instructions and scripts

`copilot-instructions.md` and `update-repos.sh` are mastered in this repository. Because the workspace copies are symlinks, pulling the ap-tools copy you ran `setup.sh` from picks up the latest versions. To suggest changes, edit the files here and raise a PR as normal.
