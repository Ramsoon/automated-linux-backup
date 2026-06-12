#!/bin/bash

# Global Configuration

# Base project directory
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Backup Locations

BACKUP_ROOT="${PROJECT_ROOT}/backups"
COMPRESSED_DIR="${BACKUP_ROOT}/compressed"

# Logging

LOG_DIR="${PROJECT_ROOT}/logs"

LOG_FILE="${LOG_DIR}/backup.log"
ERROR_LOG="${LOG_DIR}/error.log"


# Backup Sources


BACKUP_PATHS=(
    "/etc"
    "/home"
    "/var/www"
)


# Retention Policy

RETENTION_DAYS=30

# PostgreSQL Configuration

PG_HOST="localhost"
PG_PORT="1705"
PG_USER="postgres"


# Auto-discover databases
#AUTO_DISCOVER_DATABASES=true

#  (Manual)
POSTGRES_DATABASES=(
    "app_db"
    "billing_db"
)

# AWS S3 Configuration

S3_BUCKET="linux-backup-bucket"

# Optional path within bucket
S3_PREFIX="daily-backups"

AWS_REGION="eu-west-2"

# Email Notification Configuration

EMAIL_ENABLED=true

EMAIL_TO="sadiqabdulrahman00880@gmail.com"
EMAIL_FROM="backup-server@cleantest.com"

MAIL_COMMAND="/usr/bin/mail"

# Required Directories

mkdir -p "${BACKUP_ROOT}"
mkdir -p "${COMPRESSED_DIR}"
mkdir -p "${LOG_DIR}"

# retention policy cleanup
RETENTION_DAYS=30

#  S3 retention
S3_RETENTION_ENABLED=false
S3_RETENTION_DAYS=90