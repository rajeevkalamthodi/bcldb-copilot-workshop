SELECT current_setting('server_version') AS server_version, current_user;
SELECT ssl, version, cipher FROM pg_stat_ssl WHERE pid = pg_backend_pid();
SELECT datname FROM pg_database WHERE datname IN ('branchflow', 'photoalbum') ORDER BY datname;
