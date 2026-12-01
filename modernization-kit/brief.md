# PhotoAlbum modernization brief and design decisions

Status: workshop baseline proposal; review before planning.

`modernization-kit\Install-ModernizationKit.ps1` copies this file to
`docs\modernization\brief.md` in your PhotoAlbum-Java clone. Edit that copy, record decisions below, and make every later
prompt read it. Do not replace approved decisions with a new one-line goal.
This is an instructional scenario, not BCLDB enterprise architecture policy.

## Outcomes and boundaries

| ID | Required outcome | Acceptance evidence |
|---|---|---|
| MOD-01 | Understand the existing application before changing it | Source-anchored discovery, six full-analysis insight areas, baseline limitations |
| MOD-02 | Preserve the existing photo experience | Upload, gallery, details/navigation, image-byte retrieval and deletion checks |
| MOD-03 | Make architecture choices explicit | Options comparison and approved decision record, not a preselected microservice rewrite |
| MOD-04 | Upgrade Java and Spring Boot | Java 21, supported Spring Boot 4.1.3 baseline, compatible dependency graph and real build |
| MOD-05 | Replace Oracle application dependencies with PostgreSQL | Explicit PostgreSQL schema; real bytea roundtrip; supported SQL/ORM mappings |
| MOD-06 | Use a non-admin runtime database role | Separate schema (operator) and runtime roles, verified narrow grants, credentials only from environment variables |
| MOD-07 | Protect state-changing requests | Authenticated uploads/deletes, working CSRF, bounded inputs and meaningful rejection checks |
| MOD-08 | Produce a stateless, cloud-ready Linux container | Non-root runtime, port 8080, separate live/ready endpoints, photos stored only in PostgreSQL |
| MOD-09 | Make operations and recovery reviewable | Secrets outside source, safe logs, connection-pool budget, image rollback and explicit data recovery limitations |
| MOD-10 | Prove the result in the production container | Browser and API journey, bytes, persistence across container restart, authorization and logs, all against local PostgreSQL 16 |

Use fresh synthetic data. The workshop does not establish an original Oracle
runtime, move production Oracle data, deploy to Azure, implement enterprise identity, rewrite
the afternoon UI in React, introduce Kubernetes, or split the app into services.
React is a morning requirement; it is not automatically a modernization target.

## Local verification environment (fixed facts)

The workshop does not deploy to Azure. Verify everything locally with Docker.

| Item | Fact |
|---|---|
| Database | PostgreSQL 16 in a Docker Compose service bound to `127.0.0.1`, database `photoalbum` |
| Schema and grants | Applied by a separate, explicit operator step with the PostgreSQL administrator account, never by the app. Runtime role `photoalbum_runtime` gets only the rights in `docs\modernization\photoalbum-grants.sql` (copied by the kit installer), which expects the psql variable `runtime_role` (for example `psql -v runtime_role=photoalbum_runtime -f photoalbum-grants.sql`) |
| App | One non-root container on port 8080, configured only through environment variables, run with Docker Compose next to the database. Build it for the local machine's native platform (linux/arm64 on Windows on Arm); the Dockerfile must use multi-arch base images so the later cloud build can target linux/amd64 |
| Connections | Budget for a small managed server later: at most 10 pooled connections in total |
| Secrets | Local `.env` file excluded from Git; the synthetic admin password is generated locally and never committed |

Azure Container Apps with Azure Database for PostgreSQL is the **proposed
target** for a later deployment. Record Azure-specific needs (managed identity,
token refresh, TLS verification, registry, probes and scale) as design notes and
follow-on work. Do not provision Azure resources or add Azure-only code paths
that cannot be tested locally.

## Approved behavior corrections

- A failed database read returns an error response, never an empty, successful
  gallery. This intentionally changes the baseline, which showed an empty page.
- Anonymous upload and delete are rejected. With CSRF enabled the status may be
  403 rather than 401; record the actual status.

## Discovery questions

- What are the entry points, route contracts, components and dependencies?
- Which functional flows, validations, status codes and transaction boundaries
  must survive? Which intentional security changes require new expectations?
- Where are photos and metadata stored? Which Oracle-specific types, SQL,
  sequences, LOB semantics or configuration are actually present?
- Which config values and secrets exist? Record key names and purposes, never
  real secret values. Separate local, test and deployed configuration.
- What is proven by a runtime check, inferred from source, or still unknown?
- What do current tests miss? A green context-load test is not a photo journey.

## Architecture options to compare

| Option | Strategy and platform | Useful when | Workshop decision |
|---|---|---|---|
| Retain/rehost | Keep the current app and Oracle, for example on a VM | A temporary hosting move has priority over code changes | Comparison only; does not meet the workshop upgrade/database outcomes |
| Replatform on App Service | Upgrade the Java web app and use managed PostgreSQL | A managed web-app runtime is preferred over container portability | Valid alternative to discuss |
| Replatform on Container Apps | One upgraded Java/Thymeleaf container plus managed PostgreSQL | Preserve the experience while making the app container-ready | Proposed target; the workshop builds and verifies the container locally |
| Rearchitect | Split frontend/API and move media to Blob Storage, potentially add React | Independent scaling or a new product experience justifies broader change | Extension only; requires a new scope, plan and rehearsal |

Compare compatibility, retained behavior, delivery time, operating complexity,
security boundaries, storage semantics, scaling, migration risk and cost
drivers. Use qualitative tradeoffs unless a measurement or current pricing
source supports a number. Do not invent a numerical architecture score.
AKS is not a default improvement; require a concrete Kubernetes/platform need.

## Decisions to record before plan creation

| Decision | Proposed baseline | Record when reviewing |
|---|---|---|
| Migration boundary | Upgrade and replatform the existing application as one deployment unit | Why a smaller boundary would not meet the outcomes; why a rewrite is unnecessary |
| Compute and UI | One container, proposed for Azure Container Apps; retain Thymeleaf and existing navigation | Alternatives rejected and implications for session/state handling |
| Database and photos | PostgreSQL 16 with bytea and explicit schema | Actual types, limits, identifiers and transaction semantics found in source |
| Database access | Separate operator (schema) and runtime roles; credentials from environment variables | Grants actually needed; Azure managed identity as a documented follow-on |
| Application authentication | Synthetic workshop admin; public reading where supported | Intentional changes from baseline; CSRF and anonymous-mutation tests |
| Networking | Local Docker network with ports bound to 127.0.0.1 | Azure networking and TLS verification as design notes, not workshop infrastructure |
| Operations | Live is process health; ready includes database/schema; bounded scale | Pool budget against server connection limits; no secrets/photo data in logs |
| Cutover and recovery | Fresh synthetic schema, tagged image | Rollback of code is not rollback of a database schema or deleted media |

Use `docs\modernization\target-decisions.md` for the reviewed record. Include
status, rationale, rejected alternatives, consequences, open questions and
the approved brief version. Unresolved decisions that affect implementation
block plan approval. A changed target invalidates the affected plan and checks.

## Required analysis and design outputs

| Artifact | Purpose and minimum content |
|---|---|
| `docs\modernization\discovery.md` | Inventory, source references, configuration keys, runtime baseline and explicit unknowns |
| `docs\modernization\behavior-contract.md` | Photo/API behaviors, intentional security changes and acceptance checks linked to MOD IDs |
| Native assessment report and insight files | Full analysis; record actual output locations and any failed or missing aspect |
| `docs\modernization\artifact-index.md` | Map architecture, APIs, configuration, workflows, dependencies and data model to real artifacts |
| Current-state diagrams | Application layers and component relationships, with source references and declared-versus-observed distinctions |
| `docs\modernization\target-decisions.md` | Reviewed alternatives and accepted architecture decisions |
| Target topology and photo-flow diagrams | Proposed Azure resources (design only), trust boundaries, data flow and failure paths |
| `docs\modernization\data-security-operations.md` | Mapping, grants, token renewal, CSRF, health, capacity and rollback strategy |
| Native plan and tasks | Explicit prerequisites, skills, concrete acceptance evidence and traceability to approved decisions |
| `docs\modernization\verification.md` | Results mapped to MOD IDs, image tag, remaining limitations and sanitized evidence |

Architecture diagrams are source/design artifacts, not evidence that resources
exist. Label diagrams **current source**, **proposed target**, or **verified locally**.
Render and review them; validate nodes and arrows, not merely Mermaid syntax.
If Copilot fills a missing insight, label it as a Copilot supplement rather than
claiming Modernize CLI produced it.

## Change record

| Version | Change | Approval state |
|---|---|---|
| 1.0 | Added explicit discovery, full analysis, architecture options, diagrams and operational decisions | Review before participant plan creation |
| 1.1 | Local-only verification (no Azure deployment); approved behavior corrections | Workshop scope change, November 30 |
