#!/bin/bash

set -Eeuo pipefail

# Upload Backup Archive to AWS S3

BACKUP_FILE="${1:-}"

if [[ -z "${BACKUP_FILE}" ]]; then
    echo "Usage: $0 <backup_file>"
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${BASE_DIR}/scripts/config.sh"

# Logging

log_info() {
    echo "$(date '+%F %T') [INFO] $1" >> "$LOG_FILE"
}

log_error() {
    echo "$(date '+%F %T') [ERROR] $1" >> "$ERROR_LOG"
}

# Validation

if [[ ! -f "${BACKUP_FILE}" ]]; then
    log_error "Backup file not found: ${BACKUP_FILE}"
    exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
    log_error "AWS CLI not installed"
    exit 1
fi

# Upload

FILE_NAME=$(basename "${BACKUP_FILE}")

if [[ -n "${S3_PREFIX}" ]]; then
    S3_DESTINATION="s3://${S3_BUCKET}/${S3_PREFIX}/${FILE_NAME}"
else
    S3_DESTINATION="s3://${S3_BUCKET}/${FILE_NAME}"
fi

log_info "Uploading ${FILE_NAME} to ${S3_DESTINATION}"

aws s3 cp \
    "${BACKUP_FILE}" \
    "${S3_DESTINATION}" \
    --only-show-errors

# Verification


aws s3 ls "${S3_DESTINATION}" >/dev/null

log_info "Upload completed successfully: ${FILE_NAME}"