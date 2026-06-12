#!/bin/bash

set -Eeuo pipefail

# PostgreSQL Backup Script

BACKUP_DIR="${1:-}"

if [[ -z "$BACKUP_DIR" ]]; then
    echo "Usage: $0 <backup_directory>"
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${BASE_DIR}/scripts/config.sh"

mkdir -p "${BACKUP_DIR}/database"

log_info() {
    echo "$(date '+%F %T') [INFO] $1" >> "$LOG_FILE"
}

log_error() {
    echo "$(date '+%F %T') [ERROR] $1" >> "$ERROR_LOG"
}

log_info "Starting PostgreSQL backup"

# Verify PostgreSQL client tools
if ! command -v pg_dump >/dev/null 2>&1; then
    log_error "pg_dump command not found"
    exit 1
fi

if ! command -v pg_dumpall >/dev/null 2>&1; then
    log_error "pg_dumpall command not found"
    exit 1
fi

# Global Objects Backup

GLOBAL_FILE="${BACKUP_DIR}/database/postgres_globals.sql"

log_info "Backing up PostgreSQL global objects"

pg_dumpall \
    --globals-only \
    --username="${PG_USER}" \
    --host="${PG_HOST}" \
    --port="${PG_PORT}" \
    > "${GLOBAL_FILE}"

# Database Backups

for DB in "${POSTGRES_DATABASES[@]}"
do
    OUTPUT_FILE="${BACKUP_DIR}/database/${DB}.dump"

    log_info "Backing up database: ${DB}"

    pg_dump \
        --format=custom \
        --blobs \
        --verbose \
        --username="${PG_USER}" \
        --host="${PG_HOST}" \
        --port="${PG_PORT}" \
        --dbname="${DB}" \
        --file="${OUTPUT_FILE}"

    log_info "Database backup completed: ${DB}"
done

# Integrity Checks

for DB in "${POSTGRES_DATABASES[@]}"
do
    FILE="${BACKUP_DIR}/database/${DB}.dump"

    if [[ ! -s "$FILE" ]]; then
        log_error "Backup validation failed: ${FILE} is empty"
        exit 1
    fi
done

log_info "PostgreSQL backup completed successfully"