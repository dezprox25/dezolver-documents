# 06 — Cache, Queues and Judge0

## 1. Redis-compatible cache: Amazon ElastiCache for Valkey

The current application repository documents ioredis. Use ElastiCache for Valkey only after the application client and commands are verified against the selected Valkey version. Valkey uses the Redis protocol, but validate connection/TLS/auth behavior in staging.

### Starter settings

| Setting | Value |
|---|---|
| Engine | Valkey |
| Engine version | Latest supported 7.2-compatible release shown in Mumbai (or approved compatible release) |
| Deployment | Node-based cache, cluster mode disabled |
| Node type | cache.t4g.micro; confirm region/engine availability before creation |
| Node count | 1 primary, no replica for disposable demo |
| VPC | dezolver-demo-vpc |
| Subnet group | Private Data A and Private Data B |
| Public access | No; VPC only |
| Security group | sg-dezolver-cache; TCP 6379 from API/worker SGs only |
| Encryption at rest | Enabled where offered; use AWS-managed key unless policy needs customer key |
| Encryption in transit | ON |
| AUTH / RBAC | Enable user-group authentication or AUTH token; TLS is required for AUTH |
| Automatic failover / Multi-AZ | OFF for single-node disposable demo; ON with replica before real-data production |
| Snapshot/backup | Cache is rebuildable; don't use as a durable database. Enable snapshots only if an application requirement justifies it |
| Maintenance | Planned off-peak window; review minor-version upgrade behavior |

The t4g.micro node is very small (approximately 0.5 GiB according to AWS's supported node type table). It is a cache starting point only; monitor memory and evictions. If it is unavailable in the region/selected engine combination at creation time, use the smallest supported T4g node offered and record the actual class.

### What belongs in Redis

- Cache for frequently read configuration and metadata.
- Rate-limit counters.
- Short-lived coordination data.
- Socket.IO pub/sub if the app requires it.
- Rebuildable cache entries.

Do not use Redis as the only store for student profiles, final scores, payment records, certificates, document metadata, audit history or permanent session lifecycle.

### App configuration

Use TLS endpoint and port from the ElastiCache console. Store AUTH token/password in Secrets Manager. For ioredis, enable TLS and use the exact endpoint/CA requirements; do not disable certificate checks in production. Configure connection timeout, retry strategy, max retries per request and bounded connection count. Do not place endpoint credentials in the frontend.

## 2. Amazon SQS queues

Use SQS Standard queues for the starter. Standard delivery is at-least-once and can be out of order; workers must be idempotent. Use FIFO only when a specific workflow requires strict ordering and its throughput/deduplication trade-off is understood.

### Create queues

Create these queue pairs in ap-south-1:

| Main queue | Dead-letter queue | Consumer |
|---|---|---|
| dezolver-demo-submissions | dezolver-demo-submissions-dlq | Submission worker |
| dezolver-demo-notifications | dezolver-demo-notifications-dlq | Platform/notification worker |
| dezolver-demo-platform | dezolver-demo-platform-dlq | Platform worker |

### Main queue settings

- Queue type: Standard.
- Visibility timeout: initial 300 seconds for short jobs; if the worker can process longer, set this above expected processing time and extend visibility while processing. Do not set arbitrary long visibility without measuring.
- Message retention: 4 days initially; increase only with recovery/retention need.
- Delivery delay: 0 seconds.
- Maximum message size: set 256 KiB as a DEZOLVER application-level guardrail; queue messages should normally contain only small opaque identifiers and metadata, never code or files.
- Receive message wait time: 20 seconds (long polling).
- Server-side encryption: ON, SQS-managed key (SSE-SQS) for the starter.
- Access policy: owner account only; grant SendMessage to API task role and ReceiveMessage/DeleteMessage/ChangeMessageVisibility to relevant worker role.
- Dead-letter redrive: enabled; maxReceiveCount 5 as an initial retry threshold, tune after failure testing.
- DLQ retention: 14 days; alert on any visible messages.
- Redrive allow policy: restrict the DLQ to its intended source queue(s).
- Tags: Project, Environment, Workload.

SQS Standard queues can deliver duplicates. Acknowledgment means delete the message only after the worker has durably completed its own operation. If a worker crashes after committing but before deleting, redelivery must not duplicate the result.

### Message payload rule

Queue messages should carry opaque references, not student PII, private documents, raw source code, hidden testcase input, payment credentials or large file bytes. Example logical payload:

~~~json
{
  "messageId": "generated-id",
  "eventType": "submission.execute.requested",
  "schemaVersion": 1,
  "submissionId": "opaque-submission-id",
  "runId": "opaque-run-id",
  "correlationId": "opaque-correlation-id"
}
~~~

This is illustrative, not an adopted DEZOLVER event contract. M6/M7/M13/M15/M18 owner decisions must approve actual envelope/version fields and durable dispatch behavior.

### Outbox caution

Do not implement a database write followed by an unprotected SQS SendMessage call as if both were one atomic transaction. The existing cross-module review treats a transactional outbox as a proposal and leaves global behavior open. Obtain owner approval for outbox atomicity, consumer dedupe, acknowledgment, retry and audit semantics before production dispatch.

## 3. Event/job separation

- Submission job: request worker action for a specific submission/run.
- Notification job: deliver an approved notification to a recipient/channel.
- Platform job: generate a certificate, scan an upload or run a scheduled task.
- Domain event: immutable fact that an owner module committed a business change.

A job is not automatically a domain event. A notification delivery failure must not undo committed course/submission business state where the owner policy treats notification as downstream.

## 4. Judge0

### Demo mode

The application repository currently documents https://ce.judge0.com. This external endpoint can be retained temporarily for development/demo only, using dummy code and non-sensitive sample data, after reviewing the current provider terms, quotas and acceptable-use rules. Do not assume service availability, privacy terms, throughput or SLA. Do not send actual student personal data or confidential assessment content until provider terms and data-processing arrangements are approved.

### College pilot / production

Choose one of:
1. A contracted managed Judge0 provider with documented retention, region, security, capacity and SLA terms; or
2. A self-hosted Judge0 environment in a dedicated isolated account/VPC or isolated execution subnetwork.

Do not run Judge0 workers on the API or database host. Executed source code is untrusted.

### Execution isolation requirements

- No route from execution sandbox to RDS, Redis, Secrets Manager or internal admin endpoints.
- Restrict outbound internet from executed code; default deny unless a documented language/problem policy requires an exception.
- Separate Judge0 API credentials from normal API user credentials.
- Keep execution tokens and callback secrets private.
- Apply CPU, memory, wall-time, process, file and output limits.
- Use current patched images and kernel/container runtime settings recommended by Judge0.
- Do not expose hidden testcase inputs or expected outputs to students.
- Validate every returned result against expected submission/run identity.
- Monitor backlog, execution latency, timeout and infrastructure failures.

### Submission flow

~~~mermaid
sequenceDiagram
 participant API as DEZOLVER API
 participant DB as PostgreSQL
 participant Q as SQS
 participant W as Submission worker
 participant J as Judge0
 participant E as M7 Evaluation
 API->>DB: Persist submission/run under M6
 API->>Q: Dispatch approved job reference
 Q-->>W: Deliver job
 W->>DB: Reload and validate current run/problem version
 W->>J: Execute with server-owned limits
 J-->>W: Execution outcome
 W->>E: Record testcase result
 E->>DB: Commit deterministic aggregate
 W-->>Q: Delete message after durable completion
~~~

Keep processing status separate from the user-code verdict. Judge0 timeout/outage/incomplete evaluation must not become Wrong Answer.

## 5. Cache and queue monitoring

Redis: CPU, memory, evictions, connections, latency and failover events.
SQS: ApproximateAgeOfOldestMessage, ApproximateNumberOfMessagesVisible, NotVisible, DLQ message count and receive/delete failures.
Workers: success/failure counts, processing duration, restarts, concurrency and duplicate-detection count.

## 6. References

- [ElastiCache supported node types](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/CacheNodes.SupportedTypes.html)
- [Valkey cluster setup](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/SubnetGroups.designing-cluster-pre.valkey.html)
- [ElastiCache TLS](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/in-transit-encryption-enable.html)
- [SQS Standard queue creation](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/creating-sqs-standard-queues.html)
- [SQS queue parameters](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-configure-queue-parameters.html)
- [SQS dead-letter queues](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html)
- [Judge0 API documentation](https://github.com/judge0/judge0/blob/master/docs/api/docs.md)
