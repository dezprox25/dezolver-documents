# DEZOLVER — Module 17: Functional State Machines

**Document ID:** STATE-MACHINES-FS-001  
**Version:** 0.2 — archived source crosswalk and target-owned lifecycle reconciliation  
**Status:** Source-first lifecycle draft — 12 legacy machines cross-checked; target-owned machines and adopted module baselines reconciled; remaining transition/schema decisions open  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Source reconstruction:** [Earlier Module 17 forensic specification](../../functional-spec-from-old%20code/module-17-state-machines/SPECIFICATION.md)

> **Evidence caveat:** The archived implementation was rechecked against the archived backend repository dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4. Directly inspected findings are marked LEGACY-SOURCE-VERIFIED; items retained only from the previous forensic report are LEGACY-SPEC-REPORTED. Current target requirements are taken from supplied schema, RBAC, Business Flow v2 and owner Modules 1–16. Adopted decisions in Modules 3/5/6/7/9 are target baselines, but schema and code implementation remain pending. Legacy status names are not target states by default.

## 1. Purpose and mission

Module 17 defines the lifecycle/state-transition contract for entities that progress through discrete states across DEZOLVER. It is the cross-module reference for valid transitions, transition authorization, side effects, state-derived UI behavior, asynchronous transition triggers, and terminal/reversal behavior.

Prior forensic reconstruction reports **12 historical state machines**. Cross-module reconciliation adds **three target-owned lifecycle domains**, for 15 Module 17 function areas:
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
| [Prior Module 17 forensic specification](../../functional-spec-from-old%20code/module-17-state-machines/SPECIFICATION.md) | Initial inventory of 12 historical machines, transitions and reported defects | Secondary forensic artifact; cross-checked only where archived files were fetched |
| [Archived backend snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | Tenant lifecycle, event watcher/registration consumer, submission, billing, content, credentials, launch and outbox source | Historical implementation; not a target state contract |
| [Schema reconstruction](../../docs/source-text/scheema.md) | Target conceptual entities, fields and enums | Missing status fields/entities are documented as gaps, not inferred |
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | High-level onboarding, learning, coding and contest lifecycle flow | Does not define full transition matrices |
| [RBAC](../../docs/source-text/RBAC.md) | Roles, scope, ownership and server-side authorization | CRUD permission does not automatically authorize every lifecycle transition |
| [Module 1 — Authentication & User Lifecycle](../1.%20Authentication%20&%20User%20Lifecycle/README.md) | Adopted user/membership status baseline and session invalidation | Engineering schema delta remains pending |
| [Module 2 — Organization Management](../2.%20College%20-%20Department%20-%20Section%20Management/README.md) | College EntityStatus; College lifecycle transition graph remains open | College is not legacy Tenant |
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
| 1 | Tenant lifecycle | pending, trial, active, suspended, expired, cancelled, purged | Target entity is College with EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED. Tenant states are not College states. Module 2 transition graph remains open. |
| 2 | Event/contest lifecycle | draft, published, registration_open, registration_closed, live, grading, completed, cancelled | Target is ContestStatus UPCOMING/LIVE/ENDED plus separate isActive. Module 11 CON-D04/D05/D20 remain open. |
| 3 | Participant registration | registered, waitlisted, pending_payment, cancelled, refunded | Target ContestParticipant has no status/payment field in supplied schema. Registration, capacity, withdrawal and payment semantics remain CON-D07/D10/D26. |
| 4 | Submission/evaluation | pending, accepted, partial, wrong_answer, TLE, MLE, runtime_error, compilation_error, system_error | Target adopts separate submission processing state and JudgeVerdict. Module 6/7 baselines supersede legacy values. |
| 5 | Learning path/room progress | not_started, in_progress, skipped, completed; path aggregate | Target schema supplied for this review has no Roadmap/Path/PathProgress/RoomProgress entities. Legacy progress is not a target model. |
| 6 | User/invitation | user pending/active/suspended/deleted; invitation pending/accepted/expired/revoked | Module 1 target User statuses are INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; schema EntityStatus omits INVITED and has no Invitation entity. |
| 7 | Subscription/invoice/payment | legacy subscription trial/active/past_due/cancelled/unpaid; invoice draft/open/paid/void/uncollectible; provider payment states | Module 3 adopted target baseline includes PENDING and GRACE_PERIOD; old status vocabulary is not target. Schema additions are required. |
| 8 | Room content approval | draft, in_review, approved, published, archived | Legacy Room workflow is not in supplied target schema. Target Problem uses DRAFT/PUBLISHED/ARCHIVED and immutable ProblemVersion (Module 5). |
| 9 | Assessment/problem | legacy assessment draft/published/active/archived; problem draft/published/archived | Modules 5 and 9 adopted DRAFT/PUBLISHED/ARCHIVED with immutable content/revision snapshots; active for Assessment is schedule/eligibility-derived. |
| 10 | Certificate | issued, revoked | Target Certificate/CertificateTemplate schema has no status/revocation fields. Module 12 lifecycle decisions remain open. |
| 11 | Platform launch phase | A → B → C; date confirmation code; no rollback observed | Legacy operational feature-flag behavior only; no target schema state machine or rollback policy confirmed. |
| 12 | Outbox dispatch | pending/dispatched/failed/dead_letter labels | Legacy state is derived from timestamps/retry count and a separate failed table; no target outbox state enum is supplied. Module 18 owns retry/replay/retention contract. |

### 4.2 Additional target-owned lifecycle domains identified during cross-module review

| # | Target machine | Target-source evidence | Current decision/implementation position |
|---:|---|---|---|
| 13 | AssessmentAttempt / AssessmentRevision | Module 9 adopted ASMT-D11–D24 and D33–D35: immutable published revisions, explicit start, resume, attempt finalization/recovery and result release | Not in prior 12-machine legacy inventory. Add explicit Module 17 coverage; exact persisted state enum/schema migration remains engineering work. |
| 14 | SupportTicket | Target schema defines TicketStatus SUBMITTED/RESOLVED/ESCALATED/MORE_INFO_REQUESTED/CLOSED/REOPENED | Module 14 TICKET-D01–D23 leave transition graph, actor rights, timestamps, reopening and escalation open. Enum is not a transition matrix. |
| 15 | Plan / PricingQuote / PaymentRefund | Module 3 adopted Plan version/publish/activate/deactivate, quote DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN and separate full/partial refund records | These commercial control-plane machines were not separately represented in the prior 12 functions. Target schema additions and exact refund states remain pending. |

**Inventory boundary:** The 12 legacy domains remain for traceability. Three additional functions are included because target Modules 3, 9 and 14 define lifecycle-bearing concepts not represented in the initial legacy inventory. This does not approve missing schema fields or transitions left open by an owning module.

## 5. Control topologies

| Topology | Example from prior report | Required functional controls |
|---|---|---|
| Synchronous request-driven | Tenant transitions, room approval, launch phase | Auth, permission, guard, atomic state mutation, response |
| Scheduled/wall-clock | Event watcher, dunning, final grading | Idempotency, clock/time-zone semantics, concurrency lock, missed-run behavior |
| Asynchronous/event-driven | Judge0, path aggregation, cancellation/refund, certificates | Event contract, retry, dedupe, ordering, terminal failure, observability |

The inventory now contains 15 Module 17 functions: the original 12 historical domains and three added target-owned domains (AssessmentAttempt, SupportTicket, Plan/PricingQuote/PaymentRefund).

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
| 2 — College / Department / Section | College has EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED. College status meaning, transition matrix and downstream impact remain open. | College lifecycle is not legacy Tenant lifecycle. College and Subscription status are independent per SUB-D15. |
| 3 — Subscription & Seat Management | Adopted Plan version/publish/activate/deactivate; PricingQuote DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN; Subscription PENDING/ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED; invoice OPEN/PAID/VOID/UNCOLLECTIBLE; trusted payment confirmation; separate full/partial PaymentRefund records. | Module 17 documents transition ownership but cannot override SUB-D01–D40. Target schema lacks PENDING and multiple quote/refund/version fields; implementation pending. |
| 4 — Course & Enrollment | CourseEnrollment has enrolledAt/completedAt; HOD-verified Course completion is owned by Module 4. | Do not infer Course completion from an individual submission, lab or assessment. |
| 5 — Problem Management | PROB-D02: Problem DRAFT/PUBLISHED/ARCHIVED; HOD/SUPER_ADMIN publish/unpublish/archive/restore; immutable ProblemVersion; no hard-delete endpoint. | Problem publication is versioned; Manager may author drafts but not publish/archive/restore/delete. |
| 6 — Code Submission & Judge0 | SUBMIT-D05: atomic parent + run 1 + attempt + outbox; initially QUEUED with null verdict. ProcessingStatus is distinct from JudgeVerdict. Cancellation is privileged/pre-handoff only; rejudge creates new run and preserves history without new Student attempt. | This adopted target baseline supersedes legacy pending/verdict-overwrite behavior. |
| 7 — Test Case Evaluation | EVAL-D04: no PARTIAL JudgeVerdict in v1; numeric score carries partial credit. EVAL-D14: infrastructure/unknown/incomplete outcomes are recoverable FAILED with null verdict/score. EVAL-D22: SubmissionGraded after aggregate commit. | Evaluation processing status is not a Student verdict. Preserve infrastructure failure and result finality. |
| 9 — Assessments | ASMT-D09/D10: DRAFT/PUBLISHED/ARCHIVED; archive is soft retirement and restore returns DRAFT. ASMT-D11–D24 define immutable revision, explicit start, deadline, FINALIZING/RECOVERY_REQUIRED and result release. | Add AssessmentAttempt machine; do not make PUBLISHED equivalent to currently active or expired. |
| 11 — Contests | ContestStatus UPCOMING/LIVE/ENDED plus separate isActive. Schedule, registration, status/isActive precedence, cancellation, ranking and paid entry remain CON-D04/05/07/10/17–20/26–28. | Never import legacy Event draft/registration_open/grading/cancelled as target ContestStatus values. |
| 12 — Certificates | Target Certificate/CertificateTemplate schema lacks status/revocation/template-active fields; CERT-D01–D28 remain open. | Issuance/revocation states are not adopted from legacy Credentials implementation; eligibility stays Module 12-owned. |
| 13 — Notifications | Notification has isRead; delivery/channel/recipient/outbox decisions belong to Module 13. | isRead is a target read flag; do not invent delivery-state enum from legacy transient alerts. |
| 14 — Support Tickets | TicketStatus enum exists; full lifecycle and actor/transition rights remain TICKET-D01–D23. | Add Ticket state machine but keep transitions open until Module 14 decisions resolve them. |
| 15 — Audit Logging | Audit event structure, access and retention follow AUD-D01–D20. | Sensitive lifecycle transitions require the Module 15 audit contract; do not invent action names or payload fields. |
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
| ContestParticipant | joinedAt; no status/payment field | CON-D07/D10/D26 remain open; registration/payment states need an approved target model. |
| AssessmentAttempt | Not present in original supplied schema | Module 9 adopted explicit attempt/session and result states; add model/state contract before implementation. |
| SupportTicket | TicketStatus enum is defined | Enum has no allowed-transition graph; Module 14 decisions remain open. |
| Certificate / CertificateTemplate | No status, revocation, active or template lifecycle field | CERT-D18/D27 and related decisions must be resolved before stateful issue/revoke/publish behavior. |
| Roadmap / PathProgress / RoomProgress | Not present in supplied target schema | ANA-D23 and FSM-D23 remain linked schema gaps; legacy path states are not target values. |
| Outbox | Not listed as a target entity/state enum in supplied schema document | Module 18 must own target persistence, retry, dead-letter, replay and retention semantics. |

**Precedence rule:** (1) adopted decisions from the owning target module, (2) supplied target schema/RBAC/Business Flow evidence, (3) Module 17 decisions where the owner has not decided, (4) archived source only as historical behavior. A legacy transition never overrides an adopted target decision. An adopted baseline does not imply the schema or code is already implemented.

## 7. Critical legacy defects reported

| ID | Finding / observation | Evidence status | Target treatment |
|---|---|---|---|
| FSM-DEF-01 | Event registration lockout defect | LEGACY-SPEC-REPORTED; registration endpoint/guard not independently fetched in this pass | Do not import old registration guard; target registration rules remain CON-D07/D10. |
| FSM-DEF-02 | Skip-to-completion fraud: aggregator counts skipped as completed and can emit PathCompleted | LEGACY-SOURCE-VERIFIED in archived ProgressAggregatorConsumer | Critical historical defect; target path/certificate semantics remain ANA-D04/D05/D23 and CERT-D01. |
| FSM-DEF-03 | Cancelled legacy Tenant has only purged as an allowed next state; no restore/re-activate path | LEGACY-SOURCE-VERIFIED in archived TenantLifecycleService | Tenant is not target College. College reversibility remains Module 2/FSM-D03. |
| FSM-DEF-04 | Archived webhook service handles payment events, but complete provider subscription-update lifecycle was not established by the inspected webhook file | LEGACY-SOURCE-VERIFIED, scoped to fetched webhook service | Module 3 adopted webhook/payment authority; subscription reconciliation implementation remains pending. |
| FSM-DEF-05 | Archived launch service advances B/C feature flags with date confirmation; no rollback operation found | LEGACY-SOURCE-VERIFIED in archived LaunchService | Operational feature flags are not a target business entity; rollback authority remains FSM-D13. |
| FSM-DEF-06 | Archived outbox uses retry_count/failed_at and separate outbox_failed table; replay re-inserts event and archive job deletes dispatched rows after 30 days | LEGACY-SOURCE-VERIFIED in dispatcher/DLQ service | Mechanics are not approved target defaults; Module 18/FSM-D14/D20 own target contract. |

## 8. Decision log

| ID | Decision | Considerations | Status |
|---|---|---|---|
| FSM-D01 | Canonical state catalog and naming | Legacy vs target states, enum ownership, migration | Open |
| FSM-D02 | Transition authority and role matrix | Actor, permission, tenant/ownership scope | Open |
| FSM-D03 | Tenant suspend/expire/cancel/purge semantics | Reversibility, data retention, downstream access | Open |
| FSM-D04 | Event schedule transitions | Time zone, registration windows, cron delays, manual overrides | Open |
| FSM-D05 | Event registration lockout and payment transitions | Eligibility, waitlist, cancellation/refund, retry | Open |
| FSM-D06 | Submission verdict terminality and rejudge | Pending → verdict, system_error retry, rejudge policy | Open |
| FSM-D07 | Room/path skip and completion semantics | Required/optional rooms, certificate gate, path completion | Open |
| FSM-D08 | User and invitation transition rules | Invite expiry, suspension, deletion, reinvite | Open |
| FSM-D09 | Subscription/invoice/payment transition contract | Provider authority, webhook order, dunning, refund | Open |
| FSM-D10 | Content approval transition matrix | Reviewer permissions, revision, publish/archive rules | Open |
| FSM-D11 | Assessment/problem publish and archive rules | Active attempts, edit freeze, withdrawal | Open |
| FSM-D12 | Certificate issue/revoke/reissue policy | Eligibility, revocation reasons, reissue, verification | Open |
| FSM-D13 | Platform launch phase reversal/rollback | Date-code control, operator access, emergency rollback | Open |
| FSM-D14 | Outbox event state/retry/dead-letter contract | Retry limit, replay, idempotency, operator recovery | Open |
| FSM-D15 | Transition transaction and side-effect atomicity | DB transaction vs outbox/saga | Open |
| FSM-D16 | Concurrency and optimistic locking | Concurrent admin actions, watcher vs manual transition | Open |
| FSM-D17 | Transition audit/event catalogue | Audit, notification, emitted events per state change | Open |
| FSM-D18 | State invalidation/cascade rules | Parent changes, dependent records, caches | Open |
| FSM-D19 | Time source and scheduled transition semantics | UTC, tenant timezone, daylight saving, late cron | Open |
| FSM-D20 | State history and correction policy | Current-state-only vs transition history, backfill | Open |
| FSM-D21 | Frontend state reflection and stale-state behavior | Refresh, optimistic UI, conflict response | Open |
| FSM-D22 | Cross-module canonical transition ownership | Modules 1–16 and Module 18 responsibility boundaries | Open |
| FSM-D23 | Target status-field/enum reconciliation | User INVITED vs EntityStatus; Subscription PENDING; ProcessingStatus vs JudgeVerdict; missing refund/attempt/progress/room/outbox state entities | Open |
| FSM-D24 | Completeness of target-owned state-machine inventory | AssessmentAttempt, SupportTicket, Plan/Quote/Refund and additional target lifecycle concepts | Open |
| FSM-D25 | Legacy-to-target state migration/compatibility policy | Whether historical status values require mapping, backfill, quarantine or read-only retention; no automatic aliasing | Open |

## 9. Review status and readiness

- [x] Prior Module 17 forensic report reviewed.
- [x] Schema, Business Flow v2, RBAC, and Functional Specification Standard reviewed.
- [x] Twelve historical machines catalogued; three additional target-owned domains identified.
- [x] Legacy defects and decision dependencies identified.
- [x] Scoped archived backend source revalidation completed for tenant, event watcher, registration consumer, submission, billing, content, credential, launch and outbox paths; uninspected findings remain LEGACY-SPEC-REPORTED.
- [ ] State/transition matrix approved by module owners.
- [ ] Transition authority, concurrency, retry, reversal, and event side effects approved.
- [ ] Product, security, architecture, and QA sign-off complete.

**Implementation readiness:** Not ready until FSM-D01–D25 and linked module decisions are resolved.

## 10. Review workflow
1. Each owning module reviews its state and transitions.
2. Architecture defines shared transition/event/outbox invariants.
3. Product/security approves role, scope, reversibility, and sensitive transitions.
4. Module 18 resolves retries, ordering, concurrency, and partial-failure semantics.
5. QA updates decision-dependent tests.
6. Approved decisions become target requirements; legacy behavior remains separately labeled.


## 11. Cross-module reconciliation — state ownership, target baselines and open transitions

**Purpose:** Establish Module 17 as the shared transition-governance reference while preserving each domain owner's authority. This section narrows FSM-D01–D25 using adopted owner-module contracts; it does not approve remaining decisions or authorize schema changes.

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
| User/membership | M1 AUTH-D01–D25; M2 ORG-D31–D39 | User INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; only ACTIVE authenticates; membership status separate; membership-scoped role/session | Invitation and membership lifecycle, exact schema/migration |
| Organization | M2 ORG decisions | College/Department/Section statuses separate; parent inactivity gates access but does not rewrite child status; parent moves controlled | College reversibility, access effects, restore/delete and full graph |
| Subscription/billing | M3 SUB-D01–D40 | PENDING/ACTIVE/GRACE_PERIOD/SUSPENDED/CANCELLED; provider-authoritative settlement; refunds separate immutable records | Transition/timing matrix and schema details |
| Problem/content | M5 PROB-D01–D25 | DRAFT/PUBLISHED/ARCHIVED; published ProblemVersion/TestCase snapshots immutable; no hard delete | Guards, references, concurrency/history |
| Submission/evaluation | M6 Option B; M7 EVAL-D01–D27 | Submission/SubmissionRun/JudgeRun distinct; ProcessingStatus separate from JudgeVerdict; no PARTIAL verdict v1; infrastructure failure is not Wrong Answer; rejudge preserves run history | Exact persisted states/schema and event/recovery contracts |
| Course/enrollment | M4 COURSE-D01–D40 | Eligible enrollment sync idempotent; Course completion HOD-verified; withdrawal reasoned/history-preserving | Transition history, event and concurrency details |
| Labs | M8 LAB-D01–D38 | Revision-pinned assignments; individual attempts/results; M7 final evaluation feeds score; best/latest distinct; LAB-D35 only for required privileged Lab audit actions | Full Lab lifecycle, schema and event catalogue |
| Assessments | M9 ASMT-D01–D36 | Immutable revisions; explicit Start creates attempt; one active attempt; server deadline; FINALIZING/RECOVERY_REQUIRED; results gated by release policy | Persisted status/history schema and concurrency |
| Groups | M10 GRP-D01–D17 open | Group membership does not create shared Lab/Assessment results | Group lifecycle, member exit/history and association behavior |
| Contests | M11 CON-D01–D28 open | UPCOMING/LIVE/ENDED plus isActive; Participant has joinedAt; GroupContest is not participant/team; M6 owns submission context | State/isActive precedence, schedule, registration, team, scoring, cancellation, tie/payment |
| Certificates | M12 CERT-D01–D28 open | No target certificate/template status/revocation/expiry fields; Course/Contest relationships do not establish eligibility | Issue/revoke/reissue/template graph and schema |
| Notifications | M13 NOTIF-D01–D28 open | isRead is inbox state, not delivery state | Trigger/delivery/read/dismiss/history model |
| Tickets | M14 TICKET-D01–D23 open | TicketStatus enum does not define transitions | Actor rights, graph, comment visibility, SLA, assignment/history |
| Audit | M15 AUD-D01–D06 adopted; D07–D20 open | Canonical attribution, target visibility and metadata policy apply; audit durability is separate | Durability, dedupe, integrity, retention, export, context/access |
| Analytics | M16 ANA-D01–D23 open | Analytics consumes finalized owner states/results; it is not a state authority; roadmap progress absent | Roadmap model, metrics, rating, aggregation/freshness |
| Recovery | M18 ERR-D01–D32 open | Recovery preserves owner state and cannot turn incomplete processing into final business outcomes | Retry/DLQ/replay/ordering/transaction/health/retention |

### 11.3 Cross-cutting transition invariants

- **Authorization first:** resolve global User, valid session, active membership/workspace and active organization ancestors before action/resource checks. Never accept client-supplied status or organization scope as authority.
- **Owner-defined guards:** current state/version, time boundary, audience/eligibility, parent status and resource relationship are validated by the domain owner.
- **Commit before success:** return success only after the owner's state is durably committed. The proposed shared outbox is not yet approved; atomicity and fail-open/fail-closed remain open.
- **At-least-once delivery:** asynchronous deliveries may repeat; consumers must deduplicate using the event identity and owner state guard approved by architecture. The shared event envelope and acknowledgment contract remain open.
- **No stale overwrite:** use concurrency/version protection for competing admin, scheduler and worker transitions. A retry must re-evaluate current state.
- **No state conflation:** business status, processing state, verdict, delivery status, inbox read state, entitlement and account/membership status are independent.
- **Preserve history:** published revisions, financial snapshots, runs, attempts, scores, issued certificates, tickets/comments and audit history must follow owner retention policy; terminal status is not permission to delete.
- **Explicit reversals:** archive, suspend, cancel, revoke, withdraw, reopen, refund, restore and replay are distinct owner-defined transitions with actor, reason, guard and side effects.
- **Server time:** use server-authoritative absolute timestamps; browser timers do not define deadlines. Exact timezone and inclusive boundaries remain owner decisions.
- **Separate audit and notification effects:** do not infer audit or notification from every state transition.
- **Recovery is not success:** queue/Judge0/provider/renderer/network failures cannot be turned into a successful business outcome or false academic verdict.
- **Current scope controls access:** a historical actor or prior membership does not grant current access to state history or derived views.

### 11.4 Target schema/state gaps

Existing owner reviews already identify these source-schema gaps: no UserMembership or Invitation; User EntityStatus lacks INVITED; Department/Section status absent; SubscriptionStatus lacks PENDING; Plan version/Quote/PaymentRefund/WebhookEvent/seat ledger incomplete; ProblemVersion/TestCase snapshots absent; SubmissionRun/JudgeRun/ProcessingStatus incomplete; Lab revision/score history absent; Assessment revision/attempt/score/integrity entities absent; ContestParticipant has no status/payment; Certificate lifecycle fields absent; Ticket state/assignment history/SLA absent; Roadmap/PathProgress/RoomProgress absent; shared OutboxEvent/ConsumedEvent/DLQ/transition-history model not approved.

These do not authorize a generic StateHistory table, new audit/result/status column or a migration by inference. Entity choices and history persistence require owner approval.

### 11.5 FSM decision register — narrowed vs still open

| Decision | Existing owner/source contract now available | Still requires explicit decision |
|---|---|---|
| FSM-D01 state names | Adopted owner enums/statuses supersede legacy strings for M1–M9 | Canonical inventory, naming and migration compatibility |
| FSM-D02 transition authority | Identity/membership and RBAC resolution contract consolidated | Full per-transition role/action/scope matrix |
| FSM-D03 College lifecycle | College is not legacy Tenant; status separate from Subscription | Reversibility, access and retention graph |
| FSM-D04/D05 Contest | Target enum and participant source shape known | Schedule, registration, payment and participant lifecycle |
| FSM-D06 submission | M6/M7 parent/run/verdict and rejudge baseline adopted | Remaining persisted states and recovery integration |
| FSM-D07 path/room | No target roadmap model; M12 owns certificate eligibility | Whether roadmap is target v1 and its academic completion model |
| FSM-D08 User/invitation | M1 User status and separate membership/session direction adopted | Invitation/membership lifecycle and schema |
| FSM-D09 financial | M3 target state direction adopted | Exact transition and reconciliation matrix |
| FSM-D10 content | M5 Problem/version baseline adopted | Full guards and downstream version dependencies |
| FSM-D11 Assessment/problem | M5/M9 lifecycle/revision direction adopted | Schedule, active attempt, edit freeze/archive interactions |
| FSM-D12 Certificate | M12 target gaps/ownership mapped | Eligibility, issue/revoke/reissue/template transitions |
| FSM-D13 launch | Legacy launch service is not target state evidence | Whether target launch phase exists; rollback/separation of duties |
| FSM-D14 outbox | Shared event dependency and outbox proposal documented | Approve storage, retry, DLQ, replay and retention |
| FSM-D15/D16 transaction/concurrency | Owner transaction/version guards and idempotent effects identified | Atomicity/saga, locking/version and compensation strategy |
| FSM-D17 events | M15 AUD-D01–D06 and M13/M18 boundaries known | Exact transition event catalogue, audit/notification classification and envelope |
| FSM-D18 cascade | Parent/child, membership, version and entitlement dependencies inventoried | Complete cascade/revoke/transfer matrix by owner |
| FSM-D19 time | UTC/server-authoritative time is cross-platform baseline | Per-domain timezone, inclusivity, grace and late scheduler rules |
| FSM-D20 history | Owners require preservation of financial, academic, audit and ticket records | Shared vs owner-specific history, corrections, retention and backfill |
| FSM-D21 frontend | UI reflects persisted owner state and safe conflict/stale result | Global refresh/optimistic/reconciliation behavior |
| FSM-D22 ownership | Domain owner vs M17 vs M18 vs M13/M15 responsibilities documented | Final event/transaction contract and unresolved module conflicts |
| FSM-D23 schema | Required target gaps inventoried in schema blueprint/register | Exact DDL, backfill and compatibility |
| FSM-D24 inventory | 15 lifecycle areas include AssessmentAttempt, SupportTicket and Plan/Quote/Refund | Additional state machines needed for first release |
| FSM-D25 legacy mapping | Legacy states are not target aliases | Entity-by-entity map/quarantine/read-only retention |

Understanding a cross-reference does not close the corresponding FSM decision. The owner-module decision remains authoritative for business behavior.

### 11.6 Readiness boundary

Module 17 now has an explicit ownership baseline and consolidated schema-gap view. It remains **not implementation-ready** until owner transition graphs, permissions, history, event/outbox, transaction/concurrency, time/reversal and legacy-migration decisions are approved and traced to QA. No shared state-history table or global transition engine implementation is implied.

## Business rules and validations

The invariants in §6 and §11.3 form the shared transition guard baseline:
- Resolve authentication, active membership/workspace and active organization ancestors before action/resource checks.
- The domain owner validates current state/version, permission, scope, timing, eligibility and parent relationships.
- Do not conflate business status, processing state, verdict, notification delivery, inbox read state, entitlement, or user/membership status.
- Preserve history; archive, suspend, cancel, revoke, withdraw, restore, refund and replay are distinct owner-defined transitions.
- Use server-authoritative time and concurrency/version protection; exact domain guards remain with owner modules.

This summarizes existing owner rules; it does not adopt FSM-D01–D25 or create a global transition engine.

## Notifications, audit, and integrations

- **Module 13:** owns notification recipient/channel/delivery behavior; Module 17 records transition/event boundaries only where the domain owner adopts them.
- **Module 15:** owns canonical audit governance. Sensitive transitions must comply with AUD-D01–D06; exact transition catalogue and audit-of-audit remain open.
- **Module 18:** owns shared retry, ordering, concurrency, outbox/DLQ/replay and partial-failure mechanics; domain owners remain authoritative for business state.
- **Modules 1–16:** retain ownership of their respective user, organization, academic, financial, submission, evaluation, Contest, Certificate, Group, notification, ticket, analytics and audit states.

## Edge cases and failure handling

The transition catalogue and QA should cover:
- duplicate, delayed, out-of-order or stale events; repeated commands and uncertain acknowledgements;
- concurrent user, parent/child, membership, billing, submission or scheduler transitions;
- parent College/Department/Section/Group status changes while child work is active;
- deleted, archived, moved or unresolvable targets and historical resources;
- provider/queue/worker/DB failure during a multi-step transition;
- replay, compensation, restore and revocation after partial completion.

Expected outcomes follow the owning module's adopted policy. Open FSM/ERR/AUD/owner decisions remain Open.

## Acceptance criteria and QA coverage

Module 17 has **15 functions (FSM-F001–FSM-F015)** in [FUNCTION-SPECIFICATIONS.md](./FUNCTION-SPECIFICATIONS.md) and **130 QA cases** in [QA-TEST-CASES.md](./QA-TEST-CASES.md). Acceptance requires owner state guards, preserved history, idempotent stale/duplicate event handling under an approved contract, and recovery failure not to fabricate a successful business state. The open transition graphs and shared event contract still block implementation readiness.
