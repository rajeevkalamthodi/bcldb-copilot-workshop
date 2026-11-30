---
name: workshop-readiness-contract
description: Add and verify database-aware Spring Boot Actuator readiness and process liveness for a PostgreSQL application migrating to Azure Container Apps, without hiding dependency failures.
---

# PostgreSQL readiness contract

This is a reusable synthetic workshop pattern, not a customer production policy.

## Apply

1. Read the current Spring Boot version, Actuator dependency, data source and
   existing health configuration. Reuse existing configuration, do not duplicate it.
2. Expose only health information required by the platform. Do not publicly
   expose environment values, configuration properties or detailed credentials.
3. Include `readinessState` and `db` in the readiness group, and keep liveness
   independent from database availability.
4. Add a narrowly scoped schema/access health contributor when the app requires
   tables that a connection-only database check cannot validate. For PhotoAlbum,
   verify SELECT access to every required `photos` column with a zero-row query.
   Including `photo_data` in `SELECT ... WHERE 1=0` checks the column and permission
   without retrieving any photo payload. Reuse the existing data source.
5. Keep the app's container probes consistent with its listening port and paths.

Example `application.properties` settings:

```properties
management.endpoint.health.probes.enabled=true
management.endpoint.health.group.readiness.include=readinessState,db,photosSchema
management.endpoint.health.show-details=never
management.endpoints.web.exposure.include=health
```

The `photosSchema` name requires an implemented health contributor; it is not a
built-in Actuator check. Adapt that contributor to the actual mapped schema.

## Prove

- With the database available: liveness and readiness return successful HTTP.
- With a deliberately stopped **test-only** database: liveness remains successful
  and readiness returns a failure status.
- Restore that exact test database and verify readiness recovers.
- In an isolated test database, prove missing required table/column access
  makes readiness fail. Restore temporary schema/grant changes in `finally`.
- Do not stop shared/production databases or broaden firewall rules.
- Preserve the actual before/during/after result in the test evidence.

Do not mark this skill applied merely because its file exists or appears in the
plan. Verify its task reference and actual behavior.
