# 02 — System Architecture

**Status:** Proposed target architecture, grounded in DEZOLVER's 18-module specifications. Technology choices aligned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md).

## 1. Building blocks

| Building block | Responsibility | Why it exists |
|---|---|---|
| Web client | Role-based interface for Super Admin, Finance Team, HOD, Manager and Student | User interaction and presentation |
| Core API | Authentication, authorization, validation, synchronous commands and queries | One trusted entry point and simple request flow |
| Domain modules | Own business rules, authoritative state and persistence contracts | Prevents business logic and data ownership from becoming tangled |
| Submission/evaluation worker | Runs submission orchestration and coordinates Judge0/M7 evaluation | Isolates slow, bursty and resource-sensitive work |
| Platform worker | Notification delivery (in-app/email), file checks, certificates, Problem bulk import jobs (OWN-14.1), maintenance and approved scheduled jobs | Provider and scheduled work stay away from request-serving threads; two workers in the pilot (OWN-1.7) |
| Relational database (PostgreSQL 17) | Authoritative business records, transactional outbox and the submission/job queue tables | Transactions and integrity; PostgreSQL is the only durable store (OWN-1.4, OWN-1.9, OWN-1.10) |
| Cache (deferred) | No Redis initially; rate limiting is PostgreSQL-backed and atomic. Adapters stay Redis-ready for later | Add only when traffic or performance justifies it (OWN-1.9) |
| Judge0 | Executes untrusted student code in a sandbox | Isolated execution boundary |
| Object storage | Generated certificates and permitted files | Durable binary artifact storage |
| Observability | Logs, metrics, traces, alerts and audit integration | Diagnosis, operations and security evidence |

## 2. Target system diagram

```mermaid
flowchart TB
  subgraph CLIENTS[Role-based user clients]
    SA[Super Admin]
    FT[Finance Team]
    HOD[HOD]
    MGR[Manager]
    STU[Student]
  end
  FE[Web application]
  subgraph TRUSTED[DEZOLVER trusted application boundary]
    API[Core API]
    IAM[Identity / RBAC / tenant scope]
    subgraph DOMAINS[Logical domain modules]
      A[M1 Identity + M2 Organization]
      B[M3 Subscription]
      C[M4 Courses + M5 Problems]
      D[M6 Submission + M7 Evaluation + M8 Labs + M9 Assessments]
      E[M10 Groups + M11 Contests]
      F[M12-M18 Platform capabilities]
    end
    DISPATCH[Approved job / event adapter]
  end
  DB[(PostgreSQL 17 - business state, outbox, queue)]
  subgraph WORKERS[Separately deployable worker processes]
    SW[Submission / evaluation worker]
    PW[Platform worker - notifications, files, certificates, bulk imports, schedules]
  end
  J[Judge0 isolated execution]
  OBJ[(Object storage)]
  PROVIDER[Email provider - Amazon SES]
  OBS[Logs / metrics / traces / alerts]
  SA --> FE
  FT --> FE
  HOD --> FE
  MGR --> FE
  STU --> FE
  FE --> API --> IAM --> DOMAINS
  DOMAINS <--> DB
  API --> DISPATCH --> DB
  DB -->|claim with lease| SW
  DB -->|claim with lease| PW
  SW <--> J
  SW --> DB
  PW --> PROVIDER
  PW --> DB
  DOMAINS --> OBJ
  API --> OBS
  SW --> OBS
  PW --> OBS
```

The diagram is logical. Decided by the Product Owner: AWS `ap-south-1` hosting (OWN-1.6), PostgreSQL-backed queue (OWN-1.4), two workers (OWN-1.7), REST polling only (OWN-1.8), no Redis initially (OWN-1.9), Amazon SES for email (OWN-10.8). Problem bulk import (ZIP + manifest, ≤ 100 Problems, DRAFT-only, atomic) runs as a background job on the platform worker with job status and a downloadable error report (OWN-14.1). Instance counts and the final event catalogue are not decided here; the demo infrastructure sizes are provisional until load-tested (OWN-14.2, STARTER-INFRASTRUCTURE).

## 3. Logical groups are not services

| Group | Modules | Purpose |
|---|---|---|
| Identity and organization | M1, M2 | User, membership and academic organization |
| Commercial | M3 | Subscription, financial state and seats |
| Academic content | M4, M5 | Courses, enrollment, problems and versions |
| Execution and assessment | M6–M9 | Submission, evaluation, labs and assessments |
| Collaboration and competition | M10, M11 | Groups and contests |
| Platform governance/services | M12–M18 | Certificates, notifications, support, audit, analytics, state and resilience |

These are ownership/planning groupings. They are not a recommendation to create six microservices.

## 4. Synchronous request flow

```mermaid
sequenceDiagram
 participant UI as Browser
 participant API as Core API
 participant IAM as Identity/RBAC
 participant MOD as Owning module
 participant DB as Database
 UI->>API: HTTPS request
 API->>IAM: Authenticate and resolve active context
 IAM-->>API: Actor, membership, role, permission and scope
 API->>MOD: Validated command/query
 MOD->>MOD: Apply invariants and ownership checks
 MOD->>DB: Scoped read or local transaction
 DB-->>MOD: Result
 MOD-->>API: Domain result
 API-->>UI: Standard response
```

A role check alone is not sufficient. The documented authorization sequence also includes permission, tenant/data scope and ownership/resource validation before a database operation.

## 5. Asynchronous flow

```mermaid
sequenceDiagram
 participant UI as Browser
 participant API as Core API
 participant MOD as Owner module
 participant DB as Database
 participant W as Worker
 participant EXT as External dependency
 UI->>API: Start long-running operation
 API->>MOD: Authorize and validate
 MOD->>DB: Persist operation + queue row / outbox event in one transaction
 API-->>UI: Accepted + operation reference
 W->>DB: Claim row (FOR UPDATE SKIP LOCKED, renewable lease)
 W->>DB: Reload authoritative operation
 W->>EXT: Perform work
 EXT-->>W: Result or failure
 W->>DB: Persist outcome idempotently and complete the queue row
 UI->>API: Poll current operation state (REST)
 API-->>UI: Authoritative status/result
```

The queue is PostgreSQL-backed (OWN-1.4) and the transactional outbox is adopted (FSM-D15, OWN-2.6). Exact claim/lease timings and retry classes follow ERR-D13/D28.

## 6. Control plane and data plane

**Control plane:** identity, memberships, college onboarding, organization hierarchy, subscription and access configuration. These determine which actors and tenants may use the platform.

**Data plane:** courses, problems, submissions, evaluations, labs, assessments, groups, contests, certificates and analytics.

Workers must not bypass control-plane authorization. A job reference is not proof of permission; workers reload current records and validate that the operation remains allowed.

## 7. Realtime delivery

**Decided: REST polling only in v1; no WebSocket or Socket.IO** (OWN-1.8). Submission status, leaderboards and notification inboxes are read over the REST API from committed state. Clients poll with bounded intervals; polling endpoints are subject to the rate limits in OWN-11.6. Any future push channel would need a new Product Owner decision and must still reference committed state, never replace it.

## 8. Quality attributes

| Attribute | Design response | Validation |
|---|---|---|
| Security | Server-side RBAC, tenant and ownership checks | Negative tests across roles/tenants |
| Reliability | Async workers, retry, dedupe and recovery | Failure injection and replay tests |
| Performance | Long jobs off API path, measured caching | p95/p99 API and queue age |
| Scalability | API and worker pools scale independently | Workload-specific load tests |
| Maintainability | Domain ownership and dependency rules | Architecture lint/CI |
| Integrity | Owner-only writes and bounded transactions | Constraints and integration tests |
| Operability | Logs, metrics, traces, alerts and runbooks | Incident drills and dashboards |

## 9. Not decided here

This diagram does not approve a final event envelope, outbox schema or worker concurrency. Queue technology, framework, data-access approach and hosting are decided (OWN-1.2–OWN-1.6); pilot engineering targets are in OWN-5.4. Refer to the open-decision register.
