---
name: sync-skills
description: Add or update shared Copilot skills from ap-tools in the CAS and SAS UI repositories. Use when asked to distribute or refresh repository skills.
disable-model-invocation: true
---

# Sync skills

Maintain repository-local copies of the shared skills in ap-tools. This is a
maintenance workflow, not part of workspace setup.

## Establish scope

1. Locate the ap-tools checkout with the shared source skills in its root
   `skills/` directory. When invoked from the shared workspace, this maintenance
   skill is a copy and the source checkout may be elsewhere. If the source
   location is missing or ambiguous, ask for it. Do not distribute this
   maintenance skill from `.github/skills/`.
2. Use the skills and target repositories named by the user. If no skills are
   specified, use all skill directories containing a `SKILL.md` under `skills/`.
   The default targets are:
   - `hmpps-approved-premises-ui` (CAS1)
   - `hmpps-community-accommodation-tier-2-ui` (CAS2 HDC)
   - `hmpps-community-accommodation-tier-2-bail-ui` (CAS2 Bail)
   - `hmpps-temporary-accommodation-ui` (CAS3)
   - `hmpps-single-accommodation-service-ui` (SAS)
3. Find the requested local checkouts in the open workspace or alongside
   ap-tools. If their locations are missing or ambiguous, ask for the paths.
   Do not clone repositories or change remote repositories without being asked.
4. Read the source skills and each target repository's instructions. Check the
   branch and worktree status of ap-tools and each target. Preserve all existing
   changes. Do not stash, switch branches, commit, push or create PRs unless
   explicitly requested.

## Compare and update

1. Compare each selected source skill directory, including supporting files,
   with `.github/skills/<skill-name>/` in each target repository. Check for
   symlinks in destination paths before writing; do not follow them and risk
   changing files outside the target checkout.
2. Summarise which copies are missing, identical or different. If the user only
   asked to check or preview, report the differences without changing files.
3. Add missing skills as real files, not symlinks. Leave identical copies alone.
   For different copies, inspect the diff and relevant Git history to understand
   repo-specific adaptations. Do not blindly overwrite them. Ask about ambiguous
   conflicts or uncommitted changes affecting destination files before updating.
4. Apply shared updates while preserving intentional repository-specific
   guidance. Limit changes to the selected skills and directly related usage
   documentation. Do not delete extra destination files, rename skills, modify
   unrelated skills or copy ap-tools' shared workspace instructions into a UI.
   Flag obsolete files or names for a separate, explicitly agreed cleanup.
5. If a target is missing or blocked, report it explicitly and continue with
   independent targets where safe.

## Validate and report

- Inspect the resulting diff and run `git diff --check` in each changed repo.
- Check that each installed skill has a `SKILL.md` with YAML frontmatter,
  a `name` matching its directory, and a description. Check supporting file
  references and preserve invocation metadata.
- For unchanged shared copies, compare files against the source. Explain any
  deliberate repository-specific differences; do not claim exact synchronisation
  when the copies differ.
- Report each target as added, updated, already current, missing or blocked,
  together with the skills affected and checks run. Changes remain local until
  the user chooses to commit and publish them.
- Do not claim Copilot discovery was verified from filesystem checks alone.
  Where a compatible client is available, check discovery and manual invocation
  from an individual UI checkout; otherwise report that as unverified.
