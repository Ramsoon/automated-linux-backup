#!/bin/bash

set -Eeuo pipefail

# Email Notification Script

STATUS="${1:-UNKNOWN}"
ARCHIVE_NAME="${2:-N/A}"

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${BASE_DIR}/scripts/config.sh"

# Exit if notifications disabled

if [[ "${EMAIL_ENABLED}" != "true" ]]; then
    exit 0
fi

# Logging

log_info() {
    echo "$(date '+%F %T') [INFO] $1" >> "$LOG_FILE"
}

log_error() {
    echo "$(date '+%F %T') [ERROR] $1" >> "$ERROR_LOG"
}

# Mail Validation

if [[ ! -x "${MAIL_COMMAND}" ]]; then
    log_error "Mail command not found: ${MAIL_COMMAND}"
    exit 0
fi

# System Information

HOSTNAME="$(hostname -f 2>/dev/null || hostname)"
BACKUP_DATE="$(date '+%Y-%m-%d %H:%M:%S')"

# Success Notification

if [[ "${STATUS}" == "SUCCESS" ]]; then

    BACKUP_FILE="${COMPRESSED_DIR}/${ARCHIVE_NAME}"

    if [[ -f "${BACKUP_FILE}" ]]; then
        FILE_SIZE=$(du -sh "${BACKUP_FILE}" | awk '{print $1}')
    else
        FILE_SIZE="Unknown"
    fi

    SUBJECT="[SUCCESS] Backup Completed - ${HOSTNAME}"

    BODY=$(cat <<EOF
Backup completed successfully.

Hostname: ${HOSTNAME}
Date: ${BACKUP_DATE}
Archive: ${ARCHIVE_NAME}
Size: ${FILE_SIZE}

Backup Location:
${BACKUP_FILE}

Retention:
${RETENTION_DAYS} days

EOF
)

# Failure Notification

else

    SUBJECT="[FAILED] Backup Failure - ${HOSTNAME}"

    BODY=$(cat <<EOF
Backup process failed.

Hostname: ${HOSTNAME}
Date: ${BACKUP_DATE}

Please review:

${ERROR_LOG}

EOF
)

fi

# Send Mail

echo "${BODY}" | "${MAIL_COMMAND}" \
    -s "${SUBJECT}" \
    "${EMAIL_TO}" || true

log_info "Notification sent: ${STATUS}"