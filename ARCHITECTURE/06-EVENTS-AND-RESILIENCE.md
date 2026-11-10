# 06 — Events, Queues and Resilience

**Status:** Proposed architecture candidate. Global event, audit, notification and recovery decisions remain open in the source review.

## 1. What should be asynchronous

Use workers for slow, retryable, bursty or external-provider work: code execution, evaluation orchestration, notification delivery, certificate rendering, analytics projection rebuilds and scheduled maintenance.

Do not queue every internal method. Short operations that must complete within one owner transaction are simpler as in-process application calls.

## 2. Distinguish the concepts

- **Domain event:** a fact that an owner module committed.
- **Job/command:** work requested of a worker.
- **Delivery record:** queue/provider dispatch and attempt state.

A job can be retried. A committed business fact must not be undone merely because a downstream message failed.

## 3. Candidate transactional outbox flow

```mermaid
flowchart LR
 CMD[Owner command] --> TX[Owner transaction]
 TX --> BIZ[(Business state)]
 TX --> OUT[(Proposed outbox intent)]
 OUT --> DISP[Dispatcher]
 DISP --> Q[Queue]
 Q --> CON[Consumer / worker]
 CON --> DEDUPE[(Consumer dedupe)]
 CON --> SIDE[Owner-approved side effect]
 SIDE --> ACK[Acknowledge after durable commit]
 CON --> RETRY[Retry / dead-letter path]
```

The candidate is to persist the business change and durable event intent in one database transaction, then dispatch later. This addresses the dual-write gap between committing the database and publishing a queue message. Delivery remains at-least-once; consumers must be idempotent. Exactly-once transport must not be assumed.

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
 PENDING --> CLAIMED: dispatcher claims
 CLAIMED --> PUBLISHED: broker accepted
 CLAIMED --> PENDING: lease expires
 PUBLISHED --> CONSUMED: consumer commits and ack
 PUBLISHED --> RETRY_WAIT: transient failure
 RETRY_WAIT --> PUBLISHED: retry
 RETRY_WAIT --> DEAD_LETTER: threshold reached
 DEAD_LETTER --> PUBLISHED: authorized replay
```

Conceptual states only. M18 must decide exact claim/lease/ack/replay behavior before implementation.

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

Reference: [BullMQ idempotent jobs](https://docs.bullmq.io/patterns/idempotent-jobs).

## 7. Retries and dead letters

The policy must define retryable/permanent failures, exponential backoff and jitter, maximum attempts/age, visibility lease, concurrency, rate limits, ordering, poison-message handling, DLQ retention, replay authorization and audit. Validation/authentication failures should not retry indefinitely.

References: [BullMQ retries](https://docs.bullmq.io/guide/retrying-failing-jobs), [BullMQ workers](https://docs.bullmq.io/guide/workers).

## 8. Source-specific owner constraints

- M6 requires asynchronous submission processing and lifecycle events.
- M7 requires deterministic aggregation and dedupe by event/run identity.
- M8 LAB-D35 adopts fail-closed behavior for required privileged Lab audit actions if the audit record cannot be durably recorded.
- M13 event envelope/delivery history/dedupe decisions remain open.
- M15 AUD-D07 audit durability/failure policy remains open; AUD-D08 duplicate handling and AUD-D17 scope/context encoding remain open.
- M17 assigns retry/replay/retention mechanics to M18.
- M18 owns shared recovery mechanics but must not overwrite the domain owner's status/verdict.

**Do not generalize LAB-D35 to every module.** Preserve it as a Lab-owned adopted rule until each other module has an explicit decision.

## 9. Failure behavior matrix

| Failure | Required architectural response |
|---|---|
| Queue unavailable before durable intent | Follow owner transaction policy; no false success |
| Queue unavailable after intent commit | Keep pending intent observable; retry dispatch |
| Worker crashes before side effect | Re-delivery after lease/visibility timeout |
| Worker crashes after side effect before ack | Duplicate delivery expected; dedupe prevents duplicate local effect |
| Judge0 timeout | Recoverable processing failure, not Wrong Answer |
| Notification provider outage | Retry delivery separately; do not reverse committed owner state where notification is downstream |
| Audit write failure | Apply action-specific approved policy; retain Lab fail-closed rule |
| Unknown event schema version | Reject/quarantine safely |
| Duplicate/out-of-order event | Dedupe plus owner version/transition rules |

## 10. Queue technology decision

The application repository documents Redis/ioredis, but that alone does not establish a complete durable queue implementation. BullMQ is a candidate if Redis is retained. Validate persistence, managed-service capabilities, concurrency, ordering, rate limits, queue age, retry, monitoring and recovery before selection. Do not introduce Kafka simply because the system has many modules.

## 11. Approval checklist

- [ ] Versioned event envelope and compatibility.
- [ ] Owner transaction/outbox atomicity and storage.
- [ ] Dispatcher claim/lease and consumer ack.
- [ ] Consumer dedupe key and transaction boundary.
- [ ] Retry/backoff/order/DLQ/replay/retention.
- [ ] M13 delivery state and recipient/channel dedupe.
- [ ] M15 AUD-D07/D08/D17.
- [ ] M17/M18 lifecycle and recovery.
- [ ] Producer catalogues and payload allowlists.
- [ ] Duplicate, ordering, partial-failure and replay QA.
