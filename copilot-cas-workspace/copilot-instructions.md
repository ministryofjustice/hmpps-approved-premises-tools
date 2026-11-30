# HMPPS project collection

This folder is a workspace containing separate Git repositories, not a single Git repository. The repositories are siblings under this directory. Discover repositories from their Git metadata when handling collection-wide tasks; do not assume every folder is a Git project or that the current repository list will remain fixed.

## Working across repositories

- Before changing a repository, check its current branch and worktree status. Preserve existing user changes; do not stash, discard, or overwrite them unless the user asks.
- Make changes in each repository independently. Use a separate branch and commit for each repository when requested, and follow that repository's existing conventions.
- Do not push branches, create pull requests, or merge changes unless explicitly requested.
- For collection-wide requests, report which repositories were included or excluded and call out any failures or repositories that could not be processed.
- Read each repository's own instructions and use its documented build, test, and lint commands rather than assuming they are shared.
## Repository map

| Repository | What it is | Talks to |
|---|---|---|
| `hmpps-approved-premises-api` | Shared Kotlin/Spring Boot backend for all CAS services | Postgres, SQS, upstream HMPPS APIs |
| `hmpps-approved-premises-ui` | CAS1 – Approved Premises UI | API under `/cas1/**` plus shared unprefixed endpoints (`/reference-data/**`, `/people/**`) |
| `hmpps-community-accommodation-tier-2-ui` | CAS2 HDC – Home Detention Curfew UI | API under `/cas2-hdc/**` |
| `hmpps-community-accommodation-tier-2-bail-ui` | CAS2 (v2 / Bail) – Short-Term Accommodation UI | API under `/cas2/**` |
| `hmpps-temporary-accommodation-ui` | CAS3 – Temporary Accommodation UI | API under `/cas3/**` and `/cas3/v2/**` plus shared unprefixed endpoints (`/reference-data/**`, `/people/**`, `/tasks/**`) |
| `hmpps-single-accommodation-service-api` | SAS backend (Kotlin) | CAS API `/casN/external/**` endpoints via `ApprovedPremisesClient` |
| `hmpps-single-accommodation-service-ui` | SAS UI | SAS API only – **not** the CAS API |
| `hmpps-approved-premises-tools` | `ap-tools` local stack (tilt + docker): API, a CAS UI, Postgres, Redis, Wiremock, Localstack | — |

Each repository may have its own `.github/copilot-instructions.md` (the API, SAS API and – once merged – each CAS UI). Read it before working in that repository.

Naming is confusing: `tier-2-ui` is **CAS2 HDC** and `tier-2-bail-ui` is **CAS2 (v2)**. In `ap-tools` they are `--cas2` and `--cas2v2` respectively.

## How the UIs call the CAS API

All four CAS UIs share the same structure. Prefer this over re-discovering it:

- Upstream API paths are defined with `static-path` in `server/paths/api.ts`. Other files in `server/paths/` are UI routes, not API calls.
- Only `server/data/*Client.ts` classes call the API, through `RestClient` (`get`, `getPaginatedResponse`, `pipe`, `stream`, `post`, `put`, `patch`, `delete`). Known exception: CAS3 resolves report paths in `server/utils/reportUtils.ts`.
- Generic paths (e.g. `/reference-data/:type`, `/cas1/reference-data/:type`, `/tasks/:taskType/:id`) get their concrete values at the call site, usually in `server/services`.
- API request/response types live in `server/@types/shared`. They are generated from the API's OpenAPI docs by `npm run generate-types` (or the `generate-types` GitHub workflow). Do not edit them by hand. To generate from an unmerged API branch, run that branch locally via `ap-tools` and pass `http://localhost:8080/v3/api-docs/<group>` to `script/generate-types`.
- Each UI's client tests are Pact tests (`describeClient`) whose output is validated against the **dev** API OpenAPI spec over the network. A new client call fails until the endpoint exists on dev.
- The API exposes per-service OpenAPI groups at `https://approved-premises-api-dev.hmpps.service.justice.gov.uk/v3/api-docs/{CAS1Shared|CAS2|CAS2v2|CAS3Shared}`.

## Cross-repository tips

- To find API endpoint usage, match HTTP method + path from API controllers (`@GetMapping` etc., with class-level prefixes coming from meta-annotations such as `@Cas1Controller`, `@Cas3v2Controller`) against `server/paths/api.ts` and the `RestClient` call in each data client. Also include `hmpps-single-accommodation-service-api` (its `ApprovedPremisesClient` uses `@GetExchange`/`@PostExchange`).
- Dead code in a UI often spans three places: the data-client method and its Pact test, the `server/paths/api.ts` entry, and the Cypress stub in `integration_tests/mockApis` (registered in `cypress.config.ts`).
- To work on a branch without disturbing the user's checkout, use `git worktree add <dir> -b <branch> origin/main`. Install dependencies there with `npm ci`; symlinking the main checkout's `node_modules` can give false type/test failures when it doesn't match the branch's lockfile.
- Commit titles usually start with the Jira key (`FM-1234 Description` or `SAS-1234 Description`). PRs target `main` and use the repository's `.github/PULL_REQUEST_TEMPLATE.md`.
