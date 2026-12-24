# DEZOLVER — Canonical Target Schema Blueprint

**Review ID:** DEZ-CMR-001 / Target schema workstream  
**Version:** 0.3 — Product Decision Baselines applied (2026-11-16); addendum Section 12 (OWN-13.x, OWN-14.x) applied (2026-11-23); addendum Section 13 (OWN-15.1, 15.2, 15.4–15.7) applied (2026-11-23)  
**Baseline:** `docs/source-text/scheema.md` plus adopted decisions in Modules 1–9, the [Product Decision Baseline 2026-11-11](./PRODUCT-DECISION-BASELINE-2026-11-11.md) (Modules 10–18) and its [addendum of 2026-11-16](./PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN decisions)  
**Status:** Design consolidation only — NOT an approved ERD, DDL, migration, or implementation. Migrations themselves are authorised for local Docker and CI (OWN-18.4)  
**Scope:** Logical target requirements and known schema deltas from the 18-module specification set

> This document consolidates owner-approved product decisions into a single schema-design starting point. It intentionally separates (1) current conceptual schema, (2) adopted target requirements, and (3) unresolved physical design. It does not infer column types, foreign keys, indexes, new entities, or data migration behavior where the owning decision has not specified them.

## 1. Schema authority and design rules

1. The supplied schema transcription is the source baseline, not proof of a deployed database.
2. Adopted owner-module decisions control target behavior for the owned domain. A schema gap must be mapped to its owner decision before it becomes a physical change.
3. One domain concept has one canonical owner. Other modules reference it or maintain projections; they do not duplicate the authoritative record.
4. Preserve historical financial, identity-attribution, academic attempt, evaluation, audit, and state records. Do not introduce hard-delete cascades for organization, user, financial, or academic history.
5. Use UTC for persisted event/deadline timestamps where the owner decision specifies it. Apply money-safe decimal/minor-unit arithmetic as specified by Module 3.
6. Keep source-only or legacy fields as historical evidence until a separately approved migration determines retain, backfill, deprecate, or remove behavior.
7. Module 3 uses `SUB-D` / `SUB-QA`; Module 6 uses `SUBMIT-D` / `SUBMIT-QA` (see QA-AND-ID-TRACEABILITY). Identifier namespaces are not database naming instructions.
8. This blueprint itself authorizes no SQL or migration; migrations are authorised for local Docker and CI from build card E02-T01 (OWN-18.4). `schema_migrations` is a platform table that no domain module owns. SQL migration files are the schema source of truth with a Kysely typed query layer (OWN-1.3, OWN-12.1); target database PostgreSQL 17 (OWN-1.10).
9. **Precedence (OWN-1.12):** the Product Decision Baselines rank above this blueprint; module ADOPTED-DECISIONS rank above it too; this blueprint ranks above module README/function/QA files.
10. **Clean start (OWN-13.18):** no data is migrated from the old application in v1. Wherever this blueprint mentions backfill or legacy-row mapping, that work is not applicable for v1; the entries remain as target-schema changes against the source conceptual schema (added by OWN-13.18, 2026-11-23).

## 2. Global identity and organization

### 2.1 Global User and membership

| Concept | Current conceptual schema | Adopted target requirement | Physical design status |
|---|---|---|---|
| User identity | User has email, passwordHash, fullName, role, status, isActive, mfa fields and direct collegeId/departmentId/sectionId | One global User per person; **email mandatory**, globally unique, verified before activation (OWN-7.3; accepting the invitation verifies it, OWN-12.4); only ACTIVE User authenticates; existing email in another College reuses the User and adds a membership (OWN-7.9) | Adopted behavior; retain/remove/deprecate legacy fields and backfill require design |
| User status | EntityStatus = ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED | User.status = INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; remove redundant isActive | Values/authority adopted; enum migration and backfill pending |
| UserMembership | Not present | Membership holds User association, College, role, applicable Department/Section/Group scope and independent **status PENDING/ACTIVE/SUSPENDED/ENDED** (OWN-7.4). Optional **registerNumber**, unique per College when present, editable only by authorised staff, history preserved (OWN-7.6). A Student may have no Section at provisioning; once assigned, exactly one active Department + Section per College (OWN-7.7). Multiple memberships; one active workspace context at a time | Logical entity and status values adopted; exact columns, cardinality and uniqueness pending engineering |
| Invitation | Not present | Single-use activation token valid 7 days (stored securely, never logged); accepting it verifies the invited email (OWN-12.4); **seat reservation** counted against College and (where set) Department capacity until ACTIVE, released on expiry/cancel/revoke (OWN-2.1, OWN-7.2) | Logical entity adopted; physical design pending |
| Manager–Section assignment | Not present | FINANCE_TEAM or SUPER_ADMIN creates the Manager at College + Department level; the HOD assigns one or more Sections within the Department; changes audited; no duplicate or out-of-scope assignment (OWN-7.11) | Logical relation adopted; physical design pending |
| Role | Role enum omits FINANCE_TEAM | SUPER_ADMIN remains platform-wide; FINANCE_TEAM/HOD/MANAGER/STUDENT are tenant roles resolved from membership | FINANCE_TEAM role adoption clear; exact role enum and compatibility migration pending |
| RefreshSession | userId, tokenHash, expiry, revoked flag and impersonation context | Session must support revocation of affected membership sessions while preserving unrelated memberships. **No impersonation in v1** (OWN-13.20, narrowing AUTH-D14): the impersonation context is not built in v1; the concept stays approved for a later version | Membership/workspace reference or equivalent secure server-validated context remains a design choice (amended by OWN-13.20, 2026-11-23) |
| MFA | User has unspecified mfa fields | **Mandatory authenticator-app (TOTP) MFA for SUPER_ADMIN and FINANCE_TEAM before go-live** (before any real College or Student data), backend-enforced, with secure recovery codes (OWN-13.20). Logical fields: **TOTP secret reference**, **recovery code hashes** (never plain text), **MFA enforced flag**. Secrets and recovery codes are never logged or stored in audit metadata (AUD-D06). **OWN-15.4:** exactly **10 single-use recovery codes per user**, shown once and stored hashed, each with a used marker; a **re-enrolment-required** state set when another active SUPER_ADMIN resets the user's authenticator access (old secret and remaining codes invalidated); the reset is recorded in the audit log (actor, affected user, reason, time, outcome), as are recovery, code use and device replacement | Logical fields adopted; column names/types and secret-storage design pending (added by OWN-13.20, 2026-11-23) (amended by OWN-15.4, 2026-11-23) |

**Rules:** global account status, membership status and College/Department/Section status are separate gates. Direct legacy User organization fields must not authorize tenant access. Only active membership and active organization ancestors grant scoped action. HOD assignment remains one Department.hodId reference; the target HOD must have an ACTIVE HOD membership for the same College and Department. Resolve whether Department.hodId references User or UserMembership in the physical ERD; do not silently change the adopted relationship. **No `academicBatch` field or entity in v1** (OWN-7.5); use College → Department → Section and Groups.

### 2.2 Organization structure

| Entity | Adopted additions/constraints | Owner decision |
|---|---|---|
| College | College status lifecycle remains EntityStatus; College and Subscription status stay independent; College.domain is optional verified primary institutional email domain and globally unique when populated; seats remain Module 3-owned | ORG-D08/D09/D14–D18; SUB-D15 |
| Department | Add status EntityStatus NOT NULL DEFAULT ACTIVE; normalized case-insensitive uniqueness for (collegeId,name) and (collegeId,code); hodId nullable; seat fields remain Module 3-managed | ORG-D19/D20/D23/D29–D31/D39 |
| Section | Add status EntityStatus NOT NULL DEFAULT ACTIVE; normalized case-insensitive uniqueness for (departmentId,name) and (departmentId,code); departmentId immutable in normal edits | ORG-D24–D28/D39/D42 |
| CollegeOnboarding | Add workflow status SUBMITTED/UNDER_REVIEW/NEEDS_INFORMATION/APPROVED/REJECTED; add nullable unique collegeId link; remove/deprecate paymentStatus from onboarding ownership | ORG-D03–D07 |

Parent status does not rewrite child status. Effective access requires all relevant ancestors ACTIVE. Archive/restore is reversible; no physical-delete cascade. Department/Section parent migrations are controlled SUPER_ADMIN operations with dependency validation, transaction and audit.

## 3. Commercial and seat management — Module 3

**Owner decisions:** SUB-D01–D42. These are adopted; schema and billing implementation remain pending.

| Existing concept | Adopted target schema requirement |
|---|---|
| Plan | Stable unique code; version/effective-date metadata; fixed package price, currency, duration, included seats, feature entitlement configuration, add-on rate/pack and default designation. Plan edits create new versions for future purchases; existing contracts retain snapshots. Whether this is columns or a separate PlanVersion entity is not settled. |
| PricingQuote | Support both pre-onboarding CollegeOnboarding and existing College context; quote number/version/status and approval/acceptance/rejection metadata; accepted terms immutable. Status values DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN. |
| Subscription / entitlement | Add an **entitlement type DEMO / TRIAL / PAID** (OWN-2.2): SUPER_ADMIN activates a free DEMO entitlement with configurable seat limit and duration, then optionally a time-limited TRIAL, then a paid subscription; College data and configuration are preserved on conversion. Add PENDING to SubscriptionStatus; retain College-to-historical-subscription one-to-many with one current effective primary; persist accepted plan version and contracted price/currency/duration/seat/feature snapshots, renewal/cancellation effective dates and reason, and concurrency version. **DEMO/TRIAL expiry (OWN-13.2 as clarified by OWN-15.1):** the expiry lives on the **Subscription, not the College** — logical fields: **end date**; a **read-only phase** for 30 days after the end date, then SUSPENDED (whether the read-only phase is a SubscriptionStatus value or derived from the end date is physical design, OWN-11.4); **end-date extension history** (previous and new end date, SUPER_ADMIN actor, mandatory reason, time; audited). College.status is not changed by expiry or extension. **OWN-15.2:** a DEMO/TRIAL seat limit cannot be lowered below active seats + pending-invitation reservations (amended by OWN-15.1/15.2, 2026-11-23) |
| Billing settings | Persist configurable gateway, currency, tax, invoice series/due terms, reminders, grace duration, timezone, add-on/proration settings at required platform/College scope. Exact configuration entity/table boundary pending. |
| Invoice | Add issuedAt, dueAt, immutable line-item/tax/billing-party/address/tax-identifier snapshots, invoice-series reference, correction/void linkage; unique sequential invoice number within configured fiscal-year/legal-entity series, never reused. |
| PaymentTransaction | Add confirmed timestamp, safe provider references and payment method/provider metadata; enforce type-specific reference combinations and unique logical idempotency keys. Do not persist credentials, secrets or unrestricted raw provider payloads. |
| WebhookEvent | Durable provider event identity, signature-verification/processing state and received/processed timestamps; provider event ID unique. External provider webhooks remain separate from internal domain events. |
| PaymentRefund | Separate immutable refund records: amount, reason, actor, provider refund ID, status and timestamps; partial/full refund must be represented accurately. |
| Seat assignment/ledger | Student seat is consumed on ACTIVE Student membership per College; count one User once per College. Pending invitation reservations are tracked separately, not in used seats (OWN-7.2). SUSPENDED keeps the seat; ENDED/deactivation releases it exactly once (OWN-7.4). Record assignment/release/transfer/override idempotently and preserve history. Exact ledger entity names/columns remain a physical design choice. |
| Department allocation | **Optional cap (OWN-7.1):** without an explicit allocation, Students activate against College capacity; once set, the allocation caps that Department. Department used seats are always tracked. Sum of explicit allocations ≤ College total seats; an allocation cannot go below current usage = active seats + pending-invitation reservations (OWN-15.2); allocation changes never deactivate Students. Seat mutations remain Module 3-owned. Student reactivation needing a seat is rejected with HTTP 409 `SEAT_CAPACITY_EXCEEDED` while none is available (OWN-15.3) (amended by OWN-15.2/15.3, 2026-11-23) |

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
| Problem | Add status using DRAFT/PUBLISHED/ARCHIVED (shared PublishStatus), default DRAFT. Every Problem belongs to a College; **no GLOBAL audience in v1** (OWN-3.6); audience is Department-wide or selected Sections; no Problem → Group targeting (OWN-12.6). Require complete metadata and **at least one valid visible TestCase** before publish (OWN-8.7). Statement ≤ 64 KiB; ≤ 10 tags of ≤ 32 characters (OWN-8.5). **Base time limit ≤ 5 seconds**; effective limit = MIN(base × language multiplier, 15 s) (OWN-12.9); memory 256000 KB (OWN-2.7). |
| Contest visibility / reservation | A Problem used in a Contest carries a **contest-only visibility** marker: before the contest is complete its pinned ProblemVersion is reachable only through the authorised Contest, never Practice/Course/Lab; afterwards the HOD may publish it for Practice using the same immutable version (OWN-10.2, OWN-12.7). Exact field name/representation pending physical design. |
| ProblemSection | Add explicit Section audience relation for SECTION_ONLY Problems (one or more Sections of the owning College). DEPT_WIDE semantics are derived from active organization structure under Module 5 rules (OWN-3.6). |
| Draft test case | **Draft test cases are stored against the Problem** (not a ProblemVersion); publishing copies the complete ordered set into the new ProblemVersion (OWN-2.5). ≤ 50 cases per version; input and expected output ≤ 1 MiB each; ≤ 10 MiB combined; ZIP bulk import of paired `.in`/`.out` files fully validated (OWN-8.5, OWN-12.10). |
| Language configuration | Supported languages C++, Java, JavaScript, Python (OWN-2.3); Judge0 language IDs and versions read from `GET /languages` and stored in backend configuration (OWN-2.8); per-language time multipliers C++ ×1, Java ×2, JavaScript ×1, Python ×3 (OWN-8.6, OWN-12.9); default starter-code template per language (OWN-8.8). |
| ProblemVersion | Add immutable published snapshot for Problem metadata, allowed language/runtime limits and complete ordered TestCase set. Every publish creates a new version; published content is never edited in place. |
| ProblemVersion audience | **Each published ProblemVersion freezes its Section audience** (demo schema `problem_version_section`); an audience-only change **automatically creates a new version** with unchanged content. Consistent with PROB-D17 versioning and OWN-8.9 pinning (OWN-13.9) (added by OWN-13.9, 2026-11-23) |
| Bulk Problem import job | New entity for the OWN-14.1 background import: **status** (illustrative PENDING/VALIDATING/COMPLETED/FAILED — names not adopted; final names from the central state-transition catalogue, OWN-11.4), **error report reference** (downloadable row-by-row report), **idempotency key** (mandatory, OWN-13.10), **file-content hash** (duplicate-import protection), **actor**, and **scope** (College, Department and, for MANAGER, Section(s), derived from the authenticated membership, never from the ZIP or spreadsheet). One ZIP with a `problems.csv`/`problems.xlsx` manifest, ≤ 100 Problems; full validation before any record is created; atomic creation; every created Problem is DRAFT (added by OWN-14.1, 2026-11-23). **OWN-15.6/15.7:** exactly one **target College + Department** per job (SUPER_ADMIN names it; others take it from the membership); **duplicate rule:** the same file-content hash into the same target after a COMPLETED job is rejected with HTTP 409 `DUPLICATE_IMPORT` referencing the existing job, and allowed again after a FAILED job (needs a lookup on target + content hash + status, not a blanket unique constraint); idempotency key valid 24 hours (ERR-D25); **ZIP ≤ 100 MiB**; per-Problem folder with `01.in`/`01.out`… (order = number), manifest visible-cases column (at least one), optional `statement.md`; job and error report readable only by the uploader, the HOD of that College and Department, and SUPER_ADMIN (amended by OWN-15.6/15.7, 2026-11-23) |
| Versioned TestCase snapshot | Preserve stable TestCase identity, input, expectedOutput, isHidden and zero-based orderIndex. Evaluation binds to exact ProblemVersion; ordering is unique and contiguous. |

No TestCase weight or isSample field is added in Module 5 v1. Hidden contents must not leak to Student projections, logs, events, exports or diagnostics. CodeSubmission binds to the exact ProblemVersion accepted for the submission.

## 6. Code submission and evaluation — Modules 6–7

### 6.1 Module 6 Option B persistence

**Owner decisions:** Module 6 SUBMIT-D01–D28; Option B is adopted; OWN-2.6, OWN-3.7, OWN-8.2, OWN-8.3, OWN-8.4, OWN-12.12.

| Logical record | Responsibility and minimum target meaning |
|---|---|
| CodeSubmission parent | One formal Student submission, one activity context (PRACTICE/COURSE/LAB/ASSESSMENT/CONTEST), context identity, immutable ProblemVersion, attempt/idempotency identity and overall processing projection. Practice contextId is null. |
| SubmissionRun | One execution generation under the parent. Rejudge creates another run, preserves previous runs and does not consume another Student attempt. |
| JudgeRun | Per-testcase execution/token/result relationship; each testcase execution has its own Judge0 token. |
| Idempotency record/key | Required 16–128 printable ASCII Idempotency-Key, scoped to Student and submission context; valid **24 hours** (not a permanent unique index): same payload within 24 h returns the original outcome without a new attempt, changed payload returns HTTP 409, after 24 h it is a new submission (OWN-3.7). Exact storage representation pending. |
| Outbox intent | Atomic with accepted submission parent + first run + attempt allocation in the shared **transactional outbox** (adopted; OWN-2.6; see §9.2). |
| Rejudge request | Requesting admin (SUPER_ADMIN), mandatory reason and run history; creates a new SubmissionRun and consumes no Student attempt (OWN-2.6; SUBMIT-D20). |
| Run timing | Dispatch time, processing start, completion and timeout reason recorded (OWN-8.2). "Stale" (unresolved > 5 minutes) is a **calculated display indicator, not a stored status** (OWN-12.12). |

ProcessingStatus is distinct from JudgeVerdict. Infrastructure/unknown/partial outcomes are recoverable failures and never Wrong Answer. Pin language mapping and ProblemVersion/runtime configuration per run. Do not persist full Judge0 HTTP payload by default; raw access is restricted and audited.

### 6.2 Module 7 evaluation persistence boundary

Module 7 owns testcase execution interpretation, deterministic verdict/percentage aggregation, hidden-data projection and finalized grading event semantics. It consumes the pinned Module 5 testcase snapshot and Module 6 SubmissionRun/JudgeRun records. Emit SubmissionGraded only after aggregate commit; consumers dedupe by eventId/runId. Keep testcase identities stable and orderIndex zero-based. Do not add a competing CodeSubmission or activity score parent in Module 7.

The exact normalized evaluation-result fields and whether they live entirely on JudgeRun/SubmissionRun or in another result relation require a field-level Module 7-to-6 schema review before DDL. This blueprint does not invent an EvaluationResult table.

## 7. Labs and scoring — Module 8

**Owner decisions:** LAB-D01–D38. Adopted target deltas:

- **No Course link** (OWN-16.25, amends LAB-D14): drop the source `LabAssignment.courseId`; a Lab reaches Students through its audience (ContentScope + LabSection) and optional GroupLab rows only.
- Add LabStatus: DRAFT, PUBLISHED, CLOSED, ARCHIVED.
- Add LabAssignmentRevision. Each published revision snapshots ProblemVersion, maxScore, dueDate, availability, scope, late policy and attempt policy. Existing LabSubmissions stay pinned to the original revision.
- Add LabSection for explicit Section targeting when SECTION_ONLY is used.
- Extend LabSubmission with revision linkage, attempt linkage/number, trusted accepted/submitted timestamp and persisted per-attempt score. Score precision is DECIMAL(12,2), round half-up once.
- Add append-only LabScoreHistory for score changes through rejudge/reconciliation. Derive best/final score from finalized attempts; do not add LabProgress.
- Enforce unique LabSubmission.codeSubmissionId: one-to-one link for one LAB-context CodeSubmission. Each attempt is a separate CodeSubmission/LabSubmission pair.
- Keep Module 7 testcase scoring authoritative; Module 8 converts finalized percentage to Lab score using the pinned revision maxScore.
- **No cross-College audience for Labs in v1** (OWN-13.11 as clarified by OWN-15.5, amends LAB-D32): Lab scope is **College-wide within the owning College**, DEPT_WIDE or SECTION_ONLY; the OWN-13.11 restriction does not remove College-wide access, only cross-College access. Course ContentScope stays as COURSE-D07. If the scope type stays shared with Course, Labs need a constrained domain (CHECK constraint or separate type) that admits College-wide but never cross-College; the value name is physical design (added by OWN-13.11, 2026-11-23) (amended by OWN-15.5, 2026-11-23).

## 8. Assessments — Module 9

**Owner decisions:** ASMT-D01–D36. Adopted target deltas:

- Add AssessmentRevision and ordered AssessmentRevisionProblem. Published revisions are immutable; each linked Problem pins a same-College published ProblemVersion.
- Add AssessmentAttempt as one Student multi-Problem session, created transactionally on explicit Start; add AssessmentAttemptProblem to correlate each Problem/submission and attempt-level result.
- Add AssessmentSection for explicit Section audience and **AssessmentGroup** for any number of Groups (OWN-16.30; replaces the source single `groupId`); both are part of the immutable revision. A College-wide audience is a flag on the revision (set by SUPER_ADMIN only, OWN-16.3). Module 10 owns Group/GroupMember.
- Add AssessmentScoreHistory and AssessmentIntegritySignal as approved/use-required by the adopted contract. Integrity signals are disabled by default and limited to the adopted review-only telemetry.
- Persist attempt-level score/pass snapshot. Keep testcase scores in Module 7's result/run boundary.
- Add/represent maxAttempts per AssessmentRevision, attempt status/timing, server deadline, resultReleasePolicy and attempt uniqueness. Exact field types and full state set need M9/M17 field-level review.
- Every Assessment CodeSubmission uses context=ASSESSMENT and contextId=AssessmentAttempt.id, and pins the AssessmentRevisionProblem's ProblemVersion.
- No Course relationship or CourseEnrollment start prerequisite is added in v1.
- **No cross-College audience for Assessments in v1** (OWN-13.11 as clarified by OWN-15.5, amends ASMT-D06 wording): the audience may be **College-wide within the owning College**, the owning Department (all active Sections), explicit AssessmentSection rows, or the optional Group; no audience ever reaches another College. The audience representation needs a College-wide option in addition to the Department/Section/Group options (added by OWN-13.11, 2026-11-23) (amended by OWN-15.5, 2026-11-23).

### 8.1 Audience naming (25 Nov 2026)

The source `ContentScope` value **`GLOBAL`** means **College-wide within the owning College** (COURSE-D07/D31; OWN-15.5), never cross-College. The demo SQL names the same value **`COLLEGE_WIDE`** for clarity; the two names mean the same thing. New code uses `COLLEGE_WIDE`.

## 9. Audit and shared infrastructure boundaries

### 9.1 AuditLog — Module 15
AUD-D01–D21 are adopted. Retain the canonical AuditLog field names and the metadata JSON container. Actor, impersonated subject and target remain semantically distinct; target-resource scope governs visibility bounded by the viewer's active membership. AUD-D06 requires per-event allowlist/default-deny metadata (≤ 8 KB, nesting depth ≤ 3, reject never truncate — OWN-11.3). **Adopted columns:** required **`outcome`** enum SUCCESS/FAILURE/DENIED/ERROR (AUD-D21) and persisted eventId (unique), eventType, schemaVersion and correlationId (AUD-D08/D17). Do **not** add subjectId or tenantId columns (AUD-D17). Append-only with database grants/trigger and SHA-256 event hash (AUD-D09); S3 Object Lock/KMS deferred for the pilot behind a production gate owned by Dinesh (CTO), due before the first paid College goes live (OWN-3.5, OWN-12.13). AuditOutbox in the same transaction; selective fail-closed (OWN-3.1).

### 9.3 Idempotency and optimistic concurrency (OWN-13.10)
Duplicate-sensitive operations — submissions, payments, refunds, bulk imports and others — require a mandatory idempotency record (see §10, ERR-D25, OWN-3.7). Ordinary updates use **optimistic concurrency**: each entity changed through ordinary updates carries a **version column** that the update checks; a stale version returns HTTP 409 and changes nothing (ERR-D02; FSM-D16). Column name/type and the per-entity list are physical design (added by OWN-13.10, 2026-11-23).

**Consolidated idempotency rule (25 Nov 2026; no new decision, a reading of the existing ones):** every side-effecting create, submit, payment, refund, issue or reply request carries an `Idempotency-Key` of 16–128 printable ASCII characters, unique per principal + membership and bound on first use to method, route, context and request fingerprint (ERR-D05, OWN-18.1). Records are kept 24 hours; the same key with the same operation, context and payload replays the original outcome, and the same key with a different method, route, context or payload returns HTTP 409 (ERR-D06, OWN-3.7, OWN-18.1). Submissions follow SUBMIT-D10 within that rule; bulk imports also reject a repeated file by content hash (OWN-15.6). Ordinary updates use the version check instead (OWN-13.10). In the demo this covers: code submission, Assessment start (ASMT-D35), invitation create, bulk Problem import, test-case ZIP import, Group bulk add, Lab/Assessment/Contest create, Contest registration, Certificate issue (single and bulk) and the extra-attempt grant.

### 9.2 Outbox, consumed-event and delivery model
The conceptual schema has no OutboxEvent/ConsumedEvent/DLQ model. The **transactional outbox is adopted** (Baseline 2026-11-11 platform rules; FSM-D14/D15; OWN-2.6): a source mutation and its outbox record commit in one PostgreSQL transaction; outbox states PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER with lease; consumers dedupe by eventId and acknowledge after commit; DLQ keeps eventId/hash/attempts/safe error for 90 days; delivered events archive after 30 days (ERR-D13/D14/D21/D29/D30). The submission queue is PostgreSQL-backed (`FOR UPDATE SKIP LOCKED`, renewable lease; OWN-1.4) with round-robin claiming across Colleges and FIFO within a College (OWN-3.4, OWN-12.15). Redis is deferred (OWN-1.9). Physical table design is pending.

## 10. Modules 10–18 — adopted logical requirements

Modules 10–18 are no longer deferred: their decisions are adopted in the [Product Decision Baseline 2026-11-11](./PRODUCT-DECISION-BASELINE-2026-11-11.md) and amended by the [addendum of 2026-11-16](./PRODUCT-DECISION-BASELINE-2026-11-16.md). The logical requirements below are adopted; field names, types, cardinality and constraints still require owner-reviewed physical design.

| Entity / concept | Adopted logical requirement | Decision IDs |
|---|---|---|
| Group | Archive/deactivation, no hard delete; name unique case-insensitively among active Groups in a Department; **optional Section** (`sectionId` nullable); Manager-created Groups belong to one of the Manager's Sections | GRP-D02/D05; OWN-10.13 |
| GroupManager | Assignment linking Group, Manager membership and Section, with status/effective dates; assigned by the HOD within the Department | GRP-D03/D16; OWN-10.13 |
| GroupMember | Historical rows ACTIVE/LEFT/REMOVED with joinedAt/endedAt, actor/reason and source (direct assignment, bulk from Section, invite code); one active row per Student/Group | GRP-D17; OWN-10.14 |
| Group invite code | Random 20-character code, hash-only storage, 30-day expiry, revocable; rotation invalidates the prior code | GRP-D08; OWN-10.14 |
| Contest | `status` DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; `isActive` removed; explicit College/Department/Section audience relations; UTC schedule; nullable **`resultsFinalisedAt`** plus finalising actor and excluded-run list | CON-D01/D04/D05/D17; OWN-10.1 |
| ContestProblem | Ordered, pinned ProblemVersion per problem; points weight | CON-D11/D15 |
| ContestParticipant | Unique Contest/Student; eligibility snapshot at registration; registration and unregistration timestamps | CON-D10/D21; OWN-10.4 |
| **Contest per-problem result** | One row per participant and problem: best score (2 decimals, round half up — OWN-13.13), time the final best score was first achieved, attempt count; contest totals built from stored problem scores | OWN-2.10 (S1/S3/S4); OWN-12.11; OWN-13.13; CON-D15/D19 (amended by OWN-13.13, 2026-11-23) |
| Certificate | `status` PENDING/ISSUED/REVOKED/EXPIRED/FAILED with status history; exactly one of courseId/contestId; issuer, revocation reason/actor/time; template-version snapshot; 26-character Base32 verification code | OWN-3.2; CERT-D12/D13/D14/D16/D28 |
| CertificateTemplate | DRAFT/PUBLISHED/ARCHIVED; immutable versions; **Department-scoped** (not creator-owned); title unique case-insensitively among non-archived templates **per Department** (CERT-D07 as amended by OWN-13.19); built-in A4 templates with form fields; logo/signature assets in private storage | CERT-D07/D27; OWN-3.3/10.6/13.19 (amended by OWN-13.19, 2026-11-23) |
| Notification / NotificationDelivery | Inbox row with senderId/readAt; NotificationDelivery per channel PENDING/SENT/RETRYING/FAILED, attempt count, nextRetryAt, provider reference, safe error code | NOTIF-D19/D28 |
| Announcement | Scoped in-app announcement: content, **sender, audience** (individuals, Groups, Sections or Department), time and delivery | OWN-10.10; NOTIF-D04 |
| SupportTicket | `status` OPEN/IN_PROGRESS/WAITING_FOR_REQUESTER/RESOLVED/CLOSED; priority LOW/NORMAL/HIGH/URGENT; category GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST; ticketNumber; Department/Section scope; status and assignment history; SLA timestamps (created, assigned, first response, resolved, closed); **escalation flag** with reason and history entry (no ESCALATED status); private attachment entity | TICKET-D01/D08/D22; OWN-10.11/10.12 |
| Support calendar | National holiday calendar maintained by SUPER_ADMIN; per-College timezone | OWN-10.11 |
| Roadmap | Roadmap, RoadmapStep (with a required flag: only required COMPLETED steps count, ANA-D04; publish needs at least one required step, ANA-D06), StudentRoadmap, RoadmapStepProgress (NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED). Each step is one Problem, completed when the Student solves it; a required step opens only after the previous required step is completed; audience is the owning Department or selected Sections (OWN-16.38) | ANA-D04/D06/D23 |
| State history | Append-only records in tables **owned by each entity's module** (no generic shared table): entity, prior (null for initial creation where appropriate), new, actor, actor type, reason, time (UTC), correlationId, eventId where applicable; written in the transaction of the state change and its outbox records; separate from AuditLog | FSM-D20; OWN-18.2 (amended by OWN-18.2, 2026-12-23) |
| Outbox / consumed event / DLQ | See §9.2 | FSM-D14; ERR-D13/D14/D29/D30 |
| Idempotency record | Unique key over principal/membership/key; method, route, context, fingerprint and status stored on the record, and reuse with any of them different → HTTP 409; 24-hour validity, then the key is reusable; **mandatory** for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations | ERR-D25; OWN-3.7; OWN-13.10; OWN-18.1 (amended by OWN-13.10, 2026-11-23; OWN-18.1, 2026-12-23) |
| Optimistic concurrency version | Version column on entities changed through ordinary updates; stale version → HTTP 409 (see §9.3) | OWN-13.10; ERR-D02; FSM-D16 (added by OWN-13.10, 2026-11-23) |
| **Rate-limit storage** | PostgreSQL-backed atomic counters (no Redis in the demo phase); configurable limits | OWN-1.9/11.6; ERR-D10 |

### 10.1 Demo schema alignment (IMPLEMENTATION/demo, 16 November 2026)

The draft demo schema ([`001_demo_schema.sql`](../../IMPLEMENTATION/demo/001_demo_schema.sql); see the [demo README](../../IMPLEMENTATION/demo/README.md)) now carries these adopted requirements. It is a demo draft, not the approved master ERD.

| Kind | Name | Decision IDs |
|---|---|---|
| Enum | `entitlement_type` DEMO/TRIAL/PAID | OWN-2.2; SUB-D41; ERR-D27 |
| Enum | `invitation_status` PENDING/ACCEPTED/EXPIRED/CANCELLED/REVOKED | OWN-2.1/7.2; AUTH-D26 |
| Enum | `operational_failure_kind` (Judge0 internal/exec-format/unknown/unavailable, token missing/duplicate, test-case and run deadline exceeded, worker and configuration errors) | OWN-8.2/8.3; SUBMIT-D14; EVAL-D14 |
| Enum | `outbox_status` PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER | FSM-D14 |
| Enum | `audit_outcome` SUCCESS/FAILURE/DENIED/ERROR | AUD-D21 |
| Enum | `run_reason` gains RECOVERY | OWN-8.3 |
| Enum | `problem_scope` DEPT_WIDE/SECTION_ONLY (GLOBAL removed) | OWN-3.6 |
| Table | `manager_section` | OWN-7.11 |
| Table | `invitation` (with seat reservation) | OWN-2.1/7.2 |
| Table | `department_seat_allocation` (optional cap) | OWN-7.1 |
| Table | `problem_section`, `problem_version_section` | OWN-3.6 |
| Table | `problem_test_case` (draft test cases against the Problem) | OWN-2.5 |
| Table | `submission_idempotency` (24 h) | OWN-3.7; ERR-D25 |
| Table | `rejudge_request` | OWN-2.6 |
| Table | `outbox_event`, `outbox_consumer_receipt` | OWN-2.6; FSM-D14; ERR-D29 |
| Table | `audit_log` | OWN-2.6; AUD-D01/D17/D21 |
| Table | `rate_limit_counter` | OWN-1.9/11.6 |
| Column | `problem.contest_reserved` (+ `contest_released_at`) | OWN-10.2; OWN-12.7 |
| Column | `problem.time_limit_ms` ≤ 5,000; `submission_run.effective_time_limit_ms` ≤ 15,000 | OWN-12.9 |

## 11. Blueprint completion gate

This draft may become the master target ERD only after:
- Every listed logical requirement has owner-reviewed field names/types/cardinality.
- Foreign keys, same-College consistency, unique constraints, indexes and delete/retention rules are explicit.
- Module 6/7 result persistence is reconciled at field level.
- Modules 10–18 logical requirements (§10) are translated into field-level definitions; transitions not covered by the central state-transition catalogue (OWN-11.4) stay OPEN.
- ~~The legacy identity and academic data backfill approach is reviewed.~~ Not applicable: no data migration from the old application in v1 (clean start) (amended by OWN-13.18, 2026-11-23).
- Physical outbox/audit/rate-limit tables are designed from the adopted decisions (§9).
- Security/privacy, architecture and QA review are recorded.

**Current status: DESIGN DRAFT — NOT IMPLEMENTATION-READY.**

**JudgeRun cleanup tracking (OWN-13.8, added 23 Nov 2026):** JudgeRun gains a nullable `judge0DeletedAt` timestamp. It is set only after the run's results are persisted in DEZOLVER and the Judge0 submission is deleted. An index on runs that are completed but not yet deleted supports fallback cleanup of failed or interrupted executions (demo schema: `judge_run.judge0_deleted_at`).
