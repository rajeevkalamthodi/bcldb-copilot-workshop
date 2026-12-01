# PhotoAlbum modernization brief and design decisions

Status: workshop baseline proposal; review before planning.

`modernization-kit\Install-ModernizationKit.ps1` copies this file to
`docs\modernization\brief.md` in your PhotoAlbum-Java fork. Edit that copy, record decisions below, and make every later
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
| MOD-06 | Use a non-admin runtime identity | Managed identity, refreshed database credentials, certificate-validated TLS and verified narrow grants |
| MOD-07 | Protect state-changing requests | Authenticated uploads/deletes, working CSRF, bounded inputs and meaningful rejection checks |
| MOD-08 | Run a stateless Linux container on Azure Container Apps | Non-root runtime, port 8080, separate live/ready probes, external durable photo storage |
| MOD-09 | Make operations and recovery reviewable | Secrets outside source, safe logs, pool/scale budget, revision rollback and explicit data recovery limitations |
| MOD-10 | Prove the deployed result | Browser and API journey, bytes, restart/revision persistence, authorization, logs and actual Azure inventory |

Use fresh synthetic data. The workshop does not establish an original Oracle
runtime, move production Oracle data, implement enterprise identity, rewrite
the afternoon UI in React, introduce Kubernetes, or split the app into services.
React is a morning requirement; it is not automatically a modernization target.

## Provided Azure environment (fixed facts)

The facilitator preprovisions each pair's resource group before the workshop.
Design and plan against these facts; do not provision alternatives.

| Item | Fact |
|---|---|
| Compute | One Container Apps environment (Consumption) with a placeholder app whose name ends in `-photoalbum`. `..\bcldb-copilot-workshop\infra\application.bicep` deploys it: port 8080, startup/liveness/readiness probes, 0-2 replicas, HTTPS ingress |
| App identity | User-assigned managed identity ending in `-photoalbum`, already granted AcrPull; used for image pull and PostgreSQL Entra sign-in (`AZURE_CLIENT_ID`) |
| Registry | Basic ACR; publish with `..\bcldb-copilot-workshop\scripts\Publish-WorkshopImage.ps1` (linux/amd64, verified digest) |
| PostgreSQL | Flexible Server 16, Burstable Standard_B1ms (max 50 connections, shared with BranchFlow, which may use 20). Entra-only authentication, database `photoalbum`, exact-IP firewall. PhotoAlbum budget: at most 10 connections in total (5 per replica) |
| Schema and grants | Manual Container Apps job ending in `-db-operator`, with its own identity (PostgreSQL Entra administrator). Apply the explicit schema file and `..\bcldb-copilot-workshop\modernization-kit\photoalbum-grants.sql` with `..\bcldb-copilot-workshop\scripts\Initialize-Database.ps1` for runtime role `photoalbum_runtime`. The app never runs DDL |
| Logs and secrets | Log Analytics workspace attached to the environment; Container Apps secrets (no Key Vault in the workshop) |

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
| Replatform on App Service | Upgrade the Java web app and use managed PostgreSQL | A managed web-app runtime is preferred over container portability | Valid alternative to discuss, not the assigned deployment target |
| Replatform on Container Apps | One upgraded Java/Thymeleaf container plus managed PostgreSQL | Preserve the experience while teaching containers and managed identities | Proposed core path; explicit Azure Container Apps requirement |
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
| Compute and UI | Azure Container Apps; retain Thymeleaf and existing navigation | Alternatives rejected and implications for session/state handling |
| Database and photos | PostgreSQL 16 with bytea and explicit schema | Actual types, limits, identifiers and transaction semantics found in source |
| Identity | Separate operator and app user-assigned identities | Azure roles versus SQL grants; deterministic identity and token renewal |
| Application authentication | Synthetic workshop admin; public reading where supported | Intentional changes from baseline; CSRF and anonymous-mutation tests |
| Networking | Exact egress allowlist and TLS for the bounded lab | Private networking as production follow-on, not secretly added infrastructure |
| Operations | Live is process health; ready includes database/schema; bounded scale | Pool budget against server connection limits; no secrets/photo data in logs |
| Cutover and recovery | Fresh synthetic schema, verified image/revision | Rollback of code is not rollback of a database schema or deleted media |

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
| Target topology and photo-flow diagrams | Azure resources, trust boundaries, identities, data flow and failure paths |
| `docs\modernization\data-security-operations.md` | Mapping, grants, token renewal, CSRF, health, capacity and rollback strategy |
| Native plan and tasks | Explicit prerequisites, skills, concrete acceptance evidence and traceability to approved decisions |
| `docs\modernization\verification.md` | Results mapped to MOD IDs, image/revision identity, remaining limitations and sanitized evidence |

Architecture diagrams are source/design artifacts, not evidence that resources
exist. Label diagrams **current source**, **proposed target**, or **as deployed**.
Render and review them; validate nodes and arrows, not merely Mermaid syntax.
If Copilot fills a missing insight, label it as a Copilot supplement rather than
claiming Modernize CLI produced it.

## Change record

| Version | Change | Approval state |
|---|---|---|
| 1.0 | Added explicit discovery, full analysis, architecture options, diagrams and operational decisions | Review before participant plan creation |
| 1.1 | Added provided Azure environment facts and approved behavior corrections | Rehearsal finding, November 30 |
