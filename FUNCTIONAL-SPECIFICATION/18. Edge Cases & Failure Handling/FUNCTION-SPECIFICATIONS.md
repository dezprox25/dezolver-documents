# Module 18 — Edge Cases & Failure Handling: Function-Level Specifications

**Document ID:** EDGE-FAILURE-FUNCTIONS-001 | **Version:** 0.3 | **Status:** Source-first draft; ERR-D01–D32 adopted (2026-11-11) and amended by OWN-1.9/3.4/8.2/8.3/11.6/12.15 (2026-11-16)  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> Historical behavior is separately labelled from target requirements. The archived backend/frontend snapshots were rechecked at the commits named in the Module 18 README. Modules 1, 3, 6, 7 and 9 have adopted target rules that take precedence over legacy behavior. All other unapproved policy remains decision-bound.

## Adopted decisions applied (2026-11-16)

The [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over the function blocks below (OWN-1.12); see the Module 18 README §9 for the full ERR decision log.

| Function | Adopted rule |
|---|---|
| ERR-F001 | ERR-D01–D03: safe envelope `code`/`message`/`requestId`/allowlisted `details`; HTTP 400/401/403/404/409/413/422/429/502/503/504 mapping; no stack, SQL, provider payload or secrets |
| ERR-F002 | ERR-D04 UUID X-Request-Id propagated through HTTP/outbox/worker/Judge0; ERR-D17 /health/live and /health/ready |
| ERR-F003 | ERR-D05–D07/D25: Idempotency-Key 16–128 printable ASCII, atomic PostgreSQL reservation, 24 h replay, changed payload 409; submissions SUBMIT-D10 and OWN-3.7 |
| ERR-F004 | ERR-D10/D11; PostgreSQL-backed atomic counters, no Redis in the demo phase (OWN-1.9); defaults (OWN-11.6): authenticated user 300/min; unauthenticated IP 60/min; public certificate verification 20/min per IP; Group join 10/hour per Student; new tickets 10/day per user; server-side, atomic, configurable without code changes; HTTP 429 with Retry-After; stricter limits for authentication, invitation and other sensitive endpoints |
| ERR-F005 | OWN-3.4/OWN-12.15: bounded execution concurrency; round-robin across Colleges when claiming submissions; FIFO within a College; skip Colleges with nothing pending; no weights in the pilot; ERR-D28 30-second renewable lease; missing College quarantined |
| ERR-F006 | ERR-D13 retry max 8, exponential + jitter, max 15 minutes; ERR-D14 DLQ 90 days; ERR-D29 FOR UPDATE SKIP LOCKED + lease, ack after consumer commit; ERR-D30 audited replay |
| ERR-F007 | Redis deferred (OWN-1.9); ERR-D08/D09 apply only once Redis is added, as cache/coordination only |
| ERR-F008 | ERR-D16 pool budget; ERR-D31 migration/startup failure blocks readiness |
| ERR-F009 | ERR-D15; OWN-8.2 120 s per test case from processing start in Judge0 plus a 15-minute hard cap from dispatch (queue wait never counts); OWN-8.3 one automatic recovery run once Judge0 is healthy, then resubmission without consuming an attempt; operational failures never Wrong Answer/Runtime Error/TLE |
| ERR-F010 | ERR-D18/D32 single-flight refresh, all waiters settle, Idempotency-Key preserved |
| ERR-F011 | OWN-3.1 selective fail-closed for audit; notification delivery independent of source commit |
| ERR-F012 | ERR-D21 delivered outbox archived after 30 days; DLQ 90 days unless held |

## Adopted decisions applied (2026-11-23)

Section 12 of the [addendum](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (Sessions 13 and 14) wins over earlier sections and over the function blocks below.

| Function | Adopted rule |
|---|---|
| ERR-F001 | OWN-14.3: the planner produces a complete **error-code catalogue** (code, HTTP status, safe message, endpoints) together with the OpenAPI contract in Step 2, for Product Owner approval, within the ERR-D01–D04 envelope and the ERR-D02 HTTP mapping; until it is approved no code list is final (added by OWN-14.3, 2026-11-23) |
| ERR-F003 | OWN-13.10: idempotency is **mandatory** for submissions, payments, refunds, bulk imports (OWN-14.1) and other duplicate-sensitive operations; ordinary updates use **optimistic concurrency** (version check; HTTP 409 when the version is stale, ERR-D02). Extends OWN-3.7; consistent with ERR-D05/D06 (added by OWN-13.10, 2026-11-23) |
| ERR-F005 / ERR-F008 | OWN-14.2: demo load-test target **500 active users and 150 simultaneous submission requests**. The proposed infrastructure is **provisional** until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency: API 2 tasks × 1 vCPU/2 GiB; RDS `db.t4g.medium` or larger; Judge0 on one compute-optimised host of ≥ 8 vCPU. Extends OWN-5.4/OWN-12.15 (bounded concurrency, per-College round-robin, p95 proven by test) (added by OWN-14.2, 2026-11-23) |

## Adopted decisions applied (2026-11-23, Session 15)

Section 13 of the [addendum](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (Session 15) wins over earlier sections and over the function blocks below. These approvals do not authorise implementation or SQL execution.

| Function | Adopted rule |
|---|---|
| ERR-F001 | Two owner-decided codes must be included in the Step 2 error-code catalogue (OWN-14.3), both HTTP 409 conflict under ERR-D02: **`DUPLICATE_IMPORT`** — the same bulk-import file (content hash) uploaded into the same College + Department after a successful import; safe `details` reference only the existing job (OWN-15.6); **`SEAT_CAPACITY_EXCEEDED`** — Student reactivation while no seat is available (OWN-15.3); whether other seat-capacity conflicts reuse this code is set in the catalogue. Neither response exposes file contents, test data or other Students' details (added by OWN-15.3/15.6, 2026-11-23) |
| ERR-F003 | `DUPLICATE_IMPORT` is a business duplicate rule on file content, separate from idempotency: same Idempotency-Key + same payload within 24 hours still replays the original outcome (ERR-D07/D25); a new key, or a key older than 24 hours, with a file already imported successfully into that target returns `DUPLICATE_IMPORT`; after a failed job the same file is accepted as a new job. Seat checks for reactivation are atomic and concurrency-safe (OWN-7.2): two concurrent reactivations for the last seat produce one success and one `SEAT_CAPACITY_EXCEEDED` (added by OWN-15.3/15.6, 2026-11-23) |

## Shared resilience principles

- Run owner-module authentication, permission, tenant/College scope and domain guards before shared retry handling.
- Classify failures; never retry a permanent business rejection as a transient infrastructure error.
- For a mutation with uncertain outcome, reconcile authoritative database/provider state before executing another logical operation.
- Retries must retain the same operation identity and payload fingerprint; a new request UUID is not automatically the same logical operation.
- Use at-least-once delivery only with durable consumer idempotency; do not promise exactly-once effects from a queue or outbox alone.
- Keep source-domain commit, event publication, recipient notification, audit, and external channel delivery as distinct outcomes.
- Apply failure behavior by operation class and dependency state. Redis is not deployed in the demo phase (OWN-1.9); safety controls are PostgreSQL-backed.
- Redact secrets and protected payloads from API errors, logs, events, metrics and replay tools.
- Target retry counts, deadlines, rate quotas, leases and retention are owner decisions, not copied legacy constants.

## Evidence crosswalk

| Mechanism | Archived source verification | Target source/owner contract |
|---|---|---|
| API error filter | GlobalErrorFilter explicitly maps Prisma P2002/P2025 only; error envelope includes requestId | ERR-D01–D04 adopted; owner modules may define specific 403/404 behavior |
| Mutation idempotency | Optional key, GET then SET, userId/anonymous key, 30s processing and 24h response-body TTL | Module 6 SUBMIT-D10 is normative for submissions: 16–128 printable ASCII, Student/context scope, same-payload replay 24h, changed payload 409 |
| API rate limit | Fixed 60s window and legacy plan-code quotas; null quota fallback bug | Module 1 login abuse limits and Module 6 SUBMIT-D22 submission limits are distinct; general defaults OWN-11.6, quota source M3 entitlement (ERR-D11) |
| Worker fairness | Fixed 3 counter with 60s TTL and throw/decrement edge | Module 6 SUBMIT-D22; pilot fairness is round-robin per College with bounded concurrency (OWN-3.4/12.15); no general 3-job target cap |
| Outbox | ADR says enqueue jobs; inspected dispatcher invokes ConsumerRegistry handlers directly | Modules 6/7/9/13/17 define durable event and idempotency requirements; Module 18 owns shared dispatch/recovery contract |
| DLQ | Transfer cron, swallowed failures, non-transactional replay and 30-day delete job | Module 15 audit and Module 18 ERR-D14/D21 govern approved recovery/retention; no legacy timing is target default |
| Redis | RedisService reconnect strategy returns null; BullMQ has separate retry settings | Redis deferred (OWN-1.9); ERR-D08/D09/D26 apply only once Redis is added |
| Database | Eleven Prisma clients, configured connection_limit=2 and pool_timeout=30; init errors are warned/swallowed | ERR-D16/D17/D31 adopted |
| External providers | Judge0 fetches have no explicit request timeout; Razorpay verifier accepts missing secret | Modules 3/6/7 supersede legacy: signed webhook fail-closed; submission deadline/retries/polling per SUBMIT-D11/D12 and EVAL-D19 |
| Frontend | New POST key on every request; failed refresh leaves subscribers unresolved; boundary displays thrown message | ERR-D18/D32 adopted; preserve logical key, settle waiters and keep UI-safe error presentation |

## ERR-F001 — Normalize errors into API response envelope

**Evidence:** LEGACY-SOURCE-VERIFIED GlobalErrorFilter catches all exceptions. It maps Prisma P2002 to 409 and P2025 to 404. Other Prisma codes, including P2003/P2024, fall through to generic 500. HttpException bodies with a top-level code are passed through; otherwise statusToCode maps a limited HTTP list. requestId is read from X-Request-Id or generated for the error body.  
**Actors:** API exception filter, domain services, client.

**Flow:** catch exception → classify trusted error type/code → select HTTP status under approved catalogue → redact details → attach validated request correlation → write protected diagnostic event → return stable response.

**Rules and gaps:**
- The legacy error body shape is historical, not the approved target schema.
- The inspected filter does not set an X-Request-Id response header.
- Prisma/database errors beyond the two mapped codes return generic 500.
- Error messages from providers, SQL, stack traces, credentials, tokens or hidden testcase data must never be exposed.
- The legacy rate limiter throws a nested error object; exact normalized target representation remains ERR-D01–D03.
- Status 402 for feature restriction is legacy-reported; target mapping must align with owner entitlement/error decisions, not be assumed globally.
- The complete error-code catalogue (code, HTTP status, safe message, endpoints) is produced with the OpenAPI contract in Step 2 for Product Owner approval (OWN-14.3, 2026-11-23).
- The catalogue includes HTTP 409 `DUPLICATE_IMPORT` (OWN-15.6) and HTTP 409 `SEAT_CAPACITY_EXCEEDED` (OWN-15.3) with safe messages and allowlisted details (added by OWN-15.3/15.6, 2026-11-23).

**Failure/alternate:** filter receives unknown/non-Error exception; error serialization fails; logging backend unavailable; request correlation malformed; provider returns unsafe message.  
**Acceptance:** every known error category has an approved status/code; unknown errors remain safe; diagnostics preserve correlation without leaking private values; API consumers receive a versioned response contract.  
**QA:** ERR-QA-001–008. **Decisions:** ERR-D01–D04/D23.

## ERR-F002 — Correlate requests and expose health/readiness

**Evidence:** LEGACY-SOURCE-VERIFIED frontend creates X-Request-Id per request. GlobalErrorFilter includes the request header value or a generated UUID in the error body. XRayMiddleware only opens an X-Ray segment when XRAY_ENABLED=true; it does not itself propagate an application request ID to outbox/worker payloads. Public /health checks Redis status and one platform Prisma query; /health/metrics is public.  
**Actors:** API middleware, workers, monitoring/orchestrator and support operators.

**Flow:** validate or generate request correlation → attach to response and diagnostic context → persist safe correlation with outbox/job context where approved → probe critical dependencies → return separately defined liveness/readiness/degraded status.

**Rules and gaps:**
- Correlation across HTTP → outbox → queue → consumer → provider callback requires an explicit field contract; X-Ray enablement is not proof of application-level propagation.
- Current /health does not probe every Prisma schema client; a failed client can be missed if the platform client responds.
- Redis disabled is counted as healthy by the old controller.
- A degraded JSON body still returns normal controller success unless an explicit status policy is added.
- Public metrics visibility and health detail must be approved; do not reveal internal topology or identifiers.

**Acceptance:** each logical request/event has a stable trace/correlation identity; liveness and readiness are distinguishable; readiness covers dependencies required by that process role; public diagnostics are minimized.  
**QA:** ERR-QA-009–014. **Decisions:** ERR-D04/D17/D19.

## ERR-F003 — Idempotency for mutation requests

**Evidence:** LEGACY-SOURCE-VERIFIED IdempotencyInterceptor handles POST/PUT/PATCH only when a key exists and passes a regex/length check. Missing or invalid keys bypass it. Cache key is userId or the literal anonymous plus key. It performs GET then SET, uses processing TTL 30 seconds and completed-response-body TTL 24 hours, and rejects an existing processing entry with 409. Only response body is cached; status/headers are not stored.  
**Actors:** API client, idempotency layer and owning handler.

**Target baseline:** Module 6 SUBMIT-D10 (with OWN-3.7) requires 16–128 printable ASCII characters, Student/context scope, same-payload replay for 24 hours and 409 for a changed payload. SUBMIT-D28 requires replay not to consume another attempt. Module 3 SUB-D34 requires unique logical-payment keys and gateway event IDs.

**Flow:** owner identifies the logical operation and scope → validate key/fingerprint → atomically reserve key → if completed and same fingerprint, replay approved response; if processing, return approved in-flight outcome → execute operation → persist business mutation and replay record under approved durability strategy → return result → expire only after owner-approved retention.

**Rules and gaps:**
- A GET-then-SET sequence is not an atomic reservation; simultaneous calls can both execute.
- Key namespace must bind to the owner-approved principal, tenant/College, resource/context, HTTP method/route and normalized request fingerprint as applicable.
- Same key with changed body or different logical operation must not return another operation's response.
- A 30-second processing TTL must not release a still-running operation without a lease/renewal or reconciliation strategy.
- Anonymous fallback cannot be a shared namespace.
- Idempotency is mandatory (key required, never silently bypassed) for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations; ordinary updates use optimistic concurrency with a version check and HTTP 409 on a stale version (OWN-13.10, 2026-11-23).
- Bulk import: idempotency replay (same key + same payload, 24 hours) is evaluated before the file-content duplicate rule; a repeated file after a successful import under a new or expired key returns HTTP 409 `DUPLICATE_IMPORT` referencing the existing job; after a failed job it is accepted (added by OWN-15.6, 2026-11-23).
- Response replay contract must decide body, status code, headers and sensitive-field handling.
- A post-commit timeout must reconcile the committed result rather than deleting the only key and re-running the mutation.

**Failure/alternate:** Redis unavailable/disabled; claim race; handler fails before/after commit; payload mismatch; key expires while running; same user submits same key in another College.  
**Acceptance:** one logical mutation has one durable outcome; retries return that outcome only to the same authorized scope; no unsafe duplicate side effect or response disclosure.  
**QA:** ERR-QA-015–023, ERR-QA-097–104, ERR-QA-138–139 and ERR-QA-141–143. **Decisions:** ERR-D05–D09/D25/D26; SUBMIT-D10/D28; SUB-D34; OWN-13.10; OWN-15.3/15.6.

## ERR-F004 — Enforce API rate limits and quotas

**Evidence:** LEGACY-SOURCE-VERIFIED PerTenantRateLimitGuard uses Redis INCR in a fixed 60-second bucket. Legacy map uses starter 1,000, professional 10,000, enterprise 50,000, unlimited null, direct-free null. The nullish fallback converts null quotas to the starter value; unknown plans and subscription lookup failures also default to starter. Plan quota is cached for 300 seconds and Retry-After is always 60 seconds.  
**Actors:** API guard, trusted principal/tenant and plan/entitlement service.

**Target owner boundaries:**
- Module 1 owns login abuse protection: five consecutive failed attempts per account triggers a 15-minute lockout; ten attempts per IP per 15 minutes.
- Module 6 SUBMIT-D22 owns code submission limits: 10 accepted submissions/minute and two in-flight per Student defaults and configurable tenant quotas; pilot fairness is round-robin per College (OWN-3.4).
- OWN-11.6 sets the general defaults: authenticated user 300/min; unauthenticated IP 60/min; public certificate verification 20/min per IP; Group join 10/hour per Student; new tickets 10/day per user; server-side, atomic, configurable without code changes; HTTP 429 with Retry-After; stricter limits for authentication, invitation and other sensitive endpoints. Storage is PostgreSQL-backed and atomic (OWN-1.9).
- Module 3 does not adopt the legacy named plan-code request quotas as target pricing/feature policy.

**Flow:** derive principal/tenant from trusted auth context → load relevant owner quota → perform atomic quota admission → permit or return a defined rate-limit response with accurate retry metadata → emit aggregate metrics without sensitive request bodies.

**Rules and gaps:** Global defaults are OWN-11.6; quota source is the M3 entitlement snapshot (ERR-D11). Exact burst handling and route-class mapping are engineering design choices within these defaults. Do not combine login abuse protection, submission limits, tenant capacity and generic API traffic into one counter.  
**Failure/alternate:** unknown plan, absent subscription, DB lookup fails, quota changes mid-window, Redis disabled/down, concurrent increment, boundary burst, retry metadata stale.  
**Acceptance:** only approved operation classes are limited; quota is derived from the correct owner source; concurrency cannot bypass the limit; no legacy null-to-starter bug; 429 response tells client when to retry under the approved contract.  
**QA:** ERR-QA-024–032, ERR-QA-105–109, ERR-QA-133 and ERR-QA-134. **Decisions:** ERR-D10/D11/D27; OWN-1.9/11.6; AUTH login protection; SUBMIT-D22.

## ERR-F005 — Apply tenant fairness to background jobs

**Evidence:** LEGACY-SOURCE-VERIFIED createTenantFairnessMiddleware increments a Redis counter, sets a fixed 60-second TTL when count becomes 1 and has a hardcoded maximum of 3. Missing tenant or Redis runs the job without a guard. Redis INCR failure becomes count 0. An over-cap job throws before entering the try/finally decrement.  
**Actors:** queue scheduler, worker, tenant-aware job and operations.

**Flow:** validate trusted job tenant/context → schedule by approved weighted/priority policy → acquire bounded concurrency lease/slot → execute → release/expire lease on success/failure/crash → reschedule only according to explicit retry/delay policy → observe queue age and starvation.

**Rules and gaps:**
- Max three is legacy behavior, not a target global cap.
- OWN-3.4/OWN-12.15 set pilot fairness: bounded execution concurrency, round-robin across Colleges, FIFO within a College, no weights (extensible to weighted fair queuing later); it does not authorize copying the legacy counter.
- A fixed TTL is not a renewable active-work lease for long-running jobs.
- Throwing an over-cap job does not guarantee deferral unless BullMQ retry/attempt settings explicitly provide it.
- Missing tenant context and Redis errors require a target policy, not silent unlimited execution.

**Failure/alternate:** worker crash, over-cap admission, repeated redelivery, job exceeds lease TTL, missing/forged tenant, Redis unavailable, slot release fails.  
**Acceptance:** tenant fairness prevents starvation without losing jobs; concurrency accounting is recoverable; retry/defer does not leak slots or create an infinite poison loop; workload ownership is validated.  
**QA:** ERR-QA-033–038, ERR-QA-110–112 and ERR-QA-135. **Decisions:** ERR-D12/D19/D26/D28; SUBMIT-D22; OWN-3.4/12.15.

## ERR-F006 — Dispatch outbox events and recover failures/DLQ

**Evidence:** LEGACY-SOURCE-VERIFIED ADR-0004 describes publishing to BullMQ with FOR UPDATE SKIP LOCKED, but inspected OutboxDispatcherConsumer directly invokes ConsumerRegistry handlers. It fetches up to 50 rows, polls every second when empty and increments retry_count until five. A missing handler is marked dispatched.  
The inspected DLQ job runs every five minutes, selects up to 100 failed rows, attempts an outbox_failed insert, then marks the original dispatched. Insert/update errors are caught and ignored. The schema includes lastError, but transfer code does not persist it. Replay inserts a new outbox row and then marks the failed row resolved in a separate call.  
**Actors:** business transaction, outbox dispatcher, consumer, DLQ service and authorized operator.

**Flow:** business transaction + durable outbox record → atomic dispatcher claim/lease → invoke/publish according to target architecture → record per-consumer acceptance/processing → mark event complete only when required handlers are complete → bounded retry → atomic DLQ transfer → authorized replay/reconciliation → retention after resolution/hold checks.

**Rules and gaps:**
- Outbox delivery must be treated as at-least-once unless a stronger transaction/ack protocol is proven. Consumers need stable eventId/consumerId dedupe.
- A dispatcher claim must survive beyond the SELECT statement and be safe across multiple workers.
- Missing handlers need an explicit quarantine/alert/discard policy; silent dispatched state is not assumed.
- When multiple handlers exist, success by one plus failure by another must not duplicate already-completed effects.
- A consumer's dedupe marker must not commit before a separate side effect that can fail, unless recovery/compensation is guaranteed.
- DLQ source resolution must not occur until durable failed-row transfer is confirmed. Capture safe lastError classification/correlation.
- Replay must be atomic/idempotent, retain original event identity/provenance and avoid double-replay on concurrent operator clicks.
- Operator replay is permission-protected in the archived controller, but target role/permission and audit contract remain decision-bound.

**Failure/alternate:** DB transaction lost; queue publish/ack lost; multiple dispatchers select same item; no registered handler; partial handler success; consumer dedupe marker writes but side effect fails; DLQ copy fails; replay request repeated; payload is poison; cleanup overlaps transfer.  
**Acceptance:** no silent loss; each consumer effect has an idempotency boundary; events remain recoverable until durable handoff; replay and transfer are authorized, auditable and concurrency-safe; no target retry count or retention period is guessed.  
**QA:** ERR-QA-039–049 and ERR-QA-113–120. **Decisions:** ERR-D13/D14/D19–D21/D29/D30; AUD-D07/D08; FSM-F012.

## ERR-F007 — Redis outage, degraded mode and reconnection

**Evidence:** LEGACY-SOURCE-VERIFIED RedisService uses retryStrategy returning null. Missing REDIS_URL leaves client null and JSON helpers become no-op/null. Some caller paths bypass guards when no client exists; other helper calls propagate runtime Redis exceptions. QueueModule uses a separate ioredis connection with a different retry strategy (up to three retries, then stop).  
**Actors:** Redis client, API/worker feature, operations and readiness controller.

**Flow:** classify state as disabled, connecting, ready, degraded or unavailable → list dependent feature controls → apply that feature's approved fail-open/fail-closed behavior → emit dependency metrics/alert → reconnect with bounded policy → reconcile cache/lease/dedup state → restore normal operation only after health checks pass.

**Rules and gaps:** Target: Redis is deferred for the demo phase (OWN-1.9); no safety-critical control depends on it. If Redis is added later it is cache/coordination only: cache miss is not a dependency outage, reconnect uses ERR-D09 (exponential + jitter 1–30 s), and a Redis outage bypasses only the cache (ERR-D26). BullMQ is not used (OWN-1.4).  
**Failure/alternate:** startup with no REDIS_URL, transient disconnect, Redis restart, flapping, command timeout, stale idempotency/lock key, Redis restored with expired transient data.  
**Acceptance:** reconnection and degraded state are observable; critical operations follow explicit policy; disabled and unavailable states are distinguished; recovery does not permit duplicate mutations or stale lock ownership.  
**QA:** ERR-QA-050–057 and ERR-QA-121–122. **Decisions:** ERR-D08/D09/D17/D19/D26.

## ERR-F008 — Handle database pool saturation and DB errors

**Evidence:** LEGACY-SOURCE-VERIFIED PrismaService constructs 11 schema clients, configures connection_limit=2 and pool_timeout=30 when absent, and uses Promise.allSettled during connect; connection failures are warned but do not abort initialization. The prior report's 22 number is a theoretical configured pool ceiling per process if all 11 pools reach their limit, not a measured count.  
**Actors:** API/worker, Prisma clients, database and operations.

**Flow:** acquire connection within bounded pool budget → execute transaction/query → classify constraint, pool timeout, deadlock, unavailable database and uncertain commit → retry only safe idempotent work → return safe overload/dependency response → release resources and emit diagnostics.

**Rules and gaps:** P2002/P2025 are the only explicit Prisma mappings in the legacy filter; P2003/P2024 fall through to generic 500. Per-client connection limits must be reconciled with process count and other services. A startup process must not report ready if a required schema client failed, merely because the platform schema responds.  
**Failure/alternate:** pool exhaustion, DB unavailable, one schema client fails startup, transaction deadlock, timeout after commit, connection leak, concurrent transaction conflict.  
**Acceptance:** total connection budget is bounded; required dependencies are included in readiness; uncertain mutation outcome is reconciled before retry; errors are safely mapped; no partial business state.  
**QA:** ERR-QA-058–065 and ERR-QA-123–124. **Decisions:** ERR-D02/D16/D17/D19/D20/D31.

## ERR-F009 — Handle external service failure, timeout, retry and circuit breaker

**Evidence:** LEGACY-SOURCE-VERIFIED Judge0 client uses fetch without explicit per-request AbortSignal/timeout in the inspected calls; pollUntilDone defaults to 60 seconds. Archived RazorpayClient verifyWebhookSignature returns true when webhook secret is absent. The inspected email worker rethrows provider errors to its BullMQ processor. No target circuit-breaker threshold/reset policy is adopted.  
**Actors:** external client, worker, domain owner, provider and operations.

**Target owner rules:**
- Module 3 SUB-D30 requires signed webhook verification with configured secret and fails closed if the secret is missing/invalid.
- Module 3 SUB-D31 requires failed/time-out payment attempts to remain traceable and retriable idempotently; SUB-D34 requires unique payment/event idempotency and auditable reconciliation.
- Modules 6/7 SUBMIT-D11/D12 and EVAL-D19 govern up to three pre-handoff retries, jittered polling and post-token poll/reconcile behavior. OWN-8.2: 120 seconds per test case counted from processing start in Judge0, plus a 15-minute hard cap from dispatch; queue waiting never counts as a Student time-limit failure. OWN-8.3: operational failures get one automatic recovery run once Judge0 is healthy; if that also fails, the Student may resubmit without consuming an attempt; manual rejudge is rejected while the run or its recovery is active.
- A provider timeout after an external side effect may mean unknown outcome; query/reconcile before retrying.

**Flow:** call with bounded deadline → classify timeout, network, rate-limit, provider validation, auth/secret and permanent rejection → retry only if owner contract permits and operation identity is stable → after approved threshold apply queue fallback/circuit behavior → probe recovery → reconcile source state before resuming.

**Rules and gaps:** No old 60-second Judge0 polling value or proposed 50%/30-second circuit setting overrides Modules 6/7. No circuit-breaker adoption is implied. Payment operations must use provider/logical idempotency and signed webhook confirmation; email success/failure is a channel outcome, not a source-domain rollback.  
**Failure/alternate:** provider unavailable, rate limited, malformed response, secret absent, signature invalid, timeout with uncertain completion, duplicate callback, retry exhaustion, half-open probe failure.  
**Acceptance:** every external call is bounded; retries obey owner semantics; unsafe duplicate charges/submissions are prevented; infrastructure failures remain distinct from business verdicts; provider recovery is observable and reconciled.  
**QA:** ERR-QA-066–074, ERR-QA-125–127, ERR-QA-136 and ERR-QA-137. **Decisions:** ERR-D13/D15/D19/D20/D32; SUB-D30/D31/D34 (Module 3); SUBMIT-D11/D12; EVAL-D14/D19; OWN-8.2/8.3.

## ERR-F010 — Frontend API error, refresh and retry handling

**Evidence:** LEGACY-SOURCE-VERIFIED Axios request interceptor generates a new Idempotency-Key for each POST request and X-Request-Id for each request. On 401, concurrent requests subscribe to one refresh attempt. If that refresh fails, the leader logs out, but queued subscribers are not rejected or flushed. A replay through apiClient executes request interceptors again. The archived ErrorBoundary logs Error and component stack to console, renders Error.message and resets only local state.  
**Actors:** frontend API client, auth store, user and UI boundary.

**Flow:** parse normalized error safely → refresh token once for eligible 401 → resolve or reject every queued request → retry only an owner-approved request with original operation key/fingerprint → show domain-safe message and request correlation → let user retry only when safe → isolate render failure without exposing internal exception detail.

**Rules and gaps:**
- Do not retry 403, validation, quota or business conflict as an authentication refresh.
- Preserve the same Idempotency-Key across retry of the same logical mutation; generating a new key creates a new operation.
- Refresh failure must settle every waiting promise and clear subscriber state.
- ErrorBoundary does not handle asynchronous API errors; it must not replace API loading/error state.
- Raw Error.message and full component stack are not approved user-facing output/logging contracts.

**Failure/alternate:** multiple 401s; refresh expires; refresh endpoint also 401s; queued requests wait forever; retry generates a new key; network failure after server commit; render component fails repeatedly.  
**Acceptance:** no infinite refresh loop or unresolved request; logical mutation identity is preserved; errors are accessible, safe and actionable; retry never repeats a committed side effect unintentionally.  
**QA:** ERR-QA-075–082 and ERR-QA-128–130. **Decisions:** ERR-D01/D03/D06/D07/D18/D19/D23/D32.

## ERR-F011 — Apply cross-module edge-case and partial-failure handling

**Evidence:** target modules 1–17 provide domain-specific rules. Their owner decisions remain authoritative; this function coordinates shared transaction, retry, event, compensation and status behavior only.  
**Actors:** domain service, infrastructure, event consumer, audit/notification services and operator.

**Flow:** operation validates owner rule → perform primary write and required outbox/audit intent under owning transaction boundary → commit or roll back primary state → dispatch side effects independently where approved → reconcile uncertain/partial outcomes → notify caller with persisted outcome → record safe telemetry.

**Rules and examples:**
- Module 1 login lockout and session revocation must not be replaced by the generic API limiter.
- Module 3 payment/webhook, refund, invoice, subscription and seat operations must use idempotency and reconciliation; do not infer payment success from redirect.
- Module 6/7 infrastructure failures remain recoverable operational states, not Wrong Answer or PARTIAL verdict.
- Module 9 attempt/result state waits for terminal evaluation; infrastructure failure is not converted into zero.
- Module 13 channel delivery is distinct from source-domain commit; NotificationDelivery PENDING/SENT/RETRYING/FAILED (NOTIF-D13/D28).
- Module 14 ticket retries/concurrency follow TICKET-D23.
- Module 15 audit failure follows OWN-3.1 selective fail-closed and is always observable.
- Module 17 requires idempotent consumers for repeated outbox delivery.

**Acceptance:** every exceptional flow has an owner, authoritative state, retry/compensation boundary, safe client result and QA trace. No shared helper silently changes domain meaning.  
**QA:** ERR-QA-083–090 and ERR-QA-131–132. **Decisions:** ERR-D19/D20/D24 plus linked owner decisions.

## ERR-F012 — Archive/purge resilience records safely

**Evidence:** LEGACY-SOURCE-VERIFIED DLQ service runs a 5-minute transfer, scans up to 100 rows and deletes dispatched outbox rows older than 30 days at 05:00 Asia/Kolkata. The historical code calls this archive but executes DELETE.  
**Actors:** scheduled job, authorized operator, audit/retention owner.

**Flow:** identify records eligible under approved retention → exclude unresolved failure, replay-in-progress, legal hold, audit/financial/academic retention and unresolved references → archive/purge idempotently → record counts/outcomes → retain recovery evidence → alert on partial failure.

**Rules and gaps:** Legacy 30-day deletion is not target retention. Module 3 protects settled financial records and subscription history; Module 6/7 retain academic history per institution policy; Module 15 owns audit retention. Operational event cleanup cannot override those policies.  
**Failure/alternate:** cleanup overlaps DLQ transfer/replay; unresolved/held row selected; partial delete; archive target unavailable; retry after partial success.  
**Acceptance:** no unresolved or held record is silently lost; target retention is owner-approved; cleanup is auditable and safe to rerun.  
**QA:** ERR-QA-091–096 and ERR-QA-119–120. **Decisions:** ERR-D14/D21/D30; SUB-D38; SUBMIT-D19; EVAL-D23; AUD retention decisions.

## Function coverage

ERR-F001–ERR-F012 drafted. All 32 shared policy decisions are adopted (Baseline 2026-11-11) with the 2026-11-16 amendments. The 96 original QA cases are retained; ERR-QA-097–132 add source-regression and owner-module integration coverage; ERR-QA-133–137 (2026-11-16) cover OWN-1.9/3.4/8.2/8.3/11.6/12.15; ERR-QA-138–140 (2026-11-23) cover OWN-13.10 and OWN-14.2; ERR-QA-141–143 (2026-11-23) cover the `DUPLICATE_IMPORT` and `SEAT_CAPACITY_EXCEEDED` conflicts (OWN-15.3/15.6).
