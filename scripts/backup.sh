#!/bin/bash

set -Eeuo pipefail


# Automated Linux Backup Solution
# Main Orchestrator Script


BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "${BASE_DIR}/scripts/config.sh"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_DIR="${BACKUP_ROOT}/${TIMESTAMP}"

mkdir -p "${BACKUP_DIR}"

log_info() {
    echo "$(date '+%F %T') [INFO] $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo "$(date '+%F %T') [ERROR] $1" | tee -a "$ERROR_LOG"
}

cleanup_on_error() {
    local exit_code=$?

    log_error "Backup process failed with exit code ${exit_code}"

    if [[ -x "${BASE_DIR}/scripts/notify.sh" ]]; then
        "${BASE_DIR}/scripts/notify.sh" "FAILED"
    fi

    exit "${exit_code}"
}

trap cleanup_on_error ERR

log_info "=================================================="
log_info "Backup process started"
log_info "Backup directory: ${BACKUP_DIR}"


# PostgreSQL Backup


log_info "Starting PostgreSQL backup"

"${BASE_DIR}/scripts/postgres_backup.sh" "${BACKUP_DIR}"

log_info "PostgreSQL backup completed"


# File Backups


for dir in "${BACKUP_PATHS[@]}"
do
    dir_name=$(basename "$dir")

    log_info "Backing up ${dir}"

    tar -cpf \
        "${BACKUP_DIR}/${dir_name}.tar" \
        "$dir"

    log_info "${dir_name} archived"
done

# Compression


ARCHIVE_NAME="backup-${TIMESTAMP}.tar.gz"

log_info "Compressing backup"

tar -czf \
    "${COMPRESSED_DIR}/${ARCHIVE_NAME}" \
    -C "${BACKUP_ROOT}" \
    "${TIMESTAMP}"

log_info "Compression completed"

# Upload to S3

log_info "Uploading backup to S3"

"${BASE_DIR}/scripts/upload_s3.sh" \
"${COMPRESSED_DIR}/${ARCHIVE_NAME}"

log_info "S3 upload completed"

# Cleanup old backups

log_info "Running retention cleanup"

"${BASE_DIR}/scripts/cleanup.sh"

# Success Notification

"${BASE_DIR}/scripts/notify.sh" \
"SUCCESS" \
"${ARCHIVE_NAME}"

log_info "Backup completed successfully"
log_info "=================================================="