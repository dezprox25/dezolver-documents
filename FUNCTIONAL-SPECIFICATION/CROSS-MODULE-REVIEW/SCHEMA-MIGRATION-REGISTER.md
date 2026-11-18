# DEZOLVER — Schema Migration and Backfill Register

**Review ID:** DEZ-CMR-001 / Schema migration workstream  
**Version:** 0.2 — enum and field changes from the Product Decision Baselines recorded (2026-11-16)  
**Baseline:** `docs/source-text/scheema.md`, `CROSS-MODULE-REVIEW/ENTITY-SCHEMA-ALIGNMENT.md`, `TARGET-SCHEMA-BLUEPRINT.md` and the Product Decision Baselines (2026-11-11, 2026-11-16)  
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
| MIG-18 | AuditLog legacy mapping — M15 | Adopted semantics may differ from legacy names/context/metadata; AUD-D21 adds required `outcome`; AUD-D17 persists eventId/eventType/schemaVersion/correlationId | Build explicit field/action/actor/target mapping; preserve raw historical record only under approved access/retention; do not fabricate subject, outcome, eventId or scope history (legacy rows without a provable outcome are quarantined, FSM-D25) | Canonical fields mapped; no subjectId/tenantId column; D06/OWN-11.3 limits applied to new writes; legacy unknown fields not exposed by default | AUD-D01–D21 adopted; legacy mapping design pending |
| MIG-19 | Shared outbox/consumer/DLQ — M3/M6–M9/M13/M15/M17/M18 | No canonical OutboxEvent/ConsumedEvent/OutboxFailed model in conceptual schema | Create PostgreSQL outbox (PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER), consumed-event dedupe and DLQ tables per FSM-D14 and ERR-D13/D14/D21/D29/D30; submission queue in PostgreSQL (OWN-1.4); no legacy outbox rows imported as target state without explicit mapping | No lost or duplicated business effects; consumer idempotency; failure and replay traces | Transactional outbox adopted (Baseline platform rules; OWN-2.6); physical design pending |
| MIG-20 | QA identifier migration — M3/M6 | Original SUB-D/SUB-QA collision | Module 6 owner files migrated to SUBMIT (11 Nov 2026). Residual `SUB-D` references with Module 6 meaning in Modules 17/18 and cross-module reviews were corrected on 16 Nov 2026 (R-C03); genuine Module 3 `SUB-D` references kept. External test-management export remains outstanding. | Distinct QA identifier namespaces; preserve old-to-new mapping for external reconciliation | Repository migration completed after the 16 Nov correction pass; external system cutover pending |
| MIG-21 | Support Ticket enums — M14 | Source TicketStatus SUBMITTED/RESOLVED/ESCALATED/MORE_INFO_REQUESTED/CLOSED/REOPENED; source priority/category values | **Status →** OPEN/IN_PROGRESS/WAITING_FOR_REQUESTER/RESOLVED/CLOSED (TICKET-D01): ESCALATED becomes the escalation flag + reason + history entry (OWN-10.12); REOPENED becomes a reopen history entry; MORE_INFO_REQUESTED → WAITING_FOR_REQUESTER. **Priority →** LOW/NORMAL/HIGH/URGENT; **Category →** GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST (TICKET-D08). Map each source value explicitly; unmappable values quarantined (FSM-D25). Add ticketNumber, Department/Section scope, history and SLA timestamps (TICKET-D22) | Every row has one target status; no ESCALATED status remains; history preserved | Adopted; mapping table pending source data profile |
| MIG-22 | Contest status — M11 | ContestStatus UPCOMING/LIVE/ENDED plus isActive | **Status →** DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED (CON-D04); drop isActive after mapping (FSM-D23); add nullable resultsFinalisedAt and finalisation actor/excluded runs (OWN-10.1); add per-problem contest result (OWN-2.10) and explicit audience relations (CON-D01) | Status and isActive disagreements resolved by explicit mapping, never silently | Adopted; mapping pending |
| MIG-23 | Membership status and register number — M1/M2/M3 | No UserMembership; no register number | Add UserMembership.status PENDING/ACTIVE/SUSPENDED/ENDED (OWN-7.4) and optional registerNumber unique per College when present (OWN-7.6); backfill status only from provable legacy state | One active Department + Section per Student per College (OWN-7.7); seat counts reconcile (OWN-7.2) | Adopted; depends on MIG-01 |
| MIG-24 | Entitlement type — M3 | No DEMO/TRIAL concept | Add entitlement type DEMO/TRIAL/PAID (OWN-2.2); existing paid subscriptions map to PAID; no DEMO/TRIAL inferred for legacy rows | Unknown/null entitlement denies paid features (ERR-D27) | Adopted |
| MIG-25 | Problem scope and limits — M5 | `problem_scope` includes GLOBAL; no contest visibility marker; base time limit up to 60 s in the demo schema | Remove GLOBAL (OWN-3.6): each existing GLOBAL row needs an explicit owning College and DEPT_WIDE or SECTION_ONLY mapping — no default; add ProblemSection; add contest-only visibility marker (OWN-12.7); enforce base time limit ≤ 5 s (OWN-12.9) — rows above 5 s flagged for owner review, not silently capped | No GLOBAL value remains; no Problem without a College | Adopted; mapping pending |
| MIG-26 | Remove academicBatch — M4/M5/M11 | `academicBatch` fields/columns (incl. demo schema `academic_batch`) | Drop from target (OWN-7.5); archive legacy values read-only if they exist; no eligibility rule may depend on them (CON-D08 batch match and PROB-D09 batch matching withdrawn) | No target query references academicBatch | Adopted |
| MIG-27 | Certificate lifecycle and templates — M12 | No certificate status; creator-owned templates | Certificate status PENDING/ISSUED/REVOKED/EXPIRED/FAILED with history (OWN-3.2); templates DRAFT/PUBLISHED/ARCHIVED (CERT-D27) and Department-scoped (OWN-3.3); legacy issued credentials mapped to ISSUED only when artifact and verification evidence exist | No ISSUED row without a stored artifact | Adopted; mapping pending |
| MIG-28 | Draft test cases — M5 | Demo `test_case.problem_version_id` NOT NULL | Store draft test cases against the Problem; publish copies the ordered set into the ProblemVersion (OWN-2.5) | Published cases never modified or deleted | Adopted |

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
MIG-18 depends on approved M15 legacy mapping and privacy policy. MIG-19 follows the adopted outbox decisions. MIG-20 is a repository-wide documentation/test-management migration, not a DB migration.

### Gate F — Modules 10–18 enum and field changes
MIG-21–MIG-28 record enum/field changes adopted in the Product Decision Baselines. MIG-23 depends on MIG-01; MIG-25/MIG-28 precede MIG-13; MIG-22 precedes Contest result backfill.

### Demo schema enums and tables (draft, 16 November 2026)
The draft demo schema (`IMPLEMENTATION/demo/001_demo_schema.sql`) already carries: enums `entitlement_type` (MIG-24), `invitation_status` (MIG-23/OWN-2.1), `operational_failure_kind` (OWN-8.2/8.3), `outbox_status` (MIG-19), `audit_outcome` (MIG-18); `run_reason` gains RECOVERY (OWN-8.3); `problem_scope` without GLOBAL (MIG-25). Tables `manager_section`, `invitation`, `department_seat_allocation`, `problem_section`, `problem_test_case` (drafts, MIG-28), `problem_version_section`, `submission_idempotency`, `rejudge_request`, `outbox_event`, `outbox_consumer_receipt`, `audit_log`, `rate_limit_counter`. Columns `problem.contest_reserved` (OWN-12.7) and `time_limit_ms` ≤ 5,000 ms (OWN-12.9). The demo schema is a fresh build, not a migration of legacy data; the work packages above still apply to any legacy data. Full list: TARGET-SCHEMA-BLUEPRINT §10.1.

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

Module 10–18 decisions are adopted; this register records their enum/field changes (MIG-21–MIG-28) but does not approve physical DDL. Field contracts must be owner-reviewed first. Transitions not covered by an adopted decision stay OPEN in the central state-transition catalogue (OWN-11.4).

**Current status: MIGRATION PLANNING ONLY — NO MIGRATION AUTHORIZED OR EXECUTED.**
