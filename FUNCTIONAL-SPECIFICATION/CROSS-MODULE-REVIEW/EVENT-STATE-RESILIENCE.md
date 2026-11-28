# Event, State and Resilience Ownership Review

**Review ID:** DEZ-CMR-001 / Integration workstream  
**Scope:** Event producers/consumers, state authority, notification, audit and failure recovery.  
**Updated:** 16 November 2026 — transactional outbox adopted (Baseline 2026-11-11 platform rules); OWN-1.4 PostgreSQL queue, OWN-1.8 REST polling only (no WebSocket), OWN-1.9 Redis deferred, OWN-3.1 selective audit fail-closed (resolves R-C02).

## 1. Ownership map

| Domain | Canonical owner and target boundary | Downstream dependency | Remaining gate |
|---|---|---|---|
| Identity/membership and organization | M1 owns global User, membership, session and account status; M2 owns College, Department, Section and onboarding; M17 owns shared state-transition framework | M3 seat/entitlement; M13 notices; M15 audit | Membership schema; ORG-D40 and M13/15/17/18 integration |
| Billing/subscription/refund/seat | M3 owns financial state, provider authority, seat ledger and reconciliation | M13 billing notices; M15 financial audit; M17 states; M18 retries | PaymentRefund/WebhookEvent/seat schema; SUB-D30/D32/D34/D37 |
| Course/enrollment | M4 owns Course, audience, CourseEnrollment and completion | M13 notices; M15 audit; M16 reads canonical completion | Enrollment status, idempotent outbox events and COURSE-D26–D29/D40 |
| Problem/version | M5 owns Problem, TestCase and immutable ProblemVersion | M6 pins version; M7 evaluates exact snapshot; M15 audits edits; M13 availability notices | Problem.status, ProblemSection, ProblemVersion and TestCase version binding |
| Code submission | M6 owns CodeSubmission parent, SubmissionRun, JudgeRun, attempt and submission events | M7 evaluates; M4/8/9/11 validate context; M13 notices; M15 audits privileged raw/rejudge; M16 reads approved summaries | Option B schema and outbox tables (SUBMIT namespace migrated) |
| Evaluation | M7 owns testcase execution, deterministic aggregation, ProcessingStatus/verdict separation and SubmissionGraded after aggregate commit | M6 persists run; M8/9/11 consume score projections; M13 notices; M16 analytics | Result schema, hidden-data projections, eventId/runId dedupe |
| Labs | M8 owns LabAssignment revision, LabSubmission, deadline and score projection; M6/7 own code execution/evaluation | M10 Group links; M13 delivery; M15 audit; M16 derived progress; M18 retry | LabAssignmentRevision, LabSection, LabScoreHistory, one-to-one LabSubmission link |
| Assessments | M9 owns AssessmentRevision, AssessmentAttempt, finish/finalization, score aggregation and result release; M6/7 own execution/evaluation | M10 Group; M13 notices; M15 audit; M16 analytics; M17/18 lifecycle/recovery | Assessment revision/attempt schema, contextId and outbox/concurrency |
| Groups | M10 owns Group, GroupMember and GroupLab/GroupContest/GroupCourseProblem relationships | M4/8/9/11 check Group eligibility; M13 notices if adopted; M15 audit | GRP-D01–D17 adopted; schema |
| Contests | M11 owns Contest, participation, submission linkage, scoring, penalties, ranking and tie rules | M6/7 execution; M10 Groups; M12 certificate eligibility; M13 notices; M16 rating/analytics; M17 states | CON-D01–D28 adopted (OWN-2.10, OWN-10.1); schema |
| Certificates | M12 owns eligibility, issue/reissue, templates, artifact and verification | M4/11/16 supply candidate achievement facts; M13 notices; M15 audit; M17/18 recovery | CERT-D01–D28 adopted; OWN-3.2 lifecycle; schema |
| Notifications | M13 owns recipient resolution, Notification inbox, channels, templates and delivery | Consumes owner-module committed events | NOTIF-D01–D28 adopted (NotificationDelivery, envelope); schema; notification catalogue to be drafted (OWN-10.9) |
| Tickets | M14 owns requester/staff workflow, comments, assignment, escalation and SLA | M13 candidate notices; M15 audit; M18 retry/concurrency | TICKET-D01–D23 adopted; status/history schema and enum migration (MIG-21) |
| Audit | M15 owns canonical audit record, event taxonomy, actor/subject/target/scope, access and retention | All modules produce governed events | AUD-D01–D21 adopted (outcome column AUD-D21; AuditOutbox AUD-D07 with OWN-3.1 selective fail-closed; dedupe AUD-D08). Remaining: central audit event manifest (OWN-11.3, not yet drafted), physical schema and explicit legacy mapping. |
| Analytics | M16 owns metric definitions, progress/rating aggregation, privacy and projections | Reads Course/Lab/Assessment/Contest/Certificate and other owner records | ANA-D01–D23 adopted; Roadmap schema; KPI definitions catalogue (OWN-11.5) not yet approved |
| State machines | M17 documents lifecycle ownership and cross-cutting transition invariants; owner module remains domain authority | M18 provides retry/ordering/concurrency/partial-failure mechanics | FSM-D01–D25 adopted; central state-transition catalogue (OWN-11.4) drafted 28 Nov 2026, awaiting owner approval |
| Edge/failure handling | M18 owns shared error, idempotency, retries, outbox/DLQ, degraded dependency, health/readiness and recovery | Shared by Modules 1–17 | ERR-D01–D32 adopted (amended by OWN-1.9/3.4/8.2/8.3/11.6); physical outbox/DLQ/rate-limit tables |

## 2. Durable event contract is not yet a complete target model

Several adopted owner modules rely on durable events:

- M6 SUBMIT-D03/D05/D24 needs async outbox/worker and committed accepted/started/graded/failed/rejudge events (SUBMIT-D03/D25 WebSocket wording superseded by OWN-1.8: REST polling only).
- M7 EVAL-D22 emits SubmissionGraded after aggregate commit and dedupes eventId/runId.
- M8 LAB-D35 requires durable outbox, at-least-once delivery and consumer dedupe.
- M9 ASMT-D31/D35 requires safe outbox events and transactional attempt/revision/result side effects.
- M13 NOTIF-D16/D25 adopt durable owner events consumed idempotently with eventId+recipient+channel dedupe.
- M15 AUD-D07/D08/D17 adopt the AuditOutbox, dedupe and versioned envelope; OWN-3.1 sets selective fail-closed.
- M17 FSM-F012 assigns retry/replay/retention mechanics to M18.
- M18 ERR-D13/D14/D29/D30 owns dispatch/claim/acknowledgment, DLQ and replay decisions.

The source schema contains no OutboxEvent, ConsumedEvent, OutboxFailed, WebhookEvent or general delivery-attempt entity. The **transactional outbox is adopted** (Baseline 2026-11-11 platform rules; FSM-D14/D15; OWN-2.6) and stored in PostgreSQL, which also hosts the submission queue (`FOR UPDATE SKIP LOCKED`, renewable lease; OWN-1.4). No BullMQ, SQS or Redis job transport. The historical legacy outbox model is not target policy. The physical tables remain a P0 design and migration dependency (MIG-19).

## 3. Audit and notification ordering

The documents imply these distinct responsibilities:

1. The owning module commits its business state and durable event intent under its transaction contract.
2. M15 decides whether/how required audit events are durably recorded and who may read them.
3. M13 decides recipient resolution and in-app/email/realtime delivery.
4. M18 governs retry, idempotency, partial failure, DLQ and replay.
5. M16 consumes approved safe summaries for metrics and read models.

A notification channel failure must not reverse an already committed business operation where the owner module defines delivery as independent. Required audit persistence failure follows **OWN-3.1 selective fail-closed**.

### Former cross-module tension — resolved by OWN-3.1 (R-C02)

AUD-D07 (2026-11-11) made required audit events fail closed platform-wide, while this review and Module 15 said fail-closed must not be global. **OWN-3.1 resolves this:** privileged and security-sensitive events (privileged admin operations, role/permission changes, account activation/deactivation, subscription and seat-limit changes, and other events on a centrally managed list kept in the central audit event manifest, OWN-11.3) fail the action if the audit record cannot be stored; ordinary events proceed and go to durable, de-duplicated retry and are never silently discarded. LAB-D35 falls within the privileged class. ERR-D20 adopts transaction + outbox for same-DB effects and saga/compensation for external providers.

## 4. State ownership guardrails

| State-bearing concept | Owner | Cross-module guardrail |
|---|---|---|
| User/membership status | M1 | INVITED is not in supplied EntityStatus; membership PENDING/ACTIVE/SUSPENDED/ENDED (OWN-7.4); only active user and valid active membership permit scoped action |
| College/Department/Section status | M2 | College and Subscription status are independent; inactive ancestors affect effective access |
| Plan/Quote/Subscription/Invoice/Payment/Refund | M3 | Trusted payment confirmation only; partial refund does not mark full Payment refunded; refund does not silently change Subscription |
| Course/enrollment | M4 | Enrollment is event-driven/idempotent; course completion is HOD verified; no self-enrollment v1 |
| Problem/ProblemVersion | M5 | Published content is version-pinned; archive does not delete history |
| Submission/Run | M6 | ProcessingStatus distinct from verdict; retries only before handoff under owner contract; rejudge preserves runs |
| Evaluation | M7 | Infrastructure/incomplete outcomes are recoverable failures, not Wrong Answer |
| Lab | M8 | Lab revision pins ProblemVersion/policy; best and latest attempt remain distinct; CourseEnrollment.completedAt is not Lab completion |
| Assessment | M9 | Explicit Start consumes attempt; server deadline; pending infrastructure outcome remains FINALIZING/RECOVERY_REQUIRED |
| Group/GroupMember | M10 | GRP-D01–D17 adopted (archive, ACTIVE/LEFT/REMOVED history, optional Section per OWN-10.13); Group link alone is not Contest participation or score |
| Contest | M11 | DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, isActive removed (CON-D04); free-only (CON-D26); best-score ranking and tie-break (OWN-2.10); resultsFinalisedAt (OWN-10.1) |
| Certificate | M12 | PENDING/ISSUED/REVOKED/EXPIRED/FAILED (OWN-3.2); manual issuance from Course/Contest only (CERT-D01/D02) |
| Notification | M13 | Notification.isRead is inbox state, not delivery state |
| Ticket | M14 | TICKET-D01 graph replaces the source enum; escalation is a flag (OWN-10.12) |
| Audit | M15 | Audit record is distinct from application log/metric; AUD-D01–D21 adopted; selective fail-closed (OWN-3.1); scope persistence/history details go into the central audit event manifest (OWN-11.3) |
| Analytics | M16 | Derived metrics do not replace owner state; skipped steps cannot imply academic completion |
| Shared recovery | M18 | Retry/delivery state must not override owning domain status/verdict |

## 5. Integration gates

- Design the physical versioned event envelope (eventId, producer/aggregate identity, event type/version, occurredAt, safe payload projection, correlation context) from AUD-D17/ERR-D04/ERR-D29.
- Implement owner transaction plus outbox rules, consumer dedupe and post-commit acknowledgment (adopted), including partial multi-consumer success.
- Apply OWN-3.1 audit failure policy by event class; draft the central audit event manifest (OWN-11.3).
- Implement NotificationDelivery and eventId+recipient+channel dedupe (NOTIF-D16/D28); draft the notification catalogue (OWN-10.9).
- Implement analytics ingestion/rebuild/idempotency (ANA-D07/D14/D22) once the OWN-11.5 definitions catalogue is approved.
- Keep provider webhooks separate from internal events; enforce SUB-D30 secret/signature fail-closed and SUB-D34 provider-event uniqueness.


## 6. Shared event and recovery contract — proposed architecture baseline

**Status (16 November 2026):** The transactional-outbox approach below is **adopted** (Baseline 2026-11-11 platform rules; AUD-D07/D08; FSM-D14/D15; NOTIF-D25; ERR-D13/D14/D29/D30; OWN-2.6). Platform choices: PostgreSQL-backed queue and outbox (OWN-1.4); REST polling only, no WebSocket or Socket.IO in v1 (OWN-1.8); Redis deferred for the demo phase, PostgreSQL the only durable store (OWN-1.9). Schema and implementation are not approved by this section.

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

**Adopted flow** (Baseline platform rules: "A source mutation and its outbox record commit in one transaction. Consumers deduplicate by eventId and acknowledge after their transaction commits."):

1. The owner validates the command and current resource scope.
2. In one database transaction, the owner persists the business state change and a durable outbox intent for each required internal event.
3. If that database transaction/outbox write fails, the business write does not commit.
4. After commit, a dispatcher claims and publishes pending outbox records. Queue or consumer unavailability delays delivery; it does not erase the already committed outbox intent.
5. A consumer validates the envelope and processes it idempotently. The consumer commits its own side effects and its event-consumption/dedupe record atomically where they share a database.
6. Acknowledge delivery only after the consumer's durable commit. Redelivery is expected; consumers must not depend on exactly-once transport.
7. Failed delivery remains observable and retryable: retry max 8, exponential + jitter, max 15 minutes (ERR-D13); DLQ 90 days with audited replay (ERR-D14/D30); FOR UPDATE SKIP LOCKED + lease (ERR-D29); delivered events archive after 30 days (ERR-D21).

This flow separates **business commit** from **downstream delivery** while preserving durable intent. Audit actions in the OWN-3.1 privileged class must not succeed unless their audit record is stored.

### 6.4 Audit-specific durability boundary

- AUD-D01–D06 remain the adopted baseline: canonical audit field direction; central baseline plus owner event catalogues; owner-classified success/failure coverage; actor/subject/target separation; target-resource visibility bounded by viewer membership; and strict per-event allowlist/default-deny metadata.
- **AUD-D07 (adopted, amended by OWN-3.1):** AuditOutbox commits in the same PostgreSQL transaction as each audit-requiring mutation. **Selective fail-closed:** privileged/security-sensitive events on the managed list fail the action when the audit record cannot be stored; ordinary events proceed and go to durable, de-duplicated retry. The global "fail closed for required audit events" wording of 2026-11-11 is superseded.
- **AUD-D08 (adopted):** UUID eventId; same ID + same payload hash is idempotent; same ID + different payload is rejected, quarantined and alerted.
- **AUD-D17 (adopted):** versioned envelope; temporal/multi-target scope details go into the central audit event manifest (OWN-11.3, not yet drafted).
- **LAB-D35** falls within the OWN-3.1 privileged class.
- Do not silently swallow audit write, queue, transaction, timeout or acknowledgment failures.
- D06 applies to every writer path, including interceptors/decorators, manual services, workers and provider callbacks. No raw request bodies, secrets, payment payload dumps, private source code or hidden test content.

### 6.5 Notification and provider boundaries

- Notification delivery is downstream of committed owner events. A channel failure must not reverse an already committed business operation where the owner module defines notification delivery as independent.
- `Notification.isRead` represents inbox state, not email/push/realtime delivery state.
- Recipient/channel dedupe, delivery attempts and status follow NOTIF-D13/D16/D28 (adopted). Channels: in-app plus Amazon SES email (OWN-10.8, OWN-12.3; sender `no-reply@dezprox.com`, OWN-12.3a); no WebSocket, SMS or browser push in v1 (OWN-1.8, NOTIF-D11).
- External payment-provider webhooks are not internal domain events. Provider signature verification and provider-event uniqueness remain Module 3 requirements; provider callback retry/reconciliation is coordinated with M18.
- Analytics consumes approved, minimal projections after owner state commits. Analytics must not become a competing source of truth.

### 6.6 Cross-module event contract exit checklist

- [x] Event envelope direction adopted (AUD-D17, ERR-D04/D23, ANA-D22); [ ] physical field list and compatibility rules.
- [x] Producer transaction/outbox atomicity and PostgreSQL storage/claim model adopted (FSM-D15, ERR-D29, OWN-1.4); [ ] physical tables.
- [x] Consumer dedupe and post-commit acknowledgment adopted (Baseline platform rules).
- [x] Retry/backoff, dead-letter, replay authorization and retention adopted (ERR-D13/D14/D21/D30).
- [x] Audit durability/failure policy adopted (AUD-D07 as amended by OWN-3.1).
- [x] Duplicate audit/event behavior adopted (AUD-D08).
- [x] Audit subject/target/scope context adopted (AUD-D17, AUD-D05); [ ] temporal/multi-target details in the central audit event manifest (OWN-11.3).
- [ ] Complete each producer module's event catalogue and D06 metadata allowlist; identify consumer and payload projection.
- [ ] Reconcile notification delivery/dedupe and analytics ingestion with their owner decisions.
- [ ] Add failure-injection, duplicate, out-of-order, partial-consumer, replay and tenant-isolation QA before implementation sign-off.

**Readiness:** The owner boundaries and the adopted event/outbox/audit policy are documented. Physical design, the central audit event manifest (OWN-11.3), the notification catalogue (OWN-10.9), implementation and executed QA remain outstanding; the platform is not implementation-ready.
