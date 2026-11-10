# Event, State and Resilience Ownership Review

**Review ID:** DEZ-CMR-001 / Integration workstream  
**Scope:** Event producers/consumers, state authority, notification, audit and failure recovery.

## 1. Ownership map

| Domain | Canonical owner and target boundary | Downstream dependency | Remaining gate |
|---|---|---|---|
| Identity/membership and organization | M1 owns global User, membership, session and account status; M2 owns College, Department, Section and onboarding; M17 owns shared state-transition framework | M3 seat/entitlement; M13 notices; M15 audit | Membership schema; ORG-D40 and M13/15/17/18 integration |
| Billing/subscription/refund/seat | M3 owns financial state, provider authority, seat ledger and reconciliation | M13 billing notices; M15 financial audit; M17 states; M18 retries | PaymentRefund/WebhookEvent/seat schema; SUB-D30/D32/D34/D37 |
| Course/enrollment | M4 owns Course, audience, CourseEnrollment and completion | M13 notices; M15 audit; M16 reads canonical completion | Enrollment status, idempotent outbox events and COURSE-D26–D29/D40 |
| Problem/version | M5 owns Problem, TestCase and immutable ProblemVersion | M6 pins version; M7 evaluates exact snapshot; M15 audits edits; M13 availability notices | Problem.status, ProblemSection, ProblemVersion and TestCase version binding |
| Code submission | M6 owns CodeSubmission parent, SubmissionRun, JudgeRun, attempt and submission events | M7 evaluates; M4/8/9/11 validate context; M13 notices; M15 audits privileged raw/rejudge; M16 reads approved summaries | Option B schema, durable event/outbox and SUB namespace migration |
| Evaluation | M7 owns testcase execution, deterministic aggregation, ProcessingStatus/verdict separation and SubmissionGraded after aggregate commit | M6 persists run; M8/9/11 consume score projections; M13 notices; M16 analytics | Result schema, hidden-data projections, eventId/runId dedupe |
| Labs | M8 owns LabAssignment revision, LabSubmission, deadline and score projection; M6/7 own code execution/evaluation | M10 Group links; M13 delivery; M15 audit; M16 derived progress; M18 retry | LabAssignmentRevision, LabSection, LabScoreHistory, one-to-one LabSubmission link |
| Assessments | M9 owns AssessmentRevision, AssessmentAttempt, finish/finalization, score aggregation and result release; M6/7 own execution/evaluation | M10 Group; M13 notices; M15 audit; M16 analytics; M17/18 lifecycle/recovery | Assessment revision/attempt schema, contextId and outbox/concurrency |
| Groups | M10 owns Group, GroupMember and GroupLab/GroupContest/GroupCourseProblem relationships | M4/8/9/11 check Group eligibility; M13 notices if adopted; M15 audit | GRP-D01–D17; Manager-to-Group scope and membership history |
| Contests | M11 owns Contest, participation, submission linkage, scoring, penalties, ranking and tie rules | M6/7 execution; M10 Groups; M12 certificate eligibility; M13 notices; M16 rating/analytics; M17 states | CON-D01–D28; scope/participant/submission/scoring model |
| Certificates | M12 owns eligibility, issue/reissue, templates, artifact and verification | M4/11/16 supply candidate achievement facts; M13 notices; M15 audit; M17/18 recovery | CERT-D01–D28 and target lifecycle schema |
| Notifications | M13 owns recipient resolution, Notification inbox, channels, templates and delivery | Consumes owner-module committed events | NOTIF-D01–D28; no adopted envelope/delivery history model |
| Tickets | M14 owns requester/staff workflow, comments, assignment, escalation and SLA | M13 candidate notices; M15 audit; M18 retry/concurrency | TICKET-D01–D23 and status/history schema |
| Audit | M15 owns canonical audit record, event taxonomy, actor/subject/target/scope, access and retention | All modules produce governed events | AUD-D07–D20; exact owner event metadata manifests, context encoding, scope persistence/history, durability/outbox, outcome representation, dedupe and retention remain open. AUD-D01–D06 adopt canonical fields, baseline governance, classified-failure coverage, actor/subject/target separation, target-resource visibility and strict per-event metadata allowlist/default deny; explicit legacy mapping is required. |
| Analytics | M16 owns metric definitions, progress/rating aggregation, privacy and projections | Reads Course/Lab/Assessment/Contest/Certificate and other owner records | ANA-D01–D23; Roadmap/Progress/Rating source model missing |
| State machines | M17 documents lifecycle ownership and cross-cutting transition invariants; owner module remains domain authority | M18 provides retry/ordering/concurrency/partial-failure mechanics | FSM-D01–D25 and missing status fields |
| Edge/failure handling | M18 owns shared error, idempotency, retries, outbox/DLQ, degraded dependency, health/readiness and recovery | Shared by Modules 1–17 | ERR-D01–D32 and missing target outbox/recovery model |

## 2. Durable event contract is not yet a complete target model

Several adopted owner modules rely on durable events:

- M6 SUBMIT-D03/D05/D24 needs async outbox/worker and committed accepted/started/graded/failed/rejudge events.
- M7 EVAL-D22 emits SubmissionGraded after aggregate commit and dedupes eventId/runId.
- M8 LAB-D35 requires durable outbox, at-least-once delivery and consumer dedupe.
- M9 ASMT-D31/D35 requires safe outbox events and transactional attempt/revision/result side effects.
- M13 NOTIF-F009 proposes durable owner events and stable recipient/channel dedupe, while NOTIF-D25 leaves the envelope/durability boundary open.
- M15 AUD-D07/D08/D17 leaves audit durability, dedupe and cross-module event contract open.
- M17 FSM-F012 assigns retry/replay/retention mechanics to M18.
- M18 ERR-D13/D14/D29/D30 owns dispatch/claim/acknowledgment, DLQ and replay decisions.

The target schema contains no OutboxEvent, ConsumedEvent, OutboxFailed, WebhookEvent or general delivery-attempt entity. The historical legacy outbox model is not automatically target policy. This is a P0 design and migration dependency.

## 3. Audit and notification ordering

The documents imply these distinct responsibilities:

1. The owning module commits its business state and durable event intent under its transaction contract.
2. M15 decides whether/how required audit events are durably recorded and who may read them.
3. M13 decides recipient resolution and in-app/email/realtime delivery.
4. M18 governs retry, idempotency, partial failure, DLQ and replay.
5. M16 consumes approved safe summaries for metrics and read models.

A notification channel failure must not reverse an already committed business operation where the owner module defines delivery as independent. Required audit persistence failure is a separate policy and is not globally resolved.

### Explicit cross-module tension

LAB-D35 adopts fail-closed behavior for required privileged Lab audit actions if audit cannot be durably recorded. M15 AUD-D07 leaves synchronous transaction/outbox and fail-open/fail-closed policy open; M18 ERR-D20 leaves shared compensation policy open. Preserve LAB-D35 as the Lab-owned adopted baseline, but do not generalize it to every module without owner approval.

## 4. State ownership guardrails

| State-bearing concept | Owner | Cross-module guardrail |
|---|---|---|
| User/membership status | M1 | INVITED is not in supplied EntityStatus; only active user and valid active membership permit scoped action |
| College/Department/Section status | M2 | College and Subscription status are independent; inactive ancestors affect effective access |
| Plan/Quote/Subscription/Invoice/Payment/Refund | M3 | Trusted payment confirmation only; partial refund does not mark full Payment refunded; refund does not silently change Subscription |
| Course/enrollment | M4 | Enrollment is event-driven/idempotent; course completion is HOD verified; no self-enrollment v1 |
| Problem/ProblemVersion | M5 | Published content is version-pinned; archive does not delete history |
| Submission/Run | M6 | ProcessingStatus distinct from verdict; retries only before handoff under owner contract; rejudge preserves runs |
| Evaluation | M7 | Infrastructure/incomplete outcomes are recoverable failures, not Wrong Answer |
| Lab | M8 | Lab revision pins ProblemVersion/policy; best and latest attempt remain distinct; CourseEnrollment.completedAt is not Lab completion |
| Assessment | M9 | Explicit Start consumes attempt; server deadline; pending infrastructure outcome remains FINALIZING/RECOVERY_REQUIRED |
| Group/GroupMember | M10 | Group scope/membership policy remains open; Group link alone is not Contest participation or score |
| Contest | M11 | Status/isActive precedence, registration, scoring, tie and paid entry remain open |
| Certificate | M12 | Eligibility, issue/revoke/reissue and template lifecycle remain open |
| Notification | M13 | Notification.isRead is inbox state, not delivery state |
| Ticket | M14 | TicketStatus enum is not a transition graph |
| Audit | M15 | Audit record is distinct from application log/metric; actor/subject/target separation, target-resource visibility and strict per-event metadata allowlist/default-deny policy adopted; scope persistence/history and durability remain unresolved |
| Analytics | M16 | Derived metrics do not replace owner state; skipped steps cannot imply academic completion |
| Shared recovery | M18 | Retry/delivery state must not override owning domain status/verdict |

## 5. Integration gates

- Define one versioned event envelope with eventId, producer/aggregate identity, event type/version, occurredAt, safe payload projection and correlation context; confirm any College/tenant field and classification.
- Define owner transaction plus outbox rules, consumer dedupe and acknowledgment boundary, including partial multi-consumer success.
- Define audit linkage and failure policy by action class; preserve LAB-D35 without making it global.
- Define Notification dedupe per recipient/channel and delivery history model, or explicitly decide not to persist it.
- Define analytics ingestion/rebuild/idempotency only after metric and source-of-truth decisions are adopted.
- Keep provider webhooks separate from internal events; enforce SUB-D30 secret/signature fail-closed and SUB-D34 provider-event uniqueness.


## 6. Shared event and recovery contract — proposed architecture baseline

**Status:** Cross-module requirements are consolidated here as a design proposal. This section is not an adopted AUD-D07/D08 decision, does not close M13/M17/M18 decisions, and does not approve schema changes or implementation.

### 6.1 Ownership boundaries

| Responsibility | Owner | Boundary |
|---|---|---|
| Business record and domain state | Owning domain module (M1–M14, M16) | The owner validates the action, owns the authoritative record/state, and decides whether an event is required. Consumers must not rewrite the owner's domain state. |
| Internal event production | Owning module + shared event infrastructure | Event intent must be tied to the owner's committed business operation under the transaction model eventually approved. |
| Event envelope and consumer delivery mechanics | Shared architecture, coordinated by M18 | One versioned contract for identity, schema version, correlation, dispatch, acknowledgment, duplicate delivery and recovery. |
| Audit event taxonomy, attribution, visibility and retention | M15 | The audit record is distinct from application logs, metrics and notification delivery. M15 decides which events are audited and who may view them. |
| Recipient resolution and notification delivery | M13 | Notifications consume committed owner events; recipient/channel delivery state is not the source of truth for the business operation. |
| Lifecycle transitions and transition history ownership | M17 framework + domain owner | M17 governs shared transition invariants; the domain owner remains authoritative for its business state and allowed transitions. |
| Retry, dedupe, DLQ, replay, health and recovery | M18 | Recovery mechanics must not overwrite or reinterpret the owning module's business status, verdict or result. |

### 6.2 Candidate event envelope

Use one versioned internal envelope. The following are candidate logical attributes for architecture review, not approved database columns or final wire names:

| Attribute | Purpose | Status |
|---|---|---|
| `eventId` | Stable unique event identity across redelivery and replay | Required by cross-module dedupe needs; exact generation/storage contract open |
| `eventType` | Domain event name | Required concept; catalogue is owner-maintained and not yet complete |
| `schemaVersion` | Payload/envelope compatibility | Proposed shared contract |
| `producerModule` | Identifies the authoritative producer | Proposed shared contract |
| `aggregateType` + `aggregateId` | Identifies the owner record whose state changed | Proposed; exact aggregate/version rules open |
| `occurredAt` | Owner event time in a consistent timezone/format | Proposed shared contract |
| `correlationId` | Links work across a request/workflow | Cross-module need identified; exact propagation rules open |
| `causationId` | Links an event to the event/command that caused it | Optional candidate; adoption open |
| `payload` | Minimal data required by the named consumer(s) | Must obey AUD-D06: per-event allowlist, default deny, data minimization and prohibited-secret exclusion |
| Actor/subject/target context | Supports attribution where required | Must preserve AUD-D04 semantics; exact context encoding remains AUD-D17/open |

Do not treat a tenant or College identifier inside a message as authorization. Consumers must resolve access and ownership using trusted persisted relationships. For audit visibility, AUD-D05 uses affected target-resource scope bounded by the viewer's active membership; actor/subject scope is not a shortcut.

### 6.3 Candidate transactional outbox flow

**Recommended candidate for architecture review — not approved as the global policy:**

1. The owner validates the command and current resource scope.
2. In one database transaction, the owner persists the business state change and a durable outbox intent for each required internal event.
3. If that database transaction/outbox write fails, the business write does not commit.
4. After commit, a dispatcher claims and publishes pending outbox records. Queue or consumer unavailability delays delivery; it does not erase the already committed outbox intent.
5. A consumer validates the envelope and processes it idempotently. The consumer commits its own side effects and its event-consumption/dedupe record atomically where they share a database.
6. Acknowledge delivery only after the consumer's durable commit. Redelivery is expected; consumers must not depend on exactly-once transport.
7. Failed delivery remains observable and retryable. Exhaustion/DLQ thresholds, backoff schedule, claim lease, ordering, retention and replay authorization remain M18 architecture decisions.

This candidate separates **business commit** from **downstream delivery** while preserving durable intent. It does not, by itself, settle the stricter requirement for audit actions that must not succeed unless an audit record is already durable.

### 6.4 Audit-specific durability boundary

- AUD-D01–D06 remain the adopted baseline: canonical audit field direction; central baseline plus owner event catalogues; owner-classified success/failure coverage; actor/subject/target separation; target-resource visibility bounded by viewer membership; and strict per-event allowlist/default-deny metadata.
- AUD-D07 remains open. It must decide the audit durability boundary for DB/queue failure and whether required audit persistence is synchronous, transactionally accepted through an outbox, or another owner-approved mechanism.
- AUD-D08 remains open for duplicate event handling. Stable event identity and idempotent audit consumption are candidate requirements, not a closed decision.
- AUD-D17 remains open for subject/scope/context encoding and temporal/multi-target scope representation.
- Preserve **LAB-D35**: required privileged Lab audit actions fail closed when the audit record cannot be durably recorded. This Lab-owned rule must not be generalized to every module without explicit owner approval.
- Do not silently swallow audit write, queue, transaction, timeout or acknowledgment failures. Exact producer response, retry and observability behavior must be reconciled with AUD-D07 and ERR decisions.
- D06 applies to every writer path, including interceptors/decorators, manual services, workers and provider callbacks. No raw request bodies, secrets, payment payload dumps, private source code or hidden test content.

### 6.5 Notification and provider boundaries

- Notification delivery is downstream of committed owner events. A channel failure must not reverse an already committed business operation where the owner module defines notification delivery as independent.
- `Notification.isRead` represents inbox state, not email/push/realtime delivery state.
- Recipient/channel dedupe, delivery attempts, channel ordering, failure status and delivery history remain NOTIF-D decisions.
- External payment-provider webhooks are not internal domain events. Provider signature verification and provider-event uniqueness remain Module 3 requirements; provider callback retry/reconciliation is coordinated with M18.
- Analytics consumes approved, minimal projections after owner state commits. Analytics must not become a competing source of truth.

### 6.6 Cross-module event contract exit checklist

- [ ] Approve the event envelope fields, schema versioning and compatibility rules.
- [ ] Approve producer transaction/outbox atomicity and outbox storage/claim model.
- [ ] Approve consumer dedupe key, transaction boundary and acknowledgment semantics.
- [ ] Approve retry/backoff, ordering, dead-letter threshold, replay authorization and retention.
- [ ] Approve audit-specific durability/failure policy under AUD-D07; retain LAB-D35 without globalizing it.
- [ ] Approve duplicate audit/event behavior under AUD-D08.
- [ ] Approve audit subject/target/scope context under AUD-D17 and preserve AUD-D05 visibility rules.
- [ ] Complete each producer module's event catalogue and D06 metadata allowlist; identify consumer and payload projection.
- [ ] Reconcile notification delivery/dedupe and analytics ingestion with their owner decisions.
- [ ] Add failure-injection, duplicate, out-of-order, partial-consumer, replay and tenant-isolation QA before implementation sign-off.

**Readiness:** The owner boundaries and recommended architecture candidate are documented. Global event/outbox/audit behavior remains unapproved until the relevant product and architecture decisions are closed.
