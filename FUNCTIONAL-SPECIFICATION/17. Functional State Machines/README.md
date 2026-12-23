# DEZOLVER — Module 17: Functional State Machines

**Document ID:** STATE-MACHINES-FS-001  
**Version:** 0.3 — Product Decision Baselines applied: FSM-D01–D25 (2026-11-11); OWN-2.1, OWN-3.2, OWN-7.4, OWN-7.10, OWN-10.1, OWN-10.4, OWN-11.4 (2026-11-16)  
**Status:** Source-first lifecycle draft — FSM-D01–D25 adopted; central state-transition catalogue (OWN-11.4; approved 28 Nov 2026, OWN-17.11; see CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md); schema and implementation pending  
**Precedence:** the [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over this document (OWN-1.12).  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Source reconstruction:** Earlier Module 17 forensic specification — archived at commit `3b73b7c`: `functional-spec-from-old code/module-17-state-machines/SPECIFICATION.md`

> **Evidence caveat:** The archived implementation was rechecked against the archived backend repository dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4. Directly inspected findings are marked LEGACY-SOURCE-VERIFIED; items retained only from the previous forensic report are LEGACY-SPEC-REPORTED. Current target requirements are taken from supplied schema, RBAC, Business Flow v2 and owner Modules 1–16. Adopted decisions in Modules 3/5/6/7/9 are target baselines, but schema and code implementation remain pending. Legacy status names are not target states by default.

## 1. Purpose and mission

Module 17 defines the lifecycle/state-transition contract for entities that progress through discrete states across DEZOLVER. It is the cross-module reference for valid transitions, transition authorization, side effects, state-derived UI behavior, asynchronous transition triggers, and terminal/reversal behavior.

Prior forensic reconstruction reports **12 historical state machines**. Cross-module reconciliation adds **three target-owned lifecycle domains**, plus FSM-F016 (bulk import job) and FSM-F017 (MFA), for **17** Module 17 function areas:
1. Tenant lifecycle
2. Event/contest lifecycle
3. Event participant registration
4. Code submission/evaluation verdict
5. Learning path and room progress
6. User and invitation lifecycle
7. Subscription, invoice, and payment lifecycle
8. Room content approval
9. Assessment and problem lifecycle
10. Certificate lifecycle
11. Platform launch phase
12. Transactional outbox dispatch

## 2. Scope

### In scope
- Canonical state/transition inventory for 12 historical machines plus three target-owned lifecycle domains identified in Modules 3, 9 and 14.
- Transition actor/permission/precondition/side-effect contract.
- Synchronous, scheduled, and asynchronous transitions.
- Transition guards, invalidation, cascade, and concurrency considerations.
- Cross-module lifecycle coordination and event-driven side effects.
- Defect identification and target decision register.

### Out of scope
- Full function specs for individual module business features (Modules 1–16).
- Billing/payment provider behavior beyond subscription/payment/invoice state transitions (Module 3).
- Contest scoring/rank algorithm (Module 11).
- Code execution/evaluation details (Modules 6–7).
- Certificate design/verification mechanics (Module 12).
- General retries/error handling not specific to a state transition (Module 18).

## 3. Evidence sources

| Source | Evidence |
|---|---|
| Prior Module 17 forensic specification — archived at commit `3b73b7c`: `functional-spec-from-old code/module-17-state-machines/SPECIFICATION.md` | Initial inventory of 12 historical machines, transitions and reported defects | Secondary forensic artifact; cross-checked only where archived files were fetched |
| [Archived backend snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | Tenant lifecycle, event watcher/registration consumer, submission, billing, content, credentials, launch and outbox source | Historical implementation; not a target state contract |
| [Schema reconstruction](../../docs/source-text/scheema.md) | Target conceptual entities, fields and enums | Missing status fields/entities are documented as gaps, not inferred |
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | High-level onboarding, learning, coding and contest lifecycle flow | Does not define full transition matrices |
| [RBAC](../../docs/source-text/RBAC.md) | Roles, scope, ownership and server-side authorization | CRUD permission does not automatically authorize every lifecycle transition |
| [Module 1 — Authentication & User Lifecycle](../1.%20Authentication%20&%20User%20Lifecycle/README.md) | Adopted user/membership status baseline and session invalidation | Engineering schema delta remains pending |
| [Module 2 — Organization Management](../2.%20College%20-%20Department%20-%20Section%20Management/README.md) | College EntityStatus; College lifecycle per FSM-D03 (adopted) | College is not legacy Tenant |
| [Module 3 — Adopted Decisions](../3.%20Subscription%20&%20Seat%20Management/ADOPTED-DECISIONS.md) | Adopted Plan, quote, subscription, invoice, payment, refund and seat rules | Schema and implementation pending |
| [Module 5 — Adopted Decisions](../5.%20Problem%20Management/ADOPTED-DECISIONS.md) | Problem DRAFT/PUBLISHED/ARCHIVED, immutable ProblemVersion and archive/delete policy | Schema and implementation pending |
| [Module 6 — Adopted Decisions](../6.%20Code%20Submission%20&%20Judge0/ADOPTED-DECISIONS.md) and [Module 7 — Adopted Decisions](../7.%20Test%20Case%20Evaluation/ADOPTED-DECISIONS.md) | QUEUED submission creation, separate ProcessingStatus/JudgeVerdict, run history, retry and rejudge baseline | Schema and implementation pending |
| [Module 9 — Adopted Decisions](../9.%20Assessments/ADOPTED-DECISIONS.md) | Assessment lifecycle, immutable revisions, attempts, deadlines and result release | Schema and implementation pending |
| Modules 11–16 | Contest, Certificate, Notification, Ticket, Audit and Analytics contracts/decision logs | Module-owned decisions remain authoritative |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Evidence, function, acceptance, QA and decision requirements | Authoring standard, not product behavior |

### Evidence labels
- **Source-confirmed:** explicit in supplied source documentation.
- **LEGACY-SOURCE-VERIFIED:** directly observed in the archived backend snapshot identified above.
- **LEGACY-SPEC-REPORTED:** stated in the prior forensic report but not independently rechecked in the archived source snapshot.
- **TARGET-SOURCE-CONFIRMED:** explicitly present in target schema, RBAC, Business Flow or an owning module document.
- **TARGET-ADOPTED (OWNER MODULE):** product baseline already adopted by the owning module; Module 17 aligns rather than redefines it. Engineering implementation may still be pending.
- **Derived:** conclusion from multiple sources.
- **Recommendation:** target suggestion, not approved.
- **TBD / Decision Required:** missing or conflicting policy.

## 4. Lifecycle state-machine inventory

### 4.1 Historical machines carried forward from the legacy report

| # | Machine / legacy entity | Legacy-reported states or behavior | Current target-source position |
|---:|---|---|---|
| 1 | Tenant lifecycle | pending, trial, active, suspended, expired, cancelled, purged | Target entity is College with EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED. Tenant states are not College states. FSM-D03: SUSPENDED reversible; DEACTIVATED blocked until SUPER_ADMIN reactivates; ARCHIVED read-only/restorable; child states unchanged. |
| 2 | Event/contest lifecycle | draft, published, registration_open, registration_closed, live, grading, completed, cancelled | CON-D04: canonical ContestStatus DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; redundant isActive removed; scheduler authoritative (FSM-D04). Results finalisation is recorded by nullable resultsFinalisedAt (OWN-10.1). Legacy registration_open/registration_closed/grading/completed are not target values. |
| 3 | Participant registration | registered, waitlisted, pending_payment, cancelled, refunded | Source ContestParticipant has no status/payment field. CON-D07 self-registration only; CON-D10 no capacity limit, unregister only before start; CON-D26 free-only (no payment); OWN-10.4 window from publish until contest end. Participant states REGISTERED/UNREGISTERED per the central state-transition catalogue (OWN-11.4, approved 28 Nov 2026). |
| 4 | Submission/evaluation | pending, accepted, partial, wrong_answer, TLE, MLE, runtime_error, compilation_error, system_error | Target adopts separate submission processing state and JudgeVerdict. Module 6/7 baselines supersede legacy values. |
| 5 | Learning path/room progress | not_started, in_progress, skipped, completed; path aggregate | Target schema supplied for this review has no Roadmap/Path/PathProgress/RoomProgress entities. Legacy progress is not a target model. |
| 6 | User/invitation | user pending/active/suspended/deleted; invitation pending/accepted/expired/revoked | Module 1 target User statuses are INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; schema EntityStatus omits INVITED and has no Invitation entity. Invitation statuses PENDING/ACCEPTED/EXPIRED/CANCELLED/REVOKED (demo schema `invitation_status`); single-use link valid 7 days; accepting it counts as email verification (AUTH-D26, OWN-2.1, OWN-12.4). UserMembership.status PENDING/ACTIVE/SUSPENDED/ENDED (OWN-7.4, AUTH-D28). |
| 7 | Subscription/invoice/payment | legacy subscription trial/active/past_due/cancelled/unpaid; invoice draft/open/paid/void/uncollectible; provider payment states | Module 3 adopted target baseline includes PENDING and GRACE_PERIOD; old status vocabulary is not target. DEMO and TRIAL entitlements without payment (OWN-2.2). Schema additions are required. |
| 8 | Room content approval | draft, in_review, approved, published, archived | Legacy Room workflow is not in supplied target schema. Target Problem uses DRAFT/PUBLISHED/ARCHIVED and immutable ProblemVersion (Module 5). |
| 9 | Assessment/problem | legacy assessment draft/published/active/archived; problem draft/published/archived | Modules 5 and 9 adopted DRAFT/PUBLISHED/ARCHIVED with immutable content/revision snapshots; active for Assessment is schedule/eligibility-derived. |
| 10 | Certificate | issued, revoked | OWN-3.2: PENDING → ISSUED (only after the PDF is generated, stored and verified) → REVOKED / EXPIRED; FAILED if generation or storage fails. CertificateTemplate DRAFT/PUBLISHED/ARCHIVED (CERT-D27). Source schema lacks these fields. |
| 11 | Platform launch phase | A → B → C; date confirmation code; no rollback observed | Legacy operational feature-flag behavior only. FSM-D13: no date-coded platform launch phase in the target; emergency disable/rollback is audited with separation of duties. |
| 12 | Outbox dispatch | pending/dispatched/failed/dead_letter labels | Legacy state is derived from timestamps/retry count and a separate failed table. FSM-D14: target outbox states PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER (PostgreSQL, OWN-1.4); Module 18 owns retry/replay/retention (ERR-D13/D14/D21). |

### 4.2 Additional target-owned lifecycle domains identified during cross-module review

| # | Target machine | Target-source evidence | Current decision/implementation position |
|---:|---|---|---|
| 13 | AssessmentAttempt / AssessmentRevision | Module 9 adopted ASMT-D11–D24 and D33–D35: immutable published revisions, explicit start, resume, attempt finalization/recovery and result release | Not in prior 12-machine legacy inventory. Add explicit Module 17 coverage; exact persisted state enum/schema migration remains engineering work. |
| 14 | SupportTicket | Target schema defines TicketStatus SUBMITTED/RESOLVED/ESCALATED/MORE_INFO_REQUESTED/CLOSED/REOPENED | Source enum is replaced by TICKET-D01: OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; requester may reopen once within 7 calendar days (TICKET-D11); escalation is a flag + reason + history entry, not a status (OWN-10.12). Enum change recorded in SCHEMA-MIGRATION-REGISTER. |
| 15 | Plan / PricingQuote / PaymentRefund | Module 3 adopted Plan version/publish/activate/deactivate, quote DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN and separate full/partial refund records | These commercial control-plane machines were not separately represented in the prior 12 functions. Target schema additions and exact refund states remain pending. |
| 16 | Bulk Problem import job | OWN-14.1: background job on the platform worker; job status; row-by-row error report; idempotency key and file hash; full validation before atomic creation; DRAFT only | FSM-F016. Illustrative states PENDING/VALIDATING/COMPLETED/FAILED; names not adopted (added by OWN-14.1, 2026-11-23) |
| 17 | MFA enrolment / recovery / reset | OWN-13.20, OWN-15.4: TOTP enrolment with 10 single-use hashed recovery codes; reset by another active SUPER_ADMIN; re-enrolment | FSM-F017. Illustrative states NOT_ENROLLED/ENROLLED/RESET; names not adopted (added by OWN-15.4, 2026-11-23) |

**Inventory boundary:** The 12 legacy domains remain for traceability. Three additional functions are included because target Modules 3, 9 and 14 define lifecycle-bearing concepts not represented in the initial legacy inventory. FSM-F016 (2026-11-23) adds the bulk Problem import job (OWN-14.1); FSM-F017 (2026-11-23) adds the MFA enrolment, recovery and reset lifecycle (OWN-15.4). This does not approve missing schema fields or transitions left open by an owning module.

## 5. Control topologies

| Topology | Example from prior report | Required functional controls |
|---|---|---|
| Synchronous request-driven | Tenant transitions, room approval, launch phase | Auth, permission, guard, atomic state mutation, response |
| Scheduled/wall-clock | Event watcher, dunning, final grading | Idempotency, clock/time-zone semantics, concurrency lock, missed-run behavior |
| Asynchronous/event-driven | Judge0, path aggregation, cancellation/refund, certificates | Event contract, retry, dedupe, ordering, terminal failure, observability |

The inventory now contains 17 Module 17 functions: the original 12 historical domains, three added target-owned domains (AssessmentAttempt, SupportTicket, Plan/PricingQuote/PaymentRefund), the bulk Problem import job (FSM-F016) and MFA (FSM-F017).

## 6. Cross-cutting transition requirements

- State changes must be authorized server-side, including tenant/department/section/group and ownership checks.
- Client-supplied status values must not bypass transition guards.
- State updates must be atomic with required side effects or use a documented durable outbox/saga contract.
- Duplicate requests/events must not produce unintended repeated side effects.
- Concurrent transitions must not overwrite a newer state without detection.
- Terminal state, reversal, correction, cancellation, expiry, and deletion/purge semantics must be explicit.
- State-derived UI must distinguish invalid transition, permission failure, stale state, and service failure.
- Audit events for sensitive transitions must follow Module 15.
- Cross-module transitions must not bypass the owning module’s authorization or business rules.

### 6.1 Cross-module target transition ownership and precedence

| Owning module | Adopted/source-confirmed lifecycle baseline | Module 17 integration rule |
|---|---|---|
| 1 — Authentication & User Lifecycle | User statuses INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED; only ACTIVE authenticates. No permanent deletion; deactivate/archive. Session revocation follows password/email/account and membership changes. | User status and membership status are separate. Do not use legacy pending/deleted labels. Supplied schema uses EntityStatus and omits INVITED; track as schema delta. |
| 2 — College / Department / Section | College has EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; meaning and reversibility per FSM-D03. | College lifecycle is not legacy Tenant lifecycle. College and Subscription status are independent per SUB-D15. |
| 3 — Subscription & Seat Management | Adopted Plan version/publish/activate/deactivate; PricingQuote DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN; Subscription PENDING/ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED; invoice OPEN/PAID/VOID/UNCOLLECTIBLE; trusted payment confirmation; separate full/partial PaymentRefund records. | Module 17 documents transition ownership but cannot override SUB-D01–D40. Target schema lacks PENDING and multiple quote/refund/version fields; implementation pending. |
| 4 — Course & Enrollment | CourseEnrollment has enrolledAt/completedAt; HOD-verified Course completion is owned by Module 4. | Do not infer Course completion from an individual submission, lab or assessment. |
| 5 — Problem Management | PROB-D02: Problem DRAFT/PUBLISHED/ARCHIVED; HOD/SUPER_ADMIN publish/unpublish/archive/restore (Manager for own SECTION_ONLY Problems, OWN-16.40); immutable ProblemVersion; no hard-delete endpoint. | Problem publication is versioned; Manager authors and publishes own SECTION_ONLY Problems (OWN-16.40); no hard delete. |
| 6 — Code Submission & Judge0 | SUBMIT-D05: atomic parent + run 1 + attempt + outbox; initially QUEUED with null verdict. ProcessingStatus is distinct from JudgeVerdict. Cancellation is privileged/pre-handoff only; rejudge creates new run and preserves history without new Student attempt. | This adopted target baseline supersedes legacy pending/verdict-overwrite behavior. |
| 7 — Test Case Evaluation | EVAL-D04: no PARTIAL JudgeVerdict in v1; numeric score carries partial credit. EVAL-D14: infrastructure/unknown/incomplete outcomes are recoverable FAILED with null verdict/score. EVAL-D22: SubmissionGraded after aggregate commit. | Evaluation processing status is not a Student verdict. Preserve infrastructure failure and result finality. |
| 9 — Assessments | ASMT-D09/D10: DRAFT/PUBLISHED/ARCHIVED; archive is soft retirement and restore returns DRAFT. ASMT-D11–D24 define immutable revision, explicit start, deadline, FINALIZING/RECOVERY_REQUIRED and result release. | Add AssessmentAttempt machine; do not make PUBLISHED equivalent to currently active or expired. |
| 11 — Contests | CON-D04 ContestStatus DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, isActive removed; CON-D05 schedule; CON-D07/D10 registration; CON-D17/OWN-10.1 finalisation; CON-D20 cancellation; CON-D26 free-only; CON-D28 REST polling. | Never import legacy Event draft/registration_open/grading/cancelled as target ContestStatus values. |
| 12 — Certificates | CERT-D01–D28 adopted; certificate lifecycle per OWN-3.2 (PENDING/ISSUED/REVOKED/EXPIRED/FAILED); template DRAFT/PUBLISHED/ARCHIVED (CERT-D27), Department-scoped (OWN-3.3). Source schema lacks these fields. | Issuance/revocation states are not adopted from legacy Credentials implementation; eligibility stays Module 12-owned. |
| 13 — Notifications | Notification has isRead; NotificationDelivery per channel PENDING/SENT/RETRYING/FAILED (NOTIF-D13/D19/D28). | isRead is a target read flag; do not invent delivery-state enum from legacy transient alerts. |
| 14 — Support Tickets | TICKET-D01 lifecycle OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; reopen within 7 days; escalation flag (OWN-10.12). | Ticket state machine follows TICKET-D01/D04/D09–D11; the source enum is replaced. |
| 15 — Audit Logging | Audit event structure, access and retention follow AUD-D01–D21; failure rule OWN-3.1 selective fail-closed. | Sensitive lifecycle transitions require the Module 15 audit contract; do not invent action names or payload fields. |
| 16 — Student Analytics | Roadmap/PathProgress/RoomProgress target schema not supplied; skip-to-complete is a verified legacy defect; certificate eligibility is Module 12-owned. | Do not import archived PathProgress states or let skipped steps become academic completion by implication. |
| 18 — Edge Cases & Failure Handling | Owns generic retry, ordering, concurrency, dead-letter, partial failure and recovery. | Module 17 defines required transition outcomes; Module 18 owns shared recovery mechanics. |

### 6.2 Target schema/status gaps that affect transition contracts

| Entity / concept | Supplied target representation | Gap that remains open |
|---|---|---|
| User | Role enum omits FINANCE_TEAM; User uses EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED | Module 1 adopted UserStatus adds INVITED and separate membership status; schema/migration must reconcile. |
| College | EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED | State transition authority, reversibility and effects remain Module 2 decisions. |
| Subscription | SubscriptionStatus ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED | Module 3 adds PENDING; schema extension required. |
| Invoice | InvoiceStatus PAID/OPEN/VOID/UNCOLLECTIBLE | Draft stage is optional in Module 3; due/issued/void linkage needs fields and policy. |
| Payment / Refund | PaymentStatus SUCCESS/FAILED/PENDING/REFUNDED; no PaymentRefund entity in supplied schema | Module 3 requires separate immutable full/partial refund records and provider result. |
| Problem / Assessment | Shared PublishStatus DRAFT/PUBLISHED/ARCHIVED | Modules 5/9 require immutable ProblemVersion/AssessmentRevision snapshot entities not in original schema. |
| CodeSubmission | JudgeVerdict PENDING/RUNNING/ACCEPTED/WRONG_ANSWER/TLE/MLE/RUNTIME_ERROR/COMPILATION_ERROR | Modules 6/7 require separate ProcessingStatus, SubmissionRun and JudgeRun; PARTIAL/system errors are not target verdict states. |
| ContestParticipant | joinedAt; no status/payment field | CON-D07/D10/D26 adopted (self-registration, no capacity, free-only); participant states defined in the central catalogue (OWN-11.4, approved 28 Nov 2026). Per-problem contest result entity added (OWN-2.10 S4). |
| AssessmentAttempt | Not present in original supplied schema | Module 9 adopted explicit attempt/session and result states; add model/state contract before implementation. |
| SupportTicket | TicketStatus enum is defined | Enum replaced by TICKET-D01 statuses; priorities/categories per TICKET-D08; escalation flag (OWN-10.12). Migration recorded in SCHEMA-MIGRATION-REGISTER. |
| Certificate / CertificateTemplate | No status, revocation, active or template lifecycle field | OWN-3.2 certificate statuses and CERT-D27 template statuses adopted; schema fields pending. |
| Roadmap / PathProgress / RoomProgress | Not present in supplied target schema | ANA-D23 adds Roadmap/RoadmapStep/StudentRoadmap/RoadmapStepProgress; states per ANA-D04; legacy path states are not target values. |
| Outbox | Not listed as a target entity/state enum in supplied schema document | FSM-D14 states adopted; PostgreSQL storage (OWN-1.4); Module 18 retry/DLQ/replay/retention (ERR-D13/D14/D21). |

**Precedence rule:** (0) the Product Decision Baselines, newest first (OWN-1.12), (1) adopted decisions from the owning target module, (2) supplied target schema/RBAC/Business Flow evidence, (3) Module 17 decisions where the owner has not decided, (4) archived source only as historical behavior. A legacy transition never overrides an adopted target decision. An adopted baseline does not imply the schema or code is already implemented.

## 7. Critical legacy defects reported

| ID | Finding / observation | Evidence status | Target treatment |
|---|---|---|---|
| FSM-DEF-01 | Event registration lockout defect | LEGACY-SPEC-REPORTED; registration endpoint/guard not independently fetched in this pass | Do not import old registration guard; target registration rules are CON-D07/D10 and OWN-10.4. |
| FSM-DEF-02 | Skip-to-completion fraud: aggregator counts skipped as completed and can emit PathCompleted | LEGACY-SOURCE-VERIFIED in archived ProgressAggregatorConsumer | Critical historical defect; target path/certificate semantics are ANA-D04/D05/D23 and CERT-D01 (adopted): SKIPPED never counts and Roadmaps never grant certificates. |
| FSM-DEF-03 | Cancelled legacy Tenant has only purged as an allowed next state; no restore/re-activate path | LEGACY-SOURCE-VERIFIED in archived TenantLifecycleService | Tenant is not target College. College reversibility per FSM-D03 (adopted). |
| FSM-DEF-04 | Archived webhook service handles payment events, but complete provider subscription-update lifecycle was not established by the inspected webhook file | LEGACY-SOURCE-VERIFIED, scoped to fetched webhook service | Module 3 adopted webhook/payment authority; subscription reconciliation implementation remains pending. |
| FSM-DEF-05 | Archived launch service advances B/C feature flags with date confirmation; no rollback operation found | LEGACY-SOURCE-VERIFIED in archived LaunchService | Operational feature flags are not a target business entity; FSM-D13: no launch phase; emergency disable audited with separation of duties. |
| FSM-DEF-06 | Archived outbox uses retry_count/failed_at and separate outbox_failed table; replay re-inserts event and archive job deletes dispatched rows after 30 days | LEGACY-SOURCE-VERIFIED in dispatcher/DLQ service | Mechanics are not approved target defaults; Module 18/FSM-D14/D20 own target contract. |

## 8. Decision log

| ID | Decision | Considerations | Status |
|---|---|---|---|
| FSM-D01 | Canonical state catalog and naming | Domain status enums are canonical; legacy aliases only through explicit versioned migration | Adopted — 2026-11-11 |
| FSM-D02 | Transition authority and role matrix | Every transition declares role/permission/membership scope/preconditions/side effects; backend validates transactionally | Adopted — 2026-11-11 |
| FSM-D03 | College (legacy Tenant) lifecycle semantics | College and Subscription statuses independent; SUSPENDED reversible; DEACTIVATED blocked until SUPER_ADMIN reactivates; ARCHIVED read-only/restorable; child states unchanged; access requires active ancestors | Adopted — 2026-11-11 |
| FSM-D04 | Contest schedule transitions | UTC/server-authoritative; UPCOMING→LIVE at startsAt, LIVE→ENDED at endsAt; cancel/archive explicit. Canonical ContestStatus DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED (CON-D04); results finalisation via nullable resultsFinalisedAt (OWN-10.1) | Adopted — 2026-11-11; OWN-10.1 (2026-11-16) |
| FSM-D05 | Contest registration and payment transitions | Registration only inside the window while eligible; no payment transition in v1. Window opens at publish and stays open until the contest ends; late registrants get only the remaining time (OWN-10.4) | Adopted — 2026-11-11; OWN-10.4 (2026-11-16) |
| FSM-D06 | Submission verdict terminality and rejudge | ProcessingStatus separate from JudgeVerdict; only complete evaluation yields final score/verdict; operational failure never WA/zero; rejudge creates an immutable run, no new attempt. Deadlines and recovery: OWN-8.2/8.3. The 5-minute "stale" indicator (OWN-9.6) is OWN-12.12: a calculated display indicator from timestamps, not a stored status value | Adopted — 2026-11-11; OWN-8.2/8.3 (2026-11-16) |
| FSM-D07 | Room/path skip and completion semantics | Roadmap rules follow ANA-D04–D06: skipped is not completed; zero-required-step Roadmap cannot publish; no auto-certificate | Adopted — 2026-11-11 |
| FSM-D08 | User, invitation and membership transition rules | User status INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; only ACTIVE authenticates. Invitation: INVITED → single-use activation link valid 7 days → user sets password → ACTIVE (OWN-2.1). Invitation statuses PENDING/ACCEPTED/EXPIRED/CANCELLED/REVOKED (demo schema `invitation_status`); single-use link valid 7 days; accepting it counts as email verification (AUTH-D26, OWN-2.1, OWN-12.4). UserMembership.status PENDING/ACTIVE/SUSPENDED/ENDED, independent of User.status (OWN-7.4). Reactivation/transfer/restore authority per OWN-7.10. OWN-12.4: accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (a later email change uses the 24-hour link of OWN-7.13). OWN-12.5: FINANCE_TEAM has no Student-level membership management (Student memberships: HOD in Department, Manager in assigned Sections without reactivation, SUPER_ADMIN platform-wide). OWN-13.4: only SUPER_ADMIN reactivates a DEACTIVATED User; an ARCHIVED restore returns DEACTIVATED. OWN-13.5: no self-suspend/deactivate/archive/demote; the last active SUPER_ADMIN cannot be deactivated | Adopted — 2026-11-11; OWN-2.1/7.4/7.10 (2026-11-16) (amended by OWN-13.4/13.5, 2026-11-23) |
| FSM-D09 | Subscription/invoice/payment transition contract | Subscription/payment follows M3/provider authority; PENDING is not ACTIVE; duplicate/out-of-order webhooks idempotent; refund is a compensating record. DEMO and TRIAL entitlements without payment (OWN-2.2). DEMO/TRIAL end without conversion → **Subscription** read-only for 30 days → SUSPENDED; College status unchanged; data preserved; SUPER_ADMIN extends by moving the Subscription end date, audited with reason (OWN-13.2; OWN-15.1) | Adopted — 2026-11-11; OWN-2.2 (2026-11-16) (amended by OWN-13.2, 2026-11-23) (amended by OWN-15.1, 2026-11-23) |
| FSM-D10 | Content approval transition matrix | Owner controls draft/publish/archive; publish creates an immutable revision; edits create a new draft; archive blocks new assignments and retains history. Draft test cases are stored against the Problem; publish copies them into the ProblemVersion (OWN-2.5) | Adopted — 2026-11-11; OWN-2.5 (2026-11-16) |
| FSM-D11 | Assessment/problem publish and archive rules | Publish freezes an immutable revision; attempts pin it; active attempts unaffected by later edits | Adopted — 2026-11-11 |
| FSM-D12 | Certificate issue/revoke/reissue policy | **Superseded in part by OWN-3.2:** PENDING → ISSUED (only after the PDF is generated, stored and verified) → REVOKED / EXPIRED; FAILED if generation or storage fails; status history kept; controlled retry without duplicate ISSUED; revocation records reason and actor; reissue links superseded record; no hard delete | Adopted — 2026-11-11; superseded in part by OWN-3.2 (2026-11-16) |
| FSM-D13 | Platform launch phase reversal/rollback | No date-coded platform launch phase; emergency disable/rollback audited with separation of duties | Adopted — 2026-11-11 |
| FSM-D14 | Outbox event state/retry/dead-letter contract | Outbox PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER with lease and bounded retry; replay authorized, reasoned and audited (storage: PostgreSQL, OWN-1.4) | Adopted — 2026-11-11 |
| FSM-D15 | Transition transaction and side-effect atomicity | Same-DB mutation + outbox atomic; external side effects post-commit/idempotent; domain owns compensation; no distributed 2PC | Adopted — 2026-11-11 |
| FSM-D16 | Concurrency and optimistic locking | Transactions/FK/unique/optimistic version; stale write returns 409; no last-write-wins for lifecycle | Adopted — 2026-11-11 |
| FSM-D17 | Transition audit/event catalogue | Transitions map owner events/audit/notification; required audit durable before success (privileged class, OWN-3.1 selective fail-closed); notification async | Adopted — 2026-11-11; OWN-3.1 (2026-11-16) |
| FSM-D18 | State invalidation/cascade rules | Parent status affects effective access, not child state; restore only active descendants | Adopted — 2026-11-11 |
| FSM-D19 | Time source and scheduled transition semantics | Store UTC; schedule by College IANA timezone/DST; default Asia/Kolkata; late jobs reconcile | Adopted — 2026-11-11 |
| FSM-D20 | State history and correction policy | Append-only state history (entity, prior, new, actor, actor type, reason, time, correlationId, eventId where applicable), in tables owned by each entity's module (OWN-18.2); correction is a new transition | Adopted — 2026-11-11 (amended by OWN-18.2, 2026-12-23) |
| FSM-D21 | Frontend state reflection and stale-state behavior | UI reflects persisted state; no optimistic terminal display; stale conflict refreshes and explains. REST polling only, no WebSocket (OWN-1.8) | Adopted — 2026-11-11 |
| FSM-D22 | Cross-module canonical transition ownership | Domain owns semantics/permissions; M17 transition mechanics; M18 recovery; M13 notices; M15 audit | Adopted — 2026-11-11 |
| FSM-D23 | Target status-field/enum reconciliation | One canonical lifecycle status; remove redundant isActive; processing status remains distinct from verdict | Adopted — 2026-11-11 |
| FSM-D24 | Completeness of target-owned state-machine inventory | v1 state machines limited to documented identity/org/billing/enrollment/problem/submission/lab/assessment/contest/group/certificate/ticket/notification/outbox entities; no LaunchPhase/legacy Path state. OWN-11.4: one central state-transition catalogue (OWN-11.4; approved 28 Nov 2026, OWN-17.11; see CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md) covering Group, GroupManager, contest participant, roadmap, certificate template and notification delivery | Adopted — 2026-11-11; OWN-11.4 (2026-11-16) |
| FSM-D25 | Legacy-to-target state migration/compatibility policy | Migration specifies old/new/transform/backfill/quarantine; unknown values quarantined/read-only, never coerced to ACTIVE/COMPLETED. Not applicable in v1: no data is migrated from the old application (clean start); the policy applies only if a later migration is approved | Adopted — 2026-11-11 (amended by OWN-13.18, 2026-11-23) |
| FSM-D26 | Bulk Problem import job lifecycle | Background job on the platform worker; job status and row-by-row error report; mandatory idempotency key and file-content hash; full validation before any record is created; atomic creation; DRAFT only; scope from the authenticated membership. Illustrative states PENDING → VALIDATING → COMPLETED / FAILED (names not adopted; OWN-11.4 catalogue). One College + Department target per job; same file after COMPLETED → 409 `DUPLICATE_IMPORT`, allowed after FAILED; ZIP ≤ 100 MiB; job/error report visible to uploader, that HOD, SUPER_ADMIN (OWN-15.6/15.7) | Adopted — 2026-11-23 (added by OWN-14.1, 2026-11-23) (amended by OWN-15.6/15.7, 2026-11-23) |
| FSM-D27 | MFA enrolment, recovery and reset lifecycle | 10 single-use recovery codes per user, shown once, stored hashed; another active SUPER_ADMIN resets an administrator's authenticator access through an audited recovery process; the user re-enrols before any session; recovery, code use, reset and device replacement audited. Illustrative states NOT_ENROLLED → ENROLLED → RESET → ENROLLED (names not adopted; OWN-11.4 catalogue) | Adopted — 2026-11-23 (added by OWN-15.4, 2026-11-23) (amended by OWN-16.1, 2026-11-28: break-glass reset when no other active SUPER_ADMIN exists) |

## 9. Review status and readiness

- [x] Prior Module 17 forensic report reviewed.
- [x] Schema, Business Flow v2, RBAC, and Functional Specification Standard reviewed.
- [x] Twelve historical machines catalogued; three additional target-owned domains identified.
- [x] Legacy defects and decision dependencies identified.
- [x] Scoped archived backend source revalidation completed for tenant, event watcher, registration consumer, submission, billing, content, credential, launch and outbox paths; uninspected findings remain LEGACY-SPEC-REPORTED.
- [x] State/transition matrix approved: central state-transition catalogue (OWN-11.4) approved 28 Nov 2026 (OWN-17.11).
- [x] Transition authority, concurrency, retry, reversal and event side-effect policy adopted (FSM-D02/D14–D18/D20).
- [ ] Product, security, architecture, and QA sign-off complete.

**Implementation readiness:** Not ready. FSM-D01–D25 are adopted, but the central state-transition catalogue (OWN-11.4; approved 28 Nov 2026, OWN-17.11; see CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md); schema and implementation are pending.

## 10. Review workflow
1. Each owning module reviews its state and transitions.
2. Architecture defines shared transition/event/outbox invariants.
3. Product/security approves role, scope, reversibility, and sensitive transitions.
4. Module 18 resolves retries, ordering, concurrency, and partial-failure semantics.
5. QA updates decision-dependent tests.
6. Approved decisions become target requirements; legacy behavior remains separately labeled.


## 11. Cross-module reconciliation — state ownership, target baselines and open transitions

**Purpose:** Establish Module 17 as the shared transition-governance reference while preserving each domain owner's authority. FSM-D01–D25 were subsequently adopted (Baseline 2026-11-11; see §8); this section does not authorize schema changes.

### 11.1 Canonical state ownership

1. **Domain owners control business state.** Modules 1–16 own their entities, business preconditions, permitted transitions, side effects and history requirements. Module 17 cross-references these rules and defines shared transition invariants; it does not take ownership of College, Contest, Submission, Course, Problem, Lab, Assessment, Certificate, Ticket or financial state.
2. **Module 17 coordinates the transition contract.** For a state-changing command/event: authenticate; resolve active membership/scope; load authoritative current state/version; validate named transition and guards; persist under the owner's transaction/version contract; create required durable event intent; execute side effects idempotently; return persisted state.
3. **Module 18 owns recovery mechanics.** Retry, dedupe, idempotency, ordering, outbox/DLQ, replay and partial failure do not redefine domain state or transition permissions.
4. **Module 13 owns notification delivery; Module 15 owns audit governance.** A state change does not automatically imply a notification or every possible audit failure class. Owner catalogues plus AUD-D02/D03 govern audit; NOTIF decisions govern recipients/channels.
5. Adopted owner decisions override legacy state names and historical implementation. Old status names, cron intervals, retry thresholds and side effects are not target requirements unless separately adopted.
6. A schema enum is not a transition graph. Actor, current/target state, guards, timestamps, side effects, reversibility and concurrency still need owner rules.
7. User status, membership status, organizational status and Subscription status are separate state authorities.

### 11.2 Adopted target baselines to carry into the state catalogue

| Domain | Owner baseline | Module 17 alignment | Remaining work |
|---|---|---|---|
| User/membership | M1 AUTH-D01–D25; M2 ORG-D31–D39; OWN-2.1/7.4/7.10 | User INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; only ACTIVE authenticates; 7-day single-use invitation; membership PENDING/ACTIVE/SUSPENDED/ENDED (ENDED terminal); HOD reactivates/transfers within Department, SUPER_ADMIN anywhere, Manager cannot reactivate | OWN-12.4: accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (a later email change uses the 24-hour link of OWN-7.13); OWN-12.5: FINANCE_TEAM has no Student-level membership management (Student memberships: HOD in Department, Manager in assigned Sections without reactivation, SUPER_ADMIN platform-wide); exact schema/migration |
| Organization | M2 ORG decisions; FSM-D03 | College/Department/Section statuses separate; parent inactivity gates access but does not rewrite child status; parent moves controlled; FSM-D03 reversibility | Physical schema |
| Subscription/billing | M3 SUB-D01–D40 | PENDING/ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED; provider-authoritative settlement; refunds separate immutable records; DEMO/TRIAL end → Subscription 30-day read-only → SUSPENDED, College status unchanged; extension moves the Subscription end date (OWN-13.2; OWN-15.1) | Transition/timing matrix and schema details (amended by OWN-13.2, 2026-11-23) (amended by OWN-15.1, 2026-11-23) |
| Problem/content | M5 PROB-D01–D25 | DRAFT/PUBLISHED/ARCHIVED; published ProblemVersion/TestCase snapshots immutable; no hard delete | Guards, references, concurrency/history |
| Submission/evaluation | M6 Option B; M7 EVAL-D01–D27 | Submission/SubmissionRun/JudgeRun distinct; ProcessingStatus separate from JudgeVerdict; no PARTIAL verdict v1; infrastructure failure is not Wrong Answer; rejudge preserves run history | Exact persisted states/schema and event/recovery contracts |
| Course/enrollment | M4 COURSE-D01–D40 | Eligible enrollment sync idempotent; Course completion HOD-verified; withdrawal reasoned/history-preserving | Transition history, event and concurrency details |
| Labs | M8 LAB-D01–D38 | Revision-pinned assignments; individual attempts/results; M7 final evaluation feeds score; best/latest distinct; LAB-D35 only for required privileged Lab audit actions | Full Lab lifecycle, schema and event catalogue |
| Assessments | M9 ASMT-D01–D36 | Immutable revisions; explicit Start creates attempt; one active attempt; server deadline; FINALIZING/RECOVERY_REQUIRED; results gated by release policy | Persisted status/history schema and concurrency |
| Groups | M10 GRP-D01–D17 adopted; OWN-10.13/10.14 | Archive/deactivation (GRP-D02); GroupMember ACTIVE/LEFT/REMOVED history (GRP-D17); Group membership does not create shared results | Group and GroupManager transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| Contests | M11 CON-D01–D28 adopted; OWN-2.10/10.1/10.4 | DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, isActive removed; resultsFinalisedAt; registration publish→end; individual participation; GroupContest is targeting only | Contest participant transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| Certificates | M12 CERT-D01–D28 adopted; OWN-3.2/3.3 | PENDING/ISSUED/REVOKED/EXPIRED/FAILED; template DRAFT/PUBLISHED/ARCHIVED, Department-scoped | Certificate template transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026); schema |
| Notifications | M13 NOTIF-D01–D28 adopted | isRead is inbox state; NotificationDelivery PENDING/SENT/RETRYING/FAILED | Notification delivery transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| Tickets | M14 TICKET-D01–D23 adopted; OWN-10.11/10.12/13.15/13.16 | OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; reopen → IN_PROGRESS if assigned, else OPEN; escalation flag (manual only), no ESCALATED status | Target enum in the physical schema; no legacy data mapping (clean start, OWN-13.18) (amended by OWN-13.15/13.16/13.18, 2026-11-23) |
| Audit | M15 AUD-D01–D21 adopted; OWN-3.1/3.5/11.3 | Canonical attribution, target visibility and metadata policy apply; selective fail-closed | Central audit event manifest (OWN-11.3, not yet drafted) |
| Analytics | M16 ANA-D01–D23 adopted | Analytics consumes finalized owner states/results; Roadmap step states per ANA-D04 | Roadmap transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| Recovery | M18 ERR-D01–D32 adopted; OWN-1.9/3.4/8.2/8.3/11.6 | Recovery preserves owner state and cannot turn incomplete processing into final business outcomes | Implementation |

### 11.3 Cross-cutting transition invariants

- **Authorization first:** resolve global User, valid session, active membership/workspace and active organization ancestors before action/resource checks. Never accept client-supplied status or organization scope as authority.
- **Owner-defined guards:** current state/version, time boundary, audience/eligibility, parent status and resource relationship are validated by the domain owner.
- **Commit before success:** return success only after the owner's state is durably committed. The transactional outbox is adopted (FSM-D15; Baseline platform rules); audit failure follows OWN-3.1 selective fail-closed.
- **At-least-once delivery:** asynchronous deliveries may repeat; consumers deduplicate by eventId and acknowledge after their transaction commits (Baseline platform rules; ERR-D29).
- **No stale overwrite:** use concurrency/version protection for competing admin, scheduler and worker transitions. A retry must re-evaluate current state.
- **No state conflation:** business status, processing state, verdict, delivery status, inbox read state, entitlement and account/membership status are independent.
- **Preserve history:** published revisions, financial snapshots, runs, attempts, scores, issued certificates, tickets/comments and audit history must follow owner retention policy; terminal status is not permission to delete.
- **Explicit reversals:** archive, suspend, cancel, revoke, withdraw, reopen, refund, restore and replay are distinct owner-defined transitions with actor, reason, guard and side effects.
- **Server time:** use server-authoritative absolute timestamps; browser timers do not define deadlines. FSM-D19: store UTC; schedule by College IANA timezone (default Asia/Kolkata); inclusive boundaries are owner rules (e.g. CON-D05 start inclusive/end exclusive).
- **Separate audit and notification effects:** do not infer audit or notification from every state transition.
- **Recovery is not success:** queue/Judge0/provider/renderer/network failures cannot be turned into a successful business outcome or false academic verdict.
- **Current scope controls access:** a historical actor or prior membership does not grant current access to state history or derived views.

### 11.4 Target schema/state gaps

Existing owner reviews already identify these source-schema gaps: no UserMembership or Invitation; User EntityStatus lacks INVITED; Department/Section status absent; SubscriptionStatus lacks PENDING; Plan version/Quote/PaymentRefund/WebhookEvent/seat ledger incomplete; ProblemVersion/TestCase snapshots absent; SubmissionRun/JudgeRun/ProcessingStatus incomplete; Lab revision/score history absent; Assessment revision/attempt/score/integrity entities absent; ContestParticipant has no status/payment; Certificate lifecycle fields absent; Ticket state/assignment history/SLA absent; Roadmap entities absent. Outbox (FSM-D14) and append-only state history (FSM-D20) are adopted but have no physical model yet.

The adopted decisions add these as target requirements (see [TARGET-SCHEMA-BLUEPRINT](../CROSS-MODULE-REVIEW/TARGET-SCHEMA-BLUEPRINT.md)). State history is kept in tables owned by each entity's module, created in that module's milestone, not in one shared table (OWN-18.2); no migration is authorized by inference.

### 11.5 FSM decision register — narrowed vs still open

| Decision | Adopted rule (Baseline 2026-11-11 / addendum 2026-11-16) | Still open |
|---|---|---|
| FSM-D01 state names | Adopted (§8): domain enums canonical; legacy aliases only via versioned migration | Enum changes recorded in SCHEMA-MIGRATION-REGISTER; DDL pending |
| FSM-D02 transition authority | Adopted (§8) | Per-transition role/action/scope rows in the central state-transition catalogue (OWN-11.4; approved 28 Nov 2026, OWN-17.11; see CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md) |
| FSM-D03 College lifecycle | Adopted (§8): SUSPENDED reversible, DEACTIVATED until SUPER_ADMIN reactivates, ARCHIVED read-only/restorable | Physical schema |
| FSM-D04/D05 Contest | Adopted: CON-D04 statuses, OWN-10.1 finalisation, OWN-10.4 registration window | Contest participant states — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| FSM-D06 submission | Adopted; OWN-8.2 deadlines, OWN-8.3 recovery | — (stale representation settled: OWN-12.12: a calculated display indicator from timestamps, not a stored status value) |
| FSM-D07 path/room | Adopted via ANA-D04–D06/D23 | Roadmap transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| FSM-D08 User/invitation/membership | Adopted: OWN-2.1 invitation, OWN-7.4 membership statuses, OWN-7.10 reactivation/transfer/restore | — (settled: OWN-12.4: accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (a later email change uses the 24-hour link of OWN-7.13); OWN-12.5: FINANCE_TEAM has no Student-level membership management (Student memberships: HOD in Department, Manager in assigned Sections without reactivation, SUPER_ADMIN platform-wide)) |
| FSM-D09 financial | Adopted; OWN-2.2 DEMO/TRIAL entitlements; OWN-13.2 end without conversion (30-day read-only, then SUSPENDED); OWN-15.1: both phases live on the Subscription, College status unchanged, extension moves the end date | Exact entitlement transition rows in the central catalogue (amended by OWN-13.2, 2026-11-23) (amended by OWN-15.1, 2026-11-23) |
| FSM-D10 content | Adopted; OWN-2.5 draft test cases | — |
| FSM-D11 Assessment/problem | Adopted | — |
| FSM-D12 Certificate | Adopted as superseded by OWN-3.2 (PENDING/ISSUED/REVOKED/EXPIRED/FAILED) | Certificate template transitions — defined in the central catalogue (OWN-11.4, approved 28 Nov 2026) |
| FSM-D13 launch | Adopted: no launch phase | — |
| FSM-D14 outbox | Adopted: PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER; PostgreSQL storage (OWN-1.4) | Physical schema |
| FSM-D15/D16 transaction/concurrency | Adopted | — |
| FSM-D17 events | Adopted; audit failure per OWN-3.1 | Event list per transition in the central catalogue and the central audit event manifest (OWN-11.3) |
| FSM-D18 cascade | Adopted | — |
| FSM-D19 time | Adopted (UTC; College IANA timezone, default Asia/Kolkata) | — |
| FSM-D20 history | Adopted: append-only state history | — (settled: OWN-18.2: per-owner history tables); field-level design per module |
| FSM-D21 frontend | Adopted; REST polling only (OWN-1.8) | — |
| FSM-D22 ownership | Adopted | — |
| FSM-D23 schema | Adopted: one canonical status; isActive removed | Exact DDL, backfill and compatibility |
| FSM-D24 inventory | Adopted; OWN-11.4 adds a central catalogue for Group, GroupManager, contest participant, roadmap, certificate template and notification delivery | Catalogue **approved 28 Nov 2026 ([STATE-TRANSITION-CATALOGUE.md](../CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md)) (OWN-17.11)**; its 17 questions were answered by the owner |
| FSM-D25 legacy mapping | Adopted: unknown values quarantined/read-only; not applicable in v1 (clean start, OWN-13.18) | — (no legacy data migration in v1) (amended by OWN-13.18, 2026-11-23) |
| FSM-D26 bulk import job | Adopted (OWN-14.1) | Final state names set in the central catalogue (OWN-11.4, approved 28 Nov 2026) and OpenAPI (OWN-5.2) (added by OWN-14.1, 2026-11-23) |
| FSM-D27 MFA recovery/reset | Adopted (OWN-15.4) | Final state names set in the central catalogue (OWN-11.4, approved 28 Nov 2026); recovery path when no other active SUPER_ADMIN exists: break-glass procedure (OWN-16.1, 2026-11-28) (added by OWN-15.4, 2026-11-23) |

The owner-module decision remains authoritative for business behavior. Transitions the central catalogue cannot source from an adopted decision stay **OPEN** (OWN-11.4).

### 11.6 Readiness boundary

Module 17 now has an explicit ownership baseline, adopted FSM-D01–D25 and the OWN lifecycle decisions. It remains **not implementation-ready** until the central state-transition catalogue (OWN-11.4; approved 28 Nov 2026, OWN-17.11; see CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md), and schema, implementation and QA evidence exist. No global transition engine implementation is implied.
