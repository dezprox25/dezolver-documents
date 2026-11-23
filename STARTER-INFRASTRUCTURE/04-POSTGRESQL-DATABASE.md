# 04 — PostgreSQL Database (Amazon RDS)

## 1. Service selection

**Use:** Amazon RDS for PostgreSQL.

DEZOLVER uses **PostgreSQL 17** (OWN-1.10). PostgreSQL holds business state, the transactional outbox, the submission/job queue (OWN-1.4) and atomic rate-limit and OTP/request-tracking state while Redis is deferred (OWN-1.9); it is the only durable store. RDS provides managed backups, storage controls and Multi-AZ options. Do not migrate the platform to MongoDB or create one database per module for this starter.

## 2. Starter DB instance values

Create a DB instance in ap-south-1:

| Console field | Starter selection |
|---|---|
| Creation method | Standard create |
| Engine | PostgreSQL |
| Engine version | PostgreSQL 17, latest supported minor version offered in Mumbai (OWN-1.10) |
| Template | Dev/Test for disposable demo; Production for real-data pilot |
| Instance identifier | dezolver-demo-db |
| Master username | Non-default administrative name, e.g. dbadmin |
| Master password | Generated strong secret stored in Secrets Manager |
| Instance class | db.t4g.medium or larger (**provisional**, OWN-14.2); confirm offered for engine/version in region |
| Availability | Single-AZ for disposable demo only |
| Storage type | General Purpose SSD (gp3) |
| Allocated storage | 20 GiB |
| Storage autoscaling | Enabled |
| Maximum storage threshold | 100 GiB |
| Storage encryption | Enabled; AWS-managed KMS key or approved customer-managed key |
| VPC | dezolver-demo-vpc |
| DB subnet group | Private Data A + Private Data B |
| Public access | No |
| Security group | sg-dezolver-db; inbound 5432 only from API/worker SGs |
| Initial database | dezolver |
| Backup retention | 7 days for demo; choose longer policy for pilot/production |
| Backup window | Low-usage period, if selectable |
| Maintenance window | Planned low-usage period |
| Auto minor version upgrade | Enabled after staging compatibility checks |
| Deletion protection | ON for valuable/real data; OFF only for explicitly disposable demo after acknowledging deletion risk |
| Performance Insights / Database Insights | Enable only the budget-appropriate option offered in console |
| Log exports | PostgreSQL and upgrade logs to CloudWatch where useful |

**Version note:** PostgreSQL 17 is the decided version for demo and v1 (OWN-1.10). Do not pin an obsolete patch release. Select the latest supported RDS PostgreSQL 17 minor offered in Mumbai, test extensions/migrations and schedule major upgrades separately. Local development and CI use the same major version.

## 3. Why db.t4g.medium or larger

OWN-14.2 sets the demo load-test target at **500 active users and 150 simultaneous submission requests** and the provisional database class at `db.t4g.medium` (a burstable class with 2 vCPU and 4 GiB memory) or larger. The class is **provisional** until realistic load testing confirms database capacity together with API performance and Judge0 execution concurrency. CPU credits, connections (including queue-claiming workers) and sustained load must be observed during the test; resize from the measured results.

The earlier `db.t4g.small` / `db.t4g.micro` starter options are below the OWN-14.2 provisional minimum and are not used for the demo load test.

## 4. Storage settings

- gp3 General Purpose SSD; do not select Provisioned IOPS unless measurements require it.
- Start at 20 GiB.
- Enable storage autoscaling, max 100 GiB.
- Alert on FreeStorageSpace.
- RDS autoscaling increases allocated storage and does not automatically shrink it; review the max threshold before growth.
- Do not store PDFs, images, videos or other large uploads in the DB volume.

## 5. Network and TLS

- Publicly accessible = No.
- DB subnet group includes two private data subnets in separate AZs.
- Inbound TCP 5432 only from API and worker security groups.
- No inbound 0.0.0.0/0 rule.
- Enforce TLS from application to PostgreSQL and verify the RDS CA certificate according to the driver configuration.
- Store password in Secrets Manager.
- Use separate application and migration/admin credentials. The application must not connect as the RDS master user.

## 6. Database roles and migration process

Suggested logical roles:
- dezolver_app: runtime permissions on required schemas/tables only.
- dezolver_migrator: DDL/migration permission, used only by the controlled CI/CD migration task.
- dezolver_readonly: optional reporting access.
- RDS master: break-glass administration, not normal application runtime.

Do not finalize table definitions from this infrastructure guide. The target schema blueprint and migration register in the functional docs remain planning-only. M1–M18 decisions determine the physical schema.

## 7. Connection management

- Use a finite connection pool per task for the Kysely typed query layer (OWN-1.3, OWN-12.1).
- Set connection and statement timeouts.
- Calculate total API + worker connections before choosing pool sizes, including connections held by queue-claiming workers.
- Do not carry forward the legacy app documentation's pool size of 100.
- Consider RDS Proxy only if connection churn/scale justifies its fixed cost and driver/authentication behavior is verified.
- Run migrations once as a controlled deployment job, not on every API task startup.

Connection budget:

~~~text
total possible connections =
(API tasks × API pool)
+ (submission workers × worker pool)
+ (platform workers × worker pool)
+ migration/admin reserve
~~~

## 8. Backup and recovery

Disposable demo:
- Automated backups ON.
- Retention 7 days.
- Snapshot before risky schema work.
- Test point-in-time restore into a separate temporary DB.

Real-data pilot:
- Multi-AZ deployment ON.
- Deletion protection ON.
- Backup retention per approved RPO/legal retention; pilot engineering targets are RPO 24 h and RTO 8 h (OWN-5.4).
- Because the job queue and outbox live in this database, a restore also restores queue state; workers must recover expired leases after restore.
- Snapshot/restore runbook and regular restore drills.
- Restrict snapshot and restore permissions.

RDS Multi-AZ instance deployment maintains standby capacity in another AZ for failover; the standby is not a read scaling target. Read replicas are a separate read scaling decision.

## 9. What to monitor

CPU, CPU credit balance where relevant, FreeableMemory, DatabaseConnections, FreeStorageSpace, read/write latency, IOPS, database load, slow queries, deadlocks, transaction duration, backup status and maintenance events. For the PostgreSQL queue also monitor pending rows and oldest pending age per College, expired leases, retry/DLQ row counts, outbox lag and table/index bloat on queue tables (autovacuum).

Do not add a read replica just because enrollment grows. First optimize queries/indexes and connection pools, then scale the primary vertically. Add a replica only for measured read load and an understood replication-lag model.

## 10. References

- [Create an RDS DB instance](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_CreateDBInstance.html)
- [RDS PostgreSQL](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html)
- [RDS storage and gp3](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Storage.html)
- [RDS storage autoscaling](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIOPS.Autoscaling.html)
- [PostgreSQL 17 `SELECT … FOR UPDATE SKIP LOCKED`](https://www.postgresql.org/docs/17/sql-select.html#SQL-FOR-UPDATE-SHARE)
- [RDS automated backups and restore](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)
- [RDS Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.html)
- [RDS DB instance classes](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.DBInstanceClass.Types.html)
