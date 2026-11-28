# 06 — Cache, Queues and Judge0

**Realigned 16 November 2026** to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md):
- **Queue:** PostgreSQL-backed (OWN-1.4). The earlier Amazon SQS design (queues, DLQs, SQS IAM and SQS settings) is **withdrawn**; review item R-C14 (SQS settings vs ERR-D13/D14/D28) is therefore moot.
- **Cache:** Redis deferred; ElastiCache optional/later (OWN-1.9).
- **Workers:** two — submission worker and platform worker (OWN-1.7).
- **Realtime:** none; REST polling only (OWN-1.8).
- **Judge0:** public Judge0 CE with dummy data only during early development; official Judge0 CE self-hosted on AWS EC2 before real data (OWN-1.5, OWN-2.8, OWN-12.2). No separate VPS path.

- **Judge0 timing (OWN-16.10, 28 Nov 2026):** self-hosted before demo milestone D7 (load test and demo acceptance).

**Updated 23 November 2026** for Baseline §12: Judge0 cleanup only after results are persisted, with fallback cleanup (OWN-13.8, §4.3/§4.8); provisional Judge0 host size and demo load-test target (OWN-14.2, §4.2).

## 1. Redis-compatible cache: optional, deferred

**No Redis/ElastiCache is provisioned initially** (OWN-1.9). Rate limiting (OWN-11.6) and OTP/request tracking are PostgreSQL-backed and atomic. PostgreSQL remains the only durable store. The application keeps cache and rate-limit access behind adapters so Redis can be added later without changing business logic ("Redis-ready").

Add ElastiCache only when measured traffic or performance justifies it (for example, rate-limit or configuration reads loading PostgreSQL). If added later, use these starter settings:

| Setting | Value (only if ElastiCache is added later) |
|---|---|
| Engine | Valkey |
| Engine version | Latest supported release shown in Mumbai (or approved compatible release) |
| Deployment | Node-based cache, cluster mode disabled |
| Node type | cache.t4g.micro; confirm region/engine availability before creation |
| Node count | 1 primary, no replica for disposable demo |
| VPC / subnet group | dezolver-demo-vpc; Private Data A and Private Data B |
| Public access | No; VPC only |
| Security group | sg-dezolver-cache; TCP 6379 from API/worker SGs only |
| Encryption | At rest where offered; in transit ON |
| AUTH / RBAC | Enable user-group authentication or AUTH token; TLS is required for AUTH |
| Automatic failover / Multi-AZ | OFF for single-node demo; ON with replica before relying on it in production |
| Snapshot/backup | Cache is rebuildable; don't use as a durable database |

What may later belong in a cache: frequently read configuration and metadata, rebuildable cache entries, and (if moved from PostgreSQL) rate-limit counters. Do not use a cache as the only store for student profiles, final scores, payment records, certificates, document metadata, audit history, session lifecycle, queue state or idempotency keys. A cache outage must fall back to PostgreSQL.

## 2. PostgreSQL-backed queue

**Decided (OWN-1.4):** jobs are rows in PostgreSQL tables in the RDS instance. There is no SQS and no BullMQ for jobs. The physical tables follow the approved schema (Demo Pack and demo schema); this section describes the infrastructure behaviour only.

### Queues and consumers

| Logical queue | Consumer | Contents |
|---|---|---|
| Submission queue | Submission worker | One row per SubmissionRun to evaluate, written in the same transaction as the submission/run (HTTP 202 only after commit) |
| Outbox / platform jobs | Platform worker | Transactional outbox events (adopted: FSM-D15, AUD-D07, NOTIF-D25; OWN-2.6) and platform jobs: notifications, file checks, certificates, Problem bulk imports (OWN-14.1), scheduled tasks |

### Claiming

- Workers claim rows with `SELECT … FOR UPDATE SKIP LOCKED` in a short transaction and set a **renewable lease** (30 seconds, renewed while processing; ERR-D28). An expired lease makes the row claimable again.
- **Per-College round-robin** for submissions (OWN-3.4): rotate across Colleges that have pending rows; within a College take the oldest row first (FIFO); skip Colleges with nothing pending. No weights in the pilot; keep the claim query extensible to weighted fair queuing later (ERR-D12). A row without a valid College is quarantined (ERR-D28).
- **Bounded execution concurrency** (OWN-12.15): a burst (up to 300 Students × 50 test cases = 15,000 Judge0 jobs) is never dispatched at once; the submission worker limits in-flight Judge0 submissions to a configured bound within Judge0 capacity and `MAX_QUEUE_SIZE`. Queue wait, Judge0 execution time and end-to-end latency are measured separately; the p95 ≤ 15 s target must be demonstrated by representative and worst-case load tests before production onboarding.
- Acknowledge by marking the row complete in the same transaction that persists the result. A crash before that commit leaves the lease to expire and the row to be retried; consumers deduplicate by event/run identity, so duplicates do not double-score.
- Graceful shutdown: stop claiming, finish or release leased rows, exit.

### Retry and dead letters

- Outbox/platform retries: up to 8 with exponential backoff and jitter, max 15 minutes (ERR-D13); then a dead-letter row kept 90 days with authorized, audited replay (ERR-D14); delivered outbox rows archived after 30 days (ERR-D21).
- Submission runs: 120 seconds per test case from when it starts processing in Judge0, plus a 15-minute hard cap from dispatch; queue waiting never counts as a Student time-limit failure (OWN-8.2). Operational failures get one automatic recovery run once Judge0 is healthy and never consume an attempt (OWN-8.3).
- Idempotency keys are valid 24 hours per Student and submission context (OWN-3.7).

### Row payload rule

Queue and outbox rows carry opaque references (submission ID, run ID, event ID, correlation ID), not student PII, private documents, hidden test case data, payment credentials or file bytes. Source code stays in the owning submission tables. Example logical payload (illustrative, not an adopted contract):

~~~json
{
  "eventId": "generated-id",
  "eventType": "submission.execute.requested",
  "schemaVersion": 1,
  "submissionId": "opaque-submission-id",
  "runId": "opaque-run-id",
  "correlationId": "opaque-correlation-id"
}
~~~

### Outbox

The business change and its outbox row commit in one PostgreSQL transaction (adopted). Never call an external provider (Judge0, SES) inside that transaction; workers perform external side effects after commit and record the outcome idempotently.

## 3. Event/job separation

- Submission job: request worker action for a specific submission/run.
- Notification job: deliver an approved notification to a recipient/channel (platform worker).
- Platform job: generate a certificate, scan an upload, run a Problem bulk import (OWN-14.1) or run a scheduled task (platform worker).
- Domain event: immutable fact that an owner module committed a business change.

A job is not automatically a domain event. A notification delivery failure must not undo committed course/submission business state where the owner policy treats notification as downstream.

## 4. Judge0

### 4.1 Hosting path (OWN-1.5, OWN-2.8)

| Phase | Judge0 | Data allowed |
|---|---|---|
| Early development | Public Judge0 CE endpoint (`ce.judge0.com`), after reviewing current terms, quotas and acceptable-use rules | **Dummy, non-sensitive data only.** Never real student code, real hidden test cases or personal data; tokens and stored data are outside DEZOLVER control |
| Before any real College, real student submission or real hidden test case | **Official upstream Judge0 CE** (not Extra CE), pinned tested release, Docker Compose on an AWS EC2 host in `ap-south-1` (design below) | Real data |
| Later scaling | Separate Judge0 execution hosts sized by concurrent submissions | Real data |

OWN-12.2 confirms this path: the earlier "managed cloud / Linux VPS" wording is superseded and there is no separate VPS path. The EC2 deployment must be security-configured, load-tested and operationally validated before any real College or Student data.

The Judge0 endpoint URL is backend configuration, never hard-coded (OWN-2.8). Do not run Judge0 on the API, worker or database hosts. Judge0 cannot run on ECS Fargate, which does not allow the privileged containers Judge0's sandbox needs.

### 4.2 Judge0 EC2 host design

| Item | Design |
|---|---|
| Software | Official upstream Judge0 CE from the `judge0/judge0` project, deployed with its Docker Compose files (`docker-compose.yml` + `judge0.conf`). Pin one tested release (BUILD-READINESS/03 §8 was written against v1.13.1); record the exact version in configuration; never track `latest` |
| Components on the host | Judge0 API server and Judge0 workers, plus Judge0's **own internal** PostgreSQL and Redis containers. These are Judge0 implementation details on the Judge0 host only; they are not DEZOLVER's database or cache and hold no DEZOLVER business state |
| Host OS requirements | Linux host configured for **cgroup v1** (Judge0 1.13.x / isolate requirement; on distributions that default to cgroup v2, switch the host to cgroup v1 as described in the Judge0 deployment instructions) and Docker with **privileged** containers for the Judge0 server and workers |
| Instance | Single x86_64 EC2 instance for the pilot: **one compute-optimised host of ≥ 8 vCPU** (provisional, OWN-14.2). The demo load-test target is **500 active users and 150 simultaneous submission requests**; the size stays provisional until realistic load testing confirms Judge0 execution concurrency (with API performance and database capacity) before the first live College (OWN-5.4, OWN-12.15). Scale workers and EC2 capacity on measured results; Judge0 worker count and `MAX_QUEUE_SIZE` are set from the same test |
| Network placement | Private execution subnet (see 02 §3); no public IP; no public DNS name |
| Security group | `sg-dezolver-judge0`: inbound only the Judge0 API port (default 2358) from `sg-dezolver-submission-worker`. No inbound from the API, platform worker, ALB or internet. Outbound HTTPS only for image pulls/patching and SSM; no route to RDS, Secrets Manager or internal admin endpoints |
| Administration | AWS Systems Manager Session Manager; no SSH key exposed to the internet; IMDSv2 required |
| Storage | Encrypted EBS root and data volumes |
| Secrets | Judge0 authentication token(s) generated at provisioning, stored in Secrets Manager, readable by the submission worker task role and the host bootstrap only; never in Git, images or frontend |
| Logs | Host and container logs shipped to CloudWatch; never log source code or hidden test data |
| Patching | Patch OS and container runtime on a schedule; upgrade Judge0 only by pinning a new tested release, then re-run the verification checks in §4.5 |

### 4.3 Server-level settings (`judge0.conf`)

Server-level settings are fixed on the Judge0 host and are **separate from per-submission limits** (§4.4). Source: BUILD-READINESS/03 §8 (S8), approved for infrastructure documents by OWN-6.3.

| Setting | Judge0 default | DEZOLVER value | Reason / status |
|---|---|---|---|
| `ENABLE_NETWORK` / `ALLOW_ENABLE_NETWORK` | `false` / `true` per the v1.13.1 `judge0.conf` comments (03 §8 lists `true` / `true`) | **`false` / `false`**, set explicitly | Student code must not reach any network; `ALLOW_ENABLE_NETWORK=false` stops a request from turning networking on |
| Authentication (`AUTHN_TOKEN` → `X-Auth-Token`; `AUTHZ_TOKEN` → `X-Auth-User`) | Off | **On** | Tokens held only by the DEZOLVER backend in Secrets Manager; prevents direct access to submissions and test data |
| `ENABLE_WAIT_RESULT` | `true` | **`false`** | DEZOLVER submits and polls tokens asynchronously; synchronous waiting does not scale |
| `ENABLE_COMPILER_OPTIONS`, `ENABLE_COMMAND_LINE_ARGUMENTS` | `true` | **`false`** | Reduces attack surface; no decision needs them |
| `ENABLE_SUBMISSION_DELETE` | `false` | **`true`** (OWN-13.8). The submission worker sends an authorised `DELETE /submissions/{token}` (with `X-Auth-Token` and the `X-Auth-User` authorisation token) **only after the run's results are safely persisted** in DEZOLVER; fallback cleanup covers failed or interrupted executions (§4.8) | Otherwise Judge0 keeps source, hidden input and expected output readable by anyone with a token (`?fields=*`) |
| `MAX_MEMORY_LIMIT` | 512000 KB per the v1.13.1 `judge0.conf` comments; 03 §8 lists 256000 KB from `/config_info` | **≥ 256000 KB**, set explicitly and confirmed with `GET /config_info` | Per-submission memory is 256000 KB for all four languages (OWN-2.7, OWN-8.6); either default is compatible |
| `MEMORY_LIMIT` (default) | 128000 KB | Default only; DEZOLVER always sends the limit per submission | Test Java separately: the limit applies to address space and the JVM reserves extra memory |
| `MAX_CPU_TIME_LIMIT` / `MAX_WALL_TIME_LIMIT` | 15 s / 20 s | **`MAX_CPU_TIME_LIMIT` = 15 s** (the maximum effective limit); `MAX_WALL_TIME_LIMIT` ≥ the largest wall-time limit the adapter sends (default 20 s) | Problem base ≤ 5 s; effective = MIN(base × multiplier, 15 s) (OWN-12.9) |
| `MAX_MAX_FILE_SIZE` / `MAX_FILE_SIZE` | 4096 KB / 1024 KB | `MAX_MAX_FILE_SIZE` ≥ the per-submission value (default 4096 KB is sufficient); `MAX_FILE_SIZE` default about 2048 KB | 1 MiB expected outputs (OWN-8.5); output limit at least 1024 KB, about 2048 KB recommended for margin; verify the effective setting on the deployed version (OWN-12.10) |
| `MAX_QUEUE_SIZE` | 100 | Sized for peak load from the load test (OWN-5.4) | One test case = one Judge0 submission; up to 50 cases × 300 concurrent Students per wave; the submission worker bounds execution concurrency so a burst is never dispatched at once (OWN-12.15) |
| HTTP 503 (queue full) | — | Submission worker throttles and retries with backoff | A 503 is an operational condition, never a Student verdict; waiting does not count against the Student (OWN-8.2, OWN-8.3) |
| Network exposure | — | Private subnet only; no public endpoint | See §4.2 |

### 4.4 Per-submission limits (sent by the DEZOLVER adapter)

| Parameter | Value | Source |
|---|---|---|
| `language_id` | From backend configuration populated from `GET /languages` on the connected instance; never hard-coded. Demo Pack IDs 91/102/105/109 are examples to verify | OWN-2.8, OWN-2.3 |
| `cpu_time_limit` | MIN(Problem base time × language multiplier, 15 s), multipliers C++ ×1, Java ×2, JavaScript ×1, Python ×3; base ≤ 5 s; same for all cases of a run | OWN-8.6, OWN-12.9 |
| `wall_time_limit` | ≥ the effective CPU limit and ≤ the server `MAX_WALL_TIME_LIMIT` | OWN-12.9 (implementation note) |
| `memory_limit` | 256000 KB, all languages | OWN-2.7, OWN-8.6 |
| `max_file_size` | ≥ 1024 KB; about 2048 KB recommended (within `MAX_MAX_FILE_SIZE`). The application also enforces its exact 1 MiB output cap server-side and rejects oversized output safely; output is never silently truncated and treated as valid | OWN-12.10 |
| `compiler_options`, `command_line_arguments`, `enable_network` | Never sent | §4.3 |

Limits are server-owned: the browser cannot choose or raise them. Students cannot change them (OWN-8.6).

### 4.5 Monitoring and verification endpoints

| Endpoint | Use |
|---|---|
| `GET /workers` | Queue size and idle, busy and failed Judge0 workers; feeds throttling and CloudWatch alarms (backlog, failed workers) |
| `GET /version`, `GET /isolate` | Confirm the pinned Judge0 release and the sandbox version after provisioning and every upgrade |
| `GET /config_info` | Confirm network, authentication, memory, time, file-size and queue settings took effect |
| `GET /languages` | Read language IDs and compiler versions into backend configuration (OWN-2.8); re-read after every upgrade |
| `GET /statuses` | Confirm the status ID table used by the M7 mapping |

The submission worker (or a CloudWatch agent on the host) publishes Judge0 queue size, failed workers, latency, timeout rate and 503 count as metrics; alarm on backlog, failed workers and outage.

### 4.6 Execution isolation requirements

- No route from the execution sandbox to RDS, Secrets Manager or internal admin endpoints.
- Network disabled for executed code (§4.3).
- Separate Judge0 credentials from normal API user credentials.
- Keep Judge0 tokens private; validate every returned result against the expected submission/run identity.
- Apply CPU, memory, wall-time, process, file and output limits (§4.3, §4.4).
- Use current patched images and kernel/container runtime settings recommended by Judge0.
- Do not expose hidden test case inputs or expected outputs to students (OWN-8.1).
- Monitor backlog, execution latency, timeout and infrastructure failures (§4.5).

### 4.7 Submission flow

~~~mermaid
sequenceDiagram
 participant API as DEZOLVER API
 participant DB as PostgreSQL (state + queue)
 participant W as Submission worker
 participant J as Judge0 (EC2, private)
 participant E as M7 Evaluation
 API->>DB: Persist submission/run + queue row in one transaction
 W->>DB: Claim row (round-robin per College, SKIP LOCKED, lease)
 W->>DB: Reload and validate current run/problem version
 W->>J: Create submissions with server-owned limits (X-Auth-Token)
 J-->>W: Tokens
 W->>J: Poll tokens (no wait=true)
 J-->>W: Execution outcome
 W->>E: Record test case result
 E->>DB: Commit deterministic aggregate and mark queue row complete
 W->>J: Authorised delete of each Judge0 submission, only after that commit (OWN-13.8)
 W->>DB: Record cleanup per token
~~~

Keep processing status separate from the user-code verdict. Judge0 timeout, outage, 503 or incomplete evaluation must not become Wrong Answer (OWN-8.3).

### 4.8 Judge0 cleanup (OWN-13.8)

- **Normal path:** after the transaction that persists the run result (or the operational failure and its recovery run) commits, the submission worker deletes every Judge0 submission of that run with an authorised delete call and records the cleanup time per token. A delete is never sent before the result is persisted, so a lease takeover can still poll stored tokens (Demo Pack §6).
- **Fallback cleanup:** a scheduled job in the submission worker (the only service allowed to reach Judge0, §4.2) deletes Judge0 submissions left behind by failed or interrupted executions (worker crash, lease expiry, run deadline exceeded, failed delete call): tokens whose run is terminal (COMPLETED or FAILED) and not yet cleaned up. A delete that fails is retried with back-off; a token Judge0 no longer knows is treated as cleaned up. A token whose run is still QUEUED or RUNNING is never deleted.
- Cleanup failures are operational metrics and alarms; they never change a verdict, a score or a Student attempt.
- Verify on the pinned release that the delete endpoint, its authorisation and its behaviour for unfinished submissions match the Judge0 API documentation (§4.5 verification run).

## 5. Queue, cache and Judge0 monitoring

PostgreSQL queue: pending rows and oldest pending age per College, expired leases, retry and dead-letter row counts, outbox lag, claim latency. Publish as custom CloudWatch metrics.
Judge0: §4.5; plus the count and oldest age of terminal-run tokens not yet cleaned up (§4.8).
Workers: success/failure counts, processing duration, restarts, concurrency and duplicate-detection count.
Cache (only if added later): CPU, memory, evictions, connections, latency and failover events.

## 6. References

- [PostgreSQL 17 `SELECT … FOR UPDATE SKIP LOCKED`](https://www.postgresql.org/docs/17/sql-select.html#SQL-FOR-UPDATE-SHARE)
- [Judge0 repository and releases](https://github.com/judge0/judge0)
- [Judge0 release notes and deployment procedure (CHANGELOG)](https://github.com/judge0/judge0/blob/master/CHANGELOG.md)
- [Judge0 configuration file `judge0.conf` (v1.13.1)](https://github.com/judge0/judge0/blob/v1.13.1/judge0.conf)
- [Judge0 API documentation](https://github.com/judge0/judge0/blob/master/docs/api/docs.md)
- [ElastiCache supported node types](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/CacheNodes.SupportedTypes.html) (only if a cache is added later)
- [ElastiCache TLS](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/in-transit-encryption-enable.html) (only if a cache is added later)
