#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: backup_postgres.sh
# Description:
#        Back up PostgreSQL databases to a directory on the local system
#
# Source : http://www.github.com/kevinbowen777/toolbox.git
# Last modified: 20260802
# Created: 20260729
# Dependencies:
#    bash
#    pg_dump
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

PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-backup_user}"
RETENTION_DAYS=30
LOG_FILE="/var/log/postgresql/backup_cron.log"
ALERT_EMAIL="dba@leeuin.cool"
PGDATABASES=(
    bookstore
    cheese
    django-api-blog
    django-api-library
    django-blog
    django-polls
    django-shop
    django-start
    django-todo
    djapi-blog
    djapi-library
    djapi-todo
    learning-log
    library
    message-board
    news
    pastebin-drf-api
    pixshare
)

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "${LOG_FILE}"
}

# Alert function
send_alert() {
    local subject="$1"
    local message="$2"
    printf '%b\n' "${message}" | mail -s "[PostgreSQL Backup: LOCAL] ${subject}" "${ALERT_EMAIL}" 2>/dev/null || true
}

# Create timestamp for filename
TIMESTAMP=$(date +%Y%m%d_%H%M)
# Ensure backup directory exists
mkdir -p "${BACKUP_DIR}"
# Create backup
printf "Backing up %s databases to %s...\n\n" "${#PGDATABASES[@]}" "${BACKUP_DIR}"
log "Starting backup to ${BACKUP_DIR}"

BACKUP_SUCCESS=true
BACKUP_SUMMARY=""

for PROJECT in "${PGDATABASES[@]}"; do
    [ -z "${PROJECT}" ] && continue

    BACKUP_FILENAME="${PROJECT}_${TIMESTAMP}.dump"
    BACKUP_FULLPATH="${BACKUP_DIR}/${PROJECT}_${TIMESTAMP}.dump"

    if pg_dump \
        -h "${PGHOST}" \
        -p "${PGPORT}" \
        -U "${PGUSER}" \
        -Fc \
        -f "${BACKUP_FULLPATH}" \
        "${PROJECT}" 2>> "${LOG_FILE}"; then
        log "Backing up database: ${PROJECT}"

        # Get backup size
        BACKUP_SIZE=$(du -h "${BACKUP_FULLPATH}" | cut -f1)

        log "SUCCESS: ${BACKUP_FILENAME} - Size: ${BACKUP_SIZE}"
        BACKUP_SUMMARY="\t${BACKUP_SUMMARY}\n${PROJECT}: ${BACKUP_SIZE}"
    else
        echo "ERROR: Backup failed!" >&2
        log "FAILED: ${PROJECT} backup failed"
        BACKUP_SUCCESS=false
        BACKUP_SUMMARY="${BACKUP_SUMMARY}\n${PROJECT}: FAILED"
        exit 1
    fi
done

# Send notification
if [ "${BACKUP_SUCCESS}" = true ]; then
    send_alert "SUCCESS" "Backup completed successfully.\n\nSummary:${BACKUP_SUMMARY}\n"
else
    send_alert "FAILURE" "Back completed with errors. Check logs at ${LOG_FILE}"
fi

# log "Backup process completed"
log "Completed backup to ${BACKUP_DIR}"

# Delete backups older than retention period
log "Cleaning up backups older than ${RETENTION_DAYS} days"
OLD_DATABASES=$(find "${BACKUP_DIR}" -name "*.dump" -mtime +${RETENTION_DAYS} | wc -l)
find "${BACKUP_DIR}" -name "*.dump" -mtime +${RETENTION_DAYS} -delete

log "Cleaned up ${OLD_DATABASES} backups older than ${RETENTION_DAYS} days."
# printf "\nCleaned up %s backups older than %s days." "${OLD_DATABASES}" "${RETENTION_DAYS}"
# echo "Cleaned up ${OLD_DATABASES} backups older than ${RETENTION_DAYS} days"
