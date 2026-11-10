# DEZOLVER — Module 18: Edge Cases & Failure Handling

**Document ID:** EDGE-FAILURE-FS-001  
**Version:** 0.3 — Module 15 AUD-D06/D07 audit contract cross-reference aligned  
**Status:** Source-first draft — scoped legacy mechanisms rechecked; target retry, idempotency, dependency, error, recovery and operational policies remain open  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Source reconstruction:** [Earlier Module 18 forensic specification](../../functional-spec-from-old%20code/module-18-edge-cases/SPECIFICATION.md)

> **Evidence caveat:** This revision independently rechecked the archived backend at commit 1225202b5f463309f22c638cf48c10001a61a6c4 and archived frontend at commit 6a4291fae561c02edba5448615317e366c241390. Directly inspected findings are labelled LEGACY-SOURCE-VERIFIED. Findings retained only from the prior forensic report remain LEGACY-SPEC-REPORTED. These snapshots are historical implementation evidence, not target approval. Adopted decisions in owner Modules 1, 3, 6, 7 and 9 take precedence; target schema, API and implementation work may still be pending.

## 1. Purpose and mission

Module 18 defines shared behavior when requests, state changes, databases, caches, queues, workers, external providers and frontend recovery paths fail or encounter unusual conditions. It coordinates predictable error handling, safe mutation retries, rate and concurrency protection, asynchronous delivery, dependency degradation, partial-commit handling, observability and recovery.

The Module 18 contract is shared infrastructure policy. It does not override domain rules owned by Modules 1–17. It must not convert a source-reported legacy setting into a target default without an owner decision.

## 2. Scope

### In scope
- Safe error response and exception-to-status mapping.
- Request/trace correlation across HTTP and asynchronous boundaries.
- Idempotency key scope, atomic reservation, payload binding and replay.
- API rate limits, abuse controls, plan quota and tenant fairness boundaries.
- Worker retry, timeout, poison-job and fairness behavior.
- Transactional outbox dispatch, consumer idempotency, dead-letter transfer and replay.
- Redis disabled/unavailable behavior and reconnection.
- Database connection-pool saturation, startup failure and readiness.
- External service timeout, retry classification, provider idempotency and circuit-breaker policy.
- Frontend token refresh, request replay, idempotency preservation and render-error recovery.
- Cross-module partial failure, compensation and reconciliation.
- Operational record retention and recoverability, coordinated with Module 15.

### Out of scope
- Domain-specific eligibility, pricing, status transitions, scoring or permissions owned by Modules 1–17.
- Infrastructure deployment topology and vendor selection.
- Exact monitoring vendor/dashboard implementation.
- Legal or financial retention periods owned by Modules 3, 12 and 15.
- Application-code remediation. This review updates documentation only.

## 3. Evidence sources

| Source | Evidence | Boundary |
|---|---|---|
| [Prior Module 18 forensic reconstruction](../../functional-spec-from-old%20code/module-18-edge-cases/SPECIFICATION.md) | Initial error, Redis, idempotency, rate-limit, fairness, outbox/DLQ, DB, health and frontend findings | Historical report; findings were selectively rechecked |
| [Archived backend snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | Error filter, idempotency interceptor, rate-limit guard, fairness guard, Redis/Prisma services, health, queue module, dispatcher, DLQ and provider workers | Historical implementation only |
| [Archived frontend snapshot](https://github.com/dezprox25/Dezolver-frontend/tree/6a4291fae561c02edba5448615317e366c241390) | Axios request/refresh interceptors and React ErrorBoundary | Historical implementation only |
| [ADR-0003 — BullMQ](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309f22c638cf48c10001a61a6c4/docs/adr/0003-bullmq-for-async.md) | Historical queue technology decision | Does not prove every worker uses a queue or that queue defaults are target policy |
| [ADR-0004 — Transactional Outbox](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309f22c638cf48c10001a61a6c4/docs/adr/0004-transactional-outbox.md) | Historical outbox design intent | Must be compared with actual dispatcher code |
| [ADR-0014 — Razorpay Webhook Idempotency](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309a61a6c4/docs/adr/0014-razorpay-webhook-idempotency.md) | Historical webhook dedupe decision | Module 3 adopted target webhook/payment requirements take precedence |
| [Schema reconstruction](../../docs/source-text/scheema.md) | Conceptual target entities and enums | Not proof of deployed constraints or complete operational schema |
| [RBAC](../../docs/source-text/RBAC.md) and [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Roles, scope, ownership and high-level workflows | Do not define global retry or status contracts by themselves |
| Modules 1–17 | Owner-module decisions, error boundaries, status transitions, event ownership, audit and notification contracts | Owner module remains authoritative for its domain |

### Evidence labels
- **TARGET-SOURCE-CONFIRMED:** present in supplied target schema, RBAC, Business Flow or owner-module specification.
- **TARGET-ADOPTED (OWNER MODULE):** explicitly adopted by the owning module; implementation may still be pending.
- **LEGACY-SOURCE-VERIFIED:** directly observed in the archived backend/frontend commits listed above.
- **LEGACY-SPEC-REPORTED:** present in the earlier forensic report but not independently verified in the scoped source pass.
- **DERIVED RISK:** consequence inferred from inspected code; a source-level risk, not an executed exploit.
- **RECOMMENDATION:** proposed target behavior, not approved.
- **TBD / DECISION REQUIRED:** no approved target policy yet.

## 4. Shared resilience contract

1. **Classify before retrying.** Separate validation/permission/business conflicts, transient dependency failure, permanent provider rejection, unknown outcome and internal defect. Do not retry a permanent error indefinitely.
2. **Do not repeat a committed mutation.** A retry of the same logical operation must carry the same operation identity and use the owning module's idempotency/deduplication contract.
3. **Treat timeout as an unknown outcome when commit/provider completion is uncertain.** Read/reconcile authoritative state before creating a second payment, submission, attempt, invoice, certificate or other side effect.
4. **Bound retries and execution time.** Retry counts, deadlines, backoff, jitter and cancellation are chosen by the owning module or an approved shared decision. Do not silently inherit old BullMQ/ioredis constants.
5. **Keep domain state and delivery state separate.** Email, WebSocket, queue or notification delivery failure must not falsely reverse or falsify a committed source-domain result.
6. **Assume asynchronous delivery can repeat.** Use stable event identity and idempotent consumers; a successful publish/ack is not proof that every downstream side effect happened exactly once.
7. **Make degraded behavior explicit per dependency and operation.** Redis disabled, Redis connection lost, DB unavailable and provider timeout are different conditions. Never apply a universal fail-open rule to authentication, idempotency, payment, tenant isolation or other integrity controls.
8. **Expose safe errors only.** Do not return SQL, stack traces, secrets, tokens, raw provider payloads, hidden testcase data or internal topology. Diagnostic detail belongs in appropriately protected telemetry.
9. **Make partial failure observable and recoverable.** Required audit events, DLQ transfers, reconciliation and other durable records must not be silently dropped.
10. **Keep health signals honest.** Liveness, readiness and degraded status are different concepts; an HTTP 200 carrying a degraded label is not automatically a readiness contract.

## 5. Functional inventory

| ID | Function | Evidence / current review status |
|---|---|---|
| ERR-F001 | Normalize errors into API response envelope | Legacy GlobalErrorFilter directly inspected; target envelope/mapping open |
| ERR-F002 | Correlate requests and expose health/readiness | Legacy health/time endpoints directly inspected; trace/readiness contract open |
| ERR-F003 | Idempotency for mutation requests | Legacy interceptor directly inspected; non-atomic claim, scope and replay gaps verified |
| ERR-F004 | Enforce API rate limits and quotas | Legacy fixed-window guard directly inspected; plan mapping defect and target quota ownership open |
| ERR-F005 | Apply tenant fairness to background jobs | Legacy fairness guard directly inspected; fixed counter/TTL hazards verified |
| ERR-F006 | Dispatch outbox events and recover failures/DLQ | Legacy dispatcher/DLQ directly inspected; ADR/implementation mismatch and recovery hazards verified |
| ERR-F007 | Redis outage, degraded mode and reconnection | Legacy Redis client and BullMQ connection settings directly inspected; behavior differs by feature |
| ERR-F008 | Handle database pool saturation and DB errors | Legacy multi-client Prisma service directly inspected; target connection/readiness policy open |
| ERR-F009 | Handle external service failure, timeout, retry and circuit breaker | Judge0, Razorpay and email paths inspected; owner-module target rules supersede legacy behavior |
| ERR-F010 | Frontend API error, refresh and retry handling | Legacy Axios and ErrorBoundary directly inspected; refresh-queue/key-preservation defects verified |
| ERR-F011 | Apply cross-module edge-case and partial-failure handling | Owner-module failure contracts reconciled; business rules remain with their owners |
| ERR-F012 | Archive/purge resilience records safely | Legacy DLQ retention job directly inspected; target retention and legal/financial policy remain open |

## 6. Verified legacy implementation observations

| Area | Directly inspected legacy behavior | Target treatment |
|---|---|---|
| Error filter | GlobalErrorFilter maps Prisma P2002 and P2025; other Prisma errors fall through to generic 500. Error body carries requestId from X-Request-Id or a generated UUID. The filter itself does not set an X-Request-Id response header. | Do not assume P2003/P2024 mappings or an exact target envelope until ERR-D01–D04 are adopted. Never leak DB details. |
| Idempotency | Header is optional; missing/invalid keys bypass interception. Cache key uses principal userId or shared anonymous namespace plus the supplied key. GET then SET are separate; processing TTL 30s; completed-body TTL 24h. | Not a safe target contract. Module 6 SUB-D10 is normative for submissions: Student/context-scoped key, request fingerprint, same-payload replay 24h, changed payload 409. |
| Rate limiter | Fixed 60-second window; legacy plan codes and 1,000/10,000/50,000 counts. A null quota for unlimited/direct-free falls through to starter due to nullish fallback. Unknown plan/lookup failure also defaults to starter. Plan cache TTL is 300s; Retry-After is always 60s. | Legacy plan tiers/quotas are not target Module 3 entitlements. Module 1 login-abuse limits and Module 6 submission limits remain distinct owner rules. |
| Tenant fairness | Counter max 3 with 60-second TTL. Missing tenant or Redis bypasses the guard. Redis INCR error becomes count 0. Over-cap throw occurs before the decrementing try/finally. | Three jobs is not a target default. Module 6 adopts weighted fair scheduling for code execution; general fairness/lease behavior remains open. |
| Redis | RedisService uses retryStrategy returning null. Its JSON operations generally propagate client errors. No configured client makes some helpers no-op; idempotency and rate-limit callers may then execute without Redis controls. BullMQ has a separate connection policy with up to three retries. | No single platform-wide fail-open claim is valid. Decide behavior by dependent feature and distinguish Redis disabled from runtime outage. |
| Outbox dispatcher | ADR-0004 says dispatch should enqueue jobs; inspected OutboxDispatcherConsumer calls registered handlers directly. It reads with FOR UPDATE SKIP LOCKED but the shown fetch is not wrapped with an explicit transaction/claim spanning processing. No registered handler is marked dispatched. Retry count is capped at five with a one-second poll loop. | Delivery/claim/ack semantics must be explicitly chosen. Assume at-least-once only with idempotent consumer protection; do not claim exactly-once delivery. |
| DLQ transfer/replay | Five-minute job scans up to 100 rows. Transfer insert and source update errors are swallowed; source may be marked dispatched even after failed DLQ insert. lastError exists in schema but is not written by the shown transfer. Replay creates a new outbox row then resolves the DLQ row in a separate call. | Do not import cron, threshold, purge schedule or replay implementation as target policy. Transfer/replay must be atomic, recoverable and operator-authorized. |
| Database | Eleven Prisma clients are constructed; each connection string is configured with connection_limit=2 and pool_timeout=30 if not already present. Startup uses Promise.allSettled and logs connection failures without aborting startup. | 22 is a theoretical configured per-process connection ceiling if every pool reaches its limit, not a measured active count. Define the deployment-wide budget and readiness contract. |
| Health | Public /health checks Redis status and only the platform Prisma client. Redis disabled is treated as healthy. The method returns a status object but does not select a non-200 status for degraded state. /health/metrics is public. | No target liveness/readiness/degraded or metrics exposure contract is established by this legacy controller. |
| Frontend | Request interceptor creates a new Idempotency-Key for every POST and a new X-Request-Id for each request. Concurrent 401 requests queue behind refresh; failed refresh does not settle queued subscribers. Replaying through apiClient executes request interceptors again, creating a fresh POST key. ErrorBoundary displays Error.message, logs to console and resets only local boundary state. | Preserve logical request identity across retry; settle all waiting requests; use safe UI messages and approved telemetry. |
| External dependencies | Judge0 client has no explicit request AbortSignal/timeout in the inspected fetch calls and pollUntilDone defaults to 60s. Razorpay signature verification returns true when webhook secret is absent. The inspected email worker rethrows provider errors to its BullMQ processor. | Module 6/7 target deadline/poll policy supersedes old behavior; Module 3 requires webhook verification to fail closed when the secret is absent/invalid. |

### Additional source-level risks

- **Idempotency reservation race:** the inspected interceptor checks a key and then writes processing in a separate operation without an atomic SET-NX/claim step. Concurrent requests can both observe no key and execute.
- **Idempotency operation collision:** the legacy cache key does not include tenant, HTTP method, route or request fingerprint. The same user/key can be reused across operations or payloads.
- **Idempotency expiry:** the 30-second processing entry is not shown being renewed while a handler runs; an operation longer than that TTL can become executable again.
- **Fairness counter leak:** an over-cap job throws before decrement runs. The 60-second key expiry is not a robust active-job lease for long-running work.
- **Outbox handler partial success:** when multiple consumers are registered and one fails, the dispatcher retries the event. Consumers that already succeeded may run again unless each has a durable idempotency boundary.
- **DLQ partial failure:** swallowed insert/update errors make the logged transfer count unreliable and can remove an event from the retry query without a durable failed-row copy.
- **Payment webhook fail-open:** the archived Razorpay client treats a missing webhook secret as valid. Module 3's target requirement explicitly fails closed.
- **Frontend retry identity:** replaying a request through apiClient runs the request interceptor again, which creates a new POST Idempotency-Key rather than preserving the original logical request key.

These are source-level findings, not production exploit demonstrations or proof that the archived system is currently deployed.

## 7. Cross-module target failure ownership

| Owner | Target failure/recovery rule that Module 18 must preserve |
|---|---|
| Module 1 — Authentication | Approved login protection: five consecutive failed attempts triggers a 15-minute account lockout; ten attempts per IP per 15 minutes. Only ACTIVE users authenticate. Module 18 must not replace these controls with the old generic tenant quota. |
| Module 2 — Organization | College/Department/Section operations require scoped integrity and no partial parentless records. College lifecycle and dependencies remain Module 2/17-owned. |
| Module 3 — Subscription & Seats | SUB-D30: signed webhook with configured secret is required; missing/invalid secret fails closed. SUB-D31: full invoice settlement only, failed/time-out attempts remain traceable and retriable idempotently. SUB-D34: unique logical-payment idempotency keys and gateway event IDs; reconciliation is retryable/auditable and cannot fabricate success. SUB-D40: transaction/optimistic concurrency prevents duplicate operations and oversell. |
| Module 4 — Course & Enrollment | HOD-confirmed completion and enrollment/withdrawal rules remain Course-owned. A retry must not create duplicate enrollment/completion effects. |
| Module 5 — Problem Management | Immutable ProblemVersion and atomic TestCase ordering/revision behavior. Submission history stays pinned to the accepted version. |
| Module 6 — Code Submission & Judge0 | SUB-D10: 16–128 printable ASCII key, Student/context-scoped; same payload replays for 24h; changed payload returns 409. SUB-D11: up to three pre-handoff retries with exponential backoff and jitter; after tokens persist, poll/reconcile only. SUB-D12: configurable 120-second default deadline and jittered 1/2/4/5-second polls. SUB-D22: 10 accepted submissions/minute and two in-flight/Student defaults, configurable tenant quotas and weighted fair scheduling. |
| Module 7 — Test Case Evaluation | EVAL-D14: incomplete/unknown/infrastructure outcomes are recoverable FAILED with null verdict/score, never a Student wrong answer. EVAL-D19 aligns retry/poll/cancel behavior with Modules 6/17/18. EVAL-D22 emits SubmissionGraded only after aggregate commit and dedupes eventId/runId. |
| Module 9 — Assessments | ASMT-D17: unresolved evaluation remains FINALIZING/RECOVERY_REQUIRED, not zero. ASMT-D18 and D35 require transactional attempt allocation, one active attempt and idempotent/optimistic concurrency. |
| Module 11 — Contests | Registration/payment/cancellation/refund and scheduler semantics remain CON decision-bound. Module 18 supplies reliability mechanisms, not a guessed Contest retry or refund rule. |
| Module 12 — Certificates | Eligibility, duplicate issue/reissue, artifact failure and retention remain CERT-owned. Renderer/QR failure must not be reported as successful issuance. |
| Module 13 — Notifications | NOTIF-F009 proposes committed source events, stable event/recipient/channel dedupe and independent channel dispatch so delivery failure does not change the source-domain result. NOTIF-D13/D16/D24–D28 remain open; do not assume a target delivery queue/schema. |
| Module 14 — Support Tickets | TICKET-D23 keeps retry/idempotency, duplicate and concurrent update behavior open. Ticket transition policy remains Module 14-owned. |
| Module 15 — Audit Logging | AUD-D06's strict per-event metadata allowlist/default-deny storage rule applies to every audit writer. AUD-F010 requires observable audit failures and no silent loss; operation-class fail-open/fail-closed and transaction/outbox durability remain AUD-D07/D08 plus Module 18 decisions. Preserve LAB-D35 as a Lab-only fail-closed rule. |
| Module 16 — Student Analytics | Aggregation is derived from canonical owner data; duplicate/out-of-order events must not double-count or produce unsupported completion/credential eligibility. |
| Module 17 — Functional State Machines | FSM-F012 requires idempotent consumers for at-least-once delivery; retries, ordering, leases, DLQ, replay, retention and partial failure are delegated to Module 18. |

**Precedence:** owner-module adopted decisions → target schema/RBAC/Business Flow → Module 18 decisions for shared resilience gaps → archived code as historical evidence. A legacy implementation or ADR does not supersede an adopted target decision.

## 8. Critical legacy defects and discrepancies

| ID | Finding | Evidence status | Target implication |
|---|---|---|---|
| ERR-DEF-01 | Redis retryStrategy returns null in RedisService | LEGACY-SOURCE-VERIFIED | Define bounded reconnect/backoff and readiness; distinguish this client from BullMQ's separate connection settings. |
| ERR-DEF-02 | Error filter explicitly maps only P2002/P2025 | LEGACY-SOURCE-VERIFIED | Target status mapping for P2003/P2024 and unknown database errors remains ERR-D02. |
| ERR-DEF-03 | Anonymous users share one idempotency namespace | LEGACY-SOURCE-VERIFIED | Never allow response replay across anonymous callers; required routes need an approved identity scope. |
| ERR-DEF-04 | Fixed-window limiter has boundary burst; null plan quota falls back to starter | LEGACY-SOURCE-VERIFIED | Algorithm and quota source need a target decision; do not reuse legacy plan values. |
| ERR-DEF-05 | DLQ transfer can swallow insert failure and still mark original dispatched | LEGACY-SOURCE-VERIFIED | Source event must remain recoverable until failed-row transfer is durably confirmed. |
| ERR-DEF-06 | Redis behavior is inconsistent: disabled helper paths bypass controls; runtime failures may throw or be swallowed depending on caller | LEGACY-SOURCE-VERIFIED | Replace blanket fail-open description with operation-specific behavior. |
| ERR-DEF-07 | Prisma connection settings are repeated across eleven clients; startup connect failures are logged but swallowed | LEGACY-SOURCE-VERIFIED | Define total connection budget, startup policy and honest readiness. |
| ERR-DEF-08 | Frontend refresh queue is not flushed/rejected on refresh failure; replay creates a new POST key | LEGACY-SOURCE-VERIFIED | All pending requests must settle and logical mutation identity must survive retry. |
| ERR-DEF-09 | ADR-0004 describes queue enqueueing; inspected dispatcher directly invokes ConsumerRegistry handlers | LEGACY-SOURCE-VERIFIED | Reconcile architecture decision and implementation; document which acknowledgment marks an event complete. |
| ERR-DEF-10 | Outbox fetch uses row locking without a durable claim transaction in the inspected method | DERIVED RISK from LEGACY-SOURCE-VERIFIED code | Multi-dispatcher safety must use a verified claim/lease transaction or equivalent. |
| ERR-DEF-11 | Outbox events with no registered handler are marked dispatched | LEGACY-SOURCE-VERIFIED | Unknown event policy must alert/quarantine or explicitly allow discard; no silent success by default. |
| ERR-DEF-12 | Over-cap tenant fairness throw occurs before slot decrement; counter uses fixed 60-second TTL | LEGACY-SOURCE-VERIFIED | Fairness lease and retry semantics must prevent slot leaks and long-job oversubscription. |
| ERR-DEF-13 | Public health checks only the platform DB client and counts disabled Redis as healthy; degraded result remains HTTP 200 | LEGACY-SOURCE-VERIFIED | Define separate liveness/readiness and safe public detail. |
| ERR-DEF-14 | Archived Judge0 calls have no explicit request timeout; legacy poll loop is 60s | LEGACY-SOURCE-VERIFIED | Module 6/7 target deadline/poll policy supersedes old behavior. |
| ERR-DEF-15 | Archived Razorpay client accepts webhook signature when secret is missing | LEGACY-SOURCE-VERIFIED | Target must fail closed per SUB-D30. |

## 9. Decision log

All decisions below remain **Open**. Evidence review does not approve remediation recommendations or select infrastructure constants.

| ID | Decision | Considerations | Status |
|---|---|---|---|
| ERR-D01 | Canonical error envelope/version | Fields, code catalogue, requestId, details, compatibility | Open |
| ERR-D02 | Error-to-HTTP/status mapping | Prisma, validation, provider, timeout, conflict, overload | Open |
| ERR-D03 | Error detail/stack exposure | Safe client message vs protected diagnostic detail | Open |
| ERR-D04 | Request/trace correlation propagation | HTTP headers/body, outbox, queues, external services | Open |
| ERR-D05 | Idempotency key requirements and scope | Required routes, principal/tenant/context, anonymous behavior | Open |
| ERR-D06 | Idempotency retention and response replay | TTL, response body/status/headers, key reuse, sensitive data | Open |
| ERR-D07 | Idempotency handling for failures | Pre-commit vs post-commit timeout, 4xx/5xx, retryable errors | Open |
| ERR-D08 | Redis fail-open/fail-closed matrix | Auth, rate limit, idempotency, cache, locks, queue | Open |
| ERR-D09 | Redis reconnect/backoff and recovery | Backoff, max attempts, readiness, reconnection alerts | Open |
| ERR-D10 | Rate limiting algorithm and quota policy | Fixed/sliding/token bucket, burst, IP/user/tenant/route layering | Open |
| ERR-D11 | Plan quota and rate-limit response contract | Module 3 entitlement source, Module 1 login abuse, Module 6 submission limits, Retry-After | Open |
| ERR-D12 | Tenant fairness scheduling | Weighted fairness, tenant weights, concurrency leases, starvation, missing context | Open |
| ERR-D13 | Outbox retry/backoff/max attempts | Error classes, poison messages, retry owner, polling/dispatch/ack contract | Open |
| ERR-D14 | DLQ transfer/replay/retention | Atomic handoff, operator permission, payload redaction, replay/dedupe | Open |
| ERR-D15 | External service timeout/circuit-breaker policy | Judge0, email, payments; idempotency, thresholds, half-open/reset | Open |
| ERR-D16 | DB pool sizing and timeout behavior | Per-client limits, deployment-wide budget, overload response | Open |
| ERR-D17 | Health vs readiness vs degraded response | Dependency probes, disabled dependency, public detail, orchestrator semantics | Open |
| ERR-D18 | Frontend retry/token-refresh behavior | 401 queue, failure fan-out, safe retries, idempotency preservation | Open |
| ERR-D19 | Error observability and alerting | Logs, metrics, traces, PII/secret redaction, SLOs | Open |
| ERR-D20 | Cross-module partial transaction/compensation policy | Outbox, saga, rollback, reconciliation and compensation ownership | Open |
| ERR-D21 | Archival/purge of failed/outbox records | Retention, audit, legal hold, recoverability, financial/academic history | Open |
| ERR-D22 | Failure behavior for unsupported/unimplemented routes | 404 vs disabled capability response, UX accuracy | Open |
| ERR-D23 | Error contract compatibility | API clients, frontend, SDK, envelope versioning | Open |
| ERR-D24 | Maintenance/degraded-mode operator controls | Kill switches, manual recovery, admin permissions and audit | Open |
| ERR-D25 | Atomic idempotency reservation and operation binding | Atomic claim, method/route/tenant/context/request fingerprint, concurrent requests | Open |
| ERR-D26 | Dependency outage semantics by feature | Redis disabled vs runtime outage; no universal fail-open assumption | Open |
| ERR-D27 | Canonical API quota source and null/unknown plan handling | Plan entitlements vs login abuse vs submission-specific limits | Open |
| ERR-D28 | Worker fairness lease and rejected-job lifecycle | Lease expiry, over-cap release, retries, missing tenant and Redis failures | Open |
| ERR-D29 | Outbox claim, handler acknowledgment and unknown event policy | Multi-dispatcher claim, per-consumer success, no-handler behavior, event ordering | Open |
| ERR-D30 | DLQ transfer/replay transaction and provenance | Durable copy, source resolution, duplicate replay, lastError, operator trace | Open |
| ERR-D31 | DB startup/readiness and connection budget | Multi-client pool sizing, init failure, per-schema dependency health | Open |
| ERR-D32 | Frontend refresh queue and retry identity | Resolve all waiters, preserve Idempotency-Key and X-Request-Id on logical replay | Open |

## 10. Review status and readiness

- [x] Prior Module 18 forensic report reviewed.
- [x] Target schema, RBAC, Business Flow v2 and Functional Specification Standard referenced.
- [x] Archived backend error, idempotency, rate-limit, fairness, Redis, Prisma, health, queue, outbox/DLQ and provider paths rechecked at the pinned commit.
- [x] Archived frontend Axios and ErrorBoundary paths rechecked at the pinned commit.
- [x] Owner-module baselines from Modules 1, 3, 6, 7, 9, 13, 14, 15 and 17 reconciled.
- [x] Legacy evidence separated from target requirements; contradictory prior report claims corrected.
- [ ] ERR-D01–D32 approved by product, security, architecture and operations.
- [ ] Owner-module failure/retry expectations aligned and accepted.
- [ ] Target error, idempotency, rate, worker, outbox/DLQ, Redis, DB and frontend contracts implemented.
- [ ] Fault-injection, concurrency, provider, recovery and retention tests executed.

**Implementation readiness:** Not ready until ERR-D01–D32 and linked owner-module decision dependencies are resolved. This documentation update does not claim source remediation or QA execution.

## 11. Review workflow

1. Product/security approve error disclosure, auth boundaries and fail-open/fail-closed classes.
2. Architecture/backend approve idempotency, Redis, quota, DB pool, worker, outbox and DLQ contracts.
3. Modules 1, 3, 6, 7, 9, 13, 14, 15 and 17 confirm domain-specific failure/compensation ownership.
4. Frontend owners align refresh-queue settlement, safe error display and stable mutation identity.
5. Operations approve health/readiness, telemetry, alerting, replay authority and retention.
6. QA validates the updated 132-case suite after decisions and implementation are available.
