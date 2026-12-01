-- Apply as the PostgreSQL administrator (operator) after the schema, for example:
--   psql -v runtime_role=photoalbum_runtime -f photoalbum-grants.sql
-- runtime_role must be a plain role name (letters, digits, underscore).
BEGIN;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON TABLE public.photos FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO :"runtime_role";
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.photos TO :"runtime_role";
COMMIT;

SELECT has_schema_privilege(:'runtime_role', 'public', 'CREATE') AS runtime_can_create,
       (has_table_privilege(:'runtime_role', 'public.photos', 'SELECT')
        AND has_table_privilege(:'runtime_role', 'public.photos', 'INSERT')
        AND has_table_privilege(:'runtime_role', 'public.photos', 'UPDATE')
        AND has_table_privilege(:'runtime_role', 'public.photos', 'DELETE')) AS runtime_has_crud,
       has_table_privilege(:'runtime_role', 'public.photos', 'TRUNCATE') AS runtime_can_truncate;
