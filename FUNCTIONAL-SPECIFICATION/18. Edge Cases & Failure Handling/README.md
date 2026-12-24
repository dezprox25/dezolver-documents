# DEZOLVER — Module 18: Edge Cases & Failure Handling

**Document ID:** EDGE-FAILURE-FS-001  
**Version:** 0.4 — Product Decision Baselines applied: ERR-D01–D32 (2026-11-11); OWN-1.8, OWN-1.9, OWN-3.4, OWN-8.2, OWN-8.3, OWN-11.6, OWN-12.15 (2026-11-16)  
**Status:** Source-first draft — ERR-D01–D32 adopted and amended by the 2026-11-16 addendum; engineering design, implementation and QA execution pending  
**Precedence:** the [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over this document (OWN-1.12).  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Source reconstruction:** Earlier Module 18 forensic specification — archived at commit `3b73b7c`: `functional-spec-from-old code/module-18-edge-cases/SPECIFICATION.md`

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
| Prior Module 18 forensic reconstruction — archived at commit `3b73b7c`: `functional-spec-from-old code/module-18-edge-cases/SPECIFICATION.md` | Initial error, Redis, idempotency, rate-limit, fairness, outbox/DLQ, DB, health and frontend findings | Historical report; findings were selectively rechecked |
| [Archived backend snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | Error filter, idempotency interceptor, rate-limit guard, fairness guard, Redis/Prisma services, health, queue module, dispatcher, DLQ and provider workers | Historical implementation only |
| [Archived frontend snapshot](https://github.com/dezprox25/Dezolver-frontend/tree/6a4291fae561c02edba5448615317e366c241390) | Axios request/refresh interceptors and React ErrorBoundary | Historical implementation only |
| [ADR-0003 — BullMQ](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309f22c638cf48c10001a61a6c4/docs/adr/0003-bullmq-for-async.md) | Historical queue technology decision | Does not prove every worker uses a queue or that queue defaults are target policy |
| [ADR-0004 — Transactional Outbox](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309f22c638cf48c10001a61a6c4/docs/adr/0004-transactional-outbox.md) | Historical outbox design intent | Must be compared with actual dispatcher code |
| [ADR-0014 — Razorpay Webhook Idempotency](https://github.com/dezprox25/Dezolver-old-code-/blob/1225202b5f463309f22c638cf48c10001a61a6c4/docs/adr/0014-razorpay-webhook-idempotency.md) | Historical webhook dedupe decision | Module 3 adopted target webhook/payment requirements take precedence |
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
5. **Keep domain state and delivery state separate.** Email, queue or notification delivery failure (there is no WebSocket channel in v1, OWN-1.8) must not falsely reverse or falsify a committed source-domain result.
6. **Assume asynchronous delivery can repeat.** Use stable event identity and idempotent consumers; a successful publish/ack is not proof that every downstream side effect happened exactly once.
7. **Make degraded behavior explicit per dependency and operation.** Redis is not deployed in the demo phase (OWN-1.9); rate limiting and OTP/request tracking are PostgreSQL-backed. DB unavailable, provider timeout and (if Redis is added later) Redis outage are different conditions. Never apply a universal fail-open rule to authentication, idempotency, payment, tenant isolation or other integrity controls.
8. **Expose safe errors only.** Do not return SQL, stack traces, secrets, tokens, raw provider payloads, hidden testcase data or internal topology. Diagnostic detail belongs in appropriately protected telemetry.
9. **Make partial failure observable and recoverable.** Required audit events, DLQ transfers, reconciliation and other durable records must not be silently dropped.
10. **Keep health signals honest.** Liveness, readiness and degraded status are different concepts; an HTTP 200 carrying a degraded label is not automatically a readiness contract.

## 5. Functional inventory

| ID | Function | Evidence / current review status |
|---|---|---|
| ERR-F001 | Normalize errors into API response envelope | Legacy GlobalErrorFilter directly inspected; target envelope and HTTP mapping adopted (ERR-D01–D04) |
| ERR-F002 | Correlate requests and expose health/readiness | Legacy health/time endpoints directly inspected; ERR-D04/D17 adopted |
| ERR-F003 | Idempotency for mutation requests | Legacy interceptor directly inspected; non-atomic claim, scope and replay gaps verified |
| ERR-F004 | Enforce API rate limits and quotas | Legacy fixed-window guard directly inspected; target ERR-D10/D11, PostgreSQL-backed (OWN-1.9), defaults OWN-11.6 |
| ERR-F005 | Apply tenant fairness to background jobs | Legacy fairness guard directly inspected; target round-robin per College with bounded concurrency (OWN-3.4/12.15) |
| ERR-F006 | Dispatch outbox events and recover failures/DLQ | Legacy dispatcher/DLQ directly inspected; ADR/implementation mismatch and recovery hazards verified |
| ERR-F007 | Redis outage, degraded mode and reconnection | Legacy Redis client and BullMQ connection settings directly inspected; target: Redis deferred (OWN-1.9); ERR-D08/D09 apply only if Redis is added later |
| ERR-F008 | Handle database pool saturation and DB errors | Legacy multi-client Prisma service directly inspected; ERR-D16/D31 adopted |
| ERR-F009 | Handle external service failure, timeout, retry and circuit breaker | Judge0, Razorpay and email paths inspected; owner-module target rules supersede legacy behavior |
| ERR-F010 | Frontend API error, refresh and retry handling | Legacy Axios and ErrorBoundary directly inspected; refresh-queue/key-preservation defects verified |
| ERR-F011 | Apply cross-module edge-case and partial-failure handling | Owner-module failure contracts reconciled; business rules remain with their owners |
| ERR-F012 | Archive/purge resilience records safely | Legacy DLQ retention job directly inspected; ERR-D21 adopted (delivered outbox archived after 30 days, DLQ 90 days unless held) |

## 6. Verified legacy implementation observations

| Area | Directly inspected legacy behavior | Target treatment |
|---|---|---|
| Error filter | GlobalErrorFilter maps Prisma P2002 and P2025; other Prisma errors fall through to generic 500. Error body carries requestId from X-Request-Id or a generated UUID. The filter itself does not set an X-Request-Id response header. | Target envelope and HTTP mapping are adopted (ERR-D01–D04); do not copy the legacy Prisma mapping. Never leak DB details. |
| Idempotency | Header is optional; missing/invalid keys bypass interception. Cache key uses principal userId or shared anonymous namespace plus the supplied key. GET then SET are separate; processing TTL 30s; completed-body TTL 24h. | Not a safe target contract. ERR-D05–D07/D25 adopt an atomic PostgreSQL reservation. Module 6 SUBMIT-D10 and OWN-3.7 are normative for submissions: Student/context-scoped key, request fingerprint, same-payload replay 24h, changed payload 409. |
| Rate limiter | Fixed 60-second window; legacy plan codes and 1,000/10,000/50,000 counts. A null quota for unlimited/direct-free falls through to starter due to nullish fallback. Unknown plan/lookup failure also defaults to starter. Plan cache TTL is 300s; Retry-After is always 60s. | Legacy plan tiers/quotas are not target Module 3 entitlements. Module 1 login-abuse limits and Module 6 submission limits remain distinct owner rules. |
| Tenant fairness | Counter max 3 with 60-second TTL. Missing tenant or Redis bypasses the guard. Redis INCR error becomes count 0. Over-cap throw occurs before the decrementing try/finally. | Three jobs is not a target default. Target: round-robin across Colleges, FIFO within a College, bounded execution concurrency (OWN-3.4/12.15); 30-second renewable lease (ERR-D28). |
| Redis | RedisService uses retryStrategy returning null. Its JSON operations generally propagate client errors. No configured client makes some helpers no-op; idempotency and rate-limit callers may then execute without Redis controls. BullMQ has a separate connection policy with up to three retries. | No single platform-wide fail-open claim is valid. Target: Redis deferred for the demo phase; rate limiting and OTP/request tracking are PostgreSQL-backed and atomic (OWN-1.9). |
| Outbox dispatcher | ADR-0004 says dispatch should enqueue jobs; inspected OutboxDispatcherConsumer calls registered handlers directly. It reads with FOR UPDATE SKIP LOCKED but the shown fetch is not wrapped with an explicit transaction/claim spanning processing. No registered handler is marked dispatched. Retry count is capped at five with a one-second poll loop. | ERR-D29: FOR UPDATE SKIP LOCKED + lease, per-consumer dedupe, ack post-commit. Assume at-least-once with idempotent consumers; do not claim exactly-once delivery. |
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
| Module 6 — Code Submission & Judge0 | SUBMIT-D10 (with OWN-3.7): 16–128 printable ASCII key, Student/context-scoped; same payload replays for 24h; changed payload returns 409. SUBMIT-D11: up to three pre-handoff retries with exponential backoff and jitter; after tokens persist, poll/reconcile only. SUBMIT-D12 as refined by OWN-8.2: 120 seconds per test case from processing start in Judge0 plus a 15-minute hard cap from dispatch; jittered 1/2/4/5-second polls. OWN-8.3: one automatic recovery run, then resubmission without consuming an attempt. SUBMIT-D22: 10 accepted submissions/minute and two in-flight/Student defaults, configurable tenant quotas; fairness is round-robin per College in the pilot (OWN-3.4). |
| Module 7 — Test Case Evaluation | EVAL-D14: incomplete/unknown/infrastructure outcomes are recoverable FAILED with null verdict/score, never a Student wrong answer. EVAL-D19 aligns retry/poll/cancel behavior with Modules 6/17/18. EVAL-D22 emits SubmissionGraded only after aggregate commit and dedupes eventId/runId. |
| Module 9 — Assessments | ASMT-D17: unresolved evaluation remains FINALIZING/RECOVERY_REQUIRED, not zero. ASMT-D18 and D35 require transactional attempt allocation, one active attempt and idempotent/optimistic concurrency. |
| Module 11 — Contests | CON-D01–D28 adopted: free-only entry (CON-D26), registration publish→end (OWN-10.4), finalisation OWN-10.1. Module 18 supplies reliability mechanisms, not Contest business rules. |
| Module 12 — Certificates | Eligibility, duplicate issue/reissue, artifact failure and retention remain CERT-owned. Renderer/QR failure must not be reported as successful issuance. |
| Module 13 — Notifications | NOTIF-D13/D16/D24–D28 adopted: per-channel PENDING/SENT/RETRYING/FAILED delivery, dedupe on eventId+recipientId+channel, transactional consumption of the outbox; delivery failure does not change the source-domain result. |
| Module 14 — Support Tickets | TICKET-D23 adopted: idempotency for create/reply/assignment with request fingerprint, unique reservation and optimistic version; 409 conflicts. Ticket transitions remain Module 14-owned. |
| Module 15 — Audit Logging | AUD-D06's strict per-event metadata allowlist/default-deny storage rule applies to every audit writer. AUD-D07 AuditOutbox with **OWN-3.1 selective fail-closed**: privileged/security-sensitive events fail the action; ordinary events proceed with durable, de-duplicated retry, never silently discarded. LAB-D35 falls within the privileged class. |
| Module 16 — Student Analytics | Aggregation is derived from canonical owner data; duplicate/out-of-order events must not double-count or produce unsupported completion/credential eligibility. |
| Module 17 — Functional State Machines | FSM-F012 requires idempotent consumers for at-least-once delivery; retries, ordering, leases, DLQ, replay, retention and partial failure are delegated to Module 18. |

**Precedence:** Product Decision Baselines (OWN-1.12) → owner-module adopted decisions → target schema/RBAC/Business Flow → Module 18 decisions for shared resilience gaps → archived code as historical evidence. A legacy implementation or ADR does not supersede an adopted target decision.

## 8. Critical legacy defects and discrepancies

| ID | Finding | Evidence status | Target implication |
|---|---|---|---|
| ERR-DEF-01 | Redis retryStrategy returns null in RedisService | LEGACY-SOURCE-VERIFIED | Define bounded reconnect/backoff and readiness; distinguish this client from BullMQ's separate connection settings. |
| ERR-DEF-02 | Error filter explicitly maps only P2002/P2025 | LEGACY-SOURCE-VERIFIED | Target status mapping is ERR-D02 (adopted). |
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

All decisions below were adopted in the [Product Decision Baseline 2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and, where stated, amended by the [addendum of 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-1.9, OWN-3.4, OWN-8.2, OWN-8.3, OWN-11.6, OWN-12.15) and, on 23 November 2026, by its Section 12 (OWN-13.10, OWN-14.2, OWN-14.3) and Section 13 (OWN-15.3, OWN-15.6). The addendum wins where they differ (OWN-1.12).

| ID | Decision | Considerations | Status |
|---|---|---|---|
| ERR-D01 | Canonical error envelope/version | Safe error envelope code/message/requestId/allowlisted details; no stack/SQL/provider payload/secrets. A complete error-code catalogue (code, HTTP status, safe message, endpoints) is produced with the OpenAPI contract in Step 2 for Product Owner approval (OWN-14.3); it includes HTTP 409 `DUPLICATE_IMPORT` (OWN-15.6) and HTTP 409 `SEAT_CAPACITY_EXCEEDED` (OWN-15.3) | Adopted — 2026-11-11 (amended by OWN-14.3, 2026-11-23) (amended by OWN-15.3/15.6, 2026-11-23) |
| ERR-D02 | Error-to-HTTP/status mapping | 400 malformed, 401 unauthenticated, 403 in-scope denied, 404 unknown/out-of-scope, 409 conflict/idempotency/stale, 413 size, 422 domain, 429 quota, 502 provider, 503 dependency, 504 timeout | Adopted — 2026-11-11 |
| ERR-D03 | Error detail/stack exposure | Stable safe client errors; diagnostic cause server-only/redacted/correlated; never disclose user existence/hidden data | Adopted — 2026-11-11 |
| ERR-D04 | Request/trace correlation propagation | Validate or generate UUID X-Request-Id; propagate request/correlation IDs through HTTP/outbox/worker/Judge0/callback; eventId/runId separate | Adopted — 2026-11-11 |
| ERR-D05 | Idempotency key requirements and scope | Idempotency-Key required for side-effecting create/submit/payment/issue/reply; 16–128 printable ASCII; unique per principal+membership; bound on first use to method+route+context+request fingerprint; reuse with a different method, route, context or payload → 409 `IDEMPOTENCY_KEY_REUSED` (OWN-18.1). Idempotency is **mandatory** for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations; ordinary updates use optimistic concurrency (version check, HTTP 409 on stale) (OWN-13.10) | Adopted — 2026-11-11 (amended by OWN-13.10, 2026-11-23; clarified by OWN-18.1, 2026-12-23) |
| ERR-D06 | Idempotency retention and response replay | General idempotency 24 h; submission follows SUBMIT-D10 and OWN-3.7 (24 h, Student/submission context; changed payload 409); replay excludes secrets/tokens/passwords | Adopted — 2026-11-11; OWN-3.7 |
| ERR-D07 | Idempotency handling for failures | Same key/fingerprint replays committed response; changed payload 409; pre-commit transient failure releases; post-commit timeout retains | Adopted — 2026-11-11 |
| ERR-D08 | Redis fail-open/fail-closed matrix | **Superseded in part by OWN-1.9:** Redis is deferred for the demo phase; no Redis cache initially; rate limiting and OTP/request tracking are PostgreSQL-backed and atomic, so auth/submission controls do not depend on Redis and the "fail closed without Redis" wording no longer applies. Durable queue/audit/idempotency use PostgreSQL. If Redis is added later it is cache/coordination only, with feature-specific outage behavior and a PostgreSQL fallback | Adopted — 2026-11-11; amended by OWN-1.9 (2026-11-16) |
| ERR-D09 | Redis reconnect/backoff and recovery | Redis reconnect exponential + jitter 1–30 s, bounded and observable; liveness up, readiness gates required dependencies. Applies only once Redis is added (OWN-1.9) | Adopted — 2026-11-11; scope limited by OWN-1.9 |
| ERR-D10 | Rate limiting algorithm and quota policy | Layered limits by IP/principal/membership/tenant/route; AUTH/SUBMIT own exact limits. Storage PostgreSQL-backed and atomic (OWN-1.9). Defaults (OWN-11.6): authenticated user 300/min; unauthenticated IP 60/min; public certificate verification 20/min per IP; Group join 10/hour per Student; new tickets 10/day per user; server-side, atomic, configurable without code changes; HTTP 429 with Retry-After; stricter limits for authentication, invitation and other sensitive endpoints; reviewed with pilot data before production | Adopted — 2026-11-11; amended by OWN-1.9/11.6 (2026-11-16) |
| ERR-D11 | Plan quota and rate-limit response contract | Quotas from M3 entitlement snapshot; login M1, submission M6; 429 + Retry-After; unknown/expired paid entitlement denied. DEMO/TRIAL entitlements per OWN-2.2 | Adopted — 2026-11-11; OWN-2.2 |
| ERR-D12 | Tenant fairness scheduling | **Amended by OWN-3.4/OWN-12.15:** round-robin across Colleges when claiming submissions; FIFO within a College; skip Colleges with nothing pending; no weights in the pilot; bounded execution concurrency; extensible to weighted fair queuing later. Missing tenant rejected | Adopted — 2026-11-11; amended by OWN-3.4/12.15 (2026-11-16) |
| ERR-D13 | Outbox retry/backoff/max attempts | Retry transient outbox errors max 8, exponential + jitter, max 15 minutes; ack after consumer commit; permanent/unknown quarantine/DLQ | Adopted — 2026-11-11 |
| ERR-D14 | DLQ transfer/replay/retention | Durable DLQ stores eventId/hash/attempts/safe error/timestamps for 90 days; replay authorized/reasoned/audited; preserves event identity | Adopted — 2026-11-11 |
| ERR-D15 | External service timeout/circuit-breaker policy | Judge0 deadlines per OWN-8.2: 120 s per test case from processing start in Judge0 plus a 15-minute hard cap from dispatch (queue waiting never counts); OWN-8.3: operational failures get one automatic recovery run once Judge0 is healthy, then resubmission without consuming an attempt. Email timeout 10 s async retry; payment timeout 15 s/webhook reconcile; circuit opens after 5 failures/30 s, 30 s hold, one probe | Adopted — 2026-11-11; amended by OWN-8.2/8.3 (2026-11-16) |
| ERR-D16 | DB pool sizing and timeout behavior | DB pool budgeted against PostgreSQL max connections/worker count; explicit pool/timeouts; no unlimited client pools | Adopted — 2026-11-11 |
| ERR-D17 | Health vs readiness vs degraded response | /health/live and /health/ready, at the application root outside /api/v1; public status only; dependency detail internal; optional outage may be DEGRADED | Adopted — 2026-11-11; clarified by OWN-18.10 (2026-12-24) |
| ERR-D18 | Frontend retry/token-refresh behavior | Frontend refresh single-flight; queue/settle waiters; retry once after refresh; never retry non-idempotent write without same key | Adopted — 2026-11-11 |
| ERR-D19 | Error observability and alerting | Logs/metrics/traces carry request/correlation/actor scope/safe error; exclude passwords/tokens/source/hidden tests/payment payload/internal notes | Adopted — 2026-11-11 |
| ERR-D20 | Cross-module partial transaction/compensation policy | Same-DB effects transaction + outbox; external provider saga/reconciliation/idempotent command/compensation; no distributed 2PC | Adopted — 2026-11-11 |
| ERR-D21 | Archival/purge of failed/outbox records | Delivered outbox archives after 30 days; DLQ 90 days unless held; source records follow own retention | Adopted — 2026-11-11 |
| ERR-D22 | Failure behavior for unsupported/unimplemented routes | Unknown route 404; known disabled/not-built capability 501; UI cannot represent unavailable actions as working | Adopted — 2026-11-11 |
| ERR-D23 | Error contract compatibility | API prefix /api/v1; additive fields backward-compatible; breaking change /v2/migration; never repurpose field semantics | Adopted — 2026-11-11 |
| ERR-D24 | Maintenance/degraded-mode operator controls | Maintenance controls SUPER_ADMIN/Ops, reason-required, auto-expire/audited; read-only preferred; never bypass auth/scope/audit/billing | Adopted — 2026-11-11 |
| ERR-D25 | Atomic idempotency reservation and operation binding | Reserve idempotency atomically with unique DB key over principal/membership/key; method, route, context, fingerprint and status stored on the record; duplicates wait/replay; changed method, route, context or payload 409; expired keys reusable after 24 h (OWN-18.1) | Adopted — 2026-11-11 (clarified by OWN-18.1, 2026-12-23) |
| ERR-D26 | Dependency outage semantics by feature | DB outage blocks writes 503; Judge0 outage leaves committed runs queued/accepted; email retries; payment awaits provider/webhook. Redis is not deployed in the demo phase (OWN-1.9); if added later, a Redis outage bypasses cache only | Adopted — 2026-11-11; OWN-1.9 |
| ERR-D27 | Canonical API quota source and null/unknown plan handling | M3 entitlement is canonical; null/unknown subscription denies paid features; explicit free/demo entitlement required — defined by SUB-D41 / OWN-2.2 (DEMO and TRIAL entitlements activated by SUPER_ADMIN without payment) | Adopted — 2026-11-11; SUB-D41/OWN-2.2 |
| ERR-D28 | Worker fairness lease and rejected-job lifecycle | Renewable 30-second worker lease; over-cap jobs released; expired lease recovers; missing College quarantined. College weights are not used in the pilot (OWN-3.4) | Adopted — 2026-11-11; amended by OWN-3.4 |
| ERR-D29 | Outbox claim, handler acknowledgment and unknown event policy | Dispatcher FOR UPDATE SKIP LOCKED + lease; per-consumer dedupe; unknown event quarantine; ack post-commit; ordering per aggregate only if declared | Adopted — 2026-11-11 |
| ERR-D30 | DLQ transfer/replay transaction and provenance | DLQ original payload/hash/provenance immutable; replay is an audited command referencing the original eventId; dedupe prevents duplicate effects | Adopted — 2026-11-11 |
| ERR-D31 | DB startup/readiness and connection budget | Primary DB/schema migration failure blocks readiness/startup; migrations run before traffic; no swallowed initialization errors | Adopted — 2026-11-11 |
| ERR-D32 | Frontend refresh queue and retry identity | Refresh queue preserves requestId/Idempotency-Key for one logical retry; all waiters settle; no infinite retry/duplicate submission | Adopted — 2026-11-11 |
| ERR-D33 | Demo load-test target and provisional infrastructure | 500 active users and 150 simultaneous submission requests. Infrastructure provisional until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency: API 2 tasks × 1 vCPU/2 GiB; RDS `db.t4g.medium` or larger; Judge0 on one compute-optimised host of ≥ 8 vCPU. Extends OWN-5.4/OWN-12.15 | Adopted — 2026-11-23 (added by OWN-14.2, 2026-11-23) |

## 10. Review status and readiness

- [x] Prior Module 18 forensic report reviewed.
- [x] Target schema, RBAC, Business Flow v2 and Functional Specification Standard referenced.
- [x] Archived backend error, idempotency, rate-limit, fairness, Redis, Prisma, health, queue, outbox/DLQ and provider paths rechecked at the pinned commit.
- [x] Archived frontend Axios and ErrorBoundary paths rechecked at the pinned commit.
- [x] Owner-module baselines from Modules 1, 3, 6, 7, 9, 13, 14, 15 and 17 reconciled.
- [x] Legacy evidence separated from target requirements; contradictory prior report claims corrected.
- [x] ERR-D01–D32 adopted (Baseline 2026-11-11) and amended by OWN-1.9/3.4/8.2/8.3/11.6/12.15 (2026-11-16). [ ] Security, architecture and operations sign-off on the engineering design.
- [ ] Owner-module failure/retry expectations aligned and accepted.
- [ ] Target error, idempotency, rate, worker, outbox/DLQ, Redis, DB and frontend contracts implemented.
- [ ] Fault-injection, concurrency, provider, recovery and retention tests executed.

**Implementation readiness:** Not ready. Policy decisions are adopted; engineering design, implementation and executed QA evidence are pending. This documentation update does not claim source remediation or QA execution.

## 11. Review workflow

1. Product/security approve error disclosure, auth boundaries and fail-open/fail-closed classes.
2. Architecture/backend approve idempotency, Redis, quota, DB pool, worker, outbox and DLQ contracts.
3. Modules 1, 3, 6, 7, 9, 13, 14, 15 and 17 confirm domain-specific failure/compensation ownership.
4. Frontend owners align refresh-queue settlement, safe error display and stable mutation identity.
5. Operations approve health/readiness, telemetry, alerting, replay authority and retention.
6. QA validates the updated 143-case suite after implementation is available.


## 12. Cross-module resilience reconciliation — owner rules and shared recovery boundary

**Purpose:** Preserve adopted domain-specific failure behavior while defining Module 18's shared reliability responsibility. ERR-D01–D32 were subsequently adopted (Baseline 2026-11-11) and amended by the 2026-11-16 addendum; see §9 for the constants.

### 12.1 Shared Module 18 responsibility

Module 18 owns shared implementation contracts for:
- error envelope/status mapping, safe diagnostics and request/event correlation;
- atomic idempotency reservation, operation binding and response replay;
- global/route/tenant rate-limit and quota coordination;
- tenant-aware worker fairness, leases and rejected-job lifecycle;
- outbox dispatch, consumer acknowledgment, duplicate delivery, DLQ, replay and recovery;
- dependency classification and degraded modes (Redis deferred, OWN-1.9; reconnection rules apply only once Redis is added);
- database pool budgets, startup/readiness and overload handling;
- external dependency deadlines, retry/circuit-breaker and unknown outcome reconciliation;
- frontend refresh-queue settlement and preservation of logical mutation identity;
- observability, retention and operator recovery controls.

The domain owner remains authoritative for business validation, entity state, permitted action, transaction boundary, and operation-specific retry semantics. Module 18 must not infer domain behavior from generic error or queue policy.

### 12.2 Adopted owner constraints Module 18 must preserve

| Owner | Existing adopted/defined rule | Module 18 must not do |
|---|---|---|
| M1 — Authentication | Five consecutive failed login attempts trigger 15-minute account lockout; ten attempts/IP/15 minutes; only ACTIVE users authenticate | Replace login abuse controls with a generic tenant API quota or allow disabled Redis to silently bypass a required auth control |
| M2 — Organization | Parent/child integrity and controlled College/Department/Section lifecycle; scoped changes require valid relationships | Allow partial parentless records or rely on generic retry to bypass an owner guard |
| M3 — Subscription & Seats | SUB-D30 signed webhook verification; configured secret required and invalid/missing secret fails closed. SUB-D31 failed/time-out payment attempts remain traceable and retriable idempotently. SUB-D34 payment/provider event idempotency. SUB-D40 transaction/concurrency prevents duplicate operations and oversell. | Trust browser redirect, retry a payment side effect without provider reconciliation, or use legacy Razorpay fail-open behavior |
| M4 — Course & Enrollment | Eligible enrollment synchronization idempotent; Course completion HOD-verified; withdrawal rules owner-controlled | Duplicate enrollment/completion effects or synthesize course completion |
| M5 — Problem Management | Published ProblemVersion/TestCase snapshots immutable; submissions pin the accepted version | Retry against changed content/version or expose hidden test data |
| M6 — Code Submission | SUBMIT-D10/OWN-3.7 key format/scope and 24-hour same-payload replay; changed payload conflicts. SUBMIT-D11 up to three pre-handoff retries with exponential backoff+jitter; after Judge0 tokens persist, poll/reconcile only. SUBMIT-D12/OWN-8.2: 120 s per test case from processing start plus 15-minute hard cap from dispatch; jittered 1/2/4/5-second poll. OWN-8.3 one automatic recovery run. SUBMIT-D22 default 10 accepted submissions/minute and two in-flight per Student, configurable tenant quotas; round-robin per College (OWN-3.4). | Re-submit after external handoff, replace logical identity on retry, reuse legacy three-job fairness cap or overwrite runs |
| M7 — Evaluation | EVAL-D14 infrastructure/unknown/incomplete is recoverable FAILED with null verdict/score; EVAL-D22 emits SubmissionGraded after aggregate commit and dedupes eventId/runId | Convert infrastructure failure into Wrong Answer or emit grade before durable aggregate commit |
| M8 — Labs | LAB-D35 fail-closed for required privileged Lab audit actions when audit cannot be durably recorded (within the OWN-3.1 privileged class) | Apply fail-closed to ordinary events outside the OWN-3.1 managed list |
| M9 — Assessments | ASMT-D17 unresolved evaluation remains FINALIZING/RECOVERY_REQUIRED, not zero; D18/D35 transactional attempt allocation, one active attempt and idempotent/optimistic concurrency | Finalize an incomplete attempt as zero or allocate duplicate attempts on retries |
| M11 — Contests | CON-D01–D28 adopted (free-only entry, self-registration, scheduler-authoritative status, finalisation OWN-10.1) | Invent Contest retry, payment, registration or cancellation rules beyond them |
| M12 — Certificates | Eligibility, duplicate issue/reissue, artifact failure and retention remain CERT-owned | Report successful issuance when PDF/QR generation or durable artifact storage failed |
| M13 — Notifications | NOTIF-D13/D16/D24–D28 adopted: committed source events, eventId+recipient+channel dedupe, independent delivery | Treat email/in-app delivery as proof of source action |
| M14 — Support Tickets | TICKET-D23 adopted (idempotent create/reply/assignment, optimistic version, 409); ticket status transitions remain M14-owned | Infer status transitions from the enum |
| M15 — Audit | AUD-D06 strict per-event allowlist/default deny; AUD-D07/D08 with OWN-3.1 selective fail-closed | Persist raw request/ticket/payment payloads or apply a global audit fail-open or fail-closed rule |
| M16 — Analytics | Read models consume canonical owner data; freshness and dedupe remain analytics decisions | Double-count duplicate/out-of-order events or infer academic completion |
| M17 — State Machines | FSM-F012 requires at-least-once consumer idempotency; Module 18 owns retry/order/lease/DLQ/replay/retention/partial failure | Let recovery mechanics redefine the owning domain's business state |

### 12.3 Feature-specific dependency outage matrix — policy required

There is no safe universal “fail open” or “all operations fail closed” rule. Redis is deferred for the demo phase (OWN-1.9). The adopted per-feature rules are:

| Feature class | Dependency example | Existing owner constraint | Adopted rule |
|---|---|---|---|
| Authentication/security | PostgreSQL lockout/OTP/request tracking (no Redis, OWN-1.9) | AUTH lockout and active-user policy | Atomic PostgreSQL-backed controls; database outage blocks writes with 503 (ERR-D26); no Redis dependency |
| Mutation idempotency | PostgreSQL unique key | M3/M6/M9 require idempotent or transactionally protected operations | ERR-D05–D07/D25: atomic DB reservation, 24 h replay (OWN-3.7 for submissions), changed payload 409 |
| Rate limiting | PostgreSQL counters; M3 entitlement source | M1 login abuse and M6 submission quotas are distinct owner controls | ERR-D10/D11 with OWN-1.9 storage and OWN-11.6 defaults; 429 + Retry-After |
| Worker fairness | PostgreSQL queue lease | M6 submission fairness | OWN-3.4/12.15: bounded concurrency, round-robin across Colleges, FIFO within a College; ERR-D28 30 s renewable lease; missing College quarantined |
| Outbox/consumer | PostgreSQL outbox and consumers | M6/M7/M8/M9 require durable event behavior | ERR-D13/D14/D29/D30 and FSM-D14 (transactional outbox adopted) |
| Audit persistence | PostgreSQL AuditOutbox | AUD-D07; LAB-D35 | OWN-3.1 selective fail-closed: privileged/security-sensitive events fail the action; ordinary events proceed with durable, de-duplicated retry |
| Notifications | Amazon SES / in-app (no WebSocket, OWN-1.8) | Delivery is separate from the business action | NOTIF-D13/D16/D25 + ERR-D15 (email timeout 10 s, async retry) |
| Database | PostgreSQL pool | Owner transactions must not partially commit business state | ERR-D16/D17/D31 |
| External providers | Judge0, payment, email, PDF/QR renderer | M3 and M6/7 specify provider-specific rules | ERR-D15 with OWN-8.2 deadlines and OWN-8.3 recovery |
| Frontend auth/API | Refresh endpoint/network | M6 logical mutation keys must survive retry | ERR-D18/D32 |

### 12.4 Required shared decision outputs

The adopted ERR-D01–D32 and OWN decisions settle the policy for each item below; each still needs an engineering design and tests before implementation:
1. Versioned error code/envelope and safe client/diagnostic detail boundary; the complete error-code catalogue is produced with the OpenAPI contract in Step 2 (OWN-14.3), including 409 `DUPLICATE_IMPORT` (OWN-15.6) and 409 `SEAT_CAPACITY_EXCEEDED` (OWN-15.3).
2. Per-route idempotency requirements (mandatory for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations; optimistic concurrency with HTTP 409 on stale for ordinary updates — OWN-13.10), atomic reservation/store, fingerprint and uncertain-commit behavior.
3. PostgreSQL-backed rate limiting/OTP tracking (OWN-1.9), degraded/readiness signaling, and the Redis reconnect policy for when Redis is added later.
4. Rate/quota ownership with clear separation of login protection, submission limits and generic API quotas.
5. Worker fairness: bounded concurrency, round-robin across Colleges, FIFO within a College (OWN-3.4/12.15), lease and release/retry model; load testing against the demo target of 500 active users and 150 simultaneous submissions before the provisional infrastructure is confirmed (OWN-14.2, ERR-D33).
6. Approved outbox transaction, claim/lease, consumer acknowledgment, per-consumer dedupe, unknown-event handling, DLQ transfer and replay provenance.
7. DB connection budget, required dependency list and startup/readiness contract.
8. External provider timeout/retry/circuit-breaker and reconciliation rules.
9. Frontend refresh failure settlement and logical mutation identity preservation.
10. Operational observability, alerting, retention, legal hold and privileged recovery/audit policy.

### 12.5 Readiness boundary

Module 18 owner boundaries are reconciled with Modules 1–17 and ERR-D01–D32 are adopted with the 2026-11-16 amendments. This section does not implement remediation or execute QA. Module 18 remains **not implementation-ready** until engineering design, implementation and executed QA evidence exist.
