#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: validate_postgres_backup.sh
# Description:
#        Take a SQL dump file, restore to PostgreSQL, and verify.
#
# Source : http://www.github.com/kevinbowen777/toolbox.git
# Last modified: 20260812
# Created: 20260802
# Dependencies:
#    bash
#    postgreSQL
#
# Usage:
#     validate_postgres_backup.sh <pixshare_20260813_0605.dump>
#
# ========================================================================== #
set -euo pipefail

BACKUP_FILE="$1"
TEST_DB="restore_test_$(date +%s)"

# Create test database
createdb -h localhost -U postgres "${TEST_DB}"

# Restore backup
pg_restore \
    -h localhost \
    -U postgres \
    -d "${TEST_DB}" \
    --verbose \
    "${BACKUP_FILE}"

RESTORE_STATUS=$?

# Run some verification queries
if [ ${RESTORE_STATUS} -eq 0 ]; then
    TABLE_COUNT=$(psql -h localhost -U postgres -d "${TEST_DB}" -t -c \
        "SELECT count(*) FROM information_schema.tables WHERE table_schema='public';")
    echo "Restore successful. Table count: ${TABLE_COUNT}"
fi

# Clean up test database
dropdb -h localhost -U postgres "${TEST_DB}"

exit ${RESTORE_STATUS}
