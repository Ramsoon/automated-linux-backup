#!/bin/bash

set -Eeuo pipefail

# Restore Validation Script

ARCHIVE_FILE="${1:-}"

if [[ -z "${ARCHIVE_FILE}" ]]; then
    echo "Usage: $0 <backup_archive.tar.gz>"
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${BASE_DIR}/scripts/config.sh"

# Logging

log_info() {
    echo "$(date '+%F %T') [INFO] $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo "$(date '+%F %T') [ERROR] $1" | tee -a "$ERROR_LOG"
}

# Validation

if [[ ! -f "${ARCHIVE_FILE}" ]]; then
    log_error "Archive not found: ${ARCHIVE_FILE}"
    exit 1
fi

if ! command -v pg_restore >/dev/null 2>&1; then
    log_error "pg_restore command not found"
    exit 1
fi

# Create Temporary Workspace

TEMP_DIR=$(mktemp -d)

cleanup() {
    rm -rf "${TEMP_DIR}"
}

trap cleanup EXIT

# Verify Archive Integrity

log_info "Verifying archive integrity"

tar -tzf "${ARCHIVE_FILE}" >/dev/null

log_info "Archive integrity check passed"

# Extract Archive

log_info "Extracting archive"

tar -xzf "${ARCHIVE_FILE}" -C "${TEMP_DIR}"

# Locate Database Dumps

DATABASE_DIR=$(find "${TEMP_DIR}" -type d -name database | head -n 1)

if [[ -z "${DATABASE_DIR}" ]]; then
    log_error "Database backup directory not found"
    exit 1
fi

log_info "Database backup directory found"

# Validate PostgreSQL Dumps

DUMP_COUNT=0

while IFS= read -r DUMP_FILE
do
    ((DUMP_COUNT+=1))

    log_info "Validating dump: $(basename "${DUMP_FILE}")"

    pg_restore --list "${DUMP_FILE}" >/dev/null

    log_info "Dump validation passed"

done < <(find "${DATABASE_DIR}" -type f -name "*.dump")

if [[ "${DUMP_COUNT}" -eq 0 ]]; then
    log_error "No PostgreSQL dump files found"
    exit 1
fi

# Summary

log_info "=================================================="
log_info "Restore validation successful"
log_info "Archive: ${ARCHIVE_FILE}"
log_info "Validated Dumps: ${DUMP_COUNT}"
log_info "=================================================="