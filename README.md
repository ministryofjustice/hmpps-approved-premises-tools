# Community Accommodation Tools

## Project Etymology

Note - This project was originally created to support the approved premises project (CAS1). In-time it was updated to support CAS1, 2 & 3, but the original name has stuck

## Repositories

For a summary of all repositories related to community accommodation, see the [REPOS.md](REPOS.md) page.

## Copilot CAS Workspace

To clone all API and UI repositories into a single workspace folder, with shared GitHub Copilot instructions, see [copilot-cas-workspace](copilot-cas-workspace/README.md)

## Shared Copilot skills

We keep shared Copilot skills in [skills/](skills/). For example,
[form-change](skills/form-change/SKILL.md) helps with adding or updating questions
and pages in the UI forms.

### Adding or updating skills in the UIs

Open ap-tools or the shared CAS workspace in Copilot, then use
[/sync-skills](.github/skills/sync-skills/SKILL.md):

```text
/sync-skills
```

By default, this covers all shared skills, the CAS UIs and the SAS UI. You can
also request specific repos or a check without changes. The skill asks for
missing paths and about conflicts; it won't commit, push or open PRs unless you ask.

Edit shared skills here first, then sync and review the UI copies. After adding
a skill, start a fresh chat in the UI repo and check it appears in the `/` menu.

## Running SAS Services

If you want to run Single Accommodation Services, see the documentation in the [UI](https://github.com/ministryofjustice/hmpps-single-accommodation-service-ui/blob/main/README.md) and [API](https://github.com/ministryofjustice/hmpps-single-accommodation-service-api/blob/main/README.md) repositories
 to optionally forward traffic to instances running in node, not docker

## Running CAS Services

See [RUNNING-CAS.md](RUNNING-CAS.md)
