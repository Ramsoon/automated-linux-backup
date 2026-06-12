#!/bin/bash

set -Eeuo pipefail

# Backup Cleanup Script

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

for dir in "$BACKUP_ROOT" "$COMPRESSED_DIR"
do
    if [[ ! -d "$dir" ]]; then
        log_error "Directory does not exist: $dir"
        exit 1
    fi
done

log_info "Starting cleanup process"

# Remove Old Backup Directories

find "$BACKUP_ROOT" \
    -mindepth 1 \
    -maxdepth 1 \
    -type d \
    -mtime +"$RETENTION_DAYS" \
    ! -name "compressed" \
    -print \
    -exec rm -rf {} \;

# Remove Old Compressed Archives

find "$COMPRESSED_DIR" \
    -type f \
    -name "*.tar.gz" \
    -mtime +"$RETENTION_DAYS" \
    -print \
    -delete

# Optional S3 Cleanup

if [[ "${S3_RETENTION_ENABLED}" == "true" ]]; then

    log_info "Starting S3 retention cleanup"

    CUTOFF_DATE=$(date -u -d "${S3_RETENTION_DAYS} days ago" '+%Y-%m-%dT%H:%M:%SZ')

    aws s3api list-objects-v2 \
        --bucket "${S3_BUCKET}" \
        --prefix "${S3_PREFIX}/" \
        --query "Contents[?LastModified<=\`${CUTOFF_DATE}\`].[Key]" \
        --output text |
    while read -r OBJECT_KEY
    do
        [[ -z "$OBJECT_KEY" ]] && continue

        aws s3 rm "s3://${S3_BUCKET}/${OBJECT_KEY}"

        log_info "Deleted S3 object: ${OBJECT_KEY}"
    done
fi

log_info "Cleanup process completed"