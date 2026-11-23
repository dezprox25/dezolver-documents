# 06 — Events, Queues and Resilience

**Status:** Transactional outbox **adopted** (FSM-D15, AUD-D07, NOTIF-D25, ERR-D13/D14/D20/D21; demo persistence OWN-2.6). Queue technology decided: PostgreSQL-backed queue (OWN-1.4). Audit failure policy decided: selective fail-closed (OWN-3.1). Remaining detail (event catalogue, audit event manifest, state-transition catalogue) is drafted by the agent for approval (OWN-10.9, OWN-11.3, OWN-11.4). See [Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md).

## 1. What should be asynchronous

Use workers for slow, retryable, bursty or external-provider work: code execution, evaluation orchestration, notification delivery, certificate rendering, Problem bulk import (platform worker, OWN-14.1), Judge0 cleanup after results are persisted (submission worker, OWN-13.8), analytics projection rebuilds and scheduled maintenance.

Do not queue every internal method. Short operations that must complete within one owner transaction are simpler as in-process application calls.

## 2. Distinguish the concepts

- **Domain event:** a fact that an owner module committed.
- **Job/command:** work requested of a worker.
- **Delivery record:** queue/provider dispatch and attempt state.

A job can be retried. A committed business fact must not be undone merely because a downstream message failed.

## 3. Transactional outbox flow (adopted)

```mermaid
flowchart LR
 CMD[Owner command] --> TX[Owner transaction]
 TX --> BIZ[(Business state)]
 TX --> OUT[(Outbox rows in PostgreSQL)]
 OUT --> CON[Worker claims rows with lease]
 CON --> DEDUPE[(Consumer dedupe)]
 CON --> SIDE[Owner-approved side effect]
 SIDE --> ACK[Mark complete after durable commit]
 CON --> RETRY[Retry / dead-letter path in PostgreSQL]
```

The adopted rule (FSM-D15, NOTIF-D25) is to persist the business change and the outbox event in one PostgreSQL transaction, then have a worker claim and process it later. There is no external broker: the outbox and queue tables live in PostgreSQL (OWN-1.4). This addresses the dual-write gap between committing the database and publishing a queue message. Delivery remains at-least-once; consumers must be idempotent. Exactly-once transport must not be assumed.

Reference: [AWS transactional outbox pattern](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html).

## 4. Proposed event envelope

These are conceptual attributes for review, not approved DB columns or final wire names.

| Attribute | Purpose |
|---|---|
| eventId | Stable identity for dedupe/replay |
| eventType | Owner-defined event name |
| schemaVersion | Compatibility |
| producerModule | Authoritative producer |
| aggregateType / aggregateId | Owner record identity |
| occurredAt | Event time |
| correlationId | End-to-end workflow correlation |
| causationId | Optional event/command that caused it |
| payload | Minimal consumer-specific safe projection |

Actor/subject/target context must preserve M15 semantics. A College/tenant identifier inside a message is not authorization; consumers reload trusted relationships.

## 5. Candidate message lifecycle

```mermaid
stateDiagram-v2
 [*] --> PENDING
 PENDING --> CLAIMED: worker claims (SKIP LOCKED, lease)
 CLAIMED --> PENDING: lease expires
 CLAIMED --> CONSUMED: consumer commits and marks complete
 CLAIMED --> RETRY_WAIT: transient failure
 RETRY_WAIT --> PENDING: retry due
 RETRY_WAIT --> DEAD_LETTER: threshold reached
 DEAD_LETTER --> PENDING: authorized replay
```

Conceptual states only; with a PostgreSQL queue there is no separate "published to broker" step. Adopted parameters: renewable 30-second lease (ERR-D28); up to 8 retries with exponential backoff and jitter, max 15 minutes (ERR-D13); DLQ rows kept 90 days, delivered outbox archived after 30 days (ERR-D14, ERR-D21). Exact state names follow the agent-drafted state-transition catalogue (OWN-11.4).

## 6. Consumer idempotency

Recommended sequence:
1. Validate event type, version and payload.
2. Begin consumer-local transaction.
3. Insert/claim dedupe record with a unique event key.
4. If already processed, return duplicate success without repeating the effect.
5. Apply consumer-owned side effect.
6. Commit.
7. Acknowledge only after durable commit.

External provider calls need provider idempotency where available and explicit reconciliation because the DB and external provider cannot normally be committed atomically.

## 7. Retries and dead letters

The policy must define retryable/permanent failures, exponential backoff and jitter, maximum attempts/age, lease duration, concurrency, rate limits, ordering, poison-message handling, DLQ retention, replay authorization and audit. Validation/authentication failures should not retry indefinitely. Adopted values: ERR-D13 (max 8 retries, max 15 minutes backoff), ERR-D14 (DLQ 90 days, authorized and audited replay), ERR-D21, ERR-D28 (30-second renewable lease). Submission runs additionally follow OWN-8.2 (120 s per test case from Judge0 processing start; 15-minute hard cap) and OWN-8.3 (one automatic recovery run for operational failures).

Reference: [PostgreSQL `SELECT … FOR UPDATE SKIP LOCKED`](https://www.postgresql.org/docs/17/sql-select.html#SQL-FOR-UPDATE-SHARE).

## 8. Source-specific owner constraints

- M6 requires asynchronous submission processing and lifecycle events.
- M7 requires deterministic aggregation and dedupe by event/run identity.
- M8 LAB-D35 adopts fail-closed behavior for required privileged Lab audit actions if the audit record cannot be durably recorded.
- M13 consumes the outbox idempotently (NOTIF-D25); the notification catalogue is agent-drafted for approval (OWN-10.9).
- M15 audit failure policy is **selective fail-closed** (OWN-3.1): privileged and security-sensitive events on a centrally managed list fail the action if the audit record cannot be stored; ordinary events go to durable, de-duplicated retry and are never silently discarded. The audit event manifest is agent-drafted for approval (OWN-11.3).
- M17 assigns retry/replay/retention mechanics to M18.
- M18 owns shared recovery mechanics but must not overwrite the domain owner's status/verdict.

LAB-D35 is consistent with OWN-3.1; do not extend fail-closed beyond the OWN-3.1 managed list.

## 9. Failure behavior matrix

| Failure | Required architectural response |
|---|---|
| Queue unavailable before durable intent | Follow owner transaction policy; no false success |
| Queue unavailable after intent commit | Keep pending intent observable; retry dispatch |
| Worker crashes before side effect | Re-delivery after lease/visibility timeout |
| Worker crashes after side effect before ack | Duplicate delivery expected; dedupe prevents duplicate local effect |
| Judge0 timeout | Recoverable processing failure, not Wrong Answer |
| Notification provider outage | Retry delivery separately; do not reverse committed owner state where notification is downstream |
| Audit write failure | Selective fail-closed per OWN-3.1; otherwise durable de-duplicated retry |
| Unknown event schema version | Reject/quarantine safely |
| Duplicate/out-of-order event | Dedupe plus owner version/transition rules |

## 10. Queue technology decision

**Decided: PostgreSQL-backed queue** (OWN-1.4): workers claim rows with `FOR UPDATE SKIP LOCKED` and a renewable lease; no SQS, no BullMQ for jobs. Submissions are claimed **round-robin per College**, FIFO within a College, skipping Colleges with nothing pending; no weights in the pilot, with the design kept extensible to weighted fair queuing (OWN-3.4, ERR-D12/D28). Two workers consume it: the submission worker and the platform worker (OWN-1.7). Redis is deferred and is not a job transport (OWN-1.9). Do not introduce Kafka simply because the system has many modules.

## 11. Approval checklist

- [ ] Versioned event envelope and compatibility.
- [x] Owner transaction/outbox atomicity and storage (adopted; PostgreSQL).
- [ ] Worker claim/lease and completion implemented per ERR-D28 and OWN-3.4.
- [ ] Consumer dedupe key and transaction boundary.
- [ ] Retry/backoff/order/DLQ/replay/retention.
- [ ] M13 delivery state and recipient/channel dedupe.
- [ ] M15 audit event manifest (OWN-11.3) under selective fail-closed (OWN-3.1).
- [ ] M17/M18 lifecycle and recovery.
- [ ] Producer catalogues and payload allowlists.
- [ ] Duplicate, ordering, partial-failure and replay QA.
