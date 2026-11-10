# DEZOLVER — Cross-Module Integration Matrix

**Review ID:** DEZ-CMR-001 / Integration workstream  
**Version:** 0.1 — owner-boundary consolidation  
**Baseline:** Modules 1–18, target schema transcription, RBAC, Page–DB Mapping v2, Business Flow v2 and cross-module review  
**Status:** Integration design draft — NOT an approved API/event catalogue, final ERD, implementation specification or release plan

> This matrix defines domain ownership and integration boundaries. It does not invent event names, API endpoints, payload fields, permission grants or target schema not already approved by the owner module. An owner contract may be adopted while its physical implementation remains pending.

## 1. Integration principles

1. One canonical owner per domain entity and business state.
2. Consumers read an owner-approved projection or call an owner-authorized interface; they do not mutate another module's source-of-truth state.
3. Authentication and active membership scope are resolved centrally; caller-provided IDs do not grant access.
4. Page–DB Mapping is not an authorization grant.
5. Event emission, audit capture, notification delivery, analytics projection and retry/replay are distinct responsibilities.
6. Shared event/outbox architecture is currently a proposal. No producer/consumer can assume a finalized envelope, database table or queue contract.
7. Owner decisions take precedence over legacy implementation. Open decisions remain explicit blockers.
8. QA case counts are inventories, not execution evidence.

## 2. Module ownership and integration matrix

| Module | Canonical responsibility / source of truth | Important upstream dependencies | Downstream consumers / integration boundary | Current open gate |
|---|---|---|---|---|
| 1 — Authentication & User Lifecycle | Global User, credentials, account status, membership/session identity | M2 organization workspace; invitation/identity validation | All modules consume authenticated principal, active membership and session scope; M15 audits classified security actions | UserMembership/Invitation physical schema, membership lifecycle, session-to-membership binding and migration |
| 2 — College/Department/Section | College hierarchy, Department, Section, onboarding and structure lifecycle | M1 global identity/membership; M3 seats/subscription ownership | M1 authorization, M3 seat allocations, M4 courses/enrollment, M8/9 academic audience, M10 Group scope, M14 ticket scope, M15 target resource scope | Full organization transition/uniqueness schema and central RBAC reconciliation |
| 3 — Subscription & Seats | Plan/quote/subscription/invoice/payment/refund, provider authority and seat ledger | M1/M2 College and membership; external payment provider | M13 billing notices, M15 financial audit, M17 status catalogue, M18 payment/webhook retry and reconciliation | Plan/quote/financial schema; webhook event; refund/seat ledger; idempotent settlement and outbox |
| 4 — Course & Enrollment | Course, audience, CourseEnrollment and HOD-verified completion | M1/M2 scope; M3 access/entitlement where required | M13 notices, M15 audit, M16 progress analytics, M8/9 course/eligibility checks | Enrollment status/history, audience, event/outbox integration and historical migration |
| 5 — Problem Management | Problem, TestCase, audience and immutable ProblemVersion | M1/M2 authoring scope; course/lab/assessment/contest owners consume published content | M6 pinned submission version; M7 evaluation snapshot; M8/9/11 activity content; M15 audit | Problem status, ProblemSection, ProblemVersion and testcase snapshot schema |
| 6 — Code Submission & Judge0 | CodeSubmission parent, SubmissionRun, JudgeRun, attempt/idempotency and Judge0 handoff | M1/2 identity/scope; M5 ProblemVersion; M8/9/11 activity context | M7 evaluation; M8/9/11 owner activities; M13 notices where approved; M15 audit; M16 safe analytics | Option B schema, ProcessingStatus, atomic outbox, provider/run correlation, SUBMIT namespace migration |
| 7 — Test Case Evaluation | Testcase execution interpretation, verdict/score aggregation and SubmissionGraded finalization | M5 version/testcase snapshot; M6 submission/run/Judge0 execution | M8 Lab scoring, M9 Assessment aggregation, M11 Contest scoring, M13 notices, M15 audit, M16 analytics | Result persistence/projection, hidden-data masking, eventId/runId dedupe and committed event integration |
| 8 — Labs & Lab Scoring | LabAssignment/revision, audience, LabSubmission attempt and score history | M1/2 scope; M4 CourseEnrollment; M5 ProblemVersion; M6/7 execution/evaluation; M10 Group eligibility | M13 notification, M15 audit, M16 progress, M17 lifecycle, M18 retries | Revision/section/attempt/score-history schema; exact event manifests; preserve LAB-D35 exception |
| 9 — Assessments | Assessment/revision, AssessmentAttempt, attempt finalization, aggregation and result release | M1/2 identity/audience; M5 version; M6/7 submissions/results; M10 Group eligibility | M13 notices, M15 audit, M16 analytics, M17 state transitions, M18 recovery | Revision/attempt/history/integrity schema, contextId and outbox/concurrency |
| 10 — Groups | Group, GroupMember and GroupLab/GroupContest/GroupCourseProblem links | M1/2 identity, role and Section scope | M4/8/9/11 validate Group eligibility; M13 candidate notices; M15 audit; M16 cohort read models | Manager-to-Group scope, join/invite, membership history, GroupContest vs team behavior and role permissions |
| 11 — Contests | Contest, participant registration, ContestProblem, score/penalty/rank/tie and final standings | M1/2 scope; M3 paid entry only if approved; M5 ProblemVersion; M6/7 submission/evaluation; M10 Group association | M12 certificate eligibility facts, M13 notices, M16 Contest leaderboard, M15 audit, M17 lifecycle, M18 scheduler/recovery | Scope, individual/team registration, scoring/penalty/tie, paid entry, finalization and leaderboard release |
| 12 — Certificates | Eligibility, template, issuance/reissue/revocation, artifact and verification | M4 verified Course completion; M11 finalized Contest facts; M16 progress only if explicitly approved | M13 issue/verification notices; M15 audit; M17 state model; M18 artifact retry/recovery | Eligibility and authority, template security/version, PDF/QR/verification, status/retention schema |
| 13 — Notifications | Recipient resolution, inbox record, templates, channels and delivery | Committed owner events + M1/M2 recipient identity/scope | End users; M18 channel retry/recovery; M15 audit where access/changes are classified | Trigger/recipient/channel/event catalogue, delivery history, dedupe, preferences, retention and envelope |
| 14 — Support Tickets | Ticket, TicketComment, assignment/escalation/resolution business workflow | M1/M2 requester and staff scope | M13 ticket notices, M15 ticket audit events, M17 transition framework, M18 concurrency/retry | Lifecycle, assignment/visibility, internal comment privacy, HOD verification, SLA, target scope and retention |
| 15 — Audit Logging | Canonical audit record, coverage governance, actor/subject/target, visibility and retention | Every owner module's classified events; M1 identity; M18 durability/recovery | Super Admin/scoped audit viewers; M16 may consume safe diagnostics only where allowed | AUD-D07–D20, event manifests, size/key limits, context/scope history, privacy, retention and audit access |
| 16 — Student Analytics | Metric definitions, read models, progress/rating aggregation and dashboard projections | M4 enrollment; M6/7 safe results; M8/9 activity; M11 standings; M12 issued certificates; M1/2 scope | Student/HOD/Manager/Super Admin surfaces according to approved role matrix | KPI formulas, roadmap schema, rating policy, privacy thresholds, export, freshness, retention and event ingestion |
| 17 — Functional State Machines | Shared transition invariants and cross-domain lifecycle catalogue; not domain state authority | Owner-module state and guard contracts M1–M16; M18 recovery | Owner modules use shared transition conventions; M13/M15 side effects under their policies | Exact transition graphs/permissions, state history, atomicity/concurrency, time/reversal and legacy mapping |
| 18 — Edge Cases & Failure Handling | Shared error, idempotency, quota, fairness, outbox/DLQ, provider, DB/Redis, health and recovery mechanics | Owner-specific operation identity, transaction and failure expectations M1–M17 | All modules rely on common resilient infrastructure; operations/QA use observability and recovery evidence | ERR-D01–D32 and all cross-owner reliability decisions |

## 3. Critical end-to-end integration paths

| Flow | Owner sequence | Required integration contract | Main blockers |
|---|---|---|---|
| Identity and access | M1 User → M1 membership/session + M2 organization hierarchy → consuming module | Active membership/workspace resolver, canonical RBAC, scope checks, membership-scoped revocation | CMR-P0-01/02; exact UserMembership/session schema and full action matrix |
| Subscription and entitlement | M3 Plan/Quote → Subscription/Invoice → provider callback/Payment → seat ledger → M1/M2 access context | Verified provider event, idempotent financial settlement, immutable contract snapshot, seat transaction and entitlement projection | M3 schema delta, webhook event/unique key, seat ledger, M18 provider retry |
| Course enrollment | M4 Course/Audience + M1/M2 membership → CourseEnrollment → HOD-confirmed completion | Idempotent enrollment intent; Student/College/Section eligibility; owner state remains canonical | Enrollment status/history and event durability |
| Problem to evaluation | M5 ProblemVersion/TestCase → M6 CodeSubmission/SubmissionRun → Judge0 → M7 JudgeRun aggregation | Pinned version, stable testcase identity, run/token correlation, recoverable infrastructure outcome and committed grading event | M5–M7 schema/consumer contract and durable dispatch |
| Lab result | M4 enrollment + M8 Lab revision/Group eligibility → M6/7 execution/evaluation → M8 individual score/history | Group eligibility is not shared score; submission maps one-to-one to LabSubmission; finalized evaluation and revision pinned | M8 schema and event/attempt history |
| Assessment result | M9 published AssessmentRevision → explicit AssessmentAttempt → M6/7 run/evaluation → M9 finalization/release | One active Student attempt, server deadline, finalizing/recovery, no result before release | M9 attempt/revision schema, M6/7 event correlation and concurrency |
| Contest standings | M11 Contest/Participant/ProblemVersion → M6/7 submissions/evaluation → M11 final score/penalty/rank | Individual vs team participation; scoring, tie, finalization, standings visibility and stable event result identity | CON-D01–D28; M11 event/result contract |
| Certificate issuance | M4 verified Course completion or M11 approved Contest achievement → M12 eligibility/issue/artifact → M13 notice | Explicit qualification, idempotent issuance, immutable source/version, artifact status and verification access | CERT-D01–D28 and M13 delivery contract |
| Notification delivery | Any owner commits domain action → M13 recipient/inbox/channel → M18 retry/dedupe | Approved versioned event/recipient/channel contract; inbox is not delivery; channel failure does not rewrite source state | NOTIF-D01–D28 and M18 outbox/retry choices |
| Audit capture and review | Owner classified action → M15 canonical AuditLog → scoped list/detail | Actor/subject/target separation, D05 target-resource scope, D06 per-event allowlist, approved D07 durability and D08 dedupe | AUD-D07–D20, owner producer manifests and M18 |
| Support case | M14 Ticket/Comment/Assignment transition → M13 optional notice + M15 required audit → M17/M18 controls | Requester/assignee scope, internal-comment projection, transition history, notification and audit catalogue | TICKET-D01–D23 and exact target scope resolution |
| Analytics projection | Owner module commits final state/result → approved event/read model → M16 aggregation → role-scoped page | Source-of-truth owner, metric version, event dedupe, freshness, privacy and permission | ANA-D01–D23, event contract, owner metric catalogues |
| Recovery/replay | M18 dispatcher/consumer/DB/provider operation → owner reconciliation → audit/notification if required | Stable logical ID, idempotent consumer boundary, claim/ack, DLQ provenance, no false business success | ERR-D01–D32, AUD-D07/D08, FSM-D14/D15 |

## 4. Shared contract register

| Contract | Owner(s) | Minimum content before implementation |
|---|---|---|
| Identity/membership | M1/M2 | Membership entity/status, role/scope cardinality, active workspace, HOD link, session binding/revocation, legacy backfill |
| Authorization | M1/M2 + each domain owner | Resource × action × role × membership scope × field projection, route/API mapping, deny behavior and tests |
| Domain schema | Each owning module | Entity/field/type/cardinality/FK/unique/index/delete/retention contract, owner decision trace |
| Internal event envelope | Shared architecture with producer owners | event identity, name/type, schema version, producer/aggregate, event time, correlation, safe payload and actor context; no client-supplied scope authority |
| Transaction/outbox | Producer owners + M18 | Atomic state/event-intent persistence, claim lease, dispatch, per-consumer dedupe, acknowledgment and uncertain-commit behavior |
| Audit | M15 + producer owners | Required event coverage, failure class, actor/subject/target, target scope, allowlisted metadata, durability and dedupe |
| Notifications | M13 + producer owners | Trigger, recipient resolution, channel, template, preference, inbox/delivery state, dedupe, retry and privacy |
| State transitions | Domain owner + M17 | States, actor/action, current→target, guards, server time, side effects, rollback/reversal, history and concurrency |
| Recovery | M18 + owner modules | Retryable/permanent classification, logical ID, idempotency, retry/backoff, DLQ/replay authority, compensation and observability |
| Analytics | M16 + source owners | Metric definition/version, canonical source, dimensions/period, freshness, threshold/privacy, role/scope and export |
| QA traceability | All owners + QA | Unique ID, function and decision trace, expected result, block reason, execution status, evidence and cross-module run |

## 5. Priority dependency gates

### Gate A — Identity and authorization
Close M1/M2 UserMembership/session schema, organization status and canonical role/action/scope matrix. No dependent API should invent authorization from legacy User columns.

### Gate B — Shared transaction and delivery
Approve the event envelope, producer transaction/outbox, consumer dedupe/acknowledgment and owner-specific audit durability. Preserve LAB-D35 without globalizing its fail-closed policy.

### Gate C — Financial and academic schema
Approve the Module 3 commercial/payment/seat schema and Modules 4–9 enrollment/version/submission/evaluation/Lab/Assessment schema. Complete the Module 3/6 identifier migration only after the old→new reference map and external test-management links are verified.

### Gate D — Activity and platform owner decisions
Close Groups, Contests, Certificates, Notifications, Support Tickets and Analytics decisions in dependency order. Each owner publishes its exact schema, API, event and permission contracts.

### Gate E — State and recovery
Close Modules 17/18 transition, concurrency, error, retry, fairness, DB/Redis, health/readiness, DLQ, replay, retention and operator controls.

### Gate F — Engineering implementation and QA
Only approved contracts become epics and migrations. Execute module and cross-module tests for tenant isolation, concurrent writes, duplicate/out-of-order messages, provider timeouts, uncertain commit, DLQ/replay, privacy projections and historical data reconciliation.

## 6. Explicitly unresolved / not approved

- The candidate transactional-outbox architecture in EVENT-STATE-RESILIENCE.md is a proposal, not an adopted global design.
- No event names, event payload keys or API routes are inferred by this matrix unless an owner document already defines them.
- No global fail-open/fail-closed rule exists. Operation-specific policy must preserve existing owner decisions.
- No shared generic StateHistory, event, audit status, subjectId, tenantId, result or correlation database column is approved by this matrix.
- No target ELO/platform rating, Group team submission, automatic Course completion, skip-to-certificate, CertificateIssued event, paid Contest entry, notification WebSocket requirement or ticket SLA is adopted by implication.
- The Module 3/6 SUB namespace rename is proposed but not executed.
- All 18 modules remain document-reviewed; this matrix is not proof of implemented APIs, schema, workers, UI or passing QA.

**Current verdict: INTEGRATION DESIGN DRAFT — PLATFORM NOT IMPLEMENTATION-READY.**
