# Module 18 — Edge Cases & Failure Handling QA Test Cases

**Document ID:** EDGE-FAILURE-QA-001 | **Version:** 0.3 | **Status:** QA draft; ERR-D01–D32 and OWN-1.9/3.4/8.2/8.3/11.6/12.15 expected results applied; execution not performed  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> ERR-D01–D32 are adopted; expected results that cite them or the 2026-11-16 OWN decisions reflect the adopted rule. Redis-specific cases (ERR-QA-050–057, 121) apply only if Redis is added later (OWN-1.9). Security, integrity, bounded retries, and safe error disclosure are mandatory quality gates.

## Fixtures
- HTTP requests for validation, auth, permission, conflict, not-found, DB, and unknown exceptions.
- Authenticated and anonymous principals; tenant/plan quotas.
- Redis healthy/down/restarting/flapping; idempotency key records (processing/completed/expired).
- Outbox pending/dispatched/failed/dead-letter events; queue success/failure/ack-loss/duplicate delivery.
- DB pool saturated, Prisma P2002/P2003/P2024/P2025, deadlock and uncertain commit fixtures.
- Judge0, email, payment provider transient/permanent failures and circuit states.
- Frontend token expiry, concurrent 401s, invalid refresh, and component render crash.
- Operational records with age, unresolved failure, legal hold, and archive state.

## Cases

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ERR-QA-001 | ERR-F001 | Known validation error | DTO invalid → Submit invalid request | Correct status/code/envelope returned | ERR-F001 |
| ERR-QA-002 | ERR-F001 | Unauthorized error mapping | JWT missing/expired → Call protected API | 401 normalized response | ERR-F001 |
| ERR-QA-003 | ERR-F001 | Feature plan gate | Feature not entitled → Call feature API | 402/code contract matches approved mapping | ERR-F001 |
| ERR-QA-004 | ERR-F001 | Permission denial | Role lacks permission → Call route | 403/404 anti-enumeration behavior per policy | ERR-F001 |
| ERR-QA-005 | ERR-F001 | Prisma unique constraint | Duplicate unique record → Create duplicate | Conflict response; no SQL leakage | ERR-F001 |
| ERR-QA-006 | ERR-F001 | Prisma missing record | Update/delete nonexistent record → Mutate | Not-found response | ERR-F001 |
| ERR-QA-007 | ERR-F001 | Prisma FK error | Invalid relation reference → Mutate | Defined 4xx mapping; no generic opaque error if policy says map | ERR-F001 |
| ERR-QA-008 | ERR-F001 | Unknown internal exception | Unexpected server exception → Call endpoint | Safe 500 envelope; stack/secret only in protected logs | ERR-F001 |
| ERR-QA-009 | ERR-F002 | Request ID propagation | Request has trace ID → Call API and worker | Correlation retained per propagation contract | ERR-F002 |
| ERR-QA-010 | ERR-F002 | No trace ID supplied | Request lacks ID → Call API | Server generates trace/request ID | ERR-F002 |
| ERR-QA-011 | ERR-F002 | Healthy dependency probes | DB/Redis available → GET health/readiness | Statuses accurately indicate health | ERR-F002 |
| ERR-QA-012 | ERR-F002 | Redis unavailable | Redis down → Health/readiness query | Public info safe; readiness/degraded status matches policy | ERR-F002 |
| ERR-QA-013 | ERR-F002 | DB unavailable | DB down → Health/readiness query | Readiness fails appropriately; no sensitive topology exposed | ERR-F002 |
| ERR-QA-014 | ERR-F002 | Time endpoint clock | GET /time → Compare timestamp | UTC/ISO time and precision match contract | ERR-F002 |
| ERR-QA-015 | ERR-F003 | First mutation with key | Unique key, authorized user → Submit mutation | Mutation executes once; key record created | ERR-F003 |
| ERR-QA-016 | ERR-F003 | Replay completed mutation | Same actor/key/payload → Repeat request | Cached response replay; no second side effect | ERR-F003 |
| ERR-QA-017 | ERR-F003 | Concurrent in-flight request | Same key while first active → Submit concurrently | Conflict/wait behavior per policy | ERR-F003 |
| ERR-QA-018 | ERR-F003 | Same key different payload | Existing key used with different request → Submit different body | Rejected as key mismatch or approved behavior | ERR-F003 |
| ERR-QA-019 | ERR-F003 | Two users same key | Distinct principals → Send identical key | No cross-user response replay | ERR-F003 |
| ERR-QA-020 | ERR-F003 | Anonymous same key collision | Unauthenticated clients → Use same key from two clients | Namespace isolation or route restriction; no response leak | ERR-F003 |
| ERR-QA-021 | ERR-F003 | Handler throws | Mutation fails → Request with idempotency key | Key release/retention follows retry policy | ERR-F003 |
| ERR-QA-022 | ERR-F003 | Long-running handler exceeds processing TTL | Mutation runs longer than TTL → Concurrent retry | No duplicate execution due to lock expiry | ERR-F003 |
| ERR-QA-023 | ERR-F003 | Idempotency without Redis | Demo deployment has no Redis → Submit mutation twice with same key | Atomic PostgreSQL reservation prevents a duplicate side effect; no Redis dependency | ERR-F003/ERR-D25/OWN-1.9 |
| ERR-QA-024 | ERR-F004 | Within tenant quota | Requests under limit → Submit requests | Requests allowed | ERR-F004 |
| ERR-QA-025 | ERR-F004 | Exceed quota | Requests reach limit+1 → Submit request | 429 response and approved retry metadata | ERR-F004 |
| ERR-QA-026 | ERR-F004 | Boundary burst | Burst at adjacent windows → Submit across boundary | Algorithm prevents unintended quota burst | ERR-F004 |
| ERR-QA-027 | ERR-F004 | Concurrent rate-limit requests | Many parallel requests → Hit quota simultaneously | Atomic count; no over-admission beyond policy | ERR-F004 |
| ERR-QA-028 | ERR-F004 | Plan-specific quota | Tenant has plan tier → Send requests | Correct configured quota applied | ERR-F004 |
| ERR-QA-029 | ERR-F004 | Plan upgrade/downgrade | Plan changes during rate window → Request | Quota transition behavior matches policy | ERR-F004 |
| ERR-QA-030 | ERR-F004 | Rate limiting without Redis | Demo deployment has no Redis → Exceed a limit | PostgreSQL-backed atomic counter enforces the limit; 429 + Retry-After | ERR-F004/OWN-1.9 |
| ERR-QA-031 | ERR-F004 | Retry-After metadata | Request limited → Inspect response | Retry timing/headers match API contract | ERR-F004 |
| ERR-QA-032 | ERR-F004 | Exempt health/public route | Route exemption configured → Request repeatedly | Exemption follows documented rule; not overly broad | ERR-F004 |
| ERR-QA-033 | ERR-F005 | Tenant reaches concurrency cap | Tenant A has max active jobs → Enqueue more jobs | Excess tenant jobs queued/deferred | ERR-F005 |
| ERR-QA-034 | ERR-F005 | Two tenants share workers | A batch-heavy, B interactive jobs → Process queue | Tenant fairness prevents starvation | ERR-F005 |
| ERR-QA-035 | ERR-F005 | Worker crashes holding slot | Job worker crashes → Observe slot recovery | Stale slot released/recovered | ERR-F005 |
| ERR-QA-036 | ERR-F005 | Missing tenant ID in job | Job has no tenant context → Process job | Reject/quarantine or global policy applied | ERR-F005 |
| ERR-QA-037 | ERR-F005 | Tenant priority fairness | Jobs with priorities configured → Run queue | Priority/fairness policy respected | ERR-F005 |
| ERR-QA-038 | ERR-F005 | Poison job repeatedly fails | Job always throws → Worker runs | Retries bounded and job reaches recovery/DLQ | ERR-F005 |
| ERR-QA-039 | ERR-F006 | Outbox event dispatch success | Pending event → Poll and publish | Event marked dispatched only after accepted delivery | ERR-F006 |
| ERR-QA-040 | ERR-F006 | Queue unavailable | Pending outbox, queue down → Poll | Failure/retry status recorded | ERR-F006 |
| ERR-QA-041 | ERR-F006 | Publish ack lost | Broker accepted, poller times out → Retry dispatch | Duplicate delivery safe/idempotent | ERR-F006 |
| ERR-QA-042 | ERR-F006 | Consumer handler failure | Event delivery throws → Process event | Retry count/error recorded | ERR-F006 |
| ERR-QA-043 | ERR-F006 | DLQ threshold reached | Event repeatedly fails → Run DLQ processor | Failure record moved to DLQ and source no longer loops | ERR-F006 |
| ERR-QA-044 | ERR-F006 | DLQ cron overlap | Multiple DLQ workers → Run concurrently | No duplicate archival or event loss | ERR-F006 |
| ERR-QA-045 | ERR-F006 | Replay dead-letter | Operator authorized → Replay item | Replay validated and side effects idempotent | ERR-F006 |
| ERR-QA-046 | ERR-F006 | Unauthorized DLQ replay | Unprivileged user → Attempt replay | Denied and audited | ERR-F006 |
| ERR-QA-047 | ERR-F006 | Poison payload | Malformed event → Dispatch/consume | Dead-letter safely; sensitive payload handled per policy | ERR-F006 |
| ERR-QA-048 | ERR-F006 | Outbox retention | Old dispatched event → Purge job | Retention and hold conditions respected | ERR-F006 |
| ERR-QA-049 | ERR-F006 | DLQ recovery failure | Archive insert fails → Run transfer | Original event remains recoverable; alert/error recorded | ERR-F006 |
| ERR-QA-050 | ERR-F007 | Redis transient disconnect | Redis connection drops briefly → Observe service | Reconnection retry policy restores connection | ERR-F007 |
| ERR-QA-051 | ERR-F007 | Redis restart | Redis restarts → API continues/reconnects | System recovers without manual container restart if target policy requires | ERR-F007 |
| ERR-QA-052 | ERR-F007 | Rate limiter does not depend on Redis | Redis absent or (if added later) down → Send API requests | Limits still enforced from PostgreSQL; a Redis outage bypasses only cache | ERR-F007/OWN-1.9/ERR-D26 |
| ERR-QA-053 | ERR-F007 | Idempotency during Redis outage | Redis down → Retry mutation | No unsafe duplicate mutation | ERR-F007 |
| ERR-QA-054 | ERR-F007 | Redis degraded mode telemetry | Redis unavailable → Inspect health/logs | Alert and degraded status observable | ERR-F007 |
| ERR-QA-055 | ERR-F007 | Redis recovery cache state | Redis reconnects → Resume requests | Stale/partial cache invalidation or reconciliation occurs | ERR-F007 |
| ERR-QA-056 | ERR-F007 | Redis connection flapping | Repeated drops → Monitor retry behavior | Backoff avoids reconnect storm and alerts | ERR-F007 |
| ERR-QA-057 | ERR-F007 | Redis failure for distributed lock | Lock-dependent action → Redis down | Safety-critical action is denied/serialized per policy | ERR-F007 |
| ERR-QA-058 | ERR-F008 | DB pool exhausted | Connections saturated → Request query | Bounded timeout and safe mapped response | ERR-F008 |
| ERR-QA-059 | ERR-F008 | Prisma P2024 timeout | Pool wait exceeds timeout → Run query | Database timeout mapped and observable | ERR-F008 |
| ERR-QA-060 | ERR-F008 | Prisma P2003 FK violation | Invalid foreign key → Write record | Defined error response; no generic hidden issue | ERR-F008 |
| ERR-QA-061 | ERR-F008 | DB unavailable | DB connection fails → Request | No unsafe retry; service failure is observable | ERR-F008 |
| ERR-QA-062 | ERR-F008 | Deadlock/transaction conflict | Concurrent writes → Execute transaction | Retry only if safe; no partial state | ERR-F008 |
| ERR-QA-063 | ERR-F008 | Pool limit total across clients | Multiple Prisma clients → Load system | Connection budget stays within deployment limit | ERR-F008 |
| ERR-QA-064 | ERR-F008 | DB timeout on mutation | Mutation timeout/uncertain commit → Retry request | Idempotency/commit ambiguity handled safely | ERR-F008 |
| ERR-QA-065 | ERR-F008 | DB error payload privacy | Constraint/query failure → Inspect client response | SQL/schema/internal details not leaked | ERR-F008 |
| ERR-QA-066 | ERR-F009 | Judge0 transient timeout | Judge0 slow → Submit execution | Timeout bounded; retry/terminal state follows Module 6 | ERR-F009 |
| ERR-QA-067 | ERR-F009 | Judge0 unavailable | Network error → Worker executes | Retry policy bounded; submission marked appropriately | ERR-F009 |
| ERR-QA-068 | ERR-F009 | Judge0 malformed response | Invalid result JSON/status → Process response | Validation fails safely; no invalid verdict stored | ERR-F009 |
| ERR-QA-069 | ERR-F009 | Email/SES unavailable | Mail provider down → Send notification | Retry/fallback policy; notification not falsely delivered | ERR-F009 |
| ERR-QA-070 | ERR-F009 | Payment provider timeout | Payment request times out → Retry operation | Provider idempotency prevents duplicate charge | ERR-F009 |
| ERR-QA-071 | ERR-F009 | Circuit breaker opens | Failure threshold reached → Call external dependency | Fail-fast/degraded response per policy | ERR-F009 |
| ERR-QA-072 | ERR-F009 | Circuit breaker half-open | Reset interval elapsed → Probe dependency | Controlled probe; state closes only after success | ERR-F009 |
| ERR-QA-073 | ERR-F009 | Permanent provider error | Invalid request/credential → Call provider | No endless retry; actionable safe error | ERR-F009 |
| ERR-QA-074 | ERR-F009 | External service recovery | Dependency restored → Process queued work | Recovery drains safely without overload | ERR-F009 |
| ERR-QA-075 | ERR-F010 | Single 401 token refresh | Access token expired → Call API | Refresh once and replay eligible request | ERR-F010 |
| ERR-QA-076 | ERR-F010 | Concurrent 401 responses | Several API requests fail auth → Run refresh queue | One refresh flow; requests replay safely | ERR-F010 |
| ERR-QA-077 | ERR-F010 | Refresh token revoked | Refresh fails → API request | Session cleared and user redirected/re-auth prompted | ERR-F010 |
| ERR-QA-078 | ERR-F010 | 401 refresh loop | Refresh endpoint also returns 401 → Request flow | No infinite refresh/replay loop | ERR-F010 |
| ERR-QA-079 | ERR-F010 | Mutation retry | POST fails transiently → Retry through frontend | Same idempotency key preserved | ERR-F010 |
| ERR-QA-080 | ERR-F010 | 403/validation error | Permission/invalid input → API request | Not retried as auth refresh | ERR-F010 |
| ERR-QA-081 | ERR-F010 | ErrorBoundary render crash | Component throws → Render page | Boundary isolates component and recovery action available | ERR-F010 |
| ERR-QA-082 | ERR-F010 | Error envelope mismatch | Backend error shape differs → Frontend parses error | Safe fallback; no crash or lost request correlation | ERR-F010 |
| ERR-QA-083 | ERR-F011 | Auth brute-force edge | Repeated invalid login → Attempt beyond lockout threshold | Lockout/error policy applied and observable | ERR-F011 |
| ERR-QA-084 | ERR-F011 | Revoked refresh session | Refresh request → Use revoked token | 401; session cannot be revived | ERR-F011 |
| ERR-QA-085 | ERR-F011 | Duplicate tenant subdomain | Create tenant duplicate → Submit | 409 conflict; no duplicate tenant | ERR-F011 |
| ERR-QA-086 | ERR-F011 | Subscription past due | Billing dunning reaches threshold → Apply dunning | Tenant entitlement/status follows Module 3 policy | ERR-F011 |
| ERR-QA-087 | ERR-F011 | Student room not in path | Student attempts room action → Request room state mutation | 403/no progress side effect | ERR-F011 |
| ERR-QA-088 | ERR-F011 | Empty/invalid problem test case | Author submits invalid testcase → Save problem | Validation rejects invalid content | ERR-F011 |
| ERR-QA-089 | ERR-F011 | Assessment deadline boundary | Submission arrives at end time → Submit | Deadline timezone/inclusivity rule applied | ERR-F011 |
| ERR-QA-090 | ERR-F011 | Certificate render missing recipient | Credential payload incomplete → Render certificate | Worker handles safely; no unhandled crash or false issue | ERR-F011 |
| ERR-QA-091 | ERR-F012 | Purge old dispatched outbox event | Record beyond retention → Run cleanup | Only approved eligible records purged | ERR-F012 |
| ERR-QA-092 | ERR-F012 | Purge unresolved failed event | DLQ item unresolved → Run cleanup | Record retained/recoverable | ERR-F012 |
| ERR-QA-093 | ERR-F012 | Legal hold on operational record | Record under hold → Run cleanup | No purge | ERR-F012 |
| ERR-QA-094 | ERR-F012 | Archive batch partial failure | Some rows fail archive → Run batch | Successful/failed counts and retries tracked | ERR-F012 |
| ERR-QA-095 | ERR-F012 | Cleanup cron overlap | Two cleanup instances → Run simultaneously | No duplicate destructive action | ERR-F012 |
| ERR-QA-096 | ERR-F012 | Restore/replay after archive | Archived event selected for recovery → Authorized restore/replay | Recovery access and integrity preserved | ERR-F012 |

## Source-regression and owner-module integration cases

> ERR-QA-097–132 are additional documentation tests. They are not executed. Decision-dependent cases remain blocked until their referenced owner decisions are approved.

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ERR-QA-097 | ERR-F003 | Atomic idempotency reservation | Two same-scope requests with same key arrive before either completes | Exactly one reservation wins; handler is not invoked twice | ERR-D05/D25; SUBMIT-D10 |
| ERR-QA-098 | ERR-F003 | Same key used for another route or payload | Existing key is completed; submit a different method, route, context or body | HTTP 409 `IDEMPOTENCY_KEY_REUSED`; response from another operation is never replayed | ERR-D05/D06/D25; OWN-18.1 |
| ERR-QA-099 | ERR-F003 | Anonymous idempotency namespace | Two independent callers use the same key on eligible public routes | No response or operation identity is shared; anonymous policy is explicit | ERR-D05/D25 |
| ERR-QA-100 | ERR-F003 | Missing or invalid required key | Required endpoint called without key or with malformed key | Validation failure; required idempotency is not silently bypassed | ERR-D05/D25; SUBMIT-D10 |
| ERR-QA-101 | ERR-F003 | Processing reservation expires while operation runs | Mutation exceeds configured processing lease; same request is retried | Reconciliation or lease renewal prevents a second handler execution | ERR-D06/D07/D25 |
| ERR-QA-102 | ERR-F003 | Replay response fidelity | First mutation returns non-default status and headers; repeat same completed request | Approved status/body/replay metadata are consistent | ERR-D06/D23 |
| ERR-QA-103 | ERR-F003 | Commit succeeds but response is lost | Business mutation and outbox commit; connection drops before response; client retries same key | Committed result is reconciled/replayed; no duplicate side effect | ERR-D06/D07/D20/D25; SUB-D34 |
| ERR-QA-104 | ERR-F003/F007 | Redis disabled versus runtime outage | Compare missing REDIS_URL with configured Redis that becomes unavailable | Distinct states follow feature-specific policy; critical idempotency is not silently bypassed | ERR-D08/D09/D26 |
| ERR-QA-105 | ERR-F004 | Null quota for unlimited plan | Quota resolver returns null for an approved unmetered plan | Null remains unmetered only if approved; it does not fall through to starter | ERR-D10/D11/D27 |
| ERR-QA-106 | ERR-F004 | Unknown plan or failed subscription lookup | Plan code is unknown or DB lookup fails | Explicit error/default behavior; no legacy starter fallback is assumed | ERR-D10/D11/D27 |
| ERR-QA-107 | ERR-F004 | Fixed-window boundary burst | Requests approach quota at end of one minute and start of next | Approved algorithm/burst policy prevents unintended double admission | ERR-D10/D27 |
| ERR-QA-108 | ERR-F004 | Concurrent quota boundary | Many requests race on final available quota units | Atomic admission enforces approved limit | ERR-D10/D11/D27 |
| ERR-QA-109 | ERR-F004 | Retry-After accuracy | Request is limited near expiry of quota window | Retry metadata reflects actual approved retry point, not a hardcoded full window | ERR-D02/D10/D11 |
| ERR-QA-110 | ERR-F005 | Fairness rejection does not leak slot | Tenant reaches concurrency cap; additional jobs are rejected/deferred repeatedly | Counter/lease remains accurate; rejected jobs do not consume slots permanently | ERR-D12/D28 |
| ERR-QA-111 | ERR-F005 | Job outlives fairness lease | Active job duration exceeds lease/TTL; another same-tenant job arrives | Lease renewal/ownership prevents accidental oversubscription | ERR-D12/D28 |
| ERR-QA-112 | ERR-F005/F007 | Missing tenant context or Redis error | Job has no tenantId or Redis increment fails | Reject/quarantine or approved global policy; no silent fairness bypass | ERR-D08/D12/D26/D28 |
| ERR-QA-113 | ERR-F006 | Multiple outbox dispatchers claim same row | Two dispatcher instances fetch same pending batch concurrently | Durable transaction/lease allows one valid claim; duplicate processing is prevented or consumer-safe | ERR-D13/D29; FSM-D15/D16 |
| ERR-QA-114 | ERR-F006 | Event has no registered consumer | Dispatcher receives unknown eventType | Not silently marked complete unless explicit allow-discard policy exists; alert/quarantine is observable | ERR-D13/D29 |
| ERR-QA-115 | ERR-F006 | One of multiple consumers fails | One handler commits; another handler errors | Retry does not repeat committed side effect; per-consumer dedupe is durable | ERR-D13/D20/D29; FSM-F012 |
| ERR-QA-116 | ERR-F006 | Consumer marker and side effect are split | Consumer writes dedupe marker; downstream mutation then fails | Marker cannot suppress required recovery; atomicity/compensation/reconciliation applies | ERR-D20/D29; SUB-D35; ASMT-D35 |
| ERR-QA-117 | ERR-F006 | DLQ copy fails | Failed event selected for DLQ; insert to failed table fails | Original event remains recoverable and is not marked dispatched/resolved | ERR-D14/D30 |
| ERR-QA-118 | ERR-F006 | Concurrent DLQ replay | Two authorized operators replay same unresolved entry simultaneously | One canonical replay or duplicate-safe action; source resolution is atomic | ERR-D14/D30 |
| ERR-QA-119 | ERR-F006/F012 | DLQ diagnostic provenance | Event reaches DLQ after repeated failure | Safe classification, correlation and original event identity are retained per redaction policy | ERR-D14/D19/D21/D30 |
| ERR-QA-120 | ERR-F012 | Cleanup races with transfer/replay | Retention job runs while event is unresolved, replaying or held | Record excluded from purge until safely resolved and retention eligibility confirmed | ERR-D14/D21/D30; Module 15 |
| ERR-QA-121 | ERR-F007 | Redis reconnect after transient disconnect | Only if Redis is added later (OWN-1.9): configured Redis loses network then returns | Exponential + jitter backoff 1–30 s restores the connection; no permanent disconnect from null retry strategy | ERR-D08/D09/D26; OWN-1.9 |
| ERR-QA-122 | ERR-F002/F007 | Health with no Redis and partial DB failure | Redis not deployed (OWN-1.9); one required schema/migration check fails while the DB responds | Redis is not a readiness dependency; readiness fails on the required DB/migration check | ERR-D17/D31; OWN-1.9 |
| ERR-QA-123 | ERR-F008 | One Prisma schema client fails at startup | Required schema client fails; platform client responds | Process readiness follows required-schema policy, not only platform DB check | ERR-D16/D17/D31 |
| ERR-QA-124 | ERR-F008 | Pool exhaustion and P2024 mapping | DB pool reaches configured limit and query times out | Bounded safe response; observable diagnostic; no SQL leak; retry only when safe | ERR-D02/D16/D19/D31 |
| ERR-QA-125 | ERR-F009 | Judge0 request stalls after token submission | External fetch hangs or poll deadline is reached | Module 6/7 deadline/recovery applies; after tokens exist, poll/reconcile existing tokens rather than re-submit | ERR-D15/D32; SUBMIT-D11/D12; EVAL-D19 |
| ERR-QA-126 | ERR-F009 | Payment webhook secret absent | Gateway webhook arrives with missing/misconfigured secret | Fail closed; no payment/subscription mutation | SUB-D30; ERR-D15 |
| ERR-QA-127 | ERR-F009 | Payment timeout with uncertain outcome | Payment/capture/refund request times out after provider may have received it | Reconcile provider/local state with same logical idempotency identity before another financial side effect | ERR-D07/D15/D20; SUB-D31/D32/D34 |
| ERR-QA-128 | ERR-F010 | Concurrent refresh fails | Several requests wait for one refresh; refresh endpoint fails | All waiting promises settle with safe auth failure; no request remains pending indefinitely | ERR-D18/D32 |
| ERR-QA-129 | ERR-F010 | Logical POST retry preserves key | POST is replayed by refresh or approved retry mechanism | Original Idempotency-Key and payload fingerprint are retained | ERR-D05/D18/D25/D32; SUBMIT-D10 |
| ERR-QA-130 | ERR-F010 | ErrorBoundary exposes internal exception | Component throws Error containing internal data/token/SQL | UI shows safe recovery message; protected diagnostics use redaction | ERR-D03/D18/D19 |
| ERR-QA-131 | ERR-F011 | Required audit persistence fails | Operation requires audit; DB/outbox audit write fails | Privileged/security-sensitive event: operation fails; ordinary event: operation proceeds and the audit event is retried durably with de-duplication; failure observable, never silently dropped | AUD-F010; AUD-D07/D08; OWN-3.1; ERR-D19/D20 |
| ERR-QA-132 | ERR-F011 | Notification channel fails after source commit | Domain event is committed; email/realtime channel is unavailable | Source mutation remains committed; channel retry/status follows Module 13 policy without false delivery claim or source rollback | NOTIF-F009; NOTIF-D13/D24/D25; ERR-D13/D20 |

## Adopted resilience defaults — OWN decisions (added 2026-11-16)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ERR-QA-133 | ERR-F004 | Concurrent requests at a rate limit without Redis | Demo deployment (no Redis); 50 parallel requests from one user at the 300/min boundary | Atomic PostgreSQL-backed counting admits no more than the limit; excess requests get HTTP 429 with Retry-After; no Redis dependency | OWN-1.9; ERR-D10 |
| ERR-QA-134 | ERR-F004 | Default rate limits and configuration | Exceed each default: authenticated 300/min; unauthenticated IP 60/min; certificate verification 20/min per IP; Group join 10/hour per Student; new tickets 10/day per user; then change one limit in configuration | Each returns HTTP 429 with Retry-After; rate-limit events recorded without sensitive data; the changed limit applies without a code change | OWN-11.6; ERR-D10/D11 |
| ERR-QA-135 | ERR-F005 | Round-robin per College | College A has 100 pending submissions, College B 2, College C none; workers claim with bounded concurrency | Claims alternate A, B, A, B, then A only; FIFO within each College; College C is skipped; B is never starved by A | OWN-3.4/12.15; ERR-D12/D28 |
| ERR-QA-136 | ERR-F009 | Evaluation deadlines | Submission waits 10 minutes in the queue, then a test case runs in Judge0 longer than 120 s; separately a run exceeds 15 minutes from dispatch | Queue waiting is not counted against the Student; the 120 s limit counts from processing start; the 15-minute cap ends the run as an operational timeout, never TLE/Wrong Answer; dispatch, processing start, completion and timeout reason recorded | OWN-8.2; SUBMIT-D12 |
| ERR-QA-137 | ERR-F009/F011 | Operational failure recovery | Judge0 fails during a Lab run; Judge0 recovers; recovery run also fails; SUPER_ADMIN requests a manual rejudge while recovery is active | One automatic recovery run starts once Judge0 is healthy; after its failure the Student may resubmit without consuming a Lab attempt; manual rejudge is rejected while the run or its recovery is active; no duplicate recovery | OWN-8.3; LAB-D18; EVAL-D14 |

## Idempotency, concurrency and load target — OWN decisions (added 2026-11-23)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ERR-QA-138 | ERR-F003 | Mandatory idempotency on duplicate-sensitive operations | Call the refund request and bulk Problem import endpoints without an Idempotency-Key; then repeat each with the same key and payload | Requests without a key are rejected (validation error; no side effect); same key + same payload replays the original outcome with no second refund or import; same key + changed payload returns HTTP 409 | OWN-13.10; OWN-14.1; ERR-D05/D07/D25 (added by OWN-13.10, 2026-11-23) |
| ERR-QA-139 | ERR-F003/F011 | Optimistic concurrency on an ordinary update | Two staff members load the same record version and both save an ordinary update | The first update succeeds and increments the version; the second returns HTTP 409 (stale) and changes nothing; the client must reload | OWN-13.10; ERR-D02; FSM-D16 (added by OWN-13.10, 2026-11-23) |
| ERR-QA-140 | ERR-F005/F008 | Demo load-test target | Provisional infrastructure (API 2 × 1 vCPU/2 GiB, RDS db.t4g.medium, Judge0 ≥ 8 vCPU host); drive 500 active users with 150 simultaneous submission requests across at least two Colleges | p50/p95/p99 reported separately for API latency, queue wait, Judge0 execution and end-to-end result time; API p95 < 500 ms and result p95 ≤ 15 s (OWN-5.4) checked under this workload; round-robin across Colleges holds; DB connections stay within budget; infrastructure is confirmed or resized from the measured results | OWN-14.2; OWN-5.4/12.15; ERR-D12/D16/D33 (added by OWN-14.2, 2026-11-23) |

## Duplicate import and seat-capacity conflicts — Session 15 (added 2026-11-23)

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ERR-QA-141 | ERR-F001/F003 | `DUPLICATE_IMPORT` conflict | Bulk import of file A into College A / Department A completes; the same file is uploaded again under a new Idempotency-Key; then the original key is replayed with file A within 24 hours | New key: HTTP 409 with code `DUPLICATE_IMPORT`, safe message and details naming only the existing job; no new job, no Problem created. Original key + same payload within 24 hours: the original job outcome is replayed (ERR-D07), not a new 409 | OWN-15.6; ERR-D01/D02/D07/D25 (added by OWN-15.6, 2026-11-23) |
| ERR-QA-142 | ERR-F003 | Repeat after a failed import | File B import job ends FAILED; file B is uploaded again under a new key | Accepted as a new job; no `DUPLICATE_IMPORT` | OWN-15.6 (added by OWN-15.6, 2026-11-23) |
| ERR-QA-143 | ERR-F001/F003/F011 | `SEAT_CAPACITY_EXCEEDED` conflict and race | College with one free seat; two SUPER_ADMIN requests reactivate two different DEACTIVATED Students at the same time; then a third reactivation with no free seat | Exactly one concurrent request succeeds; the other and the third return HTTP 409 `SEAT_CAPACITY_EXCEEDED` with a safe message and no other Students' details; no state change and no seat consumed for the rejected requests | OWN-15.3; OWN-7.2; ERR-D02 (added by OWN-15.3, 2026-11-23) |

## Coverage / gates
- **Total:** 143 sequential cases, ERR-QA-001–143 (96 existing cases retained, 36 source-regression/owner-module integration cases and 5 adopted-default cases added on 2026-11-16; 3 cases ERR-QA-138–140 added on 2026-11-23 for OWN-13.10 and OWN-14.2; 3 cases ERR-QA-141–143 added on 2026-11-23 for OWN-15.3/15.6).
- Coverage: API error envelope, trace/health, idempotency, rate limits, tenant fairness, outbox/DLQ, Redis, DB pool, external providers, frontend refresh/retry, cross-module edge cases, archive/purge.
- ERR-D01–D32 are adopted (2026-11-11) with the 2026-11-16 amendments (OWN-1.9/3.4/8.2/8.3/11.6/12.15); legacy-phrased expected results (e.g. "per policy") are read against the adopted rule in the Module 18 README §9.
- Modules 1–17 must confirm domain-specific edge cases and compensation semantics. None of these cases is marked executed by this documentation revision.
