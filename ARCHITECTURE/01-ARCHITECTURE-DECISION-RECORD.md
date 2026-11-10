# 01 — Architecture Decision Record

**ID:** DEZ-ADR-001  
**Decision:** Modular Monolith + Isolated Workers + Judge0 Execution Boundary  
**Status:** PROPOSED — approval required  
**Review date:** 10 November 2026

## Executive decision

Build DEZOLVER as one strongly modular core backend. Keep the 18 functional modules as logical business boundaries inside that backend. Run expensive, slow or retryable work in separately deployable worker processes. Keep Judge0 outside the trusted API process and invoke it only through a controlled backend worker. Start with one authoritative relational database and enforce domain table ownership.

Do not create 18 microservices at the beginning. Do not build an unstructured monolith where all modules can change all data.

## 1. Business and technical context

DEZOLVER's functional documentation defines an academic and coding platform for multiple colleges. It contains 18 modules covering identity, organization, subscription, courses, problems, code submission, evaluation, labs, assessments, groups, contests, certificates, notifications, support, audit, analytics, state management and failure recovery.

These are business capabilities, not necessarily separate deployment units. Cross-module journeys are tightly connected. A student submission may depend on membership and scope validation, a published problem version, execution, testcase evaluation, a lab/assessment/contest context, score aggregation, audit and notification.

The documentation also identifies unresolved target design work: schema reconciliation, event/outbox behavior, audit durability, notification delivery history, retry/replay semantics and Module 10–18 product decisions. Splitting these capabilities into network services before the contracts are complete would make changes harder and introduce distributed failure modes prematurely.

## 2. Current application facts versus target proposal

The separate [Dezolver application repository](https://github.com/dezprox25/Dezolver) currently documents Express 4 + TypeScript, TypeORM, PostgreSQL, Redis/ioredis, Judge0, React 18 + Vite, Socket.IO and Render deployment. Its current architecture document is route/controller/service oriented.

The [dezolver-documents repository](https://github.com/dezprox25/dezolver-documents) contains the broader 18-module functional specifications, source schema/RBAC/business flows and cross-module reviews.

Therefore:
- This ADR recommends a target architecture; it does not assert it is implemented.
- NestJS and Prisma are not current-state facts in the inspected app documentation.
- Keeping Express and TypeORM initially is a lower-disruption option. NestJS can be assessed separately; framework choice alone does not produce modularity.
- PostgreSQL is already the documented relational database. This ADR does not recommend a database replacement.
- The schema blueprint and migration register are planning documents. No migration is authorized here.
- The shared event/outbox model is proposed, not a globally adopted policy.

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
| Runtime isolation | Separate workers for submissions/evaluation, notifications and platform jobs | PROPOSED |
| Code execution | Worker-mediated Judge0 boundary; never run code in API process | Source flow places backend between client and Judge0; worker isolation proposed |
| Database | One authoritative relational DB initially | Source/application docs describe relational model |
| ORM | Preserve TypeORM initially unless separate migration is justified | Current app repo documents TypeORM |
| Framework | Keep Express or evaluate NestJS in a separate ADR | OPEN |
| Queue | Validate current Redis implementation; BullMQ is a candidate | OPEN |
| Events/outbox | Versioned events, durable intent and idempotent consumers after approval | PROPOSED |
| Deployment | API and worker processes independently deployable | PROPOSED |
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
- [ ] Database owner approves initial database and ORM continuity.
- [ ] Security owner approves tenant authorization and Judge0 boundary.
- [ ] Platform owner approves worker runtime and queue selection.
- [ ] M13/M15/M17/M18 owners approve event, audit and recovery contracts.
- [ ] Target schema and migration gates are reconciled before migration work.

## References

- [AWS: Monolithic vs. microservices architecture](https://aws.amazon.com/compare/the-difference-between-monolithic-and-microservices-architecture/)
- [AWS Well-Architected: Service architecture](https://docs.aws.amazon.com/wellarchitected/2025-02-25/framework/rel_service_architecture_monolith_soa_microservice.html)
- [Microsoft: Microservices architecture style](https://learn.microsoft.com/en-us/azure/architecture/guide/architecture-styles/microservices)
- [Microsoft: Microservices assessment](https://learn.microsoft.com/en-us/azure/architecture/guide/technology-choices/microservices-assessment)
- [Martin Fowler: Microservices Guide](https://martinfowler.com/microservices/)
- [AWS: Decomposing monoliths](https://docs.aws.amazon.com/prescriptive-guidance/latest/modernization-decomposing-monoliths/)
