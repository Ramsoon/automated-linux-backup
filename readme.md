# Automated Linux Backup Solution

A production-oriented Linux backup and disaster recovery solution built with Bash, Cron, PostgreSQL utilities, and AWS S3.

This project automates database backups, filesystem backups, compression, cloud archival, retention management, and backup validation to improve system reliability and recovery readiness.

---

## Features

* Automated PostgreSQL backups using `pg_dump`
* Automatic PostgreSQL database discovery
* Filesystem backups of critical directories
* Backup compression using `tar` and `gzip`
* AWS S3 cloud backup storage
* Email notifications for backup success/failure
* Automated retention and cleanup policies
* Backup integrity validation
* Disaster recovery documentation
* Cron-based scheduling
* Structured logging

---

## Project Structure

```text
automated-linux-backup/
│
├── scripts/
│   ├── backup.sh
│   ├── config.sh
│   ├── postgres_backup.sh
│   ├── upload_s3.sh
│   ├── cleanup.sh
│   └── notify.sh
│
├── tests/
│   └── restore_test.sh
│
├── cron/
│   └── backup-cron.txt
│
├── docs/
│   ├── architecture.md
│   ├── setup-guide.md
│   └── disaster-recovery.md
│
├── .gitignore
└── README.md
```

---

## Architecture

```text
                 +----------------+
                 | Cron Scheduler |
                 +--------+-------+
                          |
                          v
                  +-------+--------+
                  | backup.sh      |
                  +-------+--------+
                          |
          +---------------+---------------+
          |                               |
          v                               v
 +--------+--------+           +----------+---------+
 | PostgreSQL Dump |           | File Backup        |
 | pg_dump         |           | /etc /var/www      |
 +--------+--------+           +----------+---------+
          |                               |
          +---------------+---------------+
                          |
                          v
                +---------+---------+
                | Compression       |
                | tar.gz            |
                +---------+---------+
                          |
                          v
                +---------+---------+
                | Upload to S3      |
                +---------+---------+
                          |
                          v
                +---------+---------+
                | Notification      |
                +---------+---------+
                          |
                          v
                +---------+---------+
                | Cleanup           |
                +-------------------+
```

---

## Technologies Used

| Technology | Purpose               |
| ---------- | --------------------- |
| Bash       | Automation scripting  |
| PostgreSQL | Database backups      |
| Cron       | Scheduling            |
| AWS S3     | Backup storage        |
| AWS CLI    | Cloud integration     |
| Logrotate  | Log management        |
| Mailutils  | Email notifications   |
| Linux      | Operating environment |

---

## Prerequisites

Install required packages:

### Ubuntu / Debian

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

## Configuration

### Create Configuration Files

```bash
cp config/backup.conf.example config/backup.conf
cp config/email.conf.example config/email.conf
```

### PostgreSQL Authentication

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

### Configure AWS

```bash
aws configure
```

Verify:

```bash
aws sts get-caller-identity
```

---

## Running a Backup

Execute manually:

```bash
./scripts/backup.sh
```

Example output:

```text
[INFO] Backup process started
[INFO] PostgreSQL backup completed
[INFO] Compression completed
[INFO] S3 upload completed
[INFO] Backup completed successfully
```

---

## Backup Validation

Validate a backup archive:

```bash
./tests/restore_test.sh \
/opt/backup/backups/compressed/backup-2026-06-12_01-00-00.tar.gz
```

This verifies:

* Archive integrity
* Extraction success
* PostgreSQL dump validity

---

## Scheduling with Cron

Edit cron:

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

## Example Backup Layout

```text
/opt/backup/backups/

├── 2026-06-12_01-00-00/
│   ├── database/
│   │   ├── postgres_globals.sql
│   │   ├── app_db.dump
│   │   └── billing_db.dump
│   │
│   ├── etc.tar
│   ├── home.tar
│   └── var-www.tar
│
└── compressed/
    └── backup-2026-06-12_01-00-00.tar.gz
```

---

## Recovery Process

### Download Backup

```bash
aws s3 cp \
s3://your-backup-bucket/daily/backup.tar.gz .
```

### Extract

```bash
tar -xzf backup.tar.gz
```

### Restore Database

```bash
createdb app_db

pg_restore \
--clean \
--if-exists \
--dbname app_db \
app_db.dump
```

For detailed recovery procedures, see:

```text
docs/disaster-recovery.md
```

---

## Security Considerations

* Database passwords are not stored in scripts
* PostgreSQL authentication uses `.pgpass`
* AWS credentials are managed externally
* IAM permissions should follow least privilege
* Backup validation is included
* Retention policies prevent storage exhaustion

---

## Future Improvements

* GPG backup encryption
* Slack notifications
* Microsoft Teams notifications
* AWS SNS integration
* S3 Lifecycle Policies
* Systemd timers
* Multi-region backup replication
* Automated restore drills

---

## Skills Demonstrated

* Linux Administration
* Bash Scripting
* PostgreSQL Administration
* AWS S3
* Cron Scheduling
* Backup and Recovery
* Disaster Recovery Planning
* Logging and Monitoring
* Infrastructure Automation

---

## Author

Sadiq Abdulrahaman

DevOps Engineer | Linux Administrator | Cloud Enthusiast
