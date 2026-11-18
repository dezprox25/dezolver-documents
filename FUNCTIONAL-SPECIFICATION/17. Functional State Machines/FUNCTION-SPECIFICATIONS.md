# Module 17 — Functional State Machines: Function-Level Specifications

**Document ID:** STATE-MACHINES-FUNCTIONS-001 | **Version:** 0.3 | **Status:** Draft; FSM-D01–D25 adopted (2026-11-11) and OWN lifecycle decisions applied (2026-11-16); central state-transition catalogue (OWN-11.4) not yet drafted  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> The first 12 functions preserve the historical machine inventory. Target state values and owner-module baselines are separately identified. Adopted decisions in Modules 3/5/6/7/9 are authoritative for those domains; Module 17 must not revive conflicting legacy behavior. Missing target schema/transition details remain decisions.

## Adopted lifecycle decisions applied (2026-11-16)

The [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over the function blocks below (OWN-1.12). Where a block still says a transition is "open" for a point listed here, the adopted rule applies.

| Function | Adopted lifecycle rule |
|---|---|
| FSM-F001 | FSM-D03: College SUSPENDED reversible; DEACTIVATED blocked until SUPER_ADMIN reactivates; ARCHIVED read-only/restorable; child states unchanged |
| FSM-F002 | CON-D04 ContestStatus DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, isActive removed; FSM-D04 scheduler UPCOMING→LIVE at startsAt, LIVE→ENDED at endsAt; CON-D20 cancel before/during LIVE with reason, no reopen; OWN-10.1 resultsFinalisedAt set automatically once every eligible in-window run has finished, or by the HOD 24 hours after close excluding stuck runs (audited, listed); no duplicate finalisation |
| FSM-F003 | CON-D07 self-registration only; CON-D10 no capacity, unregister only before start, participation immutable after start; CON-D26 free-only; OWN-10.4 registration opens at publish and stays open until the contest ends, late registrants get only the remaining time. Participant state set: OPEN until the central catalogue |
| FSM-F004 | FSM-D06; OWN-8.2 120 s per test case from processing start in Judge0 plus a 15-minute hard cap from dispatch, queue waiting never counts; OWN-8.3 one automatic recovery run, then resubmission without consuming an attempt; stale indicator (> 5 minutes unresolved, OWN-9.6) is OWN-12.12: a calculated display indicator from timestamps, not a stored status value |
| FSM-F005 | FSM-D07/ANA-D04–D06/D23: Roadmap step states NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED; SKIPPED never counts; no auto-certificate |
| FSM-F006 | OWN-2.1 invitation (INVITED → single-use 7-day link → password set → ACTIVE); OWN-7.4 UserMembership PENDING/ACTIVE/SUSPENDED/ENDED (PENDING no seat; ACTIVE Student one seat; SUSPENDED keeps the seat, blocks that membership; ENDED terminal, releases the seat once); OWN-7.2 seat reservation at invitation; OWN-7.10 HOD reactivates SUSPENDED Student memberships and moves Students between Sections in their Department, SUPER_ADMIN anywhere, MANAGER cannot reactivate, ENDED cannot be reactivated, ARCHIVED User restored only by SUPER_ADMIN and restore does not reactivate SUSPENDED/ENDED memberships; all audited with reason; sessions revoked. OWN-12.4: accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (a later email change uses the 24-hour link of OWN-7.13); OWN-12.5: FINANCE_TEAM has no Student-level membership management (Student memberships: HOD in Department, Manager in assigned Sections without reactivation, SUPER_ADMIN platform-wide) |
| FSM-F007 | FSM-D09; OWN-2.2 DEMO and TRIAL entitlements activated by SUPER_ADMIN without payment; data preserved on conversion to paid |
| FSM-F008 | FSM-D10; OWN-2.5 draft test cases stored against the Problem, copied into the immutable ProblemVersion at publish |
| FSM-F010 | OWN-3.2: PENDING → ISSUED (only after PDF generated, stored and verified) → REVOKED / EXPIRED; FAILED if generation or storage fails; status history; controlled retry without duplicate ISSUED; revocation records reason and actor. Template transitions: OPEN until the central catalogue |
| FSM-F011 | FSM-D13: no date-coded platform launch phase; emergency disable/rollback audited with separation of duties |
| FSM-F012 | FSM-D14: PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER with lease and bounded retry; PostgreSQL storage (OWN-1.4); retry max 8 (ERR-D13) |
| FSM-F014 | TICKET-D01: OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; TICKET-D11 one reopen within 7 days; OWN-10.12 escalation is a flag + reason + history entry, lifecycle status unchanged |

**OWN-11.4:** an agent drafts one central state-transition catalogue (OWN-11.4; to be drafted by an agent for Product Owner approval — not yet drafted; unresolved transitions marked OPEN), covering Group, GroupManager, contest participant, roadmap, certificate template and notification delivery.

## Shared transition contract

For every state-changing command/event: authenticate actor where applicable → authorize role and organizational scope → load authoritative current state/version → validate transition guard and effective time → persist the state change using the owning module's transaction/version contract → record required audit/outbox events → run side effects idempotently → return persisted state. Client-supplied status cannot bypass server guards. Concurrency, retries, delivery ordering and partial failure follow Module 18. A CRUD permission alone does not imply authority to perform every lifecycle action.

## Source precedence and historical crosswalk

| Function area | Legacy behavior directly inspected or reported | Target owner / target contract |
|---|---|---|
| Tenant → College | Archived TenantLifecycleService has pending/trial/active/suspended/expired/cancelled/purged allowlist. | Target is College EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; transitions per FSM-D03. |
| Event → Contest | Archived watcher uses draft/published/registration_open/registration_closed/live/grading/completed; 30-second cron. | Target ContestStatus DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, isActive removed (CON-D04); CON-D05/D20, OWN-10.1. |
| Registration | Archived EventRegistrationPaid consumer sets legacy Registration status to registered. | ContestParticipant has no source status/payment field; CON-D07/D10/D26 and OWN-10.4 adopted; participant states OPEN until the central catalogue (OWN-11.4). |
| Submission/evaluation | Archived SubmissionService creates pending parent and queue job; legacy rerun overwrites status/verdict. | Modules 6/7 adopted QUEUED, separate ProcessingStatus/JudgeVerdict and immutable SubmissionRun history. |
| Path progress | Archived raw-SQL room progress/aggregator counts skipped as complete. | Target Roadmap/PathProgress/RoomProgress absent from supplied schema; Module 16 ANA-D23 and Module 12 eligibility govern gaps. |
| User/invitation | Archived auth checks active user; invitation repository exists but complete invitation machine was not independently established. | Module 1 target statuses and session invalidation; OWN-2.1 invitation, OWN-7.4 membership statuses; invitation entity/schema delta remains. |
| Billing | Archived subscription/webhook services use legacy statuses/provider callbacks. | Module 3 adopted Plan/quote/subscription/invoice/payment/refund behavior; do not import old statuses. |
| Room/content | Archived Room transition map is draft→review→published→archived. | Target Problem lifecycle is DRAFT/PUBLISHED/ARCHIVED with immutable ProblemVersion per PROB-D02/D17/D19. |
| Assessment/problem | Legacy assessment controller did not establish adopted target attempt/revision model. | Modules 5 and 9 adopted content and assessment revision baselines. |
| Certificate | Archived service/consumer issues and revokes legacy credentials; auto triggers include PathCompleted/RoomCompleted/EventCompleted. | OWN-3.2 certificate lifecycle (PENDING/ISSUED/REVOKED/EXPIRED/FAILED); source schema has no lifecycle fields. |
| Platform launch | Archived LaunchService activates B/C feature flags using a date confirmation code; no rollback operation found. | FSM-D13: no target launch phase. |
| Outbox | Archived dispatcher uses timestamps/retry_count; separate failed table/DLQ; replay reinserts event. | FSM-D14 outbox states; Module 18 owns retry/dead-letter/replay/retention. |

## FSM-F001 — College lifecycle (legacy Tenant crosswalk)

**Target evidence:** College has EntityStatus ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED. **Legacy evidence:** archived TenantLifecycleService has a separate seven-state model.  
**Actors:** SUPER_ADMIN; trusted system only where Module 2/3 has an approved scheduled rule.  
**Flow:** authorized actor requests a College status change → load College/current version → validate approved College transition matrix → inspect linked department/user/subscription dependencies → persist status and approved reason/time → apply audited side effects → return College status.  
**Rules:** College is not legacy Tenant. College status and SubscriptionStatus are independent under SUB-D15. The legacy pending/trial/expired/cancelled/purged vocabulary is not a target alias. FSM-D03: SUSPENDED reversible; DEACTIVATED blocked until SUPER_ADMIN reactivates; ARCHIVED read-only/restorable; child states unchanged; access requires active ancestors.  
**Failures:** unauthorized action, invalid current→target state, concurrent update, subscription/seat dependency conflict, partial side effect.  
**Acceptance:** only approved College transitions occur; state and subscription are not silently rewritten; downstream access follows an approved matrix.  
**QA:** FSM-QA-001–008. **Decisions:** FSM-D01–D03/D15/D16/D18/D23.

## FSM-F002 — Contest lifecycle

**Target evidence:** CON-D04 ContestStatus DRAFT, UPCOMING, LIVE, ENDED, CANCELLED, ARCHIVED; redundant isActive removed. **Legacy evidence:** EventStateWatcherService has a richer event state machine and a 30-second cron.  
**Actors:** authorized contest staff, scheduler/system.  
**Flow:** create DRAFT Contest under Module 11 → publish (DRAFT → UPCOMING) → scheduler evaluates the UTC schedule: UPCOMING → LIVE at startsAt, LIVE → ENDED at endsAt (FSM-D04) → emit only owner-approved events → results finalised by setting resultsFinalisedAt (OWN-10.1) → ARCHIVED only by explicit action.  
**Rules:** Target ContestStatus is DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED (CON-D04); isActive is removed. Legacy published, registration_open, registration_closed, grading and completed are not target values. HOD/SUPER_ADMIN may cancel before/during LIVE with a reason; no hard delete, reopen or schedule change after LIVE (CON-D20). ENDED does not mean finalised: finalisation is automatic once every eligible in-window run has finished, or HOD-triggered 24 hours after close excluding stuck runs (audited and listed); no duplicate or conflicting finalisation (OWN-10.1).  
**Failures:** invalid status, incomplete configuration, scheduler delay/race, clock skew, concurrent manual/scheduled transition, unfinished grading.  
**Acceptance:** target enum and isActive are reconciled only under CON-D04; transitions are authorized, deterministic and idempotent under approved timing rules.  
**QA:** FSM-QA-009–016. **Decisions:** FSM-D04/D15/D16/D19/D22.

## FSM-F003 — Contest participant registration

**Target evidence:** ContestParticipant currently lists id, contestId, studentId, joinedAt; it has no status/payment field. **Legacy evidence:** EventRegistrationPaid consumer changes a legacy Registration to registered.  
**Actors:** Student/participant, authorized contest staff, payment worker only if CON-D26 adopts paid entry.  
**Flow:** request registration → validate Contest status/window, membership, College/Department/Section/Group eligibility and capacity → atomically create target participant relation → if paid-entry model is later adopted, wait for verified payment and process its owned registration effect → cancel/withdraw only under approved policy.  
**Rules:** Registered/waitlisted/pending_payment/cancelled/refunded are legacy/report terms, not target ContestParticipant states. CON-D07: Student self-registration only. CON-D10: no capacity limit; one participant per Contest/Student; unregister only before start; participation immutable after start. CON-D26: free-only, no payment. OWN-10.4: registration opens at publish and stays open until the contest ends; late registrants get only the remaining time. The participant state set itself is OPEN until the central state-transition catalogue (OWN-11.4) is drafted.  
**Failures:** closed contest, foreign scope, duplicate participant, capacity race, unverified payment, webhook replay, refund failure.  
**Acceptance:** no participant state is inferred from joinedAt alone; client cannot forge payment success; no double registration or oversell.  
**QA:** FSM-QA-017–024. **Decisions:** FSM-D02/D05/D15/D16 and CON-D07/D10/D26.

## FSM-F004 — Code submission, processing and evaluation verdict

**Target baseline:** Modules 6/7 adopted decisions. A CodeSubmission is the Student's formal submission; each execution is a SubmissionRun, each testcase execution a JudgeRun. Initial submission is QUEUED with null verdict. ProcessingStatus is distinct from JudgeVerdict.  
**Actors:** Student submitter, trusted submission service, Judge0/evaluation worker, SUPER_ADMIN for approved rejudge.  
**Flow:** authenticate and validate owner-module context/attempt/version → atomically persist CodeSubmission + first run + attempt + outbox/idempotency state → HTTP 202 after commit → dispatch/evaluate pinned ProblemVersion → update run processing state and final verdict/score after complete aggregation → emit deduped SubmissionGraded → rejudge only by SUPER_ADMIN with reason, creating a new run while preserving history and consuming no new Student attempt.  
**Rules:** EVAL-D04 says no PARTIAL verdict in v1; score carries partial credit. Infrastructure/unknown/incomplete outcomes are recoverable FAILED with null verdict/score, never Wrong Answer. Student cancellation is disabled; privileged cancellation is pre-handoff only. Old legacy pending parent state and overwrite-style rerun are not target behavior.  
**Failures:** duplicate idempotency key with changed payload, queue/Judge0 failure, missing/duplicate token, partial batch, late/stale callback, concurrent rejudge, invalid context/version.  
**Acceptance:** trusted worker only sets verdict; runs are version-pinned and preserved; replay/rejudge does not consume another Student attempt; infrastructure failure cannot masquerade as a code verdict.  
**QA:** FSM-QA-025–032. **Decisions:** FSM-D06/D14–D17; SUBMIT-D05/D13/D14/D18/D20/D24/D28; EVAL-D04/D14/D19/D22.

## FSM-F005 — Learning path and room progress

**Evidence:** archived controller uses raw SQL paths.room_progress; archived consumer upserts PathProgress and counts skipped as complete. Target schema supplied for review has no Roadmap/Path/PathStep/PathProgress/RoomProgress entities.  
**Actors:** Student, progress consumer, credential service only after Module 12 eligibility.  
**Flow:** only after target progress model and transition contract are approved: learner action → validate enrollment, ownership and path membership → persist canonical room/progress transition → outbox event → idempotent aggregate → update derived path progress → emit completion only under approved academic rule.  
**Rules:** Legacy not_started/in_progress/skipped/completed are not target enum values. A skipped item must not be treated as academic completion or certificate eligibility by implication. Zero-step, optional/non-room denominator, path edits and progress invalidation remain ANA-D04–D07/D23 and FSM-D07/D18. Module 12 alone owns credential eligibility.  
**Failures:** room/path model absent, forged room, replay/out-of-order event, path edit, stale aggregate, queue/database failure.  
**Acceptance:** no implementation contract is assumed until target model is approved; no skip-only path can bypass Module 12 eligibility.  
**QA:** FSM-QA-033–040. **Decisions:** FSM-D07/D15/D18/D22/D23; ANA-D04–D07/D23; CERT-D01.

## FSM-F006 — User and invitation lifecycle

**Target baseline:** Module 1 adopts User statuses INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED; only ACTIVE global users authenticate; no permanent account deletion. Membership status is separate from global User status.  
**Actors:** authorized administrator, invitee, authentication/session service.  
**Flow:** provision User/membership/invitation under Module 1 → invitee accepts a valid invitation through adopted activation flow → status/membership changes only through authorized operations → apply session invalidation to affected account/membership → audit/notify only per owner policy.  
**Rules:** User status, membership status, invitation status and RefreshSession revocation are different concepts. OWN-2.1: an admin creates the account as INVITED; the system emails a single-use activation link valid 7 days; the user sets a password and becomes ACTIVE. OWN-7.2: capacity is checked at invitation time; expired, cancelled or revoked invitations release their reservation. OWN-7.4: UserMembership.status PENDING/ACTIVE/SUSPENDED/ENDED; ENDED is terminal. OWN-7.10: HOD reactivates SUSPENDED Student memberships within the Department; SUPER_ADMIN anywhere; MANAGER cannot reactivate; ARCHIVED Users are restored only by SUPER_ADMIN and restore does not reactivate SUSPENDED/ENDED memberships. OWN-12.4: accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (a later email change uses the 24-hour link of OWN-7.13). OWN-12.5: FINANCE_TEAM has no Student-level membership management (Student memberships: HOD in Department, Manager in assigned Sections without reactivation, SUPER_ADMIN platform-wide). Supplied schema EntityStatus omits INVITED and has no Invitation entity. Never hard-delete User by assuming deleted is a valid state.  
**Failures:** expired/revoked/reused invitation, inactive user login, membership removed, session replay, duplicate invitation, unauthorized status change.  
**Acceptance:** only ACTIVE users authenticate; scope/ownership is membership-bound; revoked/expired invitation cannot activate an account; historical attribution remains.  
**QA:** FSM-QA-041–048. **Decisions:** FSM-D02/D08/D15/D18/D20/D23; AUTH-D01–D25.

## FSM-F007 — Subscription, invoice and payment lifecycle

**Target baseline:** Module 3 SUB-D01–D40 is adopted. Subscription states include PENDING, ACTIVE, GRACE_PERIOD, SUSPENDED and CANCELLED. Invoice is OPEN/PAID/VOID/UNCOLLECTIBLE (with DRAFT only if approved invoice draft stage is used). Payment is PENDING/SUCCESS/FAILED/REFUNDED; full/partial refunds are separate immutable records.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM within assigned College, payment provider, billing scheduler.  
**Flow:** Finance selects approved Plan/Quote → create PENDING Subscription and invoice → confirm only through valid signed webhook or SUPER_ADMIN-confirmed bank transfer → activate after verified settlement → renewal failure enters GRACE_PERIOD → grace expiry suspends → cancellation effective date follows SUB-D14 → invoice corrections use VOID/replacement; refunds use separate refund record and provider outcome.  
**Rules:** College status and SubscriptionStatus are independent. Browser redirect cannot mark payment successful. V1 does not support partial invoice settlement. Partial refund does not mark Payment fully REFUNDED; refund never automatically reactivates/cancels Subscription. Supplied SubscriptionStatus enum omits PENDING; schema extension required.  
**Failures:** invalid signature, duplicate/out-of-order webhook, late success, partial DB update, grace scheduler race, refund failure, concurrency/oversell.  
**Acceptance:** payment-derived status is provider/server controlled; entitlement reflects approved College+Subscription combination; financial effects are idempotent and auditable.  
**DEMO/TRIAL (SUB-D41, OWN-2.2):** SUPER_ADMIN may activate a DEMO or TRIAL entitlement without payment; SUB-D11's payment path applies to PAID subscriptions.  
**QA:** FSM-QA-049–056. **Decisions:** FSM-D09/D14–D20/D23/D25; SUB-D11–D18/D25/D28/D30–D41.

## FSM-F008 — Content approval and version publishing

**Target baseline:** Module 5 PROB-D02/D17/D19: Problem DRAFT/PUBLISHED/ARCHIVED; HOD/SUPER_ADMIN may publish/unpublish/archive/restore; published ProblemVersion snapshots immutable; no hard-delete endpoint. **Legacy evidence:** archived Room status map is draft→review→published→archived.  
**Actors:** Problem author, HOD/SUPER_ADMIN publisher, content system.  
**Flow:** author edits a draft → validate required fields, audience/language/limits/TestCases → authorized publisher publishes → create immutable ProblemVersion snapshot → later edits create new draft revision and republish → archive retires Problem without deleting published history.  
**Rules:** Legacy in_review/approved Room states are not target Problem statuses. Manager may author draft only within approved SECTION_ONLY scope; cannot publish/archive/restore/delete. Target PublishStatus is DRAFT/PUBLISHED/ARCHIVED.  
**Failures:** unauthorized publish, invalid configuration, stale revision, duplicate ordering, active assessment/contest reference, archive/delete dependency.  
**Acceptance:** only approved roles publish; submissions remain pinned to exact ProblemVersion; published history is not mutated or hard-deleted.  
**QA:** FSM-QA-057–064. **Decisions:** FSM-D02/D10/D16/D18/D20; PROB-D01/D02/D17–D19.

## FSM-F009 — Assessment and problem lifecycle

**Target baseline:** Module 9 ASMT-D09–D13: Assessment uses DRAFT/PUBLISHED/ARCHIVED; create as DRAFT; PUBLISHED is schedule/eligibility-gated; ARCHIVED is history-only and blocks new starts/submissions; restore returns DRAFT. Module 5 owns Problem publication/versioning.  
**Actors:** SUPER_ADMIN/HOD publisher; MANAGER draft author only; scheduler; Student for attempts.  
**Flow:** author creates/edits draft → validate settings/audience/problem versions → publish immutable AssessmentRevision → permit starts only inside approved schedule and eligibility → archive as soft retirement → restore to DRAFT; existing attempts remain pinned to original revision.  
**Rules:** PUBLISHED is not an ACTIVE persisted status; active/startable is schedule/eligibility-derived. No separate CANCELLED/EXPIRED persisted Assessment enum in v1. No hard-delete/cascade of attempts/results. Editing published content requires new draft revision and republish.  
**Failures:** invalid configuration, stale revision, scheduler boundary, active attempt/archive race, missing/archived ProblemVersion, concurrency conflict.  
**Acceptance:** no active/history attempt is mutated by a later revision; Manager cannot publish/archive; archived Assessment blocks new starts but preserves history.  
**QA:** FSM-QA-065–072. **Decisions:** FSM-D02/D11/D15/D16/D18/D19/D20; ASMT-D01/D09–D16.

## FSM-F010 — Certificate credential

**Target evidence:** Source Certificate/CertificateTemplate have no status/revocation fields. CERT-D01–D28 are adopted; OWN-3.2 sets the certificate lifecycle.  
**Actors:** Certificate service and roles only after Module 12 approves issue/revoke permissions.  
**Flow:** eligibility source → Module 12 validates eligibility and trigger → issue one credential under approved idempotency contract → artifact generation/verification follows Module 12 policy → revoke/reissue only if approved, retaining lineage/history.  
**Rules:** Legacy issued/revoked and legacy PathCompleted/RoomCompleted/EventCompleted auto-issuance are historical only. OWN-3.2: PENDING → ISSUED only after the PDF is generated, stored and verified → REVOKED / EXPIRED; FAILED if generation or storage fails; status history kept; controlled retry never creates a duplicate ISSUED certificate; verification reflects current status; revocation records reason and actor. Issuance is manual (CERT-D02). CertificateTemplate DRAFT/PUBLISHED/ARCHIVED (CERT-D27); template transitions are OPEN until the central catalogue (OWN-11.4). Module 16 progress cannot bypass Module 12.  
**Failures:** ineligible recipient, duplicate event, missing template, PDF/QR failure, revoke unknown/already revoked item, stale verification data.  
**Acceptance:** ISSUED is never set before the artifact is stored and verified; FAILED is recoverable without a duplicate ISSUED record; no private Certificate data is exposed.  
**QA:** FSM-QA-073–080. **Decisions:** FSM-D12/D14/D17/D18/D20/D23; CERT-D01–D28.

## FSM-F011 — Platform launch phase

**Legacy evidence:** archived LaunchService accepts phase B/C, compares confirmation against today's UTC YYYYMMDD, writes feature flags transactionally and exposes no rollback operation.  
**Actors:** authorized platform operator/system.  
**Flow:** if retained, authenticate operator → validate environment/phase guard → validate confirmation challenge → apply configuration/feature flags transactionally → record actor/reason/time → report effective phase.  
**Rules:** A/B/C is not a target business entity or supplied schema enum. FSM-D13: no date-coded platform launch phase in the target; emergency disable/rollback is audited with separation of duties.  
**Failures:** wrong/expired confirmation, unauthorized operator, out-of-order phase, concurrent update, partial feature flag set, rollback request.  
**Acceptance:** no production phase change without approved operator/confirmation/rollback policy and audit.  
**QA:** FSM-QA-081–088. **Decisions:** FSM-D02/D13/D15/D16/D17.

## FSM-F012 — Transactional outbox dispatch

**Legacy evidence:** archived dispatcher polls batches, uses FOR UPDATE SKIP LOCKED, retries up to five times, sets failed_at, moves terminal rows into separate failed table on a five-minute cron, replays by inserting a new outbox row, and deletes dispatched rows after 30 days. These are implementation facts, not target defaults.  
**Actors:** business producer, dispatcher, consumer, authorized operator.  
**Flow:** producer writes business mutation + outbox within owning transaction → dispatcher claims event → publish/handle → mark dispatched on acknowledgement → record retry/failure → dead-letter after approved threshold → authorized replay/recovery if allowed.  
**Rules:** Delivery is at-least-once; consumers must be idempotent. Legacy pending/dispatched/failed/dead_letter labels are derived from fields/tables, not one persisted enum. FSM-D14 target states: PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER with lease and bounded retry, stored in PostgreSQL (OWN-1.4). Module 18 owns retry (ERR-D13), lease/claim (ERR-D29), DLQ/replay (ERR-D14/D30), retention (ERR-D21) and operator recovery.  
**Failures:** publish succeeded but ack lost, worker crash, duplicate delivery, poison event, missing handler, queue outage, DLQ/replay duplication.  
**Acceptance:** no silent loss; duplicate delivery has no repeated business effect; terminal failure visible and recoverable by authorized operation; retention does not silently delete required history.  
**QA:** FSM-QA-089–096. **Decisions:** FSM-D14/D15/D16/D17/D20/D22/D23; Module 18.

## FSM-F013 — AssessmentAttempt and result-release lifecycle

**Target baseline:** Module 9 ASMT-D15–D24 and D33–D35 are adopted. Attempt creation occurs only on explicit Start; one active attempt per Student+Assessment; resume preserves original deadline; deadline locks attempt; explicit Finish is supported; unanswered Problems contribute 0 only after approved finish/deadline boundary; submitted Problems wait for terminal Module 7 results.  
**Actors:** Student, Assessment service/scheduler, Module 6 submission service, Module 7 evaluation, HOD/SUPER_ADMIN result-release authority.  
**Flow:** validate PUBLISHED Assessment, schedule, active membership and audience → transactionally create AssessmentAttempt on explicit Start → resume same attempt if active → accept submissions only through inclusive server deadline → Finish/expiry locks new submission → enter FINALIZING while accepted submissions are evaluated → move to RECOVERY_REQUIRED when infrastructure/unknown result prevents safe finalization → aggregate only after required evaluations are terminal → expose result under AFTER_CLOSE/IMMEDIATE_SAFE/STAFF_RELEASE policy.  
**Rules:** Module 9 has adopted FINALIZING and RECOVERY_REQUIRED operational states; exact persisted status enum/schema delta remains engineering work. Browser timer is display-only; no client auto-submit. Rejudge does not consume new attempt; newest completed run reconciles affected scores.  
**Failures:** duplicate start, resume after membership loss, deadline race, pending judge run, infrastructure failure, duplicate/stale grading event, concurrent finish/release.  
**Acceptance:** no attempt consumed by opening/reconnecting; only one active attempt; unresolved evaluation is not converted to wrong answer/zero; score visible only under approved release gate.  
**QA:** FSM-QA-097–104. **Decisions:** FSM-D02/D06/D14–D18/D20/D21/D24; ASMT-D14–D27/D33–D35; Modules 6/7.

## FSM-F014 — SupportTicket lifecycle

**Target evidence:** Source TicketStatus SUBMITTED/RESOLVED/ESCALATED/MORE_INFO_REQUESTED/CLOSED/REOPENED is replaced by TICKET-D01: OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED (enum change in SCHEMA-MIGRATION-REGISTER).  
**Actors:** Student requester and scoped staff; exact actor rights remain Module 14 decisions.  
**Flow:** authorized create → target initial status only after TICKET-D02 is resolved → staff/requester action → load current ticket and scope → enforce approved transition graph → update only approved timestamps/notes → emit audit/notification side effects only under Modules 15/13 decisions.  
**Rules:** Default OPEN/NORMAL (TICKET-D02). More-info sets WAITING_FOR_REQUESTER; requester reply returns to IN_PROGRESS if assigned, else OPEN (TICKET-D09). RESOLVED = staff work complete; CLOSED = requester confirms or 7-day auto-close (TICKET-D10). One reopen within 7 days; later reopen creates a linked ticket (TICKET-D11). Escalation is a mandatory reason + flag + history entry; no ESCALATED status; lifecycle status unchanged (OWN-10.12). Resolution targets do not auto-close tickets (OWN-10.11).  
**Failures:** unauthorized actor, wrong scope, invalid transition, forged internal note, stale ticket version, concurrent reply/close, notification failure.  
**Acceptance:** every action is authorized server-side and follows explicit transition; invalid transitions do not mutate; internal comments are never exposed to requester; no SLA/timer inferred.  
**QA:** FSM-QA-105–112. **Decisions:** FSM-D02/D16/D17/D18/D20/D22/D24; TICKET-D01–D23.

## FSM-F015 — Plan, PricingQuote and PaymentRefund lifecycle

**Target baseline:** Module 3 SUB-D02–D06/D11/D16/D27/D28/D30–D40 is adopted. Plan changes are versioned; DEFAULT/CUSTOM semantics apply; custom quotes use DRAFT/SENT/ACCEPTED/REJECTED/EXPIRED/WITHDRAWN; accepted terms immutable; refunds are separate immutable records for full/partial outcomes.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM for assigned College quote request, payment provider and billing system.  
**Flow:** SUPER_ADMIN authors/configures Plan version → validate/publish/activate/deactivate under approved catalogue action → Finance requests CUSTOM offer → SUPER_ADMIN creates/approves/sends quote → acceptance single-use before validUntil → accepted terms snapshot to purchase → refund request requires SUPER_ADMIN authorization/reason/amount → provider result updates separate refund record and derived payment refund totals.  
**Rules:** Existing subscriptions retain accepted price/seat/feature snapshots until renewal or explicit migration. Browser redirect does not settle payments. Partial refund does not mark Payment fully REFUNDED; refund does not automatically reactivate/cancel subscription. Exact target Plan status/version fields and PaymentRefund state fields are schema additions pending.  
**Failures:** expired/reused quote, version race, edited accepted quote, unauthorized discount, provider refund failure/replay, cross-College/currency reference, partial refund aggregation conflict.  
**Acceptance:** accepted quote terms are immutable; Plan changes do not silently mutate existing subscription; refund state reconciles to provider and does not falsify Payment status.  
**QA:** FSM-QA-113–120. **Decisions:** FSM-D09/D14/D15/D16/D17/D20/D23/D25; SUB-D02–D06/D16/D27/D28/D30–D40.

## Function coverage

FSM-F001–FSM-F015 drafted. The first twelve preserve the legacy inventory with target crosswalks; FSM-F013–F015 add target-owned AssessmentAttempt, SupportTicket and Plan/Quote/Refund lifecycle coverage. FSM-D01–D25 are adopted; the central state-transition catalogue (OWN-11.4) is not yet drafted and its unresolved transitions stay OPEN.
