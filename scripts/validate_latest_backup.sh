#!/bin/bash

set -euo pipefail

LATEST_BACKUP=$(find /opt/backup/backups/compressed \
    -type f \
    -name "*.tar.gz" \
    | sort \
    | tail -n 1)

if [[ -z "${LATEST_BACKUP}" ]]; then
    exit 1
fi

/opt/backup/tests/restore_test.sh "${LATEST_BACKUP}"