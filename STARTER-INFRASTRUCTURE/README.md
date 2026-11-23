# DEZOLVER Starter Infrastructure Blueprint

**Document set:** Demo and First-College Infrastructure Specification  
**Target cloud:** Amazon Web Services (AWS)  
**Primary region:** Asia Pacific (Mumbai) — `ap-south-1`  
**Architecture:** Modular monolith + ECS workers + managed PostgreSQL 17 (including the job queue) + private object storage + self-hosted Judge0 CE on EC2  
**Status:** Recommended starter baseline — validate prices, quotas and service availability in the AWS account before provisioning  
**Reviewed:** 11 November 2026; realigned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), which takes precedence over this folder (OWN-1.12). Session 12 follow-ups resolved by OWN-12.1–OWN-12.16 and OWN-12.3a (Baseline §11). Updated 23 November 2026 for Baseline §12: provisional demo sizing and load-test target (OWN-14.2), Judge0 cleanup after persistence (OWN-13.8).

## 1. Purpose

This folder defines the exact recommended starter infrastructure for the DEZOLVER demo and first controlled college pilot. It covers the AWS account, region, network, frontend, API, workers, database, cache, queue, file storage, Judge0 integration, security, backups, cost controls and growth path.

It is deliberately a **small starting profile**, not a fixed capacity limit. The pilot engineering targets are 1–3 Colleges, up to 2,000 Students per College and up to 300 concurrent Students in one live contest (OWN-5.4), but there is no application-level student maximum. Cloud task counts, database capacity and storage thresholds are operational safeguards that can be increased independently of enrollment policy.

## 2. Read in order

| Order | Document | Purpose |
|---:|---|---|
| 1 | [01 — Starter Reference Architecture](./01-STARTER-REFERENCE-ARCHITECTURE.md) | Exact starter services, sizes, topology and key decisions |
| 2 | [02 — AWS Account, Region and Network](./02-AWS-ACCOUNT-AND-NETWORK.md) | Account security, Mumbai region, VPC, subnets and security groups |
| 3 | [03 — Frontend, API and Compute](./03-FRONTEND-API-AND-COMPUTE.md) | S3/CloudFront, ECS Fargate, ALB, ECR, task sizing and deployment |
| 4 | [04 — PostgreSQL Database](./04-POSTGRESQL-DATABASE.md) | RDS settings, PostgreSQL configuration, access, backups and migration |
| 5 | [05 — File and Object Storage](./05-FILE-AND-OBJECT-STORAGE.md) | S3 buckets, student documents, certificates, uploads and access |
| 6 | [06 — Cache, Queues and Judge0](./06-CACHE-QUEUES-AND-JUDGE0.md) | Optional ElastiCache, PostgreSQL queue, worker flow and the Judge0 EC2 host design |
| 7 | [07 — Security, Backup and Monitoring](./07-SECURITY-BACKUP-AND-MONITORING.md) | IAM, secrets, encryption, audit, alerts and recovery |
| 8 | [08 — Provisioning Checklist](./08-PROVISIONING-CHECKLIST.md) | Console-by-console build order and verification |
| 9 | [09 — Cost, Scaling and Operations](./09-COST-SCALING-AND-OPERATIONS.md) | Cost controls, capacity growth and operational runbooks |
| 10 | [10 — Official References](./10-OFFICIAL-REFERENCES.md) | Official AWS, PostgreSQL and Judge0 documentation and pricing links |

## 3. Executive recommendation

| Layer | Starter selection |
|---|---|
| AWS region | `ap-south-1` (Mumbai) |
| Frontend | React + Vite + TypeScript SPA (Tailwind CSS + shadcn/ui) on private S3 origin + CloudFront + Origin Access Control (OWN-1.11) |
| API | NestJS on Amazon ECS on AWS Fargate; Linux container (OWN-1.2) |
| API task | 1 vCPU / 2 GiB memory; desired count 2 (**provisional**, OWN-14.2) |
| Load balancer | Application Load Balancer; HTTPS listener |
| Workers | Two ECS Fargate services: submission worker; platform worker (notifications, files, certificates) (OWN-1.7) |
| Submission worker task | 0.5 vCPU / 1 GiB; desired count 1 |
| Platform worker task | 0.25 vCPU / 0.5 GiB; desired count 1 (likely insufficient for ClamAV/PDF work — validate in the load test; see 01 §3) |
| Database | Amazon RDS for PostgreSQL 17 (latest minor), `db.t4g.medium` or larger (**provisional**, OWN-14.2), 20 GiB gp3 (OWN-1.10) |
| Database availability | Single-AZ for disposable demo; Multi-AZ before real-data production |
| Database storage autoscaling | Enabled; 100 GiB maximum threshold |
| Cache | None initially; rate limiting is PostgreSQL-backed and atomic. Amazon ElastiCache for Valkey optional/later (OWN-1.9) |
| Job queue | PostgreSQL-backed queue in RDS (`FOR UPDATE SKIP LOCKED`, renewable lease), round-robin per College (OWN-1.4, OWN-3.4) |
| Realtime | None; REST polling only (OWN-1.8) |
| Email | Amazon SES in `ap-south-1`, sender `no-reply@dezprox.com` (OWN-10.8) |
| File storage | Private Amazon S3 buckets |
| Secrets | AWS Secrets Manager |
| Encryption keys | AWS KMS / AWS-managed encryption keys as appropriate |
| Monitoring | CloudWatch Logs, metrics and alarms |
| Code execution | Public Judge0 CE for dummy, non-sensitive data only during early development; official Judge0 CE self-hosted on one compute-optimised EC2 instance of ≥ 8 vCPU (**provisional**, OWN-14.2) in a private subnet before any real College data (OWN-1.5, OWN-2.8, OWN-12.2); `ENABLE_SUBMISSION_DELETE=true` with an authorised delete after results are persisted, plus fallback cleanup (OWN-13.8) |

**Demo load-test target (OWN-14.2):** 500 active users and 150 simultaneous submission requests. The API, RDS and Judge0 sizes above are **provisional** until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency.

These sizes are a starter profile, not a load-test guarantee. AWS Fargate CPU/memory combinations, RDS instance and EC2 instance availability must be confirmed in the selected account/region at provisioning time.

## 4. Critical scope and capacity rules

- Do not define a hardcoded `maxStudents = 300`.
- Do not encode the initial student scenario as a permanent database or application constraint.
- A subscription seat entitlement, if adopted by M3, is a commercial rule, not a cloud capacity limit.
- ECS desired/min/max task counts are infrastructure settings and can be increased.
- RDS storage autoscaling has a configured maximum threshold; this protects the bill and requires an alert, not an enrollment limit.
- S3 grows as objects are stored; lifecycle and retention policies still need explicit governance.
- Capacity must be adjusted from observed CPU, memory, database connections, queue age, Judge0 latency and storage growth.
- Pilot engineering targets (OWN-5.4, not contractual SLAs): submission result within 15 s (p95); API under 500 ms (p95); 99.5% uptime in term time; RPO 24 h; RTO 8 h. Load and stress test before the first live College and report p50/p95/p99.

## 5. Build basis

DEZOLVER is a **new build** from these documents (OWN-1.1). The legacy [Dezolver application repository](https://github.com/dezprox25/Dezolver) (Express 4, TypeORM, Redis/ioredis, Socket.IO, Render hosting) is not evolved or reused; this blueprint does not plan for its stack. The new build uses NestJS (OWN-1.2), hand-written SQL migrations with the Kysely typed query layer (OWN-1.3, OWN-12.1), PostgreSQL 17 (OWN-1.10), a PostgreSQL-backed queue (OWN-1.4) and REST polling (OWN-1.8). Nothing here asserts that it has been implemented.

Before production deployment:
1. Confirm the new application's container builds and environment-variable requirements.
2. Implement the PostgreSQL queue workers (claim, lease renewal, per-College round-robin) and test lease recovery.
3. Run the SQL migrations against RDS PostgreSQL 17 through the controlled migration task.
4. Provision the self-hosted Judge0 EC2 host (06 §4) before any real College data.

## 6. Demo versus real student-data pilot

The disposable demo can use single-AZ RDS, the provisional two API tasks (OWN-14.2) and one task per worker. Do not mistake this for a production availability posture.

Before storing real student identity documents, academic records or production assessment data, complete the security, backup, privacy, retention, vendor and incident-readiness checklist in this folder. Enable the pilot upgrades documented in the relevant sections, including Multi-AZ database availability, private app networking, proper Judge0 isolation, managed secrets, file scanning and operational alerts.

## 7. Approval status

This is a provisioning recommendation, not authorization to create billable AWS resources. Confirm AWS account ownership, billing budget, domain control, legal/privacy requirements and deployment approval before creating the services.
