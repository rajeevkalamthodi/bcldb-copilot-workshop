# Synthetic workshop modernization policies

This is a teaching example, not an approved BCLDB production policy.

## Charter

Modernize the existing application's implementation while preserving its
observable photo lifecycle. Use only synthetic test data and verify behavior.

## Targets

- Java 21, Spring Boot 4.1.3 and PostgreSQL 16 for the rehearsed JVM application.
- Azure Container Apps with a linux/amd64 image, non-root user and port 8080.
- Retain Thymeleaf. Keep photo bytes in PostgreSQL bytea.
- Do not add services, rewrite the frontend, or deploy cloud resources during
  the bounded Modernize CLI execution.

## Identity and data

- Deterministic managed identity with refreshed Entra tokens in Azure.
- No committed credentials, tokens, personal data or secret-bearing logs.
- Explicit schema initialization by a separate operator.
- Restricted runtime CRUD grants; no runtime server administrator or DDL.
- Preserve authenticated mutations and enforce browser CSRF protection.

## Observable acceptance

- A liveness endpoint proves the process is alive.
- Readiness includes a database check and must fail when that dependency fails.
- A failed database read must not become an empty successful gallery.
- Test a real PostgreSQL byte roundtrip, metadata, anonymous rejection and CSRF.
- Record actual command outcomes, not a generated claim of compliance.

## Governance

Review the generated charter, targets and policies against this source.
Review the plan's compliance report before execution. A rulebook is agent
guidance; it does not enforce Azure policy, replace human review or prove safety.
