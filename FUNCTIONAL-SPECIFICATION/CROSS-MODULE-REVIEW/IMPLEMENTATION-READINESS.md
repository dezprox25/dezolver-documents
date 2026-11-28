# Implementation Readiness and Dependency Report

**Review ID:** DEZ-CMR-001 / Readiness workstream  
**Overall status:** NOT IMPLEMENTATION-READY  
**Basis:** Module 1–18 documents, target schema, RBAC, Page–DB Mapping, Business Flow, specification standard and the Product Decision Baselines ([2026-11-11](./PRODUCT-DECISION-BASELINE-2026-11-11.md), [2026-11-16](./PRODUCT-DECISION-BASELINE-2026-11-16.md)). This is not an application-code or deployment audit. See also [BUILD-READINESS](../../BUILD-READINESS/README.md).  
**Updated:** 16 November 2026 — Module 10–18 rows, P0 statuses and identifier-migration status corrected (R-C03, R-C12). All product decisions, including the Session 12 follow-ups (OWN-12.x), are recorded; the platform is still **NOT IMPLEMENTATION-READY**. 23 November 2026 — **Sessions 13 and 14 decided** (addendum Section 12: OWN-13.1 … OWN-13.21, OWN-14.1 … OWN-14.3). 23 November 2026 — **Session 15 decided** (addendum Section 13: OWN-15.1 … OWN-15.10); these approvals do not authorise implementation or SQL execution.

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
| 3 — Subscription & Seats | SUB-D01–D42 adopted | Plan/version, Subscription.PENDING/snapshot, quote/invoice terms, WebhookEvent, PaymentRefund and seat ledger | Adopted baseline / schema-blocked |
| 4 — Course & Enrollment | COURSE-D01–D40 adopted | Enrollment state/history, audience, idempotent automatic enrollment events | Adopted baseline / integration-blocked |
| 5 — Problem Management | PROB-D01–D25 adopted | Problem status, ProblemSection, immutable ProblemVersion and TestCase snapshots | Adopted baseline / schema-blocked |
| 6 — Code Submission | SUBMIT-D01–D28 adopted | Option B entities, ProcessingStatus, context/contextId, attempts and outbox; SUBMIT identifier namespace migrated in repository docs | Adopted baseline / schema + runtime blocked |
| 7 — Evaluation | EVAL-D01–D27 adopted | Result/run persistence, hidden-data projections, Module 5/6 integration | Adopted baseline / integration-blocked |
| 8 — Labs | LAB-D01–D38 adopted | LabAssignmentRevision, LabSection, attempt/version linkage and score history | Adopted baseline / schema-blocked |
| 9 — Assessments | ASMT-D01–D36 adopted | AssessmentRevision/Attempt, section, score/history/integrity and Module 6/7 integration | Adopted baseline / schema-blocked |
| 10 — Groups | GRP-D01–D17 adopted (Baseline 2026-11-11); OWN-10.13/10.14 | GroupManager, GroupMember history, optional Group Section, invite code schema | Decisions adopted; module-document synchronization in progress (R-D01); schema and implementation pending |
| 11 — Contests | CON-D01–D28 adopted; OWN-2.10, OWN-10.1–10.4, OWN-12.7 | Status enum migration, audience relations, per-problem result, resultsFinalisedAt, contest-only problem visibility | Decisions adopted; module-document synchronization in progress (R-D01); schema and implementation pending |
| 12 — Certificates | CERT-D01–D28 adopted; OWN-3.2/3.3/10.5–10.7 | Certificate status/history, Department-scoped templates, PDF/verification pipeline | Decisions adopted; module-document synchronization in progress (R-D01); schema and implementation pending |
| 13 — Notifications | NOTIF-D01–D28 adopted; OWN-10.8–10.10, OWN-12.3/12.3a | NotificationDelivery and Announcement schema; notification catalogue to be drafted (OWN-10.9) | Decisions adopted; module-document synchronization in progress (R-D01); schema and implementation pending |
| 14 — Support Tickets | TICKET-D01–D23 adopted; OWN-10.11/10.12 | Status/priority/category enum migration (MIG-21), history, SLA calendar, attachments | Decisions adopted; module-document synchronization in progress (R-D01); schema and implementation pending |
| 15 — Audit Logging | AUD-D01–D21 adopted; OWN-3.1 (selective fail-closed), OWN-3.5/12.13 (production gate: Dinesh, before the first paid College), OWN-11.3 (limits) | Central audit event manifest (OWN-11.3, not yet drafted), AuditLog schema with outcome/eventId, AuditOutbox | Decisions adopted and module documents synchronized (16 Nov 2026); manifest, schema and implementation pending; platform-critical |
| 16 — Student Analytics | ANA-D01–D23 adopted; OWN-7.5, OWN-11.1/11.2 | Analytics definitions catalogue (OWN-11.5; candidates not adopted until approved), Roadmap schema | Decisions adopted and module documents synchronized (16 Nov 2026); catalogue, schema and implementation pending |
| 17 — State Machines | FSM-D01–D25 adopted (Baseline 2026-11-11); OWN-2.1/3.2/7.4/7.10/10.1/10.4/12.12 | Central state-transition catalogue (OWN-11.4, drafted 28 Nov 2026, not yet approved; unresolved transitions OPEN), state-history and status schema | Decisions adopted and module documents synchronized (16 Nov 2026); cross-cutting; catalogue, schema and implementation pending |
| 18 — Edge Cases | ERR-D01–D32 adopted; OWN-1.9/3.4/8.2/8.3/11.6/12.15 | Error envelope, idempotency, PostgreSQL rate limiting, round-robin queue, outbox/DLQ engineering design | Decisions adopted and module documents synchronized (16 Nov 2026); cross-cutting; implementation pending |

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
2. Implement the adopted transactional outbox and consumer idempotency (PostgreSQL; OWN-1.4).
3. Design the physical event envelope, correlation, producer transaction, consumer dedupe and acknowledgment from the adopted decisions.
4. Implement audit durability per AUD-D07/OWN-3.1 and draft the central audit event manifest (OWN-11.3).
5. Reconcile the committed Module 3/6 identifier mapping with any external test-management systems.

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
3. Implement the adopted Group Manager scope and membership lifecycle (GRP-D03/D17, OWN-10.13/10.14) before Group-backed activity access.
4. Implement the adopted Contest permissions, audience, participation, scoring and tie model (CON-D01–D28, OWN-2.10, OWN-10.1).
5. Ensure activity-specific rules call Modules 6/7 rather than duplicating evaluator logic.

### Gate E — Platform output and governance modules
1. Implement adopted Certificate eligibility, lifecycle (OWN-3.2), templates and verification.
2. Draft the notification catalogue (OWN-10.9) and implement delivery.
3. Implement the adopted Support Ticket workflow and internal-comment visibility.
4. Draft the central audit event manifest (OWN-11.3); implement AuditLog with AUD-D21 outcome.
5. Approve the analytics definitions catalogue (OWN-11.5) and build projections from owner-module data only.

### Gate F — State, recovery and QA
1. Draft and approve the central state-transition catalogue (OWN-11.4).
2. Implement the adopted Module 18 retry/idempotency/failure/health/readiness/DLQ/retention rules.
3. Add concurrency, duplicate/out-of-order event, partial-commit, provider timeout and recovery QA.
4. Execute module and cross-module suites; attach migration, security and test-run evidence.

## 4. P0 exit blockers

| ID | Blocker | Owner(s) | Exit evidence |
|---|---|---|---|
| CMR-P0-01 | UserMembership, FINANCE_TEAM and User INVITED status contract | M1/M2 | Approved schema/migration, membership auth integration tests and canonical RBAC |
| CMR-P0-02 | Canonical RBAC and missing Section/Manager scopes | M1/M2/M4/M10/M11/M14/M15 | One consistent role-action-scope matrix reflected in backend policies and tests |
| CMR-P0-03 | Shared durable event/outbox/consumer physical model absent from target schema (policy adopted) | M3/M6–M9/M13/M15/M17/M18 | Physical envelope and outbox/DLQ tables designed from the adopted decisions; transactional producer, consumer dedupe and replay implemented and tested |
| CMR-P0-04 | Audit schema and event manifest not yet produced (policy adopted, incl. OWN-3.1) | M8/M15/M18 and all owners | AuditLog schema with outcome, central audit event manifest (OWN-11.3) |
| CMR-P0-05 | Module 3/6 decision and QA namespace collision | M3/M6 and cross-referencing modules | Owner files migrated 11 Nov 2026; residual stale references corrected 16 Nov 2026 (R-C03); external test-management reconciliation remains |
| CMR-P0-06 | Adopted academic version/attempt/Option B schema absent from conceptual schema | M5–M9 | Approved ERD/migrations and cross-module FK/index constraints |

## 5. Decision blockers

All product decisions are now recorded: GRP-D01–D17, CON-D01–D28, CERT-D01–D28, NOTIF-D01–D28, TICKET-D01–D23, ANA-D01–D23, FSM-D01–D25 and ERR-D01–D32 in the Baseline 2026-11-11; OWN-1.1 … OWN-12.16 (including all Session 12 follow-ups) in the addendum of 2026-11-16; Sessions 13 and 14 (OWN-13.1 … OWN-13.21, OWN-14.1 … OWN-14.3) were decided on 23 November 2026 and recorded in Section 12 of the addendum; Session 15 (OWN-15.1 … OWN-15.10) was decided on 23 November 2026 and recorded in Section 13. The remaining blockers are drafts to be produced and approved — central audit event manifest (OWN-11.3), central state-transition catalogue (OWN-11.4), analytics definitions catalogue (OWN-11.5), notification catalogue (OWN-10.9), OpenAPI contract (OWN-5.2) with the error-code catalogue (OWN-14.3), field-level defaults and edge cases in the build plan (OWN-13.21), engineering standards (OWN-5.3), test fixture plan (OWN-5.6) — plus schema, implementation, load-test (OWN-14.2) and QA evidence.

- AUD-D12 (cursor pagination, default 50) vs OWN-7.14 (default 20, offset metadata): **resolved** — AUD-D12 is an approved exception to OWN-7.14; retention stays AUD-D10 (amended by OWN-13.7, 2026-11-23).
- NOTIF-D08 (cursor "load more", 20 per page, max 100) vs OWN-7.14: **resolved** — approved exception (OWN-15.9) (added by OWN-15.9, 2026-11-23).
- Where the DEMO/TRIAL read-only period and SUSPENDED step live (OWN-13.2): **resolved** — on the Subscription; College status unchanged; extension moves the Subscription end date (OWN-15.1) (added by OWN-15.1, 2026-11-23).
- AUD-D01–D21 are adopted (AUD-D07 amended by OWN-3.1); physical schema, the central audit event manifest, security implementation and QA evidence remain open. Historical note (pre-16 Nov): AUD-D01–D05 adopt canonical fields, coverage governance, classified failures, actor/subject/target separation and target-resource visibility bounded by viewer membership, with no new AuditLog columns. AUD-D06 adopts strict per-event metadata allowlist/default deny, prohibited-secret exclusion and data minimization across all writer paths. Exact event-specific key/type manifests, numeric size/nesting limits, reject/omit behavior, subject key/envelope encoding, scope persistence/history, explicit legacy mapping, durability, viewer masking and runtime schema work remain unapproved.
This review does not itself approve options; it reports decisions recorded in the Baselines.

## 6. Release-readiness exit criteria

- Adopted schema delta, shared ERD, migrations, constraints and indexes reconciled.
- One canonical membership resolver and RBAC matrix implemented and security-tested.
- P0 event/outbox/audit/idempotency contracts approved by owners and implemented.
- Modules 10–18 complete required product/security/architecture decisions for their target implementation slice.
- Every QA test has a unique module-qualified ID, function trace, owner decision/source trace and execution status.
- Cross-module suites pass with evidence, including tenant isolation, concurrency, failure injection and recovery.
- Source code, hidden tests, financial data, internal ticket comments and audit metadata remain protected by approved scopes.

**Current verdict:** The documentation baseline is substantially complete; platform implementation readiness is not. No application code or QA execution evidence was produced by this review.


## 7. Foundation consolidation progress and remaining gates

**Latest documentation pass:** Three foundation/schema batches have been consolidated in the cross-module review. This records documentation progress only; it does not represent schema implementation, application code, migration execution, or QA execution.

| Batch | Updated review artifact | Result | Remaining blocker |
|---|---|---|---|
| 1A — Identity and membership | [Entity Schema Alignment](./ENTITY-SCHEMA-ALIGNMENT.md) §7 | Global User, membership-owned role/scope, separated lifecycle states, membership-aware session rules and schema delta are documented | Exact UserMembership shape/status, legacy backfill, active context and session FK/representation still require engineering approval |
| 1B — RBAC | [RBAC/Page/DB Alignment](./RBAC-PAGE-DB-ALIGNMENT.md) §7 | Canonical request authorization sequence and adopted role/scope refinements are documented | Full resource/action/page/API matrix and route-level tests remain open |
| 2A — Event architecture | [Event/State/Resilience](./EVENT-STATE-RESILIENCE.md) §6 | Owner boundaries and a transactional-outbox candidate are documented as a proposal | Envelope, transaction semantics, dedupe, acknowledgment, retry/DLQ/replay and owner approvals remain open |
| 2B — Readiness | This section | Readiness gates and next execution order consolidated | P0 contracts, remaining owner decisions, migrations, implementation and QA evidence remain outstanding |
| 3A — Target schema | [Target Schema Blueprint](./TARGET-SCHEMA-BLUEPRINT.md) | Adopted Modules 1–9 schema requirements and Module 15 AUD-D01–D06 consolidated into one logical design draft | Physical fields/types/cardinality, unresolved Module 10–18 decisions and final ERD approval remain open |
| 3B — Migration planning | [Schema Migration Register](./SCHEMA-MIGRATION-REGISTER.md) | Twenty migration/backfill work packages, sequencing, validation and approval controls documented | Profiling, owner approval, DDL and all migration execution remain outstanding |

### 7.1 Correct current baseline

The cross-module review inventory recorded **18 modules, 305 main function IDs and 2,523 module QA cases** at the time of that review (current, 28 Nov 2026: **325 functions and 2,732 QA cases**; see QA-AND-ID-TRACEABILITY.md). It records **301 adopted decision rows in Modules 1–9** and **218 newly adopted decision rows across Modules 10–18** (plus the new AUD-D21 outcome-field decision). The original 132 overlapping QA identifier strings have been removed in repository documentation by retaining Module 3 SUB-QA and migrating Module 6 to SUBMIT-QA. The repository now has 2,523 distinct QA IDs; no QA case was executed.

These are documentation inventory measures only. They do not indicate implementation or test completion.

### 7.2 P0 gate status after the two batches

| P0 | Current documentation status | What still prevents closure |
|---|---|---|
| CMR-P0-01 — Identity/membership | Target rules consolidated in Entity Schema Alignment §7 | Owner-approved relational model, membership status lifecycle, legacy data migration/backfill, active-context/session model, indexes/FKs and implementation tests |
| CMR-P0-02 — Canonical RBAC | Authorization rules consolidated in RBAC/Page/DB Alignment §7 | Complete resource/action/scope/field-projection matrix, owner reconciliation for open modules, API policy implementation and security tests |
| CMR-P0-03 — Shared events/outbox | Adopted (Baseline platform rules; Event/State/Resilience §6 updated 16 Nov 2026) | Final envelope/schema, migrations, implementation and cross-module tests |
| CMR-P0-04 — Audit contract | AUD-D01–D21 adopted, including outcome; durability amended by OWN-3.1; immutable storage gate OWN-3.5/12.13 | Central audit event manifest (OWN-11.3), schema migration, scope-history implementation, privacy enforcement and QA |
| CMR-P0-05 — M3/M6 ID collision | Owner files migrated 11 Nov 2026; residual Module 6-meaning `SUB-D` references in Modules 17/18 and cross-module reviews corrected 16 Nov 2026 | External test-management reconciliation |
| CMR-P0-06 — Academic schema | Missing adopted target entities/fields inventoried | Approved ERD, field/cardinality/constraint decisions, migrations/backfill and integration tests |

### 7.3 Completed documentation batches and next execution phase

The following nine two-deliverable batches are complete and recorded below:

1. Identity/membership + RBAC contract.
2. Event/outbox/recovery ownership proposal + readiness gates.
3. Target schema blueprint + migration/backfill register.
4. Module 3/6 decision and QA namespace collision map.
5. Groups + Contests owner-contract reconciliation.
6. Certificates + Notifications owner-contract reconciliation.
7. Support Tickets + Audit producer-boundary reconciliation.
8. Student Analytics + State Machines owner-contract reconciliation.
9. Edge Cases + all-18-module integration matrix.

**Next phase — product/architecture decision closure:** begin with the highest-impact P0 shared contracts, then process remaining owner decision registers in dependency-aware pairs. For every batch, prepare a recommendation and evidence map, distinguish facts from choices, obtain explicit owner approval, and update the owner decision log, function specification, QA expected outcomes and integration matrix together. Do not silently adopt recommendations or implement schema/code.

### 7.4 Definition of documentation-ready for engineering estimation

A module or shared platform slice can enter engineering estimation only when:

- Its owner decisions are adopted or explicitly marked as deferred with an agreed exclusion.
- Canonical entities, fields, relationships, constraints and data ownership are traceable.
- Every action has role, scope, field projection and state-transition authority.
- Producer/consumer contracts specify payload, delivery, dedupe and failure ownership where applicable.
- QA cases are uniquely identified and trace to a function and decision/source rule.
- Dependencies and migration/backfill assumptions are explicit.

This gate permits estimation and detailed design; it does **not** mean production release-ready.

### 7.5 What is deliberately not being done

- No application code, migration, database table, API, worker, queue or UI has been created or modified by this documentation pass.
- No open product decision has been silently approved by adding a recommended architecture.
- No current QA case is marked passed; test execution evidence must come from the engineering/QA environment.
- The source schema remains an unchanged conceptual baseline until approved target schema work is separately authorized.

**Current verdict:** Identity, RBAC, event ownership, target schema and migration planning are now consolidated as documentation artifacts. Physical schema approval, unresolved product decisions, migrations, implementation and QA evidence remain outstanding. Platform remains **NOT IMPLEMENTATION-READY**.


### 7.6 Batch 4 — Identifier migration map completed

The Module 3/6 collision scan is complete across the repository documentation set. The detailed owner mapping and exact selective cross-reference list are in [QA and ID Traceability §7](./QA-AND-ID-TRACEABILITY.md#7-module-3--module-6-namespace-migration-map--verified-proposal).

| Item | Result |
|---|---|
| Current collision | 28 decision IDs and 132 QA IDs |
| Proposed convention | Keep Module 3 `SUB-D/SUB-QA`; migrate Module 6 to `SUBMIT-D/SUBMIT-QA` |
| Verified external Module 6 decision cross-reference owners | Module 17 FSM-F004; Module 18 ERR-F003/F004/F005/F009/F012 |
| Confirmed Module 3 references that must remain unchanged | Module 15 audit docs; Module 17 FSM-F001/F007/F015; Module 18 ERR-F003/F009/F012 |
| External QA-ID references found in scanned repository | None outside Module 3/6 QA owners and trace inventory |
| Identifier renames performed | At the time of Batch 4: 0. Later performed (owner files 11 Nov 2026; residual references 16 Nov 2026) — see QA-AND-ID-TRACEABILITY §7 |
| Required next action | External test-management reconciliation only |

The module QA inventory was 2,523 cases at the time of this review (2,732 on 28 Nov 2026). An approved complete rename would produce 2,523 distinct QA ID strings instead of the current 2,391 distinct bare strings; it does not imply any test was executed.

**Batch 4 status (historical):** Mapping and internal repository reference scan complete at the time. The migration was later executed; external test-management links remain to be reconciled.


### 7.7 Batch 5 — Groups and Contests source reconciliation completed

| Module | Source-resolved owner boundary | Still open |
|---|---|---|
| 10 — Groups | COURSE-D39 governs GroupCourseProblem; ASMT-D06/D07/D08/D18/D32/D34 govern Assessment Group targeting (any number of Groups, OWN-16.30) and individual attempts; LAB-D05/D14/D15/D16/D19/D23/D25 govern Group-Lab eligibility and individual submissions; Modules 13/15 retain notification/audit ownership | Manager-to-Group scope, Group create/manage permissions, invite-code lifecycle, name uniqueness, membership exit/history, Finance visibility, capacity and Contest team/member-change policies |
| 11 — Contests | Module 6 governs `context=CONTEST` / `contextId=Contest.id`; Module 5 governs immutable ProblemVersion; Module 7 governs grading and hidden-test privacy; Modules 12/13/16/17/18 retain certificate, delivery, rating, state and recovery ownership | Contest scope/roles, registration model, Group/team participation, lifecycle/windows, score/penalty, ranking/ties, release, paid entry, event triggers and live leaderboard channel |

These are source-derived owner constraints, not newly adopted Module 10 or 11 decisions. The owner decision logs remain unapproved where product choices are still required.

**Batch 5 status:** Reconciliation documented in Module 10 and Module 11 README files, linked from the cross-module review index. No schema or QA changes and no product decisions were silently approved.


### 7.8 Batch 6 — Certificates and Notifications source reconciliation completed

| Module | Owner contracts already established | Open decisions that remain |
|---|---|---|
| 12 — Certificates | Target source model only has Course/Contest achievement relations; Module 4 owns HOD-verified Course completion; Module 11 owns Contest results; Modules 13/15/17/18 own notification, audit, state and recovery boundaries; RBAC owns baseline role scope | Eligibility, issue trigger/authority, source cardinality, template security/versioning, PDF/QR/verification, revocation/expiry, retention and notification details |
| 13 — Notifications | Target Notification is a per-recipient inbox row; NotificationType is a category enum; authenticated recipient ownership applies; Modules 1/3/4/6–12 own source events; Module 15 owns audit and Module 18 owns recovery | Event and recipient catalogue, staff create/update/read permissions, channel policy, templates, preferences, retention, dedupe, event envelope, email security, WebSocket scope and delivery history |

The source reconciliation is documented in the Module 12 and Module 13 README files and linked from the cross-module index. It does not adopt CERT-D01–D28 or NOTIF-D01–D28 and does not add schema fields, event triggers or delivery channels.

**Batch 6 status:** Source-reuse pass complete; decision log and engineering readiness remain open.


### 7.9 Batch 7 — Support Tickets and Audit boundary reconciliation completed

| Module | Source-resolved owner boundary | Remaining unresolved work |
|---|---|---|
| 14 — Support Tickets | Ticket and comment entities/fields/enums; requester ownership; role-level scope; Module 13 notification ownership; Module 15 audit policy; Module 17 transition framework; Module 18 reliability ownership | Staff queue/assignment scope, internal-comment confidentiality, state transition graph, HOD verification, SLA/escalation, attachments, retention, ticket scope relation and ticket-specific audit/notification catalogue |
| 15 — Audit Logging | AUD-D01–D06 adopted; canonical fields, owner event catalogues, classified failure coverage, actor/subject/target separation, target-resource visibility and strict per-event metadata allowlist/default deny. Module 14 ticket producer boundary documented. | AUD-D07–D20; exact owner event manifests, size/key limits, subject context and event envelope, scope history, durability, dedupe, retention, export, UI/taxonomy, masking, IP/UA and audit-access policy |

Module 14 README now requires a trusted target-scope resolution because the current SupportTicket schema stores College/requester/assignee but no Department/Section/Group fields. Module 15 README records that any Ticket audit metadata must be allowlisted and that Ticket descriptions/internal comments/attachments are not copied by default. No ticket workflow or AUD-D07 decision has been approved by this reconciliation.

**Batch 7 status:** Cross-module ownership and target schema boundaries documented. Product decisions and technical contracts remain open.


### 7.10 Batch 8 — Student Analytics and State Machines reconciliation completed

| Module | Source-resolved boundary | Decisions still open |
|---|---|---|
| 16 — Student Analytics | Owner data authority M1–M15; target Leaderboard is ContestScoreRank-based; Course completion is HOD-verified; M12 owns certificate eligibility; no target Roadmap/PathProgress/RoomProgress or platformRating model; no Faculty role in RBAC | Metric formulas/KPIs, access matrix, path/progress model, zero-step and skip rules, Contest ranking and any separate rating, privacy threshold, export, retention, freshness and analytics architecture |
| 17 — Functional State Machines | Domain owner retains business-state authority; M17 coordinates shared transition invariants; M18 owns recovery; M13 notification and M15 audit side effects remain separate; adopted target state baselines consolidated | Exact per-domain transition graphs, transition permissions, state history, transaction/concurrency, outbox/DLQ/replay, timing/reversal and legacy migration policy |

Module 16 and Module 17 README files now contain cross-module reconciliations. These narrow the decision space but do not close ANA-D01–D23 or FSM-D01–D25. Historical analytics calculations and legacy state transitions are not adopted as target behavior.

**Batch 8 status:** Owner-contract reconciliation documented and indexed. Analytics and state-machine product/architecture decisions remain open.


### 7.11 Batch 9 — Edge Cases and full integration matrix completed

| Deliverable | Result | Remaining gate |
|---|---|---|
| Module 18 — Edge Cases | Module 18 README §12 now reconciles ERR owner boundaries with M1–M17 adopted rules, separates login/submission/generic quotas, preserves provider-specific fail-closed and audit Lab exception, and maps feature-specific outage decisions | ERR-D01–D32 remain open; no generic fail-open/fail-closed, retry constants, circuit breaker, outbox or DLQ behavior was approved |
| Platform Integration Matrix | [PLATFORM-INTEGRATION-MATRIX.md](./PLATFORM-INTEGRATION-MATRIX.md) covers all 18 module owners, upstream/downstream boundaries, critical end-to-end paths, shared contract register and dependency gates | Owner-specific APIs/events/schema/permissions still need formal approval; matrix is not an API/event catalogue or implementation |

### 7.12 Foundation documentation pass — consolidated result

Completed documentation batches:
1. Identity/membership + RBAC contract.
2. Event/outbox/recovery ownership proposal + readiness gates.
3. Target schema blueprint + migration/backfill register.
4. Module 3/6 decision and QA namespace collision map.
5. Groups + Contests owner-contract reconciliation.
6. Certificates + Notifications owner-contract reconciliation.
7. Support Tickets + Audit producer-boundary reconciliation.
8. Student Analytics + State Machines owner-contract reconciliation.
9. Edge Cases + all-18-module integration matrix.

The cross-module review index now links the source alignment registers, target schema blueprint, migration register, owner reconciliations and master integration matrix.

**What this completion means:** the cross-module documentation baseline has been consolidated and the principal ownership/dependency boundaries are visible in one place.

**What it does not mean:** product decisions are not all adopted; schema/DDL and migration are not approved or executed; APIs/events are not fully specified; no application code, UI, worker, database or runtime behavior was changed; no QA case was executed or marked passed.

### 7.12a Status after the Product Decision Baseline addendum (16 November 2026)

The statements in §7.7–§7.11 that Module 10–18 decisions are "open" are historical. All Module 10–18 decisions are adopted (Baseline 2026-11-11) and the Product Owner decisions OWN-1.1 … OWN-12.16 are recorded in the [addendum](./PRODUCT-DECISION-BASELINE-2026-11-16.md), including all Session 12 follow-ups. Document precedence is OWN-1.12. Modules 15–18 and the cross-module reviews were synchronized on 16 November 2026. Overall status remains **NOT IMPLEMENTATION-READY**: drafts (OWN-5.2/5.3/5.6/10.9/11.3/11.4/11.5), schema, implementation and QA evidence are outstanding. See [BUILD-READINESS](../../BUILD-READINESS/README.md).

### 7.12b Status after Section 12 of the addendum (23 November 2026)

Sessions 13 and 14 are decided (OWN-13.1 … OWN-13.21, OWN-14.1 … OWN-14.3) and applied to Modules 10–18 and these review registers: Contest rounding half up (OWN-13.13); certificate template titles unique per Department (OWN-13.19); no Finance announcements (OWN-13.17); ticket reopen status and no automatic escalation flag (OWN-13.15/13.16); clean start with no legacy data migration (OWN-13.18); audit pagination exception (OWN-13.7); DEMO/TRIAL end, User reactivation/restore and self-action safeguards (OWN-13.2/13.4/13.5); bulk Problem import job (OWN-14.1); mandatory idempotency and optimistic concurrency (OWN-13.10); demo load-test target (OWN-14.2); error-code catalogue with the OpenAPI contract (OWN-14.3). Overall status remains **NOT IMPLEMENTATION-READY**.

### 7.12c Status after Section 13 of the addendum (23 November 2026)

Session 15 is decided (OWN-15.1 … OWN-15.10) and applied to Modules 13, 15, 17 and 18 and these review registers: DEMO/TRIAL expiry and extension on the Subscription, College status unchanged (OWN-15.1); seat usage = active + pending reservations (OWN-15.2); Student reactivation blocked without a free seat, HTTP 409 `SEAT_CAPACITY_EXCEEDED` (OWN-15.3); MFA recovery with 10 hashed single-use codes and audited reset by another SUPER_ADMIN (OWN-15.4, FSM-F017); College-wide Lab/Assessment audience kept, cross-College forbidden (OWN-15.5); import job access, one target per job and HTTP 409 `DUPLICATE_IMPORT` (OWN-15.6); 100 MiB ZIP and archive format (OWN-15.7); Manager manual Problem authoring in the demo (OWN-15.8); notification inbox pagination exception (OWN-15.9); stale Manager bulk Student import statement removed (OWN-15.10). Schema: MIG-29/30/33 amended, MIG-34 added. **All Session 1–15 questions are decided.** These approvals do not authorise implementation or SQL execution; overall status remains **NOT IMPLEMENTATION-READY**.

### 7.13 Immediate next execution phase

Move from document reconciliation to **decision closure**, still in two-module batches where dependency and decision ownership permit:

1. Reconcile the committed product baseline with owner function/API/QA specifications; complete canonical RBAC, outbox/audit implementation design and external test-management ID mapping.
2. Close remaining owner decisions for Modules 10–18 in dependency-aware pairs. Recommendations may be prepared from existing sources, but only the Product Owner can adopt target behavior.
3. Update the owning decision register, function specifications, QA expected outcomes and integration matrix together for every adopted decision.
4. After decisions stabilize, complete physical ERD/field definitions and migration plan; keep DDL separate until authorized.
5. Produce implementation epics and acceptance criteria only from approved contracts.
