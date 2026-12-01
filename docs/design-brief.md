# BCLDB: build new, modernize existing

Workshop date: December 3, 2026. Audience: developers learning agent-assisted
delivery in GitHub Copilot App. The app, data and processes are fictional
training material; BCLDB has not supplied internal requirements.

## Two deliberately separate repositories

1. **BranchFlow**: build a new React/TypeScript + ASP.NET Core .NET 10
   distribution-exception desk, backed by PostgreSQL and verified as a production
   container with Docker. Keep the domain small enough for a half-day.
2. **PhotoAlbum-Java**: modernize the exact Microsoft Learn Java sample at
   `0d5a4c47fa229c48bd99c625c69f80af5096a091`, preserving upload/gallery/detail/
   delete behavior and security. Do not rewrite its frontend into React:
   React is the new-app requirement; preserving behavior is the modernization
   lesson. Use Modernize CLI from Copilot App, not a substituted plugin workflow.

## Morning requirements source of truth

`branchflow-requirements.md` (repository root) is the authoritative, editable product
contract: feature IDs, acceptance checkpoints, data rules, engineering
requirements, exclusions and participant change control. Read it before
planning or implementation. Do not maintain a competing feature list here.

Participants review and optionally edit that file before Lab 1. The guide and
planning prompt display generated copies of its feature table. If participants
customize their copy, Copilot reads the saved file in preference to the published
default table, reviews impact and gets scope approval before implementing.

## Participant teaching pattern

Every lab has: goal, timebox, starting point, exact Copilot App prompt, what to
review/approve, expected files, runnable check, expected result, recovery, and
a checkpoint. Teach short build-review-run-repair cycles, not one giant prompt.
Manual commands are fallback/verification; Copilot App chat is the primary path.
Never tell participants to disable security prompts or grant blanket trust.

## Agenda (local workshop time)

| Time | Activity |
|---|---|
| 09:00-09:15 | Orientation, outcomes and preflight |
| 09:15-09:40 | Define BranchFlow and plan the app |
| 09:40-10:20 | Build backend and persistent data |
| 10:20-10:35 | Break |
| 10:35-11:20 | Build and refine the React experience |
| 11:20-11:45 | Test and repair a user journey |
| 11:45-12:30 | Run the production container, verify persistence and review |
| 12:30-13:15 | Lunch |
| 13:15-13:35 | Open pinned PhotoAlbum and baseline |
| 13:35-14:05 | Assess in Modernize CLI through Copilot |
| 14:05-14:25 | Plan and approve bounded modernization |
| 14:25-14:40 | Break |
| 14:40-15:25 | Execute and inspect changes |
| 15:25-16:05 | Run the modernized container and verify the photo lifecycle |
| 16:05-16:30 | Compare approaches, costs and cleanup |

## Public sources

- https://www.bcldb.com/about/about-ldb
- https://www.bcldb.com/doing-business-ldb/wholesale-customers
- https://www.bcldb.com/doing-business-ldb/agents-suppliers
- https://learn.microsoft.com/en-us/azure/developer/github-copilot-app-modernization/modernization-agent/quickstart?tabs=windows%2Cjava
- https://learn.microsoft.com/en-us/azure/developer/github-copilot-app-modernization/modernization-agent/cli-commands
- https://github.com/Azure-Samples/PhotoAlbum-Java

The Saskatchewan guide was referenced only for its public, simple staged
teaching structure. Its private access-code-protected labs were not accessed.
