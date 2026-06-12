# Disaster Recovery Guide

## Purpose

This document describes the recovery procedures for restoring data from backups created by the Automated Linux Backup Solution.

---

## Recovery Objectives

### Recovery Point Objective (RPO)

Target:

```text
24 hours
```

Maximum acceptable data loss:

```text
One backup cycle
```

---

### Recovery Time Objective (RTO)

Target:

```text
Less than 2 hours
```

Depending on backup size and infrastructure.

---

## Recovery Scenarios

### Database Corruption

Restore PostgreSQL database from backup.

### Application Data Loss

Restore filesystem backups.

### Complete Server Failure

Provision a new server and restore all backup components.

---

## Retrieve Backup

Download from S3:

```bash
aws s3 cp \
s3://linux-backup-bucket/daily/backup.tar.gz \
.
```

---

## Extract Archive

```bash
tar -xzf backup.tar.gz
```

---

## Restore PostgreSQL Globals

```bash
psql -U postgres \
-f postgres_globals.sql
```

---

## Restore Database

```bash
createdb app_db

pg_restore \
--clean \
--if-exists \
--dbname app_db \
app_db.dump
```

---

## Restore Files

Example:

```bash
tar -xpf etc.tar \
-C /
```

Restore only after validating target paths.

---

## Validation

Verify database:

```bash
psql app_db -c "\dt"
```

Verify services:

```bash
systemctl status postgresql
```

Verify application:

```bash
curl http://localhost/health
```

---

## Recovery Checklist

* Download backup
* Verify archive integrity
* Restore PostgreSQL globals
* Restore PostgreSQL databases
* Restore application files
* Verify services
* Verify application health checks
* Document recovery results

---

## Recovery Testing

Recovery validation should be executed regularly using:

```bash
tests/restore_test.sh
```

A backup is considered trustworthy only after successful restoration testing.
