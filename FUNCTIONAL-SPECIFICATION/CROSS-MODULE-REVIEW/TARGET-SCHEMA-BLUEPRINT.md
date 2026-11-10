# DEZOLVER — Canonical Target Schema Blueprint

**Review ID:** DEZ-CMR-001 / Target schema workstream  
**Version:** 0.1 — consolidated design draft  
**Baseline:** `docs/source-text/scheema.md` plus adopted decisions in Modules 1–9 and Module 15 AUD-D01–D06  
**Status:** Design consolidation only — NOT an approved ERD, DDL, migration, or implementation  
**Scope:** Logical target requirements and known schema deltas from the 18-module specification set

> This document consolidates owner-approved product decisions into a single schema-design starting point. It intentionally separates (1) current conceptual schema, (2) adopted target requirements, and (3) unresolved physical design. It does not infer column types, foreign keys, indexes, new entities, or data migration behavior where the owning decision has not specified them.

## 1. Schema authority and design rules

1. The supplied schema transcription is the source baseline, not proof of a deployed database.
2. Adopted owner-module decisions control target behavior for the owned domain. A schema gap must be mapped to its owner decision before it becomes a physical change.
3. One domain concept has one canonical owner. Other modules reference it or maintain projections; they do not duplicate the authoritative record.
4. Preserve historical financial, identity-attribution, academic attempt, evaluation, audit, and state records. Do not introduce hard-delete cascades for organization, user, financial, or academic history.
5. Use UTC for persisted event/deadline timestamps where the owner decision specifies it. Apply money-safe decimal/minor-unit arithmetic as specified by Module 3.
6. Keep source-only or legacy fields as historical evidence until a separately approved migration determines retain, backfill, deprecate, or remove behavior.
7. Module 3 and Module 6 both use `SUB-D` / `SUB-QA` namespaces. This is a traceability collision, not a database entity naming instruction; resolve it through the separate QA/identifier migration register.
8. No SQL or migration is authorized by this blueprint.

## 2. Global identity and organization

### 2.1 Global User and membership

| Concept | Current conceptual schema | Adopted target requirement | Physical design status |
|---|---|---|---|
| User identity | User has email, passwordHash, fullName, role, status, isActive, mfa fields and direct collegeId/departmentId/sectionId | One global User per person; global normalized unique email; one demo credential identity; only ACTIVE User authenticates | Adopted behavior; retain/remove/deprecate legacy fields and backfill require design |
| User status | EntityStatus = ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED | User.status = INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; remove redundant isActive | Values/authority adopted; enum migration and backfill pending |
| UserMembership | Not present | Membership holds User association, College, role, applicable Department/Section/Group scope, and independent membership status. Multiple memberships; one active workspace context at a time | Logical entity adopted; exact columns, cardinality, status enum and uniqueness pending engineering |
| Role | Role enum omits FINANCE_TEAM | SUPER_ADMIN remains platform-wide; FINANCE_TEAM/HOD/MANAGER/STUDENT are tenant roles resolved from membership | FINANCE_TEAM role adoption clear; exact role enum and compatibility migration pending |
| RefreshSession | userId, tokenHash, expiry, revoked flag and impersonation context | Session must support revocation of affected membership sessions while preserving unrelated memberships | Membership/workspace reference or equivalent secure server-validated context remains a design choice |

**Rules:** global account status, membership status and College/Department/Section status are separate gates. Direct legacy User organization fields must not authorize tenant access. Only active membership and active organization ancestors grant scoped action. HOD assignment remains one Department.hodId reference; the target HOD must have an ACTIVE HOD membership for the same College and Department. Resolve whether Department.hodId references User or UserMembership in the physical ERD; do not silently change the adopted relationship.

### 2.2 Organization structure

| Entity | Adopted additions/constraints | Owner decision |
|---|---|---|
| College | College status lifecycle remains EntityStatus; College and Subscription status stay independent; College.domain is optional verified primary institutional email domain and globally unique when populated; seats remain Module 3-owned | ORG-D08/D09/D14–D18; SUB-D15 |
| Department | Add status EntityStatus NOT NULL DEFAULT ACTIVE; normalized case-insensitive uniqueness for (collegeId,name) and (collegeId,code); hodId nullable; seat fields remain Module 3-managed | ORG-D19/D20/D23/D29–D31/D39 |
| Section | Add status EntityStatus NOT NULL DEFAULT ACTIVE; normalized case-insensitive uniqueness for (departmentId,name) and (departmentId,code); departmentId immutable in normal edits | ORG-D24–D28/D39/D42 |
| CollegeOnboarding | Add workflow status SUBMITTED/UNDER_REVIEW/NEEDS_INFORMATION/APPROVED/REJECTED; add nullable unique collegeId link; remove/deprecate paymentStatus from onboarding ownership | ORG-D03–D07 |

Parent status does not rewrite child status. Effective access requires all relevant ancestors ACTIVE. Archive/restore is reversible; no physical-delete cascade. Department/Section parent migrations are controlled SUPER_ADMIN operations with dependency validation, transaction and audit.

## 3. Commercial and seat management — Module 3

**Owner decisions:** SUB-D01–D40. These are adopted; schema and billing implementation remain pending.

| Existing concept | Adopted target schema requirement |
|---|---|
| Plan | Stable unique code; version/effective-date metadata; fixed package price, currency, duration, included seats, feature entitlement configuration, add-on rate/pack and default designation. Plan edits create new versions for future purchases; existing contracts retain snapshots. Whether this is columns or a separate PlanVersion entity is not settled. |
| PricingQuote | Support both pre-onboarding CollegeOnboarding and existing College context; quote number/version/status and approval/acceptance/rejection metadata; accepted terms immutable. Status values DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN. |
| Subscription | Add PENDING to SubscriptionStatus; retain College-to-historical-subscription one-to-many with one current effective primary; persist accepted plan version and contracted price/currency/duration/seat/feature snapshots, renewal/cancellation effective dates and reason, and concurrency version. |
| Billing settings | Persist configurable gateway, currency, tax, invoice series/due terms, reminders, grace duration, timezone, add-on/proration settings at required platform/College scope. Exact configuration entity/table boundary pending. |
| Invoice | Add issuedAt, dueAt, immutable line-item/tax/billing-party/address/tax-identifier snapshots, invoice-series reference, correction/void linkage; unique sequential invoice number within configured fiscal-year/legal-entity series, never reused. |
| PaymentTransaction | Add confirmed timestamp, safe provider references and payment method/provider metadata; enforce type-specific reference combinations and unique logical idempotency keys. Do not persist credentials, secrets or unrestricted raw provider payloads. |
| WebhookEvent | Durable provider event identity, signature-verification/processing state and received/processed timestamps; provider event ID unique. External provider webhooks remain separate from internal domain events. |
| PaymentRefund | Separate immutable refund records: amount, reason, actor, provider refund ID, status and timestamps; partial/full refund must be represented accurately. |
| Seat assignment/ledger | Student seat is consumed on active Student membership per College; count one User once per College. Record assignment/release/transfer/override idempotently and preserve history. Exact ledger entity names/columns remain open. |
| Department allocation | Enforce sum(Department.allocatedSeats) <= College.totalSeats and Department.usedSeats <= Department.allocatedSeats transactionally. Seat mutations remain Module 3-owned. |

Money values require consistent currency and decimal/minor-unit-safe arithmetic. Issued/settled financial records, accepted quotes, subscriptions and seat events are not hard-deleted or edited in place; use the adopted correction/void/refund/adjustment paths.

## 4. Course and enrollment — Module 4

**Owner decisions:** COURSE-D01–D40. Adopted target deltas:

### CourseEnrollment
- Add status: ENROLLED, COMPLETED, WITHDRAWN.
- Add withdrawnAt, withdrawalReason, enrollmentSource and createdById.
- Enforce one row per (courseId, studentId); unique/index support is required.
- Course publication/audience synchronization triggers automatic eligible enrollment (Option A); duplicate/retried events must not reset ENROLLED/COMPLETED.
- No Student self-enrollment or ordinary manual enrollment in v1.
- Withdrawal is staff-authorized with reason; retain enrollment history.
- Completion is HOD-verified; no inferred progress percentage.

CourseSection remains the audience association. CourseProblem is unordered and carries no weight, due date or completion contribution. GroupCourseProblem writes remain Module 10-owned; Module 4 reads after authorization.

## 5. Problem, version and testcase snapshot — Module 5

**Owner decisions:** PROB-D01–D25. Adopted target deltas:

| Entity/concept | Adopted target requirement |
|---|---|
| Problem | Add status using DRAFT/PUBLISHED/ARCHIVED (shared PublishStatus), default DRAFT. Require complete metadata and at least one valid TestCase before publish. |
| ProblemSection | Add explicit Section audience relation for SECTION_ONLY Problems. DEPT_WIDE/GLOBAL semantics are derived from active organization structure under Module 5 rules. |
| ProblemVersion | Add immutable published snapshot for Problem metadata, allowed language/runtime limits and complete ordered TestCase set. Every publish creates a new version; published content is never edited in place. |
| Versioned TestCase snapshot | Preserve stable TestCase identity, input, expectedOutput, isHidden and zero-based orderIndex. Evaluation binds to exact ProblemVersion; ordering is unique and contiguous. |

No TestCase weight or isSample field is added in Module 5 v1. Hidden contents must not leak to Student projections, logs, events, exports or diagnostics. CodeSubmission binds to the exact ProblemVersion accepted for the submission.

## 6. Code submission and evaluation — Modules 6–7

### 6.1 Module 6 Option B persistence

**Owner decisions:** Module 6 SUB-D01–D28; Option B is adopted.

| Logical record | Responsibility and minimum target meaning |
|---|---|
| CodeSubmission parent | One formal Student submission, one activity context (PRACTICE/COURSE/LAB/ASSESSMENT/CONTEST), context identity, immutable ProblemVersion, attempt/idempotency identity and overall processing projection. Practice contextId is null. |
| SubmissionRun | One execution generation under the parent. Rejudge creates another run, preserves previous runs and does not consume another Student attempt. |
| JudgeRun | Per-testcase execution/token/result relationship; each testcase execution has its own Judge0 token. |
| Idempotency record/key | Required 16–128 printable ASCII Idempotency-Key, scoped to Student/context; same payload replay within 24 hours returns the same logical result, changed payload returns conflict. Exact storage representation pending. |
| Outbox intent | Atomic with accepted submission parent + first run + attempt allocation. The adopted Module 6 behavior requires durable async processing; the shared physical outbox schema/consumer design remains cross-module approval work. |

ProcessingStatus is distinct from JudgeVerdict. Infrastructure/unknown/partial outcomes are recoverable failures and never Wrong Answer. Pin language mapping and ProblemVersion/runtime configuration per run. Do not persist full Judge0 HTTP payload by default; raw access is restricted and audited.

### 6.2 Module 7 evaluation persistence boundary

Module 7 owns testcase execution interpretation, deterministic verdict/percentage aggregation, hidden-data projection and finalized grading event semantics. It consumes the pinned Module 5 testcase snapshot and Module 6 SubmissionRun/JudgeRun records. Emit SubmissionGraded only after aggregate commit; consumers dedupe by eventId/runId. Keep testcase identities stable and orderIndex zero-based. Do not add a competing CodeSubmission or activity score parent in Module 7.

The exact normalized evaluation-result fields and whether they live entirely on JudgeRun/SubmissionRun or in another result relation require a field-level Module 7-to-6 schema review before DDL. This blueprint does not invent an EvaluationResult table.

## 7. Labs and scoring — Module 8

**Owner decisions:** LAB-D01–D38. Adopted target deltas:

- Add LabStatus: DRAFT, PUBLISHED, CLOSED, ARCHIVED.
- Add LabAssignmentRevision. Each published revision snapshots ProblemVersion, maxScore, dueDate, availability, scope, late policy and attempt policy. Existing LabSubmissions stay pinned to the original revision.
- Add LabSection for explicit Section targeting when SECTION_ONLY is used.
- Extend LabSubmission with revision linkage, attempt linkage/number, trusted accepted/submitted timestamp and persisted per-attempt score. Score precision is DECIMAL(12,2), round half-up once.
- Add append-only LabScoreHistory for score changes through rejudge/reconciliation. Derive best/final score from finalized attempts; do not add LabProgress.
- Enforce unique LabSubmission.codeSubmissionId: one-to-one link for one LAB-context CodeSubmission. Each attempt is a separate CodeSubmission/LabSubmission pair.
- Keep Module 7 testcase scoring authoritative; Module 8 converts finalized percentage to Lab score using the pinned revision maxScore.

## 8. Assessments — Module 9

**Owner decisions:** ASMT-D01–D36. Adopted target deltas:

- Add AssessmentRevision and ordered AssessmentRevisionProblem. Published revisions are immutable; each linked Problem pins a same-College published ProblemVersion.
- Add AssessmentAttempt as one Student multi-Problem session, created transactionally on explicit Start; add AssessmentAttemptProblem to correlate each Problem/submission and attempt-level result.
- Add AssessmentSection for explicit Section audience. Assessment retains its optional single groupId; Module 10 owns Group/GroupMember.
- Add AssessmentScoreHistory and AssessmentIntegritySignal as approved/use-required by the adopted contract. Integrity signals are disabled by default and limited to the adopted review-only telemetry.
- Persist attempt-level score/pass snapshot. Keep testcase scores in Module 7's result/run boundary.
- Add/represent maxAttempts per AssessmentRevision, attempt status/timing, server deadline, resultReleasePolicy and attempt uniqueness. Exact field types and full state set need M9/M17 field-level review.
- Every Assessment CodeSubmission uses context=ASSESSMENT and contextId=AssessmentAttempt.id, and pins the AssessmentRevisionProblem's ProblemVersion.
- No Course relationship or CourseEnrollment start prerequisite is added in v1.

## 9. Audit and shared infrastructure boundaries

### 9.1 AuditLog — Module 15
AUD-D01–D06 are adopted. Retain the canonical AuditLog field-name direction and existing metadata JSON container. Actor, impersonated subject and target remain semantically distinct; target-resource scope governs visibility bounded by the viewer's active membership. AUD-D06 requires per-event allowlist/default-deny metadata and prohibits secret/raw payload persistence across all writer paths. Do not add tenantId, subjectId, eventId, outcome or correlation columns by inference. AUD-D07–D20 remain open for durability, duplicates, tamper evidence, retention, export, filters, taxonomy, IP/UA, masking, event context, log separation, impersonation linkage and audit-access auditing.

### 9.2 Outbox, consumed-event and delivery model
The conceptual schema has no canonical OutboxEvent/ConsumedEvent/DLQ model. Modules 6–9 and other owners depend on durable delivery and dedupe, but the shared physical model and transactional semantics are not yet approved. The transactional-outbox approach is a recommendation in EVENT-STATE-RESILIENCE.md §6 only. Preserve LAB-D35 without globalizing its fail-closed audit rule.

## 10. Deliberately deferred schema areas

No target entity or field design is approved here for the unresolved decisions in Modules 10–14 and 16–18, including Group scope/membership history, Contest participation/scoring/paid entry, Certificate lifecycle, Notification channel/delivery history, Ticket history/SLA/attachments, Analytics roadmap/progress/rating, global state-transition persistence, and edge/recovery/DLQ storage. Those owners must close decisions and publish field-level contracts first.

## 11. Blueprint completion gate

This draft may become the master target ERD only after:
- Every listed logical requirement has owner-reviewed field names/types/cardinality.
- Foreign keys, same-College consistency, unique constraints, indexes and delete/retention rules are explicit.
- Module 6/7 result persistence is reconciled at field level.
- Modules 10–18 unresolved schema decisions are either closed or explicitly excluded from the implementation release slice.
- The legacy identity and academic data backfill approach is reviewed.
- Event/outbox/audit storage choices are separately approved.
- Security/privacy, architecture and QA review are recorded.

**Current status: DESIGN DRAFT — NOT IMPLEMENTATION-READY.**
