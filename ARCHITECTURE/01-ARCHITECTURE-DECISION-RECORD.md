# 01 — Architecture Decision Record

**ID:** DEZ-ADR-001  
**Decision:** Modular Monolith + Isolated Workers + Judge0 Execution Boundary  
**Status:** PROPOSED — architecture shape awaits final sign-off (owners in [11-OPEN-DECISIONS §7](./11-OPEN-DECISIONS.md#7-approval-record), OWN-5.5). Technology choices are **closed** by the Product Owner (OWN-1.1–OWN-1.11).  
**Review date:** 10 November 2026; realigned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), which wins over this document where they differ (OWN-1.12).

## Product Owner decisions applied (16 November 2026)

| Concern | Decision | ID |
|---|---|---|
| Build approach | New build from these documents; the existing application repository is not evolved or reused. HR/payroll features of the old app are out of scope (OWN-12.16) | OWN-1.1, OWN-12.16 |
| Backend | NestJS + TypeScript | OWN-1.2 |
| Database access | Hand-written SQL migration files are the source of truth, with the **Kysely** typed query layer (not TypeORM, not Prisma) | OWN-1.3, OWN-12.1 |
| Queue | PostgreSQL-backed submission queue (`FOR UPDATE SKIP LOCKED`, renewable lease); no SQS, no BullMQ for jobs | OWN-1.4 |
| Judge0 | Public Judge0 CE during early development with dummy, non-sensitive data only; official upstream Judge0 CE self-hosted on AWS EC2 before any real College, real student submission or real hidden test case. No separate VPS path; the earlier "managed cloud / VPS" wording is superseded | OWN-1.5, OWN-2.8, OWN-12.2 |
| Hosting | AWS `ap-south-1` (Mumbai). Render is not a target (it hosts the legacy app only) | OWN-1.6 |
| Workers | Two workers for the pilot: submission worker; platform worker (notifications, files, certificates) | OWN-1.7 |
| Realtime | REST polling only in v1; no WebSocket or Socket.IO | OWN-1.8 |
| Cache / rate limiting | Redis deferred; rate limiting and OTP/request tracking are PostgreSQL-backed and atomic; architecture stays Redis-ready; PostgreSQL is the only durable store | OWN-1.9 |
| Database version | PostgreSQL 17, latest minor release | OWN-1.10 |
| Frontend | React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui, static hosting, calling the NestJS API | OWN-1.11 |
| Events/outbox | Transactional outbox in PostgreSQL is **adopted** (FSM-D15, AUD-D07, NOTIF-D25, ERR-D13/D14/D20/D21; demo persistence OWN-2.6) | Baseline 2026-11-11, OWN-2.6 |

## Executive decision

Build DEZOLVER as one strongly modular core backend. Keep the 18 functional modules as logical business boundaries inside that backend. Run expensive, slow or retryable work in separately deployable worker processes. Keep Judge0 outside the trusted API process and invoke it only through a controlled backend worker. Start with one authoritative relational database and enforce domain table ownership.

Do not create 18 microservices at the beginning. Do not build an unstructured monolith where all modules can change all data.

## 1. Business and technical context

DEZOLVER's functional documentation defines an academic and coding platform for multiple colleges. It contains 18 modules covering identity, organization, subscription, courses, problems, code submission, evaluation, labs, assessments, groups, contests, certificates, notifications, support, audit, analytics, state management and failure recovery.

These are business capabilities, not necessarily separate deployment units. Cross-module journeys are tightly connected. A student submission may depend on membership and scope validation, a published problem version, execution, testcase evaluation, a lab/assessment/contest context, score aggregation, audit and notification.

The documentation also identifies unresolved target design work: schema reconciliation, event/outbox behavior, audit durability, notification delivery history, retry/replay semantics and Module 10–18 product decisions. Splitting these capabilities into network services before the contracts are complete would make changes harder and introduce distributed failure modes prematurely.

## 2. Current application facts versus target proposal

The separate legacy [Dezolver application repository](https://github.com/dezprox25/Dezolver) documents Express 4 + TypeScript, TypeORM, PostgreSQL, Redis/ioredis, Judge0, React 18 + Vite, Socket.IO and Render deployment. Its architecture document is route/controller/service oriented. Under OWN-1.1 it is **not** evolved or reused; it is background evidence only.

The [dezolver-documents repository](https://github.com/dezprox25/dezolver-documents) contains the broader 18-module functional specifications, source schema/RBAC/business flows and cross-module reviews, and is the specification for the new build (OWN-1.1).

Therefore:
- This ADR describes the target architecture; it does not assert it is implemented.
- The backend is NestJS + TypeScript (OWN-1.2); framework choice alone does not produce modularity, so the boundary rules below still apply.
- Database access uses hand-written SQL migration files as the source of truth with the Kysely typed query layer (OWN-1.3, OWN-12.1). TypeORM and Prisma are not used.
- PostgreSQL 17 is the relational database (OWN-1.10). This ADR does not recommend a database replacement.
- The schema blueprint and migration register are planning documents. Migrations are authorised for local Docker and CI from build card E02-T01 (OWN-18.4); no other environment is authorised here.
- The transactional outbox is adopted (FSM-D15, AUD-D07, NOTIF-D25; OWN-2.6). Exact envelope, catalogue and replay details follow M13/M15/M17/M18 decisions.

## 3. Options considered

| Option | Strengths | Costs and risks | DEZOLVER fit |
|---|---|---|---|
| Traditional monolith | Simple deployment, local calls, easier debugging and transactions | Can become coupled; all scaling is coarse unless workloads are separated | Better than premature services, but needs strict module design |
| Microservices from day one | Independent releases and scaling; failure isolation | Network failures, distributed transactions, data ownership, tracing, deployment and on-call complexity | Poor starting fit while boundaries and team operations are still maturing |
| Modular monolith + isolated workers | Explicit business boundaries, in-process calls for short workflows, separate scaling for background workloads, future extraction path | Requires discipline and automated boundary enforcement | **Recommended** |

## 4. Why this is the best initial solution

### Domain complexity is already high

The product has many domains and dependencies. The first problem to solve is ownership and contracts, not network deployment. A modular monolith can express bounded contexts while preserving simple local calls and database transactions.

### Several important decisions are not closed

Service decomposition requires stable ownership, API contracts, event schema, consistency model, retries, observability and operational owners. Several remain open in the current cross-module review. Starting with microservices would force guesses into production architecture.

### Workloads have different operational profiles

HTTP requests, Judge0 execution, evaluation, email delivery, certificate rendering and analytics have different latency, CPU, throughput and failure patterns. Worker processes isolate these workloads without forcing their entire business modules into separate services.

### Shared transactions matter

Organization, subscription, enrollment and activity workflows have relational integrity requirements. One database with strict table ownership is simpler initially than several databases and cross-service consistency mechanisms.

### The design remains evolvable

Once a module has stable interfaces, data ownership, tests, monitoring and an independent operational need, it can be extracted gradually.

## 5. Target decisions

| Concern | Recommendation | Status |
|---|---|---|
| Core backend | One modular backend deployment | PROPOSED |
| Domain structure | M1–M18 as logical modules with explicit owners | Ownership partly adopted; code enforcement proposed |
| Runtime isolation | Two workers: submission worker (submissions/evaluation) and platform worker (notifications, files, certificates, scheduled jobs) | DECIDED (OWN-1.7) |
| Code execution | Worker-mediated Judge0 boundary; never run code in API process; public Judge0 CE for dummy data only, then official Judge0 CE self-hosted on AWS EC2 before real data | DECIDED (OWN-1.5, OWN-2.8, OWN-12.2) |
| Database | One authoritative PostgreSQL 17 database | DECIDED (OWN-1.10) |
| Data access | Hand-written SQL migrations as source of truth + Kysely typed query layer; not TypeORM/Prisma | DECIDED (OWN-1.3, OWN-12.1) |
| Framework | NestJS + TypeScript | DECIDED (OWN-1.2) |
| Queue | PostgreSQL-backed queue (`FOR UPDATE SKIP LOCKED`, renewable lease), round-robin per College when claiming | DECIDED (OWN-1.4, OWN-3.4) |
| Cache / rate limiting | No Redis initially; PostgreSQL-backed atomic rate limiting; Redis-ready adapters | DECIDED (OWN-1.9) |
| Realtime | REST polling only in v1 | DECIDED (OWN-1.8) |
| Frontend | React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui, static hosting | DECIDED (OWN-1.11) |
| Events/outbox | Versioned events, transactional outbox in PostgreSQL and idempotent consumers | ADOPTED (FSM-D15, AUD-D07, NOTIF-D25; OWN-2.6) |
| Deployment | API and worker processes independently deployable on AWS `ap-south-1` | DECIDED (OWN-1.6) |
| Microservices | Extract only when measurable criteria are met | Future option |

## 6. Consequences

**Benefits**
- Smaller initial operational burden than 18 services.
- Easier local development and end-to-end debugging.
- Domain ownership can be tested before distributing processes.
- Heavy workloads can scale independently.
- A future extraction path is retained.

**Costs**
- Core API releases can still affect multiple modules.
- Boundary discipline and architecture tests are mandatory.
- A shared database needs explicit ownership rules.
- Workers require queue monitoring, retry, dedupe and recovery practices.

## 7. Reconsideration criteria

Reassess a specific module for extraction when evidence shows:
- materially different scaling needs that worker isolation cannot handle;
- deployment coupling is blocking safe delivery;
- a dedicated team owns the bounded context and on-call responsibility;
- fault isolation provides measurable value;
- data ownership and contracts are stable;
- tracing, security, deployment automation and incident response are mature.

## 8. Approval checklist

- [ ] Product approves the target architecture.
- [ ] Engineering approves module boundaries and dependency rules.
- [ ] Database owner approves the PostgreSQL 17 schema and migration approach (OWN-1.3, OWN-1.10, OWN-12.1: Kysely + hand-written SQL migrations).
- [ ] Security owner approves tenant authorization and Judge0 boundary.
- [x] Worker runtime and queue selection decided by the Product Owner (OWN-1.4, OWN-1.7); platform owner approves the implementation.
- [ ] M13/M15/M17/M18 owners approve event, audit and recovery contracts.
- [ ] Target schema and migration gates are reconciled before migration work outside local Docker and CI (OWN-18.4).

## References

- [AWS: Monolithic vs. microservices architecture](https://aws.amazon.com/compare/the-difference-between-monolithic-and-microservices-architecture/)
- [AWS Well-Architected: Service architecture](https://docs.aws.amazon.com/wellarchitected/2025-02-25/framework/rel_service_architecture_monolith_soa_microservice.html)
- [Microsoft: Microservices architecture style](https://learn.microsoft.com/en-us/azure/architecture/guide/architecture-styles/microservices)
- [Microsoft: Microservices assessment](https://learn.microsoft.com/en-us/azure/architecture/guide/technology-choices/microservices-assessment)
- [Martin Fowler: Microservices Guide](https://martinfowler.com/microservices/)
- [AWS: Decomposing monoliths](https://docs.aws.amazon.com/prescriptive-guidance/latest/modernization-decomposing-monoliths/)
