# Setup Guide

## Prerequisites

Install required packages:

Ubuntu/Debian:

```bash
sudo apt update

sudo apt install -y \
postgresql-client \
awscli \
mailutils \
tar \
gzip
```

---

## Create Project Directories

```bash
sudo mkdir -p /opt/backup

sudo chown -R $USER:$USER /opt/backup
```

---

## Clone Repository

```bash
git clone https://github.com/Ramsoon/automated-linux-backup.git

cd automated-linux-backup
```

---

## Configure PostgreSQL Authentication

Create:

```bash
~/.pgpass
```

Example:

```text
localhost:5432:*:postgres:StrongPassword
```

Set permissions:

```bash
chmod 600 ~/.pgpass
```

---

## Configure AWS

```bash
aws configure
```

Verify:

```bash
aws sts get-caller-identity
```

---

## Configure Backup Settings

Edit:

```text
config/backup.conf
```

Configure:

* Backup directories
* S3 bucket
* Retention period
* PostgreSQL settings

---

## Configure Email Notifications

Edit:

```text
config/email.conf
```

Configure:

* Recipient address
* Mail command
* Notification preferences

---

## Test Backup

Run:

```bash
./scripts/backup.sh
```

Verify:

```bash
ls -lah /opt/backup/backups
```

---

## Configure Cron

Edit:

```bash
crontab -e
```

Example:

```cron
0 1 * * * /opt/backup/scripts/backup.sh
```

Verify:

```bash
crontab -l
```

---

## Test Recovery Validation

```bash
./tests/restore_test.sh \
/opt/backup/backups/compressed/backup-file.tar.gz
```

---

## Verify S3 Upload

```bash
aws s3 ls s3://your-bucket-name/
```
