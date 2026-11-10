# 09 — Deployment and Operations

**Status:** Target guidance. Current application documentation describes Render deployment.

## 1. Current documented deployment

The application repository's ARCHITECTURE.md describes:
- React 18 + Vite frontend as a Render static site;
- Express 4 + TypeScript API as a Render Node service;
- managed PostgreSQL and Redis;
- external Judge0 endpoint;
- Socket.IO realtime;
- local Docker Compose for development.

This is the repository's documented configuration, not independent verification of current live service health. Validate Render services, secrets, queue persistence and Judge0 capacity before changing production.

## 2. Target deployment units

| Unit | Responsibility | Scale by |
|---|---|---|
| Frontend | Web/static delivery | CDN and request volume |
| Core API | Synchronous operations | HTTP concurrency and latency |
| Submission worker | Judge0 execution orchestration/evaluation | Queue age, worker capacity and Judge0 limits |
| Notification worker | In-app/email/provider delivery | Provider throughput and backlog |
| Platform worker | Schedules, certificates and maintenance | Job classes and schedules |
| PostgreSQL | Authoritative records | IOPS, connections, storage and query latency |
| Redis/queue | Cache and approved job transport | Memory, throughput and persistence |
| Judge0 | Sandboxed code execution | Isolated execution capacity |

Workers are separate runtime processes, not separate business authorities.

## 3. Environment separation

Maintain isolated development, staging and production systems. Do not share production secrets or sensitive production data with local development.

| Concern | Development | Staging | Production |
|---|---|---|---|
| Database | Local/test DB | Isolated staging DB | Managed production DB |
| Redis | Local Redis | Staging Redis | Managed Redis with approved persistence |
| Judge0 | Test instance/config | Staging-safe instance | Isolated production instance/cluster |
| Email | Sink/mock | Controlled recipients | Approved provider |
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

For workers, track consumer running state, last successful job, active jobs, queue age/depth, failure rate and graceful shutdown. Dependency health should include database, Redis/queue, Judge0, object storage and providers.

## 6. Observability

Carry request, trace, correlation, operation, job and run identifiers. Log safe actor/tenant context only where policy permits. Measure API p50/p95/p99 latency, error rate, pool saturation, slow queries, Redis health, queue age, retry/DLQ counts, submission-to-result latency, Judge0 latency/errors, provider failures and worker restarts.

Audit records are separate governed records, not a substitute for application logs. Avoid logging private source or hidden test data unnecessarily.

## 7. Scaling sequence

1. Optimize measured slow queries and connection usage.
2. Scale core API replicas for HTTP concurrency.
3. Scale submission workers within Judge0 capacity and fairness limits.
4. Scale notification workers against provider rate limits.
5. Separate platform job classes if they contend with critical work.
6. Add read replicas or projections only when justified and consistency is understood.
7. Extract a domain service only when roadmap criteria are met.

## 8. Operational runbooks

Prepare procedures for database outage/restore, Redis/queue outage, stuck jobs, poison messages, Judge0 outage, provider outage, failed release, secret rotation, migration recovery, data corruption, tenant-isolation incident and certificate artifact regeneration.

Backups are incomplete until restores are tested. Worker shutdown should stop claiming jobs, finish or safely release active work, close connections and exit within the platform grace period.

## 9. Production readiness checklist

- [ ] Hosting platform and service inventory confirmed.
- [ ] Backup/PITR and restore test complete.
- [ ] Redis persistence/availability appropriate to queue use.
- [ ] Judge0 sandbox, capacity and network restrictions confirmed.
- [ ] Secrets stored outside source control and frontend bundles.
- [ ] TLS and CORS/origin policy approved.
- [ ] Dashboards, alerts and correlation IDs available.
- [ ] SLOs and operational owners assigned.
- [ ] Old/new schema and event compatibility tested for rollout.
- [ ] Rollback and recovery limitations documented.
