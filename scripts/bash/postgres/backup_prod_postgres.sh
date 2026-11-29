#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: backup_prod_postgres.sh
# Description:
#        Back up PostgreSQL databases to a directory on the local system
#
#        This script creates a skeleton file for bash scripts
#
# Source : http://www.github.com/kevinbowen777/toolbox.git
# Last modified: 20261009
# Created: 20260805
# Dependencies:
#    bash
#    pg_dump
#    pg_restore
#
# ========================================================================== #
set -euo pipefail

DAY=$(date | awk '{print $3}')

# Alternate backup location based on even/odd day
if [[ $((DAY % 2)) -eq 0 ]]; then
  BACKUP_DIR="/home/kbowen/storage2/archive/db_backups"
else
  BACKUP_DIR="/home/kbowen/storage/archive/db_backups"
fi

# PGHOST="${PGHOST:-leeuin}"
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-backup_user}"
PGGLOBALUSER="${PGGLOBALUSER:-postgres}"
RETENTION_DAYS=180
LOG_FILE="/var/log/postgresql/prod_backup_cron.log"
ALERT_EMAIL="dba@leeuin.cool"

# Get list of databases (excluding templates)
# NOTE: '\timing off' should be set in .psqlrc
mapfile -t DATABASES < <(psql -h "${PGHOST}" -p "${PGPORT}" -U "${PGUSER}" -d postgres -At -c \
    "SELECT datname FROM pg_database WHERE datistemplate = false AND datname != 'postgres' AND datname NOT SIMILAR TO '%test_%' ORDER BY datname;")

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "${LOG_FILE}"
}

# Alert function
send_alert() {
    local subject="$1"
    local message="$2"
    printf '%b\n' "${message}" | mail -s "[PostgreSQL Backup: PROD] ${subject}" "${ALERT_EMAIL}" 2>/dev/null || true
}

# Create backup directory
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
DAILY_DIR="${BACKUP_DIR}/${TIMESTAMP}"
mkdir -p "${DAILY_DIR}"

log "Starting backup to ${DAILY_DIR}"

BACKUP_SUCCESS=true
BACKUP_SUMMARY=""

for DB in "${DATABASES[@]}"; do
    [ -z "${DB}" ] && continue

    BACKUP_FILE="${DAILY_DIR}/${DB}.dump"
    log "Backing up database: ${DB}"

    START_TIME=$(date +%s)

    #Create backup with compression
    if pg_dump \
        -h "${PGHOST}" \
        -p "${PGPORT}" \
        -U "${PGUSER}" \
        -Fc \
        --verbose \
        -f "${BACKUP_FILE}" \
        "${DB}" 2>> "${LOG_FILE}"; then

        END_TIME=$(date +%s)
        DURATION=$((END_TIME - START_TIME))
        BACKUP_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)

        log "SUCCESS: ${DB} - Size: ${BACKUP_SIZE}, Duration: ${DURATION}s"
        BACKUP_SUMMARY="${BACKUP_SUMMARY}\n${DB}: ${BACKUP_SIZE} (${DURATION}s)"

        # Verify the backup
        if pg_restore --list "${BACKUP_FILE}" > /dev/null 2>&1; then
            log "VERIFIED: ${DB} backup is readable"
        else
            log "WARNING: ${DB} backup verification failed"
            BACKUP_SUCCESS=false
        fi
    else
        log "FAILED: ${DB} backup failed"
        BACKUP_SUCCESS=false
        BACKUP_SUMMARY="${BACKUP_SUMMARY}\n${DB}: FAILED"
    fi
done

# Also backup global objects (roles, tablespaces)
log "Backing up global objects"
GLOBALS_FILE="${DAILY_DIR}/globals.sql"
if pg_dumpall \
    -h "${PGHOST}" \
    -p "${PGPORT}" \
    -U "${PGGLOBALUSER}" \
    --globals-only \
    -f "${GLOBALS_FILE}" 2>> "${LOG_FILE}"; then
    log "SUCCESS: Global objects backed up"
else
    log "FAILED: Global objects backup failed"
    BACKUP_SUCCESS=false
fi

# Calculate total backup size
TOTAL_SIZE=$(du -sh "${DAILY_DIR}" | cut -f1)
log "Total backup size: ${TOTAL_SIZE}"

# Clean up old backups
log "Cleaning up backups older than ${RETENTION_DAYS} days"
find "${BACKUP_DIR}" -mindepth 1 -maxdepth 1 -type d -mtime +${RETENTION_DAYS} -exec rm -rf {} \;

# Send notification
if [ "${BACKUP_SUCCESS}" = true ]; then
    send_alert "SUCCESS" "Backup completed successfully.\n\nSummary:\t${BACKUP_SUMMARY}\n\nTotal size: ${TOTAL_SIZE}"
else
    send_alert "FAILURE" "Back completed with errors. Check logs at ${LOG_FILE}"
fi

log "Backup process completed"
