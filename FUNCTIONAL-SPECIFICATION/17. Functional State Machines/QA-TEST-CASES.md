# Module 17 — Functional State Machines QA Test Cases

**Document ID:** STATE-MACHINES-QA-001 | **Version:** 0.2 | **Status:** QA draft; FSM-D01–D25 and OWN lifecycle decisions applied to target expected results; catalogue-dependent cases blocked  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> Fixtures FSM-QA-001–096 use legacy state names from the prior forensic findings; where an adopted decision now decides the outcome, the expected result cites it. Cases that depend on the central state-transition catalogue (OWN-11.4, approved 28 Nov 2026, OWN-17.11) remain blocked. Authorization, invalid-transition, idempotency, and integrity tests remain mandatory.

## Fixtures
- Tenants in pending/trial/active/suspended/expired/cancelled states with different scopes.
- Events in draft/published/registration_open/closed/live/grading/completed/cancelled; registration records in each reported state.
- Submission verdict fixtures and Judge0 callback/rejudge event versions.
- Paths/rooms with required/optional/skipped/completed states and certificate eligibility.
- Users/invitations in active/pending/suspended/deleted and pending/accepted/expired/revoked.
- Subscription/invoice/payment states and signed/forged/replayed provider webhooks.
- Content rooms and assessments/problems across lifecycle states and revisions.
- Certificates issued/revoked; launch phase A/B/C; outbox pending/dispatched/failed/dead_letter.

## Cases

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| FSM-QA-001 | FSM-F001 | Allowed tenant transition | Tenant state and authorized actor → Request allowed state change | Transition succeeds and effects match policy | FSM-F001 |
| FSM-QA-002 | FSM-F001 | Illegal tenant transition | Tenant in active state → Request disallowed target state | Rejected; state unchanged | FSM-F001 |
| FSM-QA-003 | FSM-F001 | Tenant transition by non-admin | Scoped user → Request global transition | Denied | FSM-F001 |
| FSM-QA-004 | FSM-F001 | Suspend tenant | Tenant active → Authorized suspend | Tenant status and access/session effects follow policy | FSM-F001 |
| FSM-QA-005 | FSM-F001 | Cancelled tenant recovery | Tenant cancelled → Request reactivate/restore | Allowed only if approved; otherwise explicit denial | FSM-F001 |
| FSM-QA-006 | FSM-F001 | Purge tenant | Tenant has retained records → Request purge | Retention/legal hold/dependency guard applied | FSM-F001 |
| FSM-QA-007 | FSM-F001 | Concurrent tenant state updates | Two admins transition same tenant → Submit concurrently | Conflict detected; no lost update | FSM-F001 |
| FSM-QA-008 | FSM-F001 | Tenant downstream access | Tenant suspended/expired → Attempt protected operation | Access enforcement matches approved tenant state | FSM-F001 |
| FSM-QA-009 | FSM-F002 | Publish event | Event draft configured → Publish event | State changes only after guard/authorization | FSM-F002 |
| FSM-QA-010 | FSM-F002 | Scheduled registration open | Event scheduled for opening → Watcher evaluates due event | Registration opens once at approved time | FSM-F002 |
| FSM-QA-011 | FSM-F002 | Watcher delayed/replayed | Cron delayed or repeated → Process event transitions | No duplicate side effects; timing semantics followed | FSM-F002 |
| FSM-QA-012 | FSM-F002 | Registration close time boundary | Event at close time → Watcher executes around boundary | UTC/timezone and boundary rule applied | FSM-F002 |
| FSM-QA-013 | FSM-F002 | Start event | Registration closed/event start reached → Authorized/manual or watcher transition | Event becomes live per approved guard | FSM-F002 |
| FSM-QA-014 | FSM-F002 | Cancel live event | Event live with participants → Admin cancels | Cancellation effects/refunds follow approved policy | FSM-F002 |
| FSM-QA-015 | FSM-F002 | Complete event | Grading pending → Final grading completion | Completion occurs only after approved result finalization | FSM-F002 |
| FSM-QA-016 | FSM-F002 | Watcher overlapping runs | Concurrent cron instances → Process same event | Lock/idempotency prevents double transition | FSM-F002 |
| FSM-QA-017 | FSM-F003 | Register eligible participant | Registration open, capacity available → Submit registration | Registered/pending payment state as policy requires | FSM-F003 |
| FSM-QA-018 | FSM-F003 | Registration closed | Event closed → Submit registration | Rejected; no registration record improperly created | FSM-F003 |
| FSM-QA-019 | FSM-F003 | Capacity race | Last seat, multiple applicants → Register concurrently | Capacity not exceeded; waitlist policy followed | FSM-F003 |
| FSM-QA-020 | FSM-F003 | Duplicate registration | Participant already registered → Register again | Idempotent/duplicate response; no second active registration | FSM-F003 |
| FSM-QA-021 | FSM-F003 | Payment pending timeout | Registration pending_payment → Timeout job runs | Expired/cancelled state per approved policy | FSM-F003 |
| FSM-QA-022 | FSM-F003 | Payment webhook replay | Same provider event repeated → Process twice | No duplicate payment/registration transition | FSM-F003 |
| FSM-QA-023 | FSM-F003 | Cancel registration | Eligible registration → Cancel | Cancellation deadline/refund rules applied | FSM-F003 |
| FSM-QA-024 | FSM-F003 | Refund failure | Cancellation triggers provider refund → Provider refund fails | Registration/refund states reflect unresolved refund; not falsely refunded | FSM-F003 |
| FSM-QA-025 | FSM-F004 | Submission accepted by API | Valid code submission → Submit code | Submission begins with ProcessingStatus QUEUED and verdict null | FSM-F004/SUBMIT-D05 |
| FSM-QA-026 | FSM-F004 | Judge0 returns accepted | Pending execution → Worker receives accepted verdict | Trusted worker updates verdict/result | FSM-F004 |
| FSM-QA-027 | FSM-F004 | Student attempts to set verdict | Student request includes verdict=accepted → Submit/modify request | Client cannot set authoritative verdict | FSM-F004 |
| FSM-QA-028 | FSM-F004 | Judge0 system error | Execution service fails → Worker receives system_error | Retry/rejudge policy followed; terminal state not assumed prematurely | FSM-F004 |
| FSM-QA-029 | FSM-F004 | Duplicate worker callback | Same evaluation result twice → Process callback twice | Idempotent result; no duplicate side effect | FSM-F004 |
| FSM-QA-030 | FSM-F004 | Rejudge older result arrives late | Rejudge version 2 pending; version 1 callback delayed → Process callback | Stale result cannot overwrite latest approved evaluation | FSM-F004 |
| FSM-QA-031 | FSM-F004 | Partial verdict/score | Some tests pass → Evaluate | No PARTIAL verdict in v1; the numeric score carries partial credit | FSM-F004/EVAL-D04 |
| FSM-QA-032 | FSM-F004 | Verdict terminality | Submission already final → Attempt new verdict | Only rejudge/correction policy can change result | FSM-F004 |
| FSM-QA-033 | FSM-F005 | Start room | Room not_started → Student starts | State becomes in_progress | FSM-F005 |
| FSM-QA-034 | FSM-F005 | Complete room | Room eligible to complete → Student completes | Completed state and progress event applied | FSM-F005 |
| FSM-QA-035 | FSM-F005 | Skip room | Room is required → Student skips | Skipped state is distinct from completed; credential policy respected | FSM-F005 |
| FSM-QA-036 | FSM-F005 | Skip all rooms | Path required steps all skipped → Aggregator processes | No unauthorized certificate eligibility | FSM-F005 |
| FSM-QA-037 | FSM-F005 | Room access forged | Room not in learner path/tenant → Student mutates progress | Forbidden; no state update | FSM-F005 |
| FSM-QA-038 | FSM-F005 | Duplicate progress event | Same event delivered twice → Aggregator consumes | Aggregate not double-counted | FSM-F005 |
| FSM-QA-039 | FSM-F005 | Path zero steps | Empty path → Aggregate progress | Defined zero-step behavior | FSM-F005 |
| FSM-QA-040 | FSM-F005 | Path step removed after progress | Progress exists; content changed → Reaggregate | Approved invalidation/reconciliation applies | FSM-F005 |
| FSM-QA-041 | FSM-F006 | Accept valid invitation | Pending invitation, valid token → Invitee accepts | Single-use link within 7 days: user sets password and the account becomes ACTIVE; link cannot be reused | FSM-F006/OWN-2.1 |
| FSM-QA-042 | FSM-F006 | Accept expired invitation | Expired token → Accept invite | Rejected after 7 days; account stays INVITED; the seat reservation is released | FSM-F006/OWN-2.1/7.2 |
| FSM-QA-043 | FSM-F006 | Accept revoked invitation | Revoked invite → Accept | Rejected | FSM-F006 |
| FSM-QA-044 | FSM-F006 | Duplicate invite acceptance | Invite already accepted → Accept again | Idempotent/safe response; no duplicate membership | FSM-F006 |
| FSM-QA-045 | FSM-F006 | Suspend user | Active user → Authorized admin suspends | User SUSPENDED; cannot authenticate; sessions revoked; seat handling per OWN-7.2 | FSM-F006/FSM-D08/OWN-7.2 |
| FSM-QA-046 | FSM-F006 | Deleted user login | User deleted → Attempt login | Denied | FSM-F006 |
| FSM-QA-047 | FSM-F006 | Reinvite existing user | User/invitation already exists → Send invitation | Conflict/reinvite policy applied | FSM-F006 |
| FSM-QA-048 | FSM-F006 | Unauthorized user status change | Non-admin actor → Attempt suspend/delete | Denied | FSM-F006 |
| FSM-QA-049 | FSM-F007 | Payment success webhook | Valid signed payment event → Process callback | Payment/subscription/invoice updated consistently | FSM-F007 |
| FSM-QA-050 | FSM-F007 | Invalid webhook signature | Forged event → Submit webhook | Rejected; no billing state mutation | FSM-F007 |
| FSM-QA-051 | FSM-F007 | Duplicate webhook | Provider event already handled → Replay event | Idempotent processing | FSM-F007 |
| FSM-QA-052 | FSM-F007 | Out-of-order webhook | Payment failure then success callbacks arrive out of order → Process callbacks | Provider event ordering/version policy prevents stale state | FSM-F007 |
| FSM-QA-053 | FSM-F007 | Subscription past_due | Payment failure → Apply dunning/status transition | Entitlement/grace behavior follows policy | FSM-F007 |
| FSM-QA-054 | FSM-F007 | Subscription cancellation | Active subscription → Cancel subscription | Effective date/renewal/entitlement behavior follows policy | FSM-F007 |
| FSM-QA-055 | FSM-F007 | Refund status | Payment refund requested/failed/succeeded → Process provider result | Payment and invoice statuses consistent; no premature refunded state | FSM-F007 |
| FSM-QA-056 | FSM-F007 | Provider subscription update absent | Provider changes subscription → Check synchronization | Webhook/poll/reconciliation requirement is defined and gaps observable | FSM-F007 |
| FSM-QA-057 | FSM-F008 | Submit room for review | Draft room → Author submits | State becomes in_review if authorized | FSM-F008 |
| FSM-QA-058 | FSM-F008 | Unauthorized reviewer approval | User lacks reviewer permission → Approve content | Denied | FSM-F008 |
| FSM-QA-059 | FSM-F008 | Approve reviewed revision | Room in review → Reviewer approves | Approved state tied to reviewed revision | FSM-F008 |
| FSM-QA-060 | FSM-F008 | Publish unapproved content | Draft/review state → Attempt publish | Denied unless approved transition policy explicitly allows | FSM-F008 |
| FSM-QA-061 | FSM-F008 | Edit published content | Published room → Author modifies | Revision/freeze policy applied; active references protected | FSM-F008 |
| FSM-QA-062 | FSM-F008 | Archive room used by active path | Published room referenced by learners → Archive | Dependency warning/guard and learner impact policy applied | FSM-F008 |
| FSM-QA-063 | FSM-F008 | Concurrent reviewer decisions | Two reviewers act on same revision → Approve/reject concurrently | Conflict detection; one canonical result | FSM-F008 |
| FSM-QA-064 | FSM-F008 | Stale approval | Revision changes after review → Publish older approved revision | Stale revision blocked or version policy applied | FSM-F008 |
| FSM-QA-065 | FSM-F009 | Publish assessment | Assessment draft valid → Publish | Authorized transition; configuration validation enforced | FSM-F009 |
| FSM-QA-066 | FSM-F009 | Activate assessment at schedule | Published assessment due → Scheduler executes | Active state at approved time/timezone | FSM-F009 |
| FSM-QA-067 | FSM-F009 | Archive assessment with active attempt | Learner attempt in progress → Archive | Attempt preservation/termination policy applied | FSM-F009 |
| FSM-QA-068 | FSM-F009 | Edit published problem | Problem published → Modify problem | Version/freeze policy applied | FSM-F009 |
| FSM-QA-069 | FSM-F009 | Publish invalid assessment | Required settings missing → Publish | Validation errors; state unchanged | FSM-F009 |
| FSM-QA-070 | FSM-F009 | Archive problem referenced in assessment | Problem in use → Archive | Dependency/active assessment policy applied | FSM-F009 |
| FSM-QA-071 | FSM-F009 | Concurrent assessment status update | Admin and scheduler act together → Transition concurrently | Conflict handling prevents lost state | FSM-F009 |
| FSM-QA-072 | FSM-F009 | Withdraw assessment | Published/active assessment → Admin withdraws | Learner notification and attempt/result policy applied | FSM-F009 |
| FSM-QA-073 | FSM-F010 | Issue eligible certificate | Eligibility validated by Module 12 → Issue credential | Certificate issued once with immutable identity | FSM-F010 |
| FSM-QA-074 | FSM-F010 | Issue certificate from duplicate event | Eligibility event replayed → Process twice | No duplicate credential unless explicit reissue workflow | FSM-F010 |
| FSM-QA-075 | FSM-F010 | Attempt certificate without eligibility | Ineligible learner → Request issue | Denied | FSM-F010 |
| FSM-QA-076 | FSM-F010 | Revoke certificate | Issued certificate → Authorized revoke with reason | ISSUED → REVOKED with reason and actor recorded; verification shows revoked | FSM-F010/OWN-3.2 |
| FSM-QA-077 | FSM-F010 | Verify revoked certificate | Revoked credential → Public verification request | Not reported as valid | FSM-F010 |
| FSM-QA-078 | FSM-F010 | Reissue/replacement certificate | Credential revoked/lost → Request reissue | Policy and lineage/reason applied | FSM-F010 |
| FSM-QA-079 | FSM-F010 | Unknown certificate revocation | Invalid certificate ID → Revoke | Safe not-found; no mutation | FSM-F010 |
| FSM-QA-080 | FSM-F010 | Certificate verification cache stale | Certificate revoked; cache old → Verify | Cache invalidated or freshness guarantees applied | FSM-F010 |
| FSM-QA-081 | FSM-F011 | Advance launch phase | Current phase A; authorized operator → Confirm target B | Transition accepted per guard | FSM-F011 |
| FSM-QA-082 | FSM-F011 | Wrong confirmation code | Operator submits wrong code → Request phase advance | Rejected; phase unchanged | FSM-F011 |
| FSM-QA-083 | FSM-F011 | Unauthorized launch phase update | Unprivileged actor → Request advance | Denied | FSM-F011 |
| FSM-QA-084 | FSM-F011 | Concurrent phase advances | Two operators act → Advance phase simultaneously | Conflict/lock prevents invalid phase skip | FSM-F011 |
| FSM-QA-085 | FSM-F011 | Rollback launch phase | Current phase B/C → Request rollback | Approved rollback policy applied; no undocumented irreversible assumption | FSM-F011 |
| FSM-QA-086 | FSM-F011 | Phase update partial failure | Config update fails midway → Advance phase | Atomicity/recovery; no mixed phase configuration | FSM-F011 |
| FSM-QA-087 | FSM-F011 | Confirmation code expires/reused | Code old or already used → Submit | Validity/replay policy enforced | FSM-F011 |
| FSM-QA-088 | FSM-F011 | Audit launch transition | Authorized phase transition → Inspect audit | Actor, phase, time and outcome audited safely | FSM-F011 |
| FSM-QA-089 | FSM-F012 | Dispatch pending outbox event | Valid pending event → Dispatcher publishes | PENDING → PROCESSING (leased) → DELIVERED after consumer commit/ack | FSM-F012/FSM-D14 |
| FSM-QA-090 | FSM-F012 | Queue publish failure | Pending event; queue unavailable → Dispatch | Failure recorded and retry policy applied | FSM-F012 |
| FSM-QA-091 | FSM-F012 | Publish succeeds but ack lost | Event published, dispatcher timeout → Retry dispatch | Duplicate delivery safely handled | FSM-F012 |
| FSM-QA-092 | FSM-F012 | Consumer duplicate delivery | Same message delivered twice → Consumer processes | Consumer idempotency prevents repeated side effects | FSM-F012 |
| FSM-QA-093 | FSM-F012 | Poison event | Invalid payload repeatedly fails → Process until threshold | Dead-letter handling and alert follows policy | FSM-F012 |
| FSM-QA-094 | FSM-F012 | Dead-letter replay | Dead-letter item reviewed → Authorized operator replays | Replay permission and duplicate safety enforced | FSM-F012 |
| FSM-QA-095 | FSM-F012 | Outbox lease/claim expiry | Dispatcher worker crashes after claim → Another worker claims | No permanently stuck event; concurrency guard works | FSM-F012 |
| FSM-QA-096 | FSM-F012 | Event ordering/version | Related events delivered out of order → Consume | Ordering/version contract protects dependent state | FSM-F012 |

## Target-owned lifecycle and legacy-crosswalk regression cases

> These 34 cases are documentation/contract regression guards. They are not executed. They prevent legacy states from overriding adopted target module baselines and expose target schema gaps that must be resolved before implementation.

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| FSM-QA-097 | FSM-F013 | Start consumes one AssessmentAttempt | Student eligible; Assessment PUBLISHED and inside start window → explicit Start | One attempt created transactionally; opening details/reconnecting alone does not consume an attempt | ASMT-D15/D18 |
| FSM-QA-098 | FSM-F013 | Resume active attempt | Student has one active attempt → reconnect/refresh and resume | Same attempt and original deadline returned; no second attempt | ASMT-D18 |
| FSM-QA-099 | FSM-F013 | Concurrent duplicate Start | Two Start requests race for one Student+Assessment | One active attempt only; losing request receives safe conflict/idempotent result | ASMT-D18/D35 |
| FSM-QA-100 | FSM-F013 | Deadline boundary | Submit at receivedAt equal to deadlineAt, then after deadline | Inclusive deadline accepts exact-boundary request; later request rejected; browser clock is not authoritative | ASMT-D15/D16 |
| FSM-QA-101 | FSM-F013 | Finish/expiry locks attempt | Student explicitly Finish or server deadline occurs | No new submissions after lock; unsent editor code is not implicitly submitted | ASMT-D16/D17 |
| FSM-QA-102 | FSM-F013 | Evaluation pending at Finish | Attempt has accepted CodeSubmission still being evaluated | Attempt remains FINALIZING; score/pass is not finalized early | ASMT-D17/D22 |
| FSM-QA-103 | FSM-F013 | Judge infrastructure failure | Accepted submission has unknown/internal/partial infrastructure outcome | Attempt enters RECOVERY_REQUIRED; infrastructure failure is not wrong answer or zero | ASMT-D17; EVAL-D14 |
| FSM-QA-104 | FSM-F013 | Rejudge after result release | SUPER_ADMIN rejudges existing submission with reason | New SubmissionRun is preserved; no new AssessmentAttempt; affected scores recompute from newest completed run | ASMT-D27; SUBMIT-D20; EVAL-D07 |
| FSM-QA-105 | FSM-F014 | Enum does not imply transition | Ticket exists in SUBMITTED; actor requests arbitrary enum value | Source SUBMITTED value is not a target status; only TICKET-D01 transitions (OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED) by permitted actors are accepted | TICKET-D01/D02 |
| FSM-QA-106 | FSM-F014 | More information request | Staff requests more information and requester replies | More-info sets WAITING_FOR_REQUESTER; requester reply returns to IN_PROGRESS if assigned, else OPEN; SLA clock paused while waiting | TICKET-D09/D16/D18 |
| FSM-QA-107 | FSM-F014 | Resolve versus close | Ticket moves from active handling to RESOLVED or CLOSED | RESOLVED records resolvedAt (staff work complete); CLOSED records closedAt on requester confirmation or 7-day auto-close | TICKET-D10 |
| FSM-QA-108 | FSM-F014 | Reopen after closure | Requester/staff requests REOPENED | Requester may reopen once within 7 calendar days; a later or second reopen creates a linked new ticket | TICKET-D04/D11 |
| FSM-QA-109 | FSM-F014 | Escalation target and SLA absent | Staff escalates a ticket | Escalation requires a reason, sets the escalation flag and adds a history entry; lifecycle status unchanged; no ESCALATED status; higher-level owner notified; resolution targets (URGENT 1 … LOW 10 business days) shown but never auto-close | OWN-10.11/10.12; TICKET-D12/D18 |
| FSM-QA-110 | FSM-F014 | Internal comment privacy | Staff creates TicketComment with isInternal=true; requester reads ticket | Internal comment excluded from requester view; author/visibility policy enforced | TICKET-D07/D20 |
| FSM-QA-111 | FSM-F014 | Concurrent status/reply | Requester reply and staff close occur concurrently | Conflict/stale-state policy prevents lost update and unauthorized transition | TICKET-D01/D23; Module 18 |
| FSM-QA-112 | FSM-F014 | Target status field exists but workflow is open | Inspect TicketStatus enum and attempt implementation from enum only | Use the TICKET-D01 graph; the source enum values are not target values and are not aliased; no legacy ticket data is migrated (clean start, OWN-13.18) | TICKET-D01; OWN-13.18 (amended by OWN-13.18, 2026-11-23) |
| FSM-QA-113 | FSM-F015 | Plan version change | SUPER_ADMIN edits a Plan already used by active subscriptions | New version applies to future purchases; existing contract snapshot remains unchanged until explicit migration | SUB-D02/D16 |
| FSM-QA-114 | FSM-F015 | Quote acceptance single use | CUSTOM quote is SENT and still valid → accept twice or after validUntil | Only first valid acceptance succeeds; expired/reused acceptance rejected | SUB-D04/D06 |
| FSM-QA-115 | FSM-F015 | Quote edit after acceptance | Accepted quote terms are modified | Accepted terms remain immutable; correction uses approved reissue/withdrawal flow | SUB-D04/D06 |
| FSM-QA-116 | FSM-F015 | Subscription initial payment unverified | Subscription is PENDING; browser redirect reports success without signed webhook/manual verification | PAID subscription remains PENDING; redirect cannot force ACTIVE (DEMO/TRIAL entitlements are activated by SUPER_ADMIN without payment, SUB-D41) | SUB-D11/D28/D30/D41 |
| FSM-QA-117 | FSM-F015 | Grace expiry | Renewal unpaid; Subscription enters GRACE_PERIOD then grace ends | Existing contracted features follow grace policy; expiry moves to SUSPENDED; College.status remains independent | SUB-D13/D15/D25 |
| FSM-QA-118 | FSM-F015 | Period-end versus immediate cancellation | FINANCE_TEAM requests cancellation; SUPER_ADMIN requests immediate cancellation | Finance request is period-end by default; immediate cancellation is SUPER_ADMIN-only with reason | SUB-D14/D26 |
| FSM-QA-119 | FSM-F015 | Partial refund | SUPER_ADMIN approves partial refund; provider confirms partial amount | Separate refund record is stored; Payment is not marked fully REFUNDED until fully refunded | SUB-D28/D32 |
| FSM-QA-120 | FSM-F015 | Refund does not mutate subscription automatically | Payment refund succeeds | Refund outcome recorded; subscription does not auto-reactivate or cancel | SUB-D32 |
| FSM-QA-121 | FSM-F001 | College status versus legacy Tenant status | Request target College transition using legacy trial/expired/cancelled/purged value | Reject unknown target values; target College uses EntityStatus and approved Module 2 transitions | ORG-F007; FSM-D03/D23 |
| FSM-QA-122 | FSM-F001/F007 | College and Subscription statuses differ | College ACTIVE; Subscription SUSPENDED (or vice versa) | Apply each owning module access/entitlement rule; do not silently rewrite the other status | SUB-D15/D25 |
| FSM-QA-123 | FSM-F002 | Legacy Event states are not ContestStatus | Client requests draft/registration_open/grading/cancelled as target ContestStatus | Target accepts only DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; legacy registration_open/grading are rejected; no reopen after cancellation | CON-D04/D20 |
| FSM-QA-124 | FSM-F002 | Contest status and isActive conflict | Legacy row has ContestStatus and isActive that disagree | isActive is removed from the target; status is the single canonical lifecycle field; no legacy rows exist in v1 because no data is migrated (clean start, OWN-13.18) | CON-D04; FSM-D23; OWN-13.18 (amended by OWN-13.18, 2026-11-23) |
| FSM-QA-125 | FSM-F003 | Participant row has no status/payment fields | Inspect target ContestParticipant and request pending_payment/refunded state | Legacy pending_payment/refunded are rejected; v1 entry is free-only; participant states are REGISTERED/UNREGISTERED per the central catalogue (OWN-11.4, approved 28 Nov 2026) | CON-D07/D10/D26; FSM-D23 |
| FSM-QA-126 | FSM-F004 | Initial submission state | Valid submission is accepted by Module 6 | Parent/run/attempt/outbox commit atomically; initial ProcessingStatus QUEUED and verdict null | SUBMIT-D05 |
| FSM-QA-127 | FSM-F004 | ProcessingStatus and JudgeVerdict are distinct | Worker reports infrastructure/internal error | Store operational failure/recoverability separately; do not set WRONG_ANSWER or non-existent PARTIAL verdict | SUBMIT-D13/D14; EVAL-D04/D14 |
| FSM-QA-128 | FSM-F004 | Rejudge preserves run history | SUPER_ADMIN rejudge with reason | New run for same ProblemVersion; prior runs remain; no new Student attempt | SUBMIT-D20; EVAL-D07 |
| FSM-QA-129 | FSM-F006 | User status versus target EntityStatus | Global User is INVITED/SUSPENDED/DEACTIVATED/ARCHIVED | Only ACTIVE authenticates; INVITED must be supported by Module 1 target schema even though supplied EntityStatus omits it | AUTH-D09/D10; FSM-D23 |
| FSM-QA-130 | FSM-F012 | Outbox state and retention mapping | Compare archived retry_count/failed_at/outbox_failed and 30-day delete job with target requirements | Legacy constants are not imported; target uses FSM-D14 states, retry max 8 (ERR-D13), DLQ 90 days (ERR-D14) and delivered-event archive after 30 days (ERR-D21) | FSM-D14/D20; ERR-D13/D14/D21 |

## Adopted lifecycle cases — OWN decisions (added 2026-11-16)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| FSM-QA-131 | FSM-F006 | Student membership seat lifecycle | Invite → PENDING; activate; suspend; reactivate; end | PENDING consumes no seat (reservation tracked separately); ACTIVE consumes one seat; SUSPENDED keeps it; reactivation consumes no extra seat; ENDED releases it exactly once and is terminal | OWN-7.2/7.4 |
| FSM-QA-132 | FSM-F006 | Reactivation authority | SUSPENDED Student membership; MANAGER, HOD (same Department) and SUPER_ADMIN each request reactivation; then reactivate an ENDED membership | MANAGER denied; HOD and SUPER_ADMIN allowed with reason, audited, sessions revoked; ENDED cannot be reactivated (new membership needed) | OWN-7.10/7.4; AUTH-D12 |
| FSM-QA-133 | FSM-F006 | Restore an ARCHIVED User | ARCHIVED User with one SUSPENDED and one ENDED membership; HOD then SUPER_ADMIN request restore | HOD denied; SUPER_ADMIN restore validates account, membership, College and seats; the User returns to DEACTIVATED, not ACTIVE (reactivation is a separate SUPER_ADMIN step); SUSPENDED/ENDED memberships are not reactivated by the restore | OWN-7.10; OWN-13.4 (amended by OWN-13.4, 2026-11-23) |
| FSM-QA-134 | FSM-F010 | Certificate artifact storage fails | HOD issues an eligible certificate; PDF generation succeeds but storage fails; HOD retries | Status PENDING → FAILED (never ISSUED); retry produces exactly one ISSUED certificate after the PDF is stored and verified; history kept | OWN-3.2; CERT-D26 |
| FSM-QA-135 | FSM-F003 | Registration window | Contest published (UPCOMING); Student registers before start, another during LIVE, another after ENDED | First two accepted (late registrant gets only the remaining time, no extension); after ENDED rejected; duplicate registration rejected | OWN-10.4; CON-D10 |
| FSM-QA-136 | FSM-F002 | Contest results finalisation | Contest ENDED with one stuck run; 24 hours pass; HOD finalises; a second finalisation is attempted | Not auto-finalised while an eligible run is unresolved; HOD finalises after 24 hours with the stuck run excluded and listed, actor/time recorded and audited; second finalisation rejected | OWN-10.1; CON-D17 |

## Adopted lifecycle cases — OWN decisions (added 2026-11-23)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| FSM-QA-137 | FSM-F007 | DEMO/TRIAL ends without conversion | College on a TRIAL entitlement; trial end passes without conversion; users log in during the next 30 days; day 31 passes; separately SUPER_ADMIN extends another College's trial | During the 30 days users can log in and view, but new submissions and new content are rejected; after 30 days the **Subscription** is SUSPENDED and College status is unchanged; all data preserved; the extended College's Subscription end date moves and it keeps full access until the new end | OWN-13.2; OWN-15.1 (added by OWN-13.2, 2026-11-23) (amended by OWN-15.1, 2026-11-23) |
| FSM-QA-138 | FSM-F006 | Reactivate a DEACTIVATED User | DEACTIVATED User; HOD, FINANCE_TEAM and SUPER_ADMIN each request reactivation | Only SUPER_ADMIN succeeds (DEACTIVATED → ACTIVE), audited with reason; other roles denied with no state change | OWN-13.4 (added by OWN-13.4, 2026-11-23) |
| FSM-QA-139 | FSM-F006 | Self-action safeguard | An HOD and a SUPER_ADMIN each try to suspend, deactivate, archive or demote their own account | Every request rejected; account state and role unchanged | OWN-13.5 (added by OWN-13.5, 2026-11-23) |
| FSM-QA-140 | FSM-F006 | Last active SUPER_ADMIN | Exactly one ACTIVE SUPER_ADMIN remains; another authorised actor requests its deactivation | Rejected; the last active SUPER_ADMIN stays ACTIVE | OWN-13.5 (added by OWN-13.5, 2026-11-23) |
| FSM-QA-141 | FSM-F016 | Valid bulk Problem import | HOD uploads a ZIP with a manifest of 3 valid Problems and paired `.in`/`.out` files, with an Idempotency-Key | Job moves through the illustrative states to COMPLETED; 3 Problems created as DRAFT in the HOD's Department; none published; actor, scope, key and file hash recorded | OWN-14.1 (added by OWN-14.1, 2026-11-23) |
| FSM-QA-142 | FSM-F016 | One invalid row | Manifest of 100 Problems where row 57 has no visible test case | Job FAILED; no Problem created; downloadable error report names row 57 and the reason | OWN-14.1; OWN-8.7 (added by OWN-14.1, 2026-11-23) |
| FSM-QA-143 | FSM-F016 | Duplicate import | Same Idempotency-Key and same ZIP submitted twice; then the same key with a different ZIP | Second request returns the original job outcome, no second job or Problems; changed payload under the same key returns HTTP 409 | OWN-14.1; OWN-13.10; ERR-D07 (added by OWN-14.1, 2026-11-23) |
| FSM-QA-144 | FSM-F016 | Import authority and scope | MANAGER imports a manifest containing a Department-wide Problem and a row naming another College's ID; FINANCE_TEAM and STUDENT attempt an import | MANAGER job FAILED (Department-wide row rejected; scope comes from the membership, never from the file); FINANCE_TEAM and STUDENT denied | OWN-14.1; PROB-D01 (added by OWN-14.1, 2026-11-23) |

## Adopted lifecycle cases — Session 15 (added 2026-11-23)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| FSM-QA-145 | FSM-F007 | DEMO/TRIAL expiry lives on the Subscription | ACTIVE College with a TRIAL Subscription; the end date passes without conversion; day 31 after the end date passes | Subscription read-only for 30 days, then SUSPENDED; College.status stays ACTIVE throughout and no College status transition or history entry is written; all data preserved | OWN-15.1; FSM-D03; SUB-D15 (added by OWN-15.1, 2026-11-23) |
| FSM-QA-146 | FSM-F007 | Extension moves the Subscription end date | Subscription in its read-only period; SUPER_ADMIN extends with a reason; FINANCE_TEAM tries to extend; SUPER_ADMIN tries without a reason | SUPER_ADMIN extension moves the end date into the future, normal access resumes until the new end date, audited with previous/new end date and reason; College status unchanged; FINANCE_TEAM denied; missing reason rejected (HTTP 400) with no change | OWN-15.1 (added by OWN-15.1, 2026-11-23) |
| FSM-QA-147 | FSM-F006 | Student reactivation without a free seat | College of 10 seats with 9 ACTIVE Students and 1 pending-invitation reservation; SUPER_ADMIN reactivates a DEACTIVATED Student; the invitation then expires; reactivation is retried | First request HTTP 409 `SEAT_CAPACITY_EXCEEDED`, no state change and no seat consumed; after the reservation is released the retry succeeds and consumes one seat. Same result when the Department allocation (where set) is full | OWN-15.3; OWN-15.2; OWN-7.2 (added by OWN-15.3, 2026-11-23) |
| FSM-QA-148 | FSM-F006 | SUSPENDED membership at full capacity | College at full capacity; HOD reactivates a SUSPENDED Student membership in the Department | Succeeds: the SUSPENDED membership kept its seat, so no extra seat is needed and no `SEAT_CAPACITY_EXCEEDED` is returned | OWN-7.2; OWN-7.10; OWN-15.3 (added by OWN-15.3, 2026-11-23) |
| FSM-QA-149 | FSM-F017 | MFA reset by another SUPER_ADMIN | FINANCE_TEAM user has lost the authenticator and all codes; the user, then a second active SUPER_ADMIN, request the reset; the user logs in afterwards | Self-request is not a reset (needs another active SUPER_ADMIN); the second SUPER_ADMIN's reset invalidates the old secret and remaining codes and is audited with reason; at the next login no session is issued until the user re-enrols; role unchanged | OWN-15.4; OWN-7.13 (added by OWN-15.4, 2026-11-23) |
| FSM-QA-150 | FSM-F017 | Recovery codes and device replacement | SUPER_ADMIN enrols; uses code 3 once, then again; later replaces the device | Enrolment issues exactly 10 codes shown once and stored hashed; first use of code 3 succeeds and is audited, reuse rejected; device replacement re-enrols, the old secret and old code set stop working, the event is audited | OWN-15.4; OWN-13.20 (added by OWN-15.4, 2026-11-23) |
| FSM-QA-151 | FSM-F016 | Duplicate file after success or failure | HOD imports file A (job COMPLETED), then uploads file A again under a new Idempotency-Key; separately file B ends FAILED and is uploaded again unchanged | File A again: HTTP 409 `DUPLICATE_IMPORT` referencing the completed job; no new job or Problems. File B again after FAILED: accepted as a new job | OWN-15.6 (added by OWN-15.6, 2026-11-23) |
| FSM-QA-152 | FSM-F016 | Archive format and size | Upload a 101 MiB ZIP; then a ZIP with `01.in` but no `01.out`; then a manifest row with an empty visible-cases column | Each import ends FAILED (or is rejected at upload for size) with no Problem created; the error report names the size, pairing or visible-cases fault | OWN-15.7; OWN-8.7 (added by OWN-15.7, 2026-11-23) |
| FSM-QA-153 | FSM-F016 | Job and error-report access | MANAGER-A runs an import in Section A; MANAGER-A, the HOD of that Department, SUPER_ADMIN, MANAGER-B, the HOD of another Department and FINANCE_TEAM open the job and error report | MANAGER-A (uploader), that HOD and SUPER_ADMIN see it; the others are refused with no data | OWN-15.6 (added by OWN-15.6, 2026-11-23) |

## Coverage / gates
- **Total:** 153 sequential tests, FSM-QA-001–153 (96 legacy-domain cases retained, 34 target-owned/crosswalk cases and 6 adopted-lifecycle cases added on 2026-11-16; 8 cases FSM-QA-137–144 added on 2026-11-23 for OWN-13.2/13.4/13.5/14.1; 9 cases FSM-QA-145–153 added on 2026-11-23 for OWN-15.1/15.3/15.4/15.6/15.7).
- Coverage: 12 historical domains (tenant, event, registration, submission, learning progress, user/invitation, billing/payment, content approval, assessment/problem, certificates, launch phase, outbox) plus target AssessmentAttempt, SupportTicket and Plan/PricingQuote/PaymentRefund lifecycle cross-checks.
- FSM-D01–D25 (adopted 2026-11-11) and the OWN lifecycle decisions (2026-11-16) are reflected in the cited expected results. Cases on Group, GroupManager, contest participant, roadmap, certificate template and notification delivery transitions remain blocked until the central state-transition catalogue (OWN-11.4) is approved.
- Module 18 must define retry, ordering, concurrency, dead-letter, and partial-failure expectations.
