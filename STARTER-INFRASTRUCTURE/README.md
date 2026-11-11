# DEZOLVER Starter Infrastructure Blueprint

**Document set:** Demo and First-College Infrastructure Specification  
**Target cloud:** Amazon Web Services (AWS)  
**Primary region:** Asia Pacific (Mumbai) — `ap-south-1`  
**Architecture:** Modular monolith + ECS workers + managed PostgreSQL + private object storage  
**Status:** Recommended starter baseline — validate prices, quotas and service availability in the AWS account before provisioning  
**Reviewed:** 11 November 2026

## 1. Purpose

This folder defines the exact recommended starter infrastructure for the DEZOLVER demo and first controlled college pilot. It covers the AWS account, region, network, frontend, API, workers, database, cache, queue, file storage, Judge0 integration, security, backups, cost controls and growth path.

It is deliberately a **small starting profile**, not a fixed capacity limit. The initial planning scenario may be one college and one or two departments, but there is no application-level maximum of 300 students. Cloud task counts, database capacity and storage thresholds are operational safeguards that can be increased independently of enrollment policy.

## 2. Read in order

| Order | Document | Purpose |
|---:|---|---|
| 1 | [01 — Starter Reference Architecture](./01-STARTER-REFERENCE-ARCHITECTURE.md) | Exact starter services, sizes, topology and key decisions |
| 2 | [02 — AWS Account, Region and Network](./02-AWS-ACCOUNT-AND-NETWORK.md) | Account security, Mumbai region, VPC, subnets and security groups |
| 3 | [03 — Frontend, API and Compute](./03-FRONTEND-API-AND-COMPUTE.md) | S3/CloudFront, ECS Fargate, ALB, ECR, task sizing and deployment |
| 4 | [04 — PostgreSQL Database](./04-POSTGRESQL-DATABASE.md) | RDS settings, PostgreSQL configuration, access, backups and migration |
| 5 | [05 — File and Object Storage](./05-FILE-AND-OBJECT-STORAGE.md) | S3 buckets, student documents, certificates, uploads and access |
| 6 | [06 — Cache, Queues and Judge0](./06-CACHE-QUEUES-AND-JUDGE0.md) | ElastiCache, SQS/DLQ, worker flow and isolated code execution |
| 7 | [07 — Security, Backup and Monitoring](./07-SECURITY-BACKUP-AND-MONITORING.md) | IAM, secrets, encryption, audit, alerts and recovery |
| 8 | [08 — Provisioning Checklist](./08-PROVISIONING-CHECKLIST.md) | Console-by-console build order and verification |
| 9 | [09 — Cost, Scaling and Operations](./09-COST-SCALING-AND-OPERATIONS.md) | Cost controls, capacity growth and operational runbooks |
| 10 | [10 — Official AWS References](./10-OFFICIAL-REFERENCES.md) | Official product documentation and pricing links |

## 3. Executive recommendation

| Layer | Starter selection |
|---|---|
| AWS region | `ap-south-1` (Mumbai) |
| Frontend | Private S3 origin + CloudFront + Origin Access Control |
| API | Amazon ECS on AWS Fargate; Linux container |
| API task | 0.5 vCPU / 1 GiB memory; desired count 1 |
| Load balancer | Application Load Balancer; HTTPS listener |
| Workers | Separate ECS Fargate services for submissions and platform/notifications |
| Submission worker task | 0.5 vCPU / 1 GiB; desired count 1 |
| Platform worker task | 0.25 vCPU / 0.5 GiB; desired count 1 |
| Database | Amazon RDS for PostgreSQL 15, `db.t4g.small`, 20 GiB gp3 |
| Database availability | Single-AZ for disposable demo; Multi-AZ before real-data production |
| Database storage autoscaling | Enabled; 100 GiB maximum threshold |
| Cache | Amazon ElastiCache for Valkey, `cache.t4g.micro`, cluster mode disabled, one node |
| Job queue | Amazon SQS Standard queues with DLQs |
| File storage | Private Amazon S3 buckets |
| Secrets | AWS Secrets Manager |
| Encryption keys | AWS KMS / AWS-managed encryption keys as appropriate |
| Monitoring | CloudWatch Logs, metrics and alarms |
| Code execution | Existing Judge0 endpoint for non-sensitive demo testing only; dedicated/contracted execution for real student work |

These sizes are a starter profile, not a load-test guarantee. AWS Fargate CPU/memory combinations and RDS/cache node availability must be confirmed in the selected account/region at provisioning time.

## 4. Critical scope and capacity rules

- Do not define a hardcoded `maxStudents = 300`.
- Do not encode the initial student scenario as a permanent database or application constraint.
- A subscription seat entitlement, if adopted by M3, is a commercial rule, not a cloud capacity limit.
- ECS desired/min/max task counts are infrastructure settings and can be increased.
- RDS storage autoscaling has a configured maximum threshold; this protects the bill and requires an alert, not an enrollment limit.
- S3 grows as objects are stored; lifecycle and retention policies still need explicit governance.
- Capacity must be adjusted from observed CPU, memory, database connections, queue age, Judge0 latency and storage growth.

## 5. Important current-state compatibility note

The current [Dezolver application repository](https://github.com/dezprox25/Dezolver) documents Express 4 + TypeScript, TypeORM, PostgreSQL, Redis/ioredis, React/Vite, Socket.IO and a Judge0 endpoint. This starter blueprint preserves PostgreSQL and plans for Redis-compatible cache behavior. It does not assume that NestJS, Prisma, SQS workers, ECS or the target M1–M18 schema have already been implemented.

Before production deployment:
1. Inspect the actual application code and environment-variable requirements.
2. Implement the worker and SQS integration in a controlled branch.
3. Validate ioredis TLS and Valkey compatibility.
4. Confirm TypeORM migrations against PostgreSQL 15.
5. Validate the existing Socket.IO deployment when API replicas exceed one.

## 6. Demo versus real student-data pilot

The disposable demo can use single-AZ RDS/cache, one API task and one worker task. Do not mistake this for a production availability posture.

Before storing real student identity documents, academic records or production assessment data, complete the security, backup, privacy, retention, vendor and incident-readiness checklist in this folder. Enable the pilot upgrades documented in the relevant sections, including Multi-AZ database availability, private app networking, proper Judge0 isolation, managed secrets, file scanning and operational alerts.

## 7. Approval status

This is a provisioning recommendation, not authorization to create billable AWS resources. Confirm AWS account ownership, billing budget, domain control, legal/privacy requirements and deployment approval before creating the services.
