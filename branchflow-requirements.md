# BranchFlow requirements and features

**Version:** 1.0 workshop baseline  
**Status:** Ready for participant review; not a BCLDB-approved production specification  
**Owner:** Each participant or pair owns its local copy  
**Application:** Morning greenfield exercise, December 3, 2026

## Purpose and source of truth

Build a small distribution-exception desk for a fictional team tracking delivery
shortages, damage and delays. BCLDB's public distribution responsibilities inform
the scenario; its particular processes and records are invented for training.
Use synthetic data only.

This is the **single authoritative requirements file** for BranchFlow.
Development, review and testing prompts must read it. The feature
table displayed in the workshop guide and its planning prompt is generated from
this file. Edit this file, not those generated copies.

The workshop design brief describes the teaching context, not a second product
specification. The afternoon PhotoAlbum modernization is a separate application
and must not inherit or implement BranchFlow features.

## Users and primary journey

The fictional operations coordinator opens a private demo workspace, identifies
an exception, records affected units, starts an investigation, resolves it with
a note and reviews the history. A second browser workspace must not see or alter
the first workspace's records.

Primary journey: **Create -> Find -> Inspect -> Investigate -> Resolve -> Reload
and verify history**.

## Feature catalogue

All rows are in the default half-day scope. Keep IDs stable when editing wording.
Add new IDs rather than reusing the identity of a removed feature.

<!-- BRANCHFLOW-FEATURE-TABLE:START -->
| ID | Feature | User outcome | Acceptance checkpoint |
|---|---|---|---|
| BF-01 | Isolated demo workspace | Each browser can practise without overwriting another learner's records. | A fresh browser context cannot read or mutate the first context's exceptions; synthetic-data notice is visible. |
| BF-02 | Operations dashboard | See current workload at a glance. | Summary metrics are calculated from persisted workspace records and update after relevant changes; no decorative hard-coded totals. |
| BF-03 | Record an exception | Capture a shortage, damage or delay. | Save reference, fictional location, type, priority, affected units and description; server rejects invalid enums, lengths and quantities. |
| BF-04 | Search and filter | Find relevant exceptions quickly. | Search by reference and combine status, priority, type and location filters; clear filters and no-match states work. |
| BF-05 | Exception details | Understand an exception before acting. | Open a record and see its fields, current status, available next action and event history. |
| BF-06 | Controlled lifecycle | Move work forward consistently. | Only Open -> Investigating -> Resolved is accepted; stale or invalid transitions are rejected without losing existing data. |
| BF-07 | Resolution note | Explain how the exception was resolved. | A nonblank resolution note is required by the API, not only the form; the saved note remains visible after reload. |
| BF-08 | Append-only history | Retain a clear account of changes. | Creation and successful lifecycle changes append timestamped events; a rejected action does not invent a successful event. |
| BF-09 | Durable PostgreSQL data | Keep work beyond a process restart. | Records, resolution notes and history survive an API or container restart using the same database. |
| BF-10 | Polished responsive React UI | Work comfortably on desktop, tablet and mobile. | Unaltered official logo, BCLDB-inspired crimson/charcoal theme, labelled controls and visible focus; essential journey works at 1440, 768 and 390px without page overflow. |
| BF-11 | Honest UI states | Understand loading, empty results and failures. | Loading, empty, validation, error and retry states are usable; failed requests preserve entered form data and never display false success. |
| BF-12 | Production container | Run the finished app the way it would ship. | One React/.NET image runs with Docker Compose against PostgreSQL, with working liveness/readiness endpoints and the complete user journey in that container. |
<!-- BRANCHFLOW-FEATURE-TABLE:END -->

## Data and behavior rules

- Reference: 3–32 uppercase letters, digits or hyphens, starting with a letter
  or digit; unique within its workspace. Description: 10–1,000 characters.
  Affected units: integer 1–10,000. Resolution note: 10–600 characters.
  Reject blank values after trimming. Keep frontend/API/database limits aligned.
- Types: Shortage, Damage, Delay. Priorities: Low, Medium, High.
  Fictional locations: Metro demo, Island demo, Interior demo, Northern demo.
  Any participant edits must update the API, schema, UI and relevant checks.
- Status starts at Open. Only the next valid transition is allowed; no reopening,
  deletion of history, bulk updates or alternative workflow is in the baseline.
- Creation, status update and its history event must commit consistently.
  Concurrent actions must not overwrite newer changes silently.
- Dashboard, queries and writes are scoped to the browser's workspace.
  A random HttpOnly workspace cookie is demo isolation, **not user authentication**.
- Seed records, location names, references, resolution text and test fixtures
  are fictional. Do not enter personal, supplier, customer or production data.

## Engineering and experience requirements

| ID | Requirement | Verification |
|---|---|---|
| NFR-01 | React + TypeScript frontend, ASP.NET Core net10.0 backend, PostgreSQL 16. | Inspect project targets and lockfiles; build frontend/API and exercise real PostgreSQL, not an in-memory replacement. |
| NFR-02 | One same-origin Linux container on port 8080 serves React and the API, built for the machine's native platform (linux/amd64 on Intel/AMD, linux/arm64 on Windows on Arm) from multi-arch base images. | Build/run the image and verify its platform matches the machine, non-root runtime and actual routes. |
| NFR-03 | Parameterized asynchronous SQL or EF, strict server validation, cancellation and explicit errors. | Focused API tests cover invalid input, missing/cross-workspace records, concurrency and unavailable dependencies. |
| NFR-04 | Protect browser mutations; keep CORS closed; use secure HttpOnly workspace cookies in HTTPS. | Check real HTTP rejection paths and browser behavior; do not disable CSRF or broaden CORS to repair a test. |
| NFR-05 | Explicit idempotent schema initialization; operator and runtime privileges are separate. | Apply schema as operator; run application with CRUD grants and no runtime schema-creation/admin requirement. |
| NFR-06 | Database credentials come only from environment variables or a local, Git-ignored `.env`; the app connects as the restricted runtime role. | Inspect configuration and Git history; no baked-in or chat-pasted credentials; runtime role cannot create or drop objects. |
| NFR-07 | Process liveness is independent of PostgreSQL; readiness checks the database. | Prove healthy -> database unavailable -> recovered behavior without replacing errors with empty successful data. |
| NFR-08 | Accessible controls, keyboard operation, responsive layout and reduced-motion support. | Browser checks cover labels, focus, dialogs, status feedback, viewport widths and console/network errors. |
| NFR-09 | Official logo unmodified; crimson, charcoal and light neutrals; properly licensed typography. | Review desktop/mobile screenshots against the public brand source and the synthetic-training disclaimer. |
| NFR-10 | Evidence and documentation follow the implemented requirement IDs. | README and REHEARSAL.md map BF/NFR IDs to relevant commands, observed checks, gaps and intentional changes. |

## Out of scope

Production BCLDB integrations; real inventory, ordering, payment or regulatory
decisions; enterprise user authentication/authorization; personal information;
AI chat; microservices; Kubernetes; Redis; notifications; offline synchronization;
production availability or compliance claims.

Azure deployment, private networking, enterprise identity, backup/restore drills, CI/CD and
operational governance are production follow-on work, not silently implemented
extras for the half-day lab.

## Participant customization and change control

1. Open this file in Copilot App **before Lab 1**. Keep the default scope or edit
   feature rows and their acceptance checkpoints. Save your local version.
2. Ask Copilot to review gaps, contradictions, dependencies and timebox impact.
   A label/layout change is lower risk than adding an API field or lifecycle
   state, which also affects schema, validation, filters and tests.
3. Keep security, data-isolation and deployment constraints unless a deliberate
   redesign has been reviewed. Editing a file never authorizes cloud
   spending, production access or broader permissions.
4. Approve the revised scope and implementation plan before code changes.
   Record the change below and commit the reviewed requirement version.
5. Every later prompt reads this file again. If code, tests or a copied prompt
   disagree with it, surface the mismatch; do not silently change requirements
   to make an implementation pass.
6. For a later feature change: update this file first, review the affected
   requirements/tests, implement, rerun relevant checks and update evidence.

| Version | Decision/change | Reviewed by | Acceptance impact |
|---|---|---|---|
| 1.0 | Default synthetic workshop feature baseline. | Participant/pair to review before implementation. | BF-01 through BF-12 and NFR-01 through NFR-10. |

## Definition of done

The approved features work through React -> .NET -> real PostgreSQL, relevant
positive/negative checks pass, the production-container journey demonstrates persistence, and
evidence records requirement IDs and actual outcomes. No unresolved failure is
presented as a completed checkpoint. Participant customizations need their own
checks; the reference rehearsal does not automatically validate edited features.

Official logo:
https://www.bcldb.com/themes/custom/bcldb/assets/images/bcldb_logo.png
