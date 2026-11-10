# Implementation Readiness and Dependency Report

**Review ID:** DEZ-CMR-001 / Readiness workstream  
**Overall status:** NOT IMPLEMENTATION-READY  
**Basis:** Module 1–18 documents, target schema, RBAC, Page–DB Mapping, Business Flow and specification standard. This is not an application-code or deployment audit.

## 1. Readiness categories

- **Adopted baseline / schema-blocked:** owner module adopted direction but required schema, constraints or shared contracts are not present in the supplied model.
- **Decision-blocked:** owner decisions remain open.
- **Integration-blocked:** target choice exists but dependent module wiring remains incomplete.
- **Unverified:** documents do not establish implementation or test execution.

## 2. Module readiness

| Module | Decision state | Main blockers | Readiness |
|---|---|---|---|
| 1 — Authentication | AUTH-D01–D25 approved | FINANCE_TEAM, UserMembership, INVITED status and membership-scoped sessions | Adopted baseline / schema-blocked |
| 2 — Organization | ORG-D01–D42 adopted | Onboarding status/link, Department/Section lifecycle and unique constraints, canonical Section RBAC | Adopted baseline / schema-blocked |
| 3 — Subscription & Seats | SUB-D01–D40 adopted | Plan/version, Subscription.PENDING/snapshot, quote/invoice terms, WebhookEvent, PaymentRefund and seat ledger | Adopted baseline / schema-blocked |
| 4 — Course & Enrollment | COURSE-D01–D40 adopted | Enrollment state/history, audience, idempotent automatic enrollment events | Adopted baseline / integration-blocked |
| 5 — Problem Management | PROB-D01–D25 adopted | Problem status, ProblemSection, immutable ProblemVersion and TestCase snapshots | Adopted baseline / schema-blocked |
| 6 — Code Submission | SUB-D01–D28 adopted | Option B entities, ProcessingStatus, context/contextId, attempts, outbox and SUB namespace migration | Adopted baseline / schema + traceability blocked |
| 7 — Evaluation | EVAL-D01–D27 adopted | Result/run persistence, hidden-data projections, Module 5/6 integration | Adopted baseline / integration-blocked |
| 8 — Labs | LAB-D01–D38 adopted | LabAssignmentRevision, LabSection, attempt/version linkage and score history | Adopted baseline / schema-blocked |
| 9 — Assessments | ASMT-D01–D36 adopted | AssessmentRevision/Attempt, section, score/history/integrity and Module 6/7 integration | Adopted baseline / schema-blocked |
| 10 — Groups | GRP-D01–D17 open/deferred | Manager-to-Group scope, membership lifecycle/history, Finance visibility | Decision-blocked |
| 11 — Contests | CON-D01–D28 open | Scope, registration, group participation, submission linkage, scoring/penalty/ranking/tie and paid entry | Decision-blocked |
| 12 — Certificates | CERT-D01–D28 open | Eligibility, issue/reissue, template lifecycle, PDF/QR, verification and retention | Decision-blocked |
| 13 — Notifications | NOTIF-D01–D28 open | Event trigger/recipient/channel, delivery/retry, dedupe and event envelope | Decision-blocked |
| 14 — Support Tickets | TICKET-D01–D23 open | Lifecycle, actor rights, assignment, internal comments, SLA and retention | Decision-blocked |
| 15 — Audit Logging | AUD-D07–D20 open; AUD-D01–D06 adopted | Canonical fields, coverage governance, classified failures, actor/subject/target attribution, target-resource visibility and strict per-event metadata allowlist/default-deny policy adopted; exact event metadata manifests, numeric size limits, key/envelope encoding, scope persistence/history, outcome representation, durability, viewer masking and retention remain | Decision-blocked; platform-critical |
| 16 — Student Analytics | ANA-D01–D23 open | Metrics, progress/roadmap model, rating, privacy and aggregation | Decision-blocked |
| 17 — State Machines | FSM-D01–D25 open | Transition catalogues, target fields, history, reversal and owner side effects | Decision-blocked; cross-cutting |
| 18 — Edge Cases | ERR-D01–D32 open | Error, idempotency, Redis, quotas, fairness, outbox/DLQ, provider and frontend retry contracts | Decision-blocked; cross-cutting |

## 3. Suggested dependency order

This is a planning proposal, not an approved delivery schedule.

### Gate A — Identity, organization and authorization
1. Approve the canonical UserMembership/workspace contract.
2. Add FINANCE_TEAM and User INVITED/membership status model.
3. Align RefreshSession and revocation semantics to membership scope.
4. Add organization onboarding and Department/Section lifecycle/uniqueness schema.
5. Reconcile central RBAC with owner decisions, including Section, Manager, Finance, Student Course and HOD College access.

Reason: all modules depend on trusted identity, role and organizational scope.

### Gate B — Financial and shared event foundations
1. Apply Module 3 Plan/Subscription/Invoice/Payment/Refund/Webhook/seat schema.
2. Approve the shared transactional outbox and consumer idempotency architecture.
3. Define a common event envelope, correlation, producer transaction, consumer dedupe and acknowledgment.
4. Close audit durability/identity/scope for privileged operations.
5. Approve the Module 3/6 SUB namespace migration.

Reason: billing/seat enforcement and durable events are prerequisites to enrollment, submission, notification and audit workflows.

### Gate C — Academic source-of-truth
1. Apply Module 4 CourseEnrollment status/history and audience rules.
2. Apply Module 5 Problem status/audience/immutable version and TestCase snapshots.
3. Apply Module 6 Option B CodeSubmission/SubmissionRun/JudgeRun/ProcessingStatus/context/attempt schema.
4. Apply Module 7 normalized testcase result and aggregate persistence.

Reason: Labs, Assessments, Contests, Analytics and Certificates consume these canonical records.

### Gate D — Activity owners
1. Implement Lab revisions, audience, attempts and score history.
2. Implement Assessment revisions, attempts, finalization and result release.
3. Resolve Group Manager scope and membership lifecycle before Group-backed activity access.
4. Resolve Contest permissions/scope/participation/submission/scoring/penalty/tie model.
5. Ensure activity-specific rules call Modules 6/7 rather than duplicating evaluator logic.

### Gate E — Platform output and governance modules
1. Resolve Certificate eligibility, issue/reissue, template and verification.
2. Resolve Notifications event/recipient/channel/delivery semantics.
3. Resolve Support Ticket workflow and internal-comment visibility.
4. Resolve Audit Logging scope relationships, event catalogue, access and retention; the canonical target field names were adopted under AUD-D01, while migration/runtime schema work remains unapproved.
5. Resolve Analytics metrics and build projections from owner-module data only.

### Gate F — State, recovery and QA
1. Approve Module 17 transitions in their owning-module context.
2. Approve Module 18 retry/idempotency/failure/health/readiness/DLQ/retention matrix.
3. Add concurrency, duplicate/out-of-order event, partial-commit, provider timeout and recovery QA.
4. Execute module and cross-module suites; attach migration, security and test-run evidence.

## 4. P0 exit blockers

| ID | Blocker | Owner(s) | Exit evidence |
|---|---|---|---|
| CMR-P0-01 | UserMembership, FINANCE_TEAM and User INVITED status contract | M1/M2 | Approved schema/migration, membership auth integration tests and canonical RBAC |
| CMR-P0-02 | Canonical RBAC and missing Section/Manager scopes | M1/M2/M4/M10/M11/M14/M15 | One consistent role-action-scope matrix reflected in backend policies and tests |
| CMR-P0-03 | Shared durable event/outbox/consumer contract absent from target schema | M3/M6–M9/M13/M15/M17/M18 | Approved event envelope, transactional producer, consumer dedupe, acknowledgment and DLQ/replay design |
| CMR-P0-04 | Audit schema/durability/scope open while modules depend on audit | M8/M15/M18 and all owners | Canonical DTO/schema, event catalogue and operation-class failure policy |
| CMR-P0-05 | Module 3/6 decision and QA namespace collision | M3/M6 and cross-referencing modules | Approved full-reference migration with uniqueness verified |
| CMR-P0-06 | Adopted academic version/attempt/Option B schema absent from conceptual schema | M5–M9 | Approved ERD/migrations and cross-module FK/index constraints |

## 5. Decision blockers

- GRP-D01–D17: Groups and membership.
- CON-D01–D28: Contest lifecycle, participation, scoring and ranking.
- CERT-D01–D28: Certificate lifecycle and eligibility.
- NOTIF-D01–D28: Notification events and channel contract.
- TICKET-D01–D23: Ticket workflow, assignment and escalation.
- AUD-D07–D20 remain open. AUD-D01–D05 adopt canonical fields, coverage governance, classified failures, actor/subject/target separation and target-resource visibility bounded by viewer membership, with no new AuditLog columns. AUD-D06 adopts strict per-event metadata allowlist/default deny, prohibited-secret exclusion and data minimization across all writer paths. Exact event-specific key/type manifests, numeric size/nesting limits, reject/omit behavior, subject key/envelope encoding, scope persistence/history, explicit legacy mapping, durability, viewer masking and runtime schema work remain unapproved.
- ANA-D01–D23: Analytics metrics, progress and rating.
- FSM-D01–D25: State transition and history contracts.
- ERR-D01–D32: Shared failure and recovery contract.

This review does not approve options in those registers.

## 6. Release-readiness exit criteria

- Adopted schema delta, shared ERD, migrations, constraints and indexes reconciled.
- One canonical membership resolver and RBAC matrix implemented and security-tested.
- P0 event/outbox/audit/idempotency contracts approved by owners and implemented.
- Modules 10–18 complete required product/security/architecture decisions for their target implementation slice.
- Every QA test has a unique module-qualified ID, function trace, owner decision/source trace and execution status.
- Cross-module suites pass with evidence, including tenant isolation, concurrency, failure injection and recovery.
- Source code, hidden tests, financial data, internal ticket comments and audit metadata remain protected by approved scopes.

**Current verdict:** The documentation baseline is substantially complete; platform implementation readiness is not. No application code or QA execution evidence was produced by this review.
