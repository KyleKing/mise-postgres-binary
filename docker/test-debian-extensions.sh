#!/bin/bash
set -euo pipefail

cd /opt/pg
eval "$(mise env -s bash)"

initdb -D "$HOME/data" --encoding=UTF8 --locale=C
pg_ctl start -D "$HOME/data" -l "$HOME/pg.log" -w \
    -o "-c shared_preload_libraries=auto_explain,pg_cron,pg_prewarm,pg_stat_statements"
psql -v ON_ERROR_STOP=1 postgres <<SQL
CREATE EXTENSION vector;
CREATE EXTENSION pg_cron;
CREATE EXTENSION pg_repack;
CREATE EXTENSION pg_trgm;
CREATE EXTENSION pgstattuple;
CREATE EXTENSION pg_stat_statements;
CREATE TABLE repack_me (id int PRIMARY KEY);
INSERT INTO repack_me SELECT generate_series(1, 1000);
SQL
pg_repack -t repack_me postgres
pg_ctl stop -D "$HOME/data" -m fast
echo "=== Extensions test passed ==="
