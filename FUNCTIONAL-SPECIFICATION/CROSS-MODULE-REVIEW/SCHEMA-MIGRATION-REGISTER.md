# DEZOLVER — Schema Migration and Backfill Register

**Review ID:** DEZ-CMR-001 / Schema migration workstream  
**Version:** 0.1 — migration planning draft  
**Baseline:** `docs/source-text/scheema.md` and `CROSS-MODULE-REVIEW/ENTITY-SCHEMA-ALIGNMENT.md`  
**Status:** Planning register only — no SQL or migration is approved or executed

> This register translates adopted target requirements into migration work packages. It is not a migration script. Each row requires owner-reviewed field definitions, data profiling, forward/backfill/rollback planning, compatibility decisions and verification tests before implementation.

## 1. Migration controls

- Do not write migration SQL from this register alone.
- Never silently discard legacy data. Retain, map, backfill, deprecate or archive each legacy field with explicit evidence.
- Preserve identity attribution, settled financial records, published academic versions, attempts, runs, scores, audit history and relevant foreign-key relationships.
- Use expand → backfill → validate → switch reads/writes → contract only where the approved design supports staged migration.
- Use transactions for relationship/uniqueness changes where feasible; use online/backfill batches with checkpoints for large tables.
- Record row counts, rejected rows, ambiguous matches, duplicates and reconciliation totals.
- No hard-delete cascade for College, Department, Section, User, financial records or academic history.
- Every migration needs an owner, dependency, precondition, data repair policy, rollback or forward-fix policy, and evidence.

## 2. Work package register

| ID | Domain / owner | Source change required | Migration/backfill work | Key validation | Status |
|---|---|---|---|---|---|
| MIG-01 | Global identity — M1/M2 | Role enum, User.status, UserMembership absent; direct User organization fields and isActive exist | Profile current User rows; map legacy role + College/Department/Section to one or more candidate memberships; detect Users whose legacy rows do not represent multiple membership history; backfill only unambiguous memberships; preserve legacy mapping until cutover approved | Global normalized email uniqueness; every tenant action resolves membership; no inaccessible users; no accidental duplicate User | Design contract consolidated; physical model/backfill open |
| MIG-02 | Sessions — M1 | RefreshSession has userId but no explicit membership context | Design session-to-membership association or equivalent secure context; migrate/revoke existing sessions at cutover according to approved policy; invalidate affected membership sessions without revoking unrelated memberships | Revocation by global User vs one membership; stale role/scope claim cannot authorize | Open |
| MIG-03 | Organization lifecycle — M2/M17 | Department/Section lack status; no normalized scoped uniqueness; CollegeOnboarding lacks adopted workflow state/link | Add statuses with ACTIVE default only after data profile; normalize names/codes; identify duplicates before constraints; introduce onboarding state and nullable College link; remove/deprecate onboarding paymentStatus only after Module 3 ownership confirmed | Every child relation valid; no duplicate normalized names/codes; conversion idempotent; parent/child active-state behavior preserved | Adopted decision; migration design pending |
| MIG-04 | Plan catalogue — M3 | Plan lacks stable version and complete commercial configuration | Choose Plan columns vs PlanVersion; backfill version 1 for current plans; snapshot existing contracted terms before allowing edits | One current effective version; existing subscription terms do not change on catalogue edit | Adopted requirement; entity choice pending |
| MIG-05 | Quotes — M3 | PricingQuote primarily linked to onboarding; no complete accepted-term history | Add existing-College quote context, version/number/status and accepted snapshot; preserve accepted historical terms | Single-use acceptance; no missing College link; accepted terms immutable | Adopted requirement; exact relation pending |
| MIG-06 | Subscription — M3/M17 | No PENDING; no complete plan/contract snapshot | Add PENDING path and immutable contract snapshot; reconcile existing ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED rows; no inferred payment success | At most one current effective primary subscription per College; status and entitlement reconciliation | Adopted requirement; state/backfill pending |
| MIG-07 | Billing settings — M3 | No normalized billing configuration model | Decide platform vs College settings ownership and scope; move current gateway/tax/series/due/grace/timezone defaults only from verified config source | Gateway secrets remain secret-managed; each invoice resolves one valid series/currency/tax configuration | Open physical design |
| MIG-08 | Invoice — M3 | Missing explicit dueAt and immutable line/tax/billing snapshots/series reference | Backfill dueAt only from reliable source terms; do not invent due dates; snapshot only where original data supports it; add correction/void linkage and series config | Unique sequential number per legal entity/fiscal series; issued invoices remain immutable; totals reconcile | Adopted requirement; historical backfill needs source review |
| MIG-09 | Payments/webhooks — M3/M18 | PaymentTransaction lacks full safe provider refs; no WebhookEvent model | Normalize provider references and verification/processing state; persist provider event ID with unique constraint; do not import raw webhook secrets/payloads | Invalid signature never settles payment; duplicate provider event cannot duplicate settlement | Adopted requirement; event entity design pending |
| MIG-10 | Refunds — M3/M17 | No PaymentRefund entity | Create immutable refund history from verified provider/refund source; represent partial/full state without rewriting original transaction | Sum of successful refunds cannot exceed settled amount; full vs partial state reconciles | Adopted requirement; data profiling pending |
| MIG-11 | Seat allocation — M1/M2/M3 | College/Department counters without immutable seat assignment ledger | Reconcile active Student memberships by College; detect duplicate users, transfers and historical changes; build opening balance only from verified membership state; create auditable assignment/release/transfer events | One User counted once per College; active allocation sums within capacity; no false release on unrelated membership changes | Adopted requirement; ledger model/backfill pending |
| MIG-12 | CourseEnrollment — M4 | Status/withdrawal metadata absent | Map existing enrollment rows to ENROLLED only where current row semantics support it; identify completedAt rows for COMPLETED; do not fabricate withdrawn history | Unique (courseId,studentId); duplicates resolved; repeat disabled; completed rows not reset by sync | Adopted requirement; backfill mapping pending |
| MIG-13 | Problem lifecycle/audience — M5 | Problem.status, ProblemSection, ProblemVersion absent | Profile existing Problems and TestCases; assign draft/published/archive state only from trustworthy source evidence; create immutable initial ProblemVersion snapshots for valid published content; resolve missing/invalid testcase ordering | Each version snapshot matches source content; hidden data access remains protected; invalid content cannot be published by migration default | Adopted requirement; snapshot backfill pending |
| MIG-14 | Code submission Option B — M6 | CodeSubmission currently mixes parent + judge token/verdict; SubmissionRun/JudgeRun/context/version/attempt absent | Backfill parent/run only when legacy row/run correlation is unambiguous; map legacy Judge0 tokens to run/testcase only when provable; isolate ambiguous/orphan tokens for review; preserve original submission identity | Every accepted submission pins one ProblemVersion/context; no fabricated testcase result; attempt count and idempotency remain correct | Option B adopted; backfill high risk |
| MIG-15 | Evaluation result history — M6/M7 | Existing evaluation data may not match normalized run/testcase ownership | Map only verified testcase identities/order and completed outcomes into canonical run records; preserve raw legacy evidence separately where allowed; unknown/incomplete becomes recoverable/unknown, never Wrong Answer by inference | Deterministic aggregate reproduced; hidden testcase fields not exposed; rejudge history append-only | Target behavior adopted; exact storage mapping open |
| MIG-16 | Labs — M8 | No LabStatus, LabAssignmentRevision, LabSection or LabScoreHistory; LabSubmission→CodeSubmission ERD cardinality one-to-many conflicts with adopted one-to-one | Create first revision from current config where reliable; pin ProblemVersion; reconcile submission links; add unique LabSubmission.codeSubmissionId; retain prior scores as history only when proven | Each LAB CodeSubmission maps to one LabSubmission; score precision/rounding correct; old attempts remain pinned | Adopted requirement; migration design pending |
| MIG-17 | Assessments — M9 | Assessment revision/attempt/section/score/integrity history absent | Create initial revision from current Assessment + ordered AssessmentProblem only where ordering is unambiguous; backfill attempts only from provable start/submission records; do not infer missing deadlines, start events or integrity signals | One active attempt per Student+Assessment; all submissions point to pinned attempt/version; history preserved | Adopted requirement; backfill risk high |
| MIG-18 | AuditLog legacy mapping — M15 | Adopted semantics may differ from legacy names/context/metadata | Build explicit field/action/actor/target mapping; preserve raw historical record only under approved access/retention; do not fabricate subject, outcome, eventId or scope history | Canonical fields mapped without new columns by inference; D06 allowlist applied to new writes; legacy unknown fields not exposed by default | D01–D06 adopted; legacy mapping and later decisions open |
| MIG-19 | Shared outbox/consumer/DLQ — M3/M6–M9/M13/M15/M17/M18 | No canonical OutboxEvent/ConsumedEvent/OutboxFailed model in conceptual schema | Do not add tables until shared envelope, transaction, dedupe, acknowledgment, retry, DLQ and replay decisions are approved; separately preserve owner-required existing durable event commitments | No lost or duplicated business effects; consumer idempotency; failure and replay traces | Proposed architecture only; approval open |
| MIG-20 | QA identifier migration — M3/M6 | Original SUB-D/SUB-QA collision | Repository documentation migrated atomically: Module 3 keeps SUB; Module 6 uses SUBMIT; Module 17/18/index updated. External test-management export remains outstanding. | Repository has 2,523 distinct QA IDs; preserve old-to-new mapping for external reconciliation | Repository migration committed; external system cutover pending |

## 3. Required sequencing and dependency gates

### Gate A — Identity and organization first
MIG-01 → MIG-02 → MIG-03. Do not migrate seat assignments, enrollment or staff permissions before the membership resolver and organization lifecycle contract are stable.

### Gate B — Commercial and durable event foundations
MIG-04–MIG-11 depend on identity/College ownership. The outbox portion of MIG-19 must be approved before producers that require it are implemented. Payment-provider WebhookEvent remains distinct from internal events.

### Gate C — Academic source-of-truth
MIG-12 → MIG-13 → MIG-14 → MIG-15. ProblemVersion/TestCase snapshot identity must be stable before submission/evaluation backfill. Do not migrate dependent Lab/Assessment rows against unstable submission identifiers.

### Gate D — Activity history
MIG-16 and MIG-17 depend on M4 enrollment/audience, M5 ProblemVersion, M6 submission parent/runs and M7 finalized results. Preserve original revision/version and accepted timestamps where evidence exists.

### Gate E — Governance and global traceability
MIG-18 depends on approved M15 legacy mapping and privacy policy. MIG-19 depends on shared event architecture decisions. MIG-20 is a repository-wide documentation/test-management migration, not a DB migration.

## 4. Per-migration approval checklist

Before any migration is implemented, attach:

- [ ] Exact old and new entity/field definitions and types.
- [ ] Owner decision IDs and product/security/privacy approval.
- [ ] Row-count and data-quality profile of the current database.
- [ ] Deterministic backfill mapping and ambiguous-row quarantine policy.
- [ ] Unique/FK/index/constraint plan and same-tenant consistency checks.
- [ ] Compatibility/read-write deployment plan and expected locking/downtime.
- [ ] Rollback or forward-repair strategy.
- [ ] Before/after reconciliation queries and expected counts.
- [ ] Unit, integration, failure, concurrency and security test evidence.
- [ ] Retention, archive, audit and privacy validation.

## 5. Explicit exclusions

This register does not approve physical schema for open owner decisions in Modules 10–14 and 16–18. Their Group, Contest, Certificate, Notification, Ticket, Analytics, State Machine and Edge/Recovery entities must be added only after their owner decisions and field contracts are reconciled. No global outbox/audit policy is inferred from the recommended architecture proposal.

**Current status: MIGRATION PLANNING ONLY — NO MIGRATION AUTHORIZED OR EXECUTED.**
