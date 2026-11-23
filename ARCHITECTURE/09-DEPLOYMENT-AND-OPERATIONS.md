# 09 — Deployment and Operations

**Status:** Target guidance. Hosting decided: **AWS `ap-south-1` (Mumbai)** (OWN-1.6, [Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)). The AWS service configuration is in [STARTER-INFRASTRUCTURE/](../STARTER-INFRASTRUCTURE/README.md).

## 1. Legacy deployment (background only)

The legacy application repository's ARCHITECTURE.md describes a Render deployment (static frontend, Express API, managed PostgreSQL and Redis, external Judge0, Socket.IO). Render hosts the legacy app only; it is **not** a DEZOLVER target. The new build is not an evolution of that app (OWN-1.1) and does not use Render, Redis-as-queue or Socket.IO (OWN-1.4, OWN-1.6, OWN-1.8, OWN-1.9).

## 2. Target deployment units

| Unit | Responsibility | Scale by |
|---|---|---|
| Frontend | React + Vite + TypeScript static SPA (OWN-1.11) | CDN and request volume |
| Core API | Synchronous operations (NestJS) | HTTP concurrency and latency |
| Submission worker | Judge0 execution orchestration/evaluation | Queue age, worker capacity and Judge0 limits |
| Platform worker | Notification delivery (in-app/email via Amazon SES), file checks, certificates, schedules and maintenance (OWN-1.7) | Job classes, provider throughput and backlog |
| PostgreSQL 17 | Authoritative records, outbox, job/submission queue, rate-limit state (OWN-1.4, OWN-1.9, OWN-1.10) | IOPS, connections, storage and query latency |
| Judge0 | Sandboxed code execution: public CE for dummy data only, then self-hosted official Judge0 CE on AWS EC2 (OWN-1.5) | Concurrent submissions and Judge0 worker count |
| Redis (optional, later) | Cache only, when traffic or performance justifies it; never a job transport or durable store (OWN-1.9) | Not provisioned initially |

Workers are separate runtime processes, not separate business authorities.

## 3. Environment separation

Maintain isolated development, staging and production systems. Do not share production secrets or sensitive production data with local development.

| Concern | Development | Staging | Production |
|---|---|---|---|
| Database | Local/test PostgreSQL 17 | Isolated staging DB | Amazon RDS for PostgreSQL 17 |
| Cache | None (PostgreSQL-backed rate limiting) | None | None initially; ElastiCache optional later (OWN-1.9) |
| Judge0 | Public Judge0 CE, dummy non-sensitive data only (OWN-1.5) | Self-hosted Judge0 CE (same pinned release) before any real data | Self-hosted official Judge0 CE on EC2, private subnet (OWN-1.5, OWN-2.8) |
| Email | Sink/mock | Controlled recipients | Amazon SES `ap-south-1`, sender `no-reply@dezprox.com`, separate dev/prod configuration (OWN-10.8) |
| Secrets | Local secret store/env excluded from Git | Environment secret store | Managed secret store |
| Release | Developer workflow | CI controlled | Approved pipeline |

## 4. Release pipeline

```mermaid
flowchart TD
 PR[Pull request] --> L[Lint + typecheck]
 L --> U[Unit tests]
 U --> A[Architecture boundary tests]
 A --> I[Integration + contract tests]
 I --> S[Security / tenant tests]
 S --> B[Build immutable artifacts]
 B --> ST[Deploy staging]
 ST --> E[Smoke + E2E + migration checks]
 E --> AP[Release approval]
 AP --> P[Production rollout]
 P --> V[Health / queue / latency verification]
 V -->|healthy| DONE[Complete]
 V -->|unhealthy| RB[Rollback / recovery]
```

## 5. Health/readiness

Expose separate liveness and readiness. Readiness should reflect dependencies required for safe traffic acceptance. Optional provider outages should not necessarily take the entire API offline if unrelated functions can continue.

For workers, track consumer running state, last successful job, active jobs, queue age/depth, failure rate and graceful shutdown. Dependency health should include database (including queue tables), Judge0 (`GET /workers`), object storage and providers.

## 6. Observability

Carry request, trace, correlation, operation, job and run identifiers. Log safe actor/tenant context only where policy permits. Measure API p50/p95/p99 latency, error rate, pool saturation, slow queries, queue age per College, retry/DLQ counts, submission-to-result latency, Judge0 latency/errors, provider failures and worker restarts.

**Pilot engineering targets (OWN-5.4; not contractual SLAs):** 1–3 Colleges; up to 2,000 Students per College; up to 300 concurrent Students in one live contest; submission result within 15 s (p95); API under 500 ms (p95); 99.5% uptime in term time; RPO 24 h; RTO 8 h. Load and stress test before the first live College, reporting p50/p95/p99; document backup/restore/DR; reassess before going beyond three Colleges. A burst of up to 300 Students × 50 test cases (15,000 jobs) is never dispatched without concurrency control: bounded execution concurrency, FIFO within each College, round-robin across Colleges; queue wait, Judge0 execution time and end-to-end latency are measured separately; representative and worst-case load tests must demonstrate the p95 target before production onboarding; scale workers and EC2 capacity on measured results (OWN-12.15). **Demo load-test target (OWN-14.2):** 500 active users and 150 simultaneous submission requests; the API (2 tasks × 1 vCPU / 2 GiB), RDS (`db.t4g.medium` or larger) and Judge0 (one compute-optimised host ≥ 8 vCPU) sizes are provisional until realistic load testing confirms API, database and Judge0 concurrency (see STARTER-INFRASTRUCTURE).

Audit records are separate governed records, not a substitute for application logs. Avoid logging private source or hidden test data unnecessarily.

## 7. Scaling sequence

1. Optimize measured slow queries and connection usage.
2. Scale core API replicas for HTTP concurrency.
3. Scale submission workers within Judge0 capacity and fairness limits; add separate Judge0 execution hosts sized by concurrent submissions (OWN-1.5).
4. Separate platform job classes (for example notifications) into their own worker only if they contend with critical work; the pilot runs two workers (OWN-1.7).
5. Add Redis (ElastiCache) only when measured traffic or performance justifies it (OWN-1.9).
6. Add read replicas or projections only when justified and consistency is understood.
7. Extract a domain service only when roadmap criteria are met.

## 8. Operational runbooks

Prepare procedures for database outage/restore (the PostgreSQL queue shares its fate), stuck jobs and expired leases, poison messages, Judge0 outage, provider outage, failed release, secret rotation, migration recovery, data corruption, tenant-isolation incident and certificate artifact regeneration.

Backups are incomplete until restores are tested. Worker shutdown should stop claiming jobs, finish or safely release active work, close connections and exit within the platform grace period.

## 9. Production readiness checklist

- [x] Hosting platform decided: AWS `ap-south-1` (OWN-1.6). Service inventory in STARTER-INFRASTRUCTURE.
- [ ] Backup/PITR and restore test complete against RPO 24 h / RTO 8 h (OWN-5.4).
- [ ] PostgreSQL queue lease recovery and per-College round-robin claiming tested (OWN-1.4, OWN-3.4).
- [ ] Judge0 sandbox, capacity and network restrictions confirmed on the self-hosted EC2 instance before real data (OWN-1.5).
- [ ] Audit production-readiness gate passed before production onboarding: Object Lock, KMS, access restrictions, retention (OWN-3.5; owner Dinesh (CTO), before the first paid College goes live, OWN-12.13).
- [ ] Secrets stored outside source control and frontend bundles.
- [ ] TLS and CORS/origin policy approved.
- [ ] Dashboards, alerts and correlation IDs available.
- [ ] SLOs and operational owners assigned.
- [ ] Old/new schema and event compatibility tested for rollout.
- [ ] Rollback and recovery limitations documented.
