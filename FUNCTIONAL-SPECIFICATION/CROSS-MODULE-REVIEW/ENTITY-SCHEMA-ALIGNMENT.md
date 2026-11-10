# Entity and Schema Alignment Register

**Review ID:** DEZ-CMR-001 / Schema workstream  
**Baseline:** docs/source-text/scheema.md  
**Status:** Gap register only. This review does not approve schema migrations.

> The supplied schema is a transcription of the conceptual ER diagram. Gaps below are compared with adopted owner-module requirements. A gap does not authorize implementation by inference; the owner must approve field shape, cardinality, constraints and migration/backfill.

## 1. Identity and organization

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P0 | Role | Role enum omits FINANCE_TEAM | M1 makes FINANCE_TEAM first-class and requires it in the role model/schema | M1, M2 | Blocking |
| P0 | UserMembership | No membership entity; User carries direct collegeId, departmentId, sectionId | M1 adopts global User plus multiple organizational memberships; ORG-D32 makes membership the authorization source of truth | M1, M2 | Blocking |
| P0 | User lifecycle | User.status uses EntityStatus; EntityStatus lacks INVITED | M1 adopts INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED and separate membership status | M1, M17 | Blocking |
| P1 | RefreshSession | No explicit membership/workspace relation | M1 permits multiple memberships/workspace contexts and membership-scoped session revocation | M1, M2 | Required |
| P1 | Department | No status field or normalized uniqueness represented | ORG-D19/D23/D39 require Department lifecycle and uniqueness within College | M2, M17 | Required |
| P1 | Section | No status field or normalized uniqueness represented | ORG-D25/D28/D39 require Section lifecycle and uniqueness within Department | M2, M17 | Required |
| P1 | CollegeOnboarding | No workflow status or collegeId link; paymentStatus exists | ORG-D03 adds workflow states; ORG-D05 removes onboarding payment ownership; ORG-D06 adds nullable unique College link; ORG-D07 explicit idempotent conversion | M2, M3, M15, M17 | Required |
| P1 | Section RBAC | No canonical Section Management permission row | ORG-D24–D28/D42 require explicit Section actions by SUPER_ADMIN/HOD, Finance aggregate-only and Manager read-only assigned scope | M2 | Required |

## 2. Subscription and commercial control plane

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P0 | Plan | No stable code/version/default/publish or explicit supported entitlement configuration | SUB-D02/D07/D16 require editable versioned Plan catalogue and contracted snapshots | M3, M17 | Blocking |
| P0 | Subscription | SubscriptionStatus lacks PENDING; no contracted term/entitlement snapshot | SUB-D11 requires PENDING before trusted settlement; lifecycle/version rules need fields | M3, M17 | Blocking |
| P1 | PricingQuote | Status varchar; no explicit accepted version/immutable accepted terms | SUB-D04/D06/D16 require single-use acceptance and immutable accepted terms | M3, M17 | Required |
| P1 | Invoice | No explicit dueAt, line/tax snapshot or fiscal series fields | SUB-D17/D35/D36 require explicit due/numbering rules, immutable snapshots and secure PDF pipeline | M3 | Required |
| P0 | Payment webhook | No WebhookEvent/dedup entity or signature processing state | SUB-D30/D34 require configured-secret signature verification, unique provider event IDs and retryable reconciliation | M3, M18 | Blocking |
| P0 | PaymentRefund | No PaymentRefund entity | SUB-D32 requires separate immutable full/partial refund records | M3, M17 | Blocking |
| P1 | Seat ledger | Seat counters exist but no immutable assignment/event ledger | SUB-D19–D24/D40 require membership-driven seat counting, allocation constraints and idempotent seat events | M1, M2, M3 | Required |

## 3. Academic, submission and evaluation model

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P1 | CourseEnrollment | Only enrolledAt/completedAt; no status/withdrawal metadata | COURSE-D11–D18 require automated enrollment, ENROLLED/COMPLETED/WITHDRAWN and retained history | M1, M2, M4 | Required |
| P1 | Course audience | CourseSection exists; audience synchronization semantics are not represented | COURSE-D07/D09 require Section audience materialization and current/future Section handling | M2, M4 | Required |
| P0 | Problem lifecycle/audience | No Problem.status, ProblemSection or ProblemVersion | PROB-D02/D05/D17 require DRAFT/PUBLISHED/ARCHIVED, explicit audience and immutable published snapshots | M4–M7 | Blocking |
| P0 | TestCase version binding | TestCase belongs only to Problem | PROB-D12/D13/D17 and EVAL-D09/D20 require ordered TestCase snapshots pinned to ProblemVersion | M5–M7 | Blocking |
| P0 | CodeSubmission Option B | Existing CodeSubmission has judge0Token/verdict; no SubmissionRun/JudgeRun or ProcessingStatus | M6 adopts parent + SubmissionRun + JudgeRun, separate processing status, context and attempt data | M5–M9, M11 | Blocking |
| P0 | Submission idempotency/outbox | No canonical submission idempotency/attempt/outbox model | SUB-D05/D10/D24/D28 require atomic creation, Student/context key, durable events and replay without extra attempt | M6, M9, M18 | Blocking |
| P1 | Lab revision/history | LabAssignment/LabSubmission lack revision and score history | LAB-D25–D34 require LabAssignmentRevision, pinned ProblemVersion, accepted timestamps, score history and one-to-one CodeSubmission relationship | M4–M8, M10 | Required |
| P1 | Lab audience | No LabSection relation | LAB-D32 requires explicit Section targeting where SECTION_ONLY is used | M2, M4, M5, M8 | Required |
| P0 | Assessment revisions/attempts | Only Assessment and AssessmentProblem | ASMT-D11–D24/D33–D35 require revision, attempt, section, result/history and integrity models | M6, M7, M9, M10, M17 | Blocking |
| P1 | Assessment submission context | CodeSubmission lacks target context/contextId fields | ASMT-D34 requires context=ASSESSMENT and contextId=AssessmentAttempt.id | M6, M9 | Required |
| P0 | Contest scope/participation | Contest has collegeId/createdById; participant has joinedAt only | CON-D01/D07–D13/D23/D26 remain open on scope, status, submission, capacity and paid entry | M2, M6, M10, M11 | Decision + schema blocked |
| P1 | Group Manager/member lifecycle | No Section/Manager Group relation; GroupMember has no status/history | GRP-D03/D06/D17 remain open on assignment scope, multiple membership and history | M1, M2, M10 | Decision + schema blocked |

## 4. Platform outputs and governance

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P1 | CertificateTemplate lifecycle | No status/active field | CERT-D27 asks whether template lifecycle exists and which roles can transition it | M12, M17 | Decision blocked |
| P1 | Certificate lifecycle | No status/revocation/expiry lineage | CERT-D13/D15–D18/D26/D28 leave issue/reissue, verification, revocation and failure recovery open | M12, M15, M17, M18 | Decision + schema blocked |
| P1 | Notification delivery | Notification is recipient inbox only; no delivery channel/status/history | NOTIF-D13/D16/D24–D28 leave delivery, dedupe, event envelope and attempt history open | M3–M15, M18 | Decision + schema blocked |
| P1 | Ticket history/operations | Current status/assignee/timestamps; no history, assignment history, SLA or attachment model | TICKET-D01/D06/D09/D12/D15/D18–D23 remain open | M1, M2, M13–M15, M17, M18 | Decision + schema blocked |
| P0 | AuditLog contract | Canonical actor/target/action/metadata/time fields and target-resource visibility policy adopted; target schema has no tenantId, subjectId, eventId, dedicated outcome, or correlation column/contract | AUD-D03 adopts success/classified-failure coverage; AUD-D04 adopts separate actor/subject/target semantics; AUD-D05 adopts target-resource visibility bounded by viewer membership with unscoped events hidden from scoped roles. Scope columns are not added. Scope persistence after target move/archive and multi-target scope mapping remain technical dependencies under AUD-D17; outcome representation remains open. Exact owner event lists and explicit legacy mapping remain required. | M1–M18, especially M15 | Blocking |
| P0 | Roadmap/progress/rating | Page map names Roadmap; schema has no Roadmap/Path/PathStep/PathProgress/RoomProgress/platform rating | ANA-D23 requires reconciliation; ANA-D01–D22 leave metrics, rating, aggregation and privacy open | M4, M8, M9, M12, M16–M18 | Decision + schema blocked |
| P0 | Outbox/consumer/DLQ | No target OutboxEvent, ConsumedEvent, OutboxFailed or WebhookEvent | Modules 6–9/13/15/17/18 rely on durable events, dedupe, retry/replay and audit | M3, M6–M9, M13, M15, M17, M18 | Blocking |
| P0 | General idempotency/dedupe | Payment has idempotencyKey, but no shared operation/event dedupe contract | M3 payments, M6 submissions, M7 eventId/runId, M9 starts, M13 recipient/channel dedupe need coordinated rules | M3, M6, M7, M9, M13, M18 | Blocking |

## 5. LabSubmission cardinality discrepancy

The supplied ERD depicts CodeSubmission to LabSubmission as one-to-many. LAB-D25 adopts one-to-one for a single LAB-context CodeSubmission and its LabSubmission link, because each Module 6 CodeSubmission has one context/contextId and a LAB context points to one LabAssignment. The migration needs an explicit unique constraint or equivalently explicit relation design; neither source cardinality nor adopted decision alone is enough without a reviewed migration plan.

## 6. Schema governance rule

For every adopted gap, the owner module must provide an approved field/entity definition, relationship cardinality, unique/index policy, retention behavior and migration/backfill strategy. Do not add fields by inference or duplicate another module's canonical record.
