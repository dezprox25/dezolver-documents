# 10 — Implementation and Service-Extraction Roadmap

**Status:** Recommended sequence. Dates and staffing remain to be assigned by the team.

## 1. Guiding approach

Stabilize product and architecture decisions first. Then establish module boundaries, build core capabilities, implement the execution pipeline, complete platform capabilities and validate production operations. DEZOLVER is a **new build** from these documents (OWN-1.1), so there is no framework, ORM or hosting migration of the legacy app; the technology stack is fixed by OWN-1.2–OWN-1.11.

## 2. Roadmap overview

```mermaid
flowchart TD
 P0[Phase 0: Architecture and product decisions] --> P1[Phase 1: Module boundaries and foundations]
 P1 --> P2[Phase 2: Identity, organization, subscription and academic core]
 P2 --> P3[Phase 3: Submission, Judge0 and evaluation]
 P3 --> P4[Phase 4: Labs, assessments, groups and contests]
 P4 --> P5[Phase 5: Platform services, audit and analytics]
 P5 --> P6[Phase 6: Production readiness and scale]
 P6 --> P7[Phase 7: Evidence-based service extraction if needed]
```

## 2a. Demo plan (OWN-16.6, 24 November 2026)

The demo includes the platform's main features in full: Labs, Assessments, Groups, Contests, Certificates and Student Analytics (OWN-16.6). **Phases 1–5 are therefore part of the demo** for the modules below (Courses and Notifications excepted, OWN-16.24, OWN-16.16). Phase 6 follows the demo, except the demo load test (OWN-14.2), which is part of demo acceptance. The demo runs on dummy data with internal testers (OWN-16.9). The order keeps the dependencies: every activity runs student code through the Module 6/7 pipeline, Labs and Contests can target Groups, and Certificates and Analytics read finalised activity results.

| Demo milestone | Roadmap phase | Modules | Demo is shown when |
|---|---|---|---|
| D1 Foundations | 1 | Repository, CI, migrations, auth context, error contract, audit and outbox plumbing | No cross-module writes; architecture and authorisation tests pass in CI |
| D2 Organisation and people | 2 | M1, M2, M3 (DEMO/TRIAL entitlement and seats) | A College is onboarded through the UI; staff and Students are invited and active |
| D3 Problems | 2 | M5 (authoring, test cases, versions, bulk import) | The HOD publishes a Problem |
| D4 Code execution | 3 | M6, M7 | A Student's submission is judged on Judge0 and the result shown with hidden cases masked |
| D5 Main activities | 4 | M10 Groups, M8 Labs, M9 Assessments, M11 Contests, each with its M15 audit events (OWN-16.17) | A Lab, an Assessment and a Contest each run end to end, with scoring, result release and the contest leaderboard |
| D6 Results and insight | 5 | M12 Certificates, M16 Student Analytics (definitions OWN-16.15) | Certificates are issued and publicly verified; dashboards show finalised results only |
| D7 Demo acceptance | 6 (load test only) | All of the above | Load test at 500 active users and 150 simultaneous submissions (OWN-14.2); Demo Pack acceptance checklist passed |

**After the demo:** M14 Support Tickets first (OWN-16.8); then M4 Courses and Enrollment (OWN-16.24); the rest of Phase 6 (backup restore drills, SLOs, Judge0 security tests, the audit tamper-proofing gate before the first paid College, OWN-12.13), M13 Notifications in v1 (OWN-16.16), PAID billing and payments, the audit log viewer, and Phase 7.

**Judge0 for the demo (OWN-16.10, 28 Nov 2026):** development uses public Judge0 CE with dummy data; official Judge0 CE is self-hosted on AWS EC2 **before milestone D7**, so the load test and demo acceptance run on it. PAID billing stays after the demo (OWN-16.11).

## 3. Phase details and exit criteria

### Phase 0 — Architecture and product decisions
- Approve or amend ADR-001 (sign-off owners per OWN-5.5).
- ~~Confirm implementation repository and target product scope.~~ Decided: new build from these documents (OWN-1.1); HR/payroll out of scope (OWN-12.16).
- Reconcile module ownership and dependencies.
- Close P0 schema and identifier namespace issues.
- ~~Resolve FINANCE_TEAM RBAC/schema discrepancy.~~ Resolved: FINANCE_TEAM is an adopted tenant role (Baseline 2026-11-11, Target Schema Blueprint).
- ~~Verify current framework, ORM, DB, Redis, deployment and Judge0 configuration from code/config.~~ Decided: NestJS (OWN-1.2), hand-written SQL migrations + Kysely (OWN-1.3, OWN-12.1), PostgreSQL 17 (OWN-1.10), PostgreSQL queue (OWN-1.4), no Redis initially (OWN-1.9), AWS `ap-south-1` (OWN-1.6), Judge0 path per OWN-1.5 and OWN-12.2.
- Assign owners to queue/event/outbox/audit/notification/recovery gates.

**Exit:** approved ADR, owners and decisions recorded; no unapproved migration (local Docker and CI: authorised, OWN-18.4).

### Phase 1 — Modular backend foundation
- Create explicit module composition and public interfaces.
- Define trusted auth context with actor and active tenant membership.
- Standardize validation, errors and API response contract.
- Define transaction and table ownership rules.
- Add dependency lint and architecture tests.
- Add request/job correlation and worker bootstrap conventions.

**Exit:** no cross-module writes/private imports; architecture and authorization tests in CI.

### Phase 2 — Core domains
Suggested order: M1 identity, M2 organization, M3 subscription/seats, M4 courses/enrollment, M5 problems/versioning.

**Exit:** onboarding, membership, role/scope, subscription, enrollment and problem publishing/version contracts adopted; tenant tests pass.

### Phase 3 — Execution pipeline
Implement M6 submission lifecycle, worker/Judge0 adapter and M7 evaluation aggregation/recovery.

**Exit:** code never executes in API process; duplicate delivery cannot duplicate grading; infra failures differ from code verdicts; hidden tests protected; pipeline observable and failure-tested.

### Phase 4 — Academic activities
Implement M8 Labs and M9 Assessments using M6/M7; then M10 Groups and M11 Contests after product decisions are adopted.

**Exit:** each activity owns lifecycle, eligibility, attempts and scoring; deadline, concurrency and finalization tests pass.

### Phase 5 — Platform services
Implement M12 Certificates, M13 Notifications, M14 Support, M15 Audit and M16 Analytics with M17 transition rules and M18 recovery.

**Exit:** certificate lifecycle, notification delivery state, audit policy, analytics metric source and recovery contract are adopted and testable.

### Phase 6 — Production readiness
Perform load/soak/failure-injection tests, backup restore drills, Judge0 security/capacity tests (self-hosted EC2 instance), tenant isolation, dashboards/alerts, SLO and rollback validation. Test against the pilot targets in OWN-5.4 and report p50/p95/p99. Pass the audit production-readiness gate (OWN-3.5; owner Dinesh (CTO), before the first paid College goes live, OWN-12.13).

**Exit:** critical flows meet the OWN-5.4 pilot targets, no unresolved P0 security/data-integrity issue, operations can recover.

### Phase 7 — Service extraction
Extract only a bounded capability that satisfies measurable criteria. Use a strangler migration: route one narrow use case through a stable interface, compare outputs, transfer single-writer ownership and retire the old path only after reconciliation.

## 4. Candidate extraction priorities

| Capability | Potential | Why | Prerequisites |
|---|---|---|---|
| M6/M7 submission/evaluation processing | High | Compute-intensive, bursty, distinct resource/failure profile | Stable run/job lifecycle, metrics, ownership and recovery |
| M13 Notifications | High | Provider delivery, retry and throughput can vary independently | Recipient/channel dedupe and event contract |
| M16 Analytics | High | Read-heavy, derived and potentially rebuildable projections | Adopted metrics, source contracts and privacy |
| M12 Certificate rendering | Medium | Artifact generation can be separately scaled | Eligibility/artifact lifecycle |
| M3 payment integration | Medium | External webhooks and reconciliation differ operationally | Financial authority and webhook model |
| M1/M2 identity/organization | Low initially | Central cross-cutting security invariants | Mature identity and membership contracts |
| M4/M5 courses/problems | Low initially | Closely related content and versioning | Stable content/enrollment contracts |
| M8–M11 labs/assessments/groups/contests | Low initially | Strong business collaboration | Stable attempt, participation and scoring rules |

Priorities are candidates, not approval to decompose.

## 5. Extraction decision criteria

Require evidence of:
- independent scaling need that workers cannot satisfy;
- release coupling that materially blocks delivery;
- stable bounded context and public API;
- dedicated owning team and on-call responsibility;
- independent data ownership/migration plan;
- meaningful fault-isolation benefit;
- mature tracing, security, deployment automation and incident handling;
- measured benefit exceeding cost and latency.

## 6. Anti-patterns

- 18 microservices because there are 18 functional modules.
- Rewriting framework, ORM, DB schema, queue and hosting in one release.
- Treating directory structure as enough to enforce modularity.
- Shared repositories that any module can write.
- Judge0 execution inside HTTP request handlers.
- Ungoverned events or messages with no versioning/dedupe.
- Assuming exactly-once delivery.
- Premature Kafka/Kubernetes or database-per-module.
- Extracting services without an operational owner, runbook and telemetry.

## 7. First engineering backlog

1. Approve architecture and scope.
2. Create the new repository and engineering standards (OWN-1.1, OWN-5.3); the legacy app is reference only.
3. Draft the OpenAPI contract from the approved specifications for Product Owner approval (OWN-5.2).
4. Add module boundary and dependency tests.
5. Reconcile target schema and migration gates.
6. Implement trusted auth context and tenant-scoped query conventions.
7. Introduce worker entry point and controlled Judge0 adapter.
8. Approve event/outbox/audit before durable event implementation.
9. Deliver one vertical reference workflow end-to-end.
10. Expand module-by-module with QA evidence.
