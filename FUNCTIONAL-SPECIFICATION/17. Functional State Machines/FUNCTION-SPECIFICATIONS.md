# Module 17 — Functional State Machines: Function-Level Specifications

**Document ID:** STATE-MACHINES-FUNCTIONS-001 | **Version:** 0.2 | **Status:** Draft; owner-module alignment and transition gaps open  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> The first 12 functions preserve the historical machine inventory. Target state values and owner-module baselines are separately identified. Adopted decisions in Modules 3/5/6/7/9 are authoritative for those domains; Module 17 must not revive conflicting legacy behavior. Missing target schema/transition details remain decisions.

## Shared transition contract

For every state-changing command/event: authenticate actor where applicable → authorize role and organizational scope → load authoritative current state/version → validate transition guard and effective time → persist the state change using the owning module's transaction/version contract → record required audit/outbox events → run side effects idempotently → return persisted state. Client-supplied status cannot bypass server guards. Concurrency, retries, delivery ordering and partial failure follow Module 18. A CRUD permission alone does not imply authority to perform every lifecycle action.

## Source precedence and historical crosswalk

| Function area | Legacy behavior directly inspected or reported | Target owner / target contract |
|---|---|---|
| Tenant → College | Archived TenantLifecycleService has pending/trial/active/suspended/expired/cancelled/purged allowlist. | Target is College EntityStatus ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; Module 2 transitions remain open. |
| Event → Contest | Archived watcher uses draft/published/registration_open/registration_closed/live/grading/completed; 30-second cron. | Target ContestStatus UPCOMING/LIVE/ENDED plus isActive; Module 11 CON-D04/D05/D20 open. |
| Registration | Archived EventRegistrationPaid consumer sets legacy Registration status to registered. | ContestParticipant has no target status/payment field; CON-D07/D10/D26 open. |
| Submission/evaluation | Archived SubmissionService creates pending parent and queue job; legacy rerun overwrites status/verdict. | Modules 6/7 adopted QUEUED, separate ProcessingStatus/JudgeVerdict and immutable SubmissionRun history. |
| Path progress | Archived raw-SQL room progress/aggregator counts skipped as complete. | Target Roadmap/PathProgress/RoomProgress absent from supplied schema; Module 16 ANA-D23 and Module 12 eligibility govern gaps. |
| User/invitation | Archived auth checks active user; invitation repository exists but complete invitation machine was not independently established. | Module 1 target statuses and session invalidation; invitation entity/schema delta remains. |
| Billing | Archived subscription/webhook services use legacy statuses/provider callbacks. | Module 3 adopted Plan/quote/subscription/invoice/payment/refund behavior; do not import old statuses. |
| Room/content | Archived Room transition map is draft→review→published→archived. | Target Problem lifecycle is DRAFT/PUBLISHED/ARCHIVED with immutable ProblemVersion per PROB-D02/D17/D19. |
| Assessment/problem | Legacy assessment controller did not establish adopted target attempt/revision model. | Modules 5 and 9 adopted content and assessment revision baselines. |
| Certificate | Archived service/consumer issues and revokes legacy credentials; auto triggers include PathCompleted/RoomCompleted/EventCompleted. | Target Certificate has no lifecycle fields; Module 12 CERT decisions remain open. |
| Platform launch | Archived LaunchService activates B/C feature flags using a date confirmation code; no rollback operation found. | Operational capability only; no target state entity/policy source-confirmed. |
| Outbox | Archived dispatcher uses timestamps/retry_count; separate failed table/DLQ; replay reinserts event. | Module 18 owns target retry/dead-letter/replay/retention; no target outbox state enum supplied. |

## FSM-F001 — College lifecycle (legacy Tenant crosswalk)

**Target evidence:** College has EntityStatus ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED. **Legacy evidence:** archived TenantLifecycleService has a separate seven-state model.  
**Actors:** SUPER_ADMIN; trusted system only where Module 2/3 has an approved scheduled rule.  
**Flow:** authorized actor requests a College status change → load College/current version → validate approved College transition matrix → inspect linked department/user/subscription dependencies → persist status and approved reason/time → apply audited side effects → return College status.  
**Rules:** College is not legacy Tenant. College status and SubscriptionStatus are independent under SUB-D15. The legacy pending/trial/expired/cancelled/purged vocabulary is not a target alias. College status meaning, reversibility, login/academic access effects and dependent-record handling remain Module 2/FSM-D03.  
**Failures:** unauthorized action, invalid current→target state, concurrent update, subscription/seat dependency conflict, partial side effect.  
**Acceptance:** only approved College transitions occur; state and subscription are not silently rewritten; downstream access follows an approved matrix.  
**QA:** FSM-QA-001–008. **Decisions:** FSM-D01–D03/D15/D16/D18/D23.

## FSM-F002 — Contest lifecycle

**Target evidence:** ContestStatus UPCOMING, LIVE, ENDED and separate isActive. **Legacy evidence:** EventStateWatcherService has a richer event state machine and a 30-second cron.  
**Actors:** authorized contest staff, scheduler/system.  
**Flow:** create/update Contest metadata under Module 11 → request approved publish/schedule operation → scheduler evaluates UTC schedule and lifecycle guard → transition ContestStatus/isActive according to CON-D04/D05 → emit only owner-approved events → final grading and completion follow Module 11.  
**Rules:** Do not introduce legacy draft, registration_open, registration_closed, grading or cancelled as target ContestStatus values. ENDED does not by itself mean archived or inactive. Module 11 cancellation, rescheduling, status/isActive precedence, manual override and watcher boundaries remain open.  
**Failures:** invalid status, incomplete configuration, scheduler delay/race, clock skew, concurrent manual/scheduled transition, unfinished grading.  
**Acceptance:** target enum and isActive are reconciled only under CON-D04; transitions are authorized, deterministic and idempotent under approved timing rules.  
**QA:** FSM-QA-009–016. **Decisions:** FSM-D04/D15/D16/D19/D22.

## FSM-F003 — Contest participant registration

**Target evidence:** ContestParticipant currently lists id, contestId, studentId, joinedAt; it has no status/payment field. **Legacy evidence:** EventRegistrationPaid consumer changes a legacy Registration to registered.  
**Actors:** Student/participant, authorized contest staff, payment worker only if CON-D26 adopts paid entry.  
**Flow:** request registration → validate Contest status/window, membership, College/Department/Section/Group eligibility and capacity → atomically create target participant relation → if paid-entry model is later adopted, wait for verified payment and process its owned registration effect → cancel/withdraw only under approved policy.  
**Rules:** Registered/waitlisted/pending_payment/cancelled/refunded are legacy/report terms, not target ContestParticipant states. CON-D07/D10/D26 govern self/staff registration, duplicates/capacity/withdrawal/payment.  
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
**Rules:** User status, membership status, invitation status and RefreshSession revocation are different concepts. Supplied schema EntityStatus omits INVITED and supplied schema has no Invitation entity; Module 1 owns schema delta and fine-grained invitation policy. Never hard-delete User by assuming deleted is a valid state.  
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
**QA:** FSM-QA-049–056. **Decisions:** FSM-D09/D14–D20/D23/D25; SUB-D11–D18/D25/D28/D30–D40.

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

**Target evidence:** Certificate and CertificateTemplate fields exist, but neither has a status/revocation/template-active field in supplied schema. Module 12 CERT-D01–D28 remain open.  
**Actors:** Certificate service and roles only after Module 12 approves issue/revoke permissions.  
**Flow:** eligibility source → Module 12 validates eligibility and trigger → issue one credential under approved idempotency contract → artifact generation/verification follows Module 12 policy → revoke/reissue only if approved, retaining lineage/history.  
**Rules:** Legacy issued/revoked and legacy PathCompleted/RoomCompleted/EventCompleted auto-issuance are historical only. CertificateTemplate draft/published/active lifecycle is open in CERT-D27. Module 16 progress cannot bypass Module 12.  
**Failures:** ineligible recipient, duplicate event, missing template, PDF/QR failure, revoke unknown/already revoked item, stale verification data.  
**Acceptance:** no issuance/revocation/template publish transition is presumed until Module 12 adds target contract; no private Certificate data is exposed.  
**QA:** FSM-QA-073–080. **Decisions:** FSM-D12/D14/D17/D18/D20/D23; CERT-D01–D28.

## FSM-F011 — Platform launch phase

**Legacy evidence:** archived LaunchService accepts phase B/C, compares confirmation against today's UTC YYYYMMDD, writes feature flags transactionally and exposes no rollback operation.  
**Actors:** authorized platform operator/system.  
**Flow:** if retained, authenticate operator → validate environment/phase guard → validate confirmation challenge → apply configuration/feature flags transactionally → record actor/reason/time → report effective phase.  
**Rules:** A/B/C is not a target business entity or supplied schema enum. Do not assume automatic monotonic progression, irreversible promotion or date-code challenge is approved target behavior. Rollback/emergency downgrade and separation of duties remain FSM-D13.  
**Failures:** wrong/expired confirmation, unauthorized operator, out-of-order phase, concurrent update, partial feature flag set, rollback request.  
**Acceptance:** no production phase change without approved operator/confirmation/rollback policy and audit.  
**QA:** FSM-QA-081–088. **Decisions:** FSM-D02/D13/D15/D16/D17.

## FSM-F012 — Transactional outbox dispatch

**Legacy evidence:** archived dispatcher polls batches, uses FOR UPDATE SKIP LOCKED, retries up to five times, sets failed_at, moves terminal rows into separate failed table on a five-minute cron, replays by inserting a new outbox row, and deletes dispatched rows after 30 days. These are implementation facts, not target defaults.  
**Actors:** business producer, dispatcher, consumer, authorized operator.  
**Flow:** producer writes business mutation + outbox within owning transaction → dispatcher claims event → publish/handle → mark dispatched on acknowledgement → record retry/failure → dead-letter after approved threshold → authorized replay/recovery if allowed.  
**Rules:** Delivery is at-least-once; consumers must be idempotent. Legacy pending/dispatched/failed/dead_letter labels are derived from fields/tables, not one persisted enum. Module 18 owns retry, ordering, lease, DLQ, replay, retention and operator recovery.  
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

**Target evidence:** SupportTicket has TicketStatus SUBMITTED, RESOLVED, ESCALATED, MORE_INFO_REQUESTED, CLOSED, REOPENED. TicketStatus is an enum, not an allowed-transition graph.  
**Actors:** Student requester and scoped staff; exact actor rights remain Module 14 decisions.  
**Flow:** authorized create → target initial status only after TICKET-D02 is resolved → staff/requester action → load current ticket and scope → enforce approved transition graph → update only approved timestamps/notes → emit audit/notification side effects only under Modules 15/13 decisions.  
**Rules:** Do not infer transition from enum ordering. SUBMITTED default, requester comment/close/reopen, RESOLVED vs CLOSED, MORE_INFO_REQUESTED response, ESCALATED destination/SLA and reopen windows remain TICKET-D01–D23.  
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

FSM-F001–FSM-F015 drafted. The first twelve preserve the legacy inventory with target crosswalks; FSM-F013–F015 add target-owned AssessmentAttempt, SupportTicket and Plan/Quote/Refund lifecycle coverage. Exact state catalogues, permission matrix, schema delta, history and transition side effects remain governed by FSM-D01–D25 and owner-module decisions.
