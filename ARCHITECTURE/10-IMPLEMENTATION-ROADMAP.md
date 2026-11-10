# 10 — Implementation and Service-Extraction Roadmap

**Status:** Recommended sequence. Dates and staffing remain to be assigned by the team.

## 1. Guiding approach

Stabilize product and architecture decisions before restructuring. Then establish module boundaries, migrate core capabilities, implement the execution pipeline, complete platform capabilities and validate production operations. Avoid an uncontrolled rewrite that changes framework, ORM, schema and deployment at the same time.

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

## 3. Phase details and exit criteria

### Phase 0 — Architecture and product decisions
- Approve or amend ADR-001.
- Confirm implementation repository and target product scope.
- Reconcile module ownership and dependencies.
- Close P0 schema and identifier namespace issues.
- Resolve FINANCE_TEAM RBAC/schema discrepancy.
- Verify current framework, ORM, DB, Redis, deployment and Judge0 configuration from code/config.
- Assign owners to queue/event/outbox/audit/notification/recovery gates.

**Exit:** approved ADR, owners and decisions recorded; no unapproved migration.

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
Perform load/soak/failure-injection tests, backup restore drills, Judge0 security/capacity tests, tenant isolation, dashboards/alerts, SLO and rollback validation.

**Exit:** critical flows meet agreed SLOs, no unresolved P0 security/data-integrity issue, operations can recover.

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
2. Confirm source code repository and inventory current code/routes/models.
3. Map existing code to M1–M18 and identify legacy/out-of-scope features.
4. Add module boundary and dependency tests.
5. Reconcile target schema and migration gates.
6. Implement trusted auth context and tenant-scoped query conventions.
7. Introduce worker entry point and controlled Judge0 adapter.
8. Approve event/outbox/audit before durable event implementation.
9. Deliver one vertical reference workflow end-to-end.
10. Expand module-by-module with QA evidence.
