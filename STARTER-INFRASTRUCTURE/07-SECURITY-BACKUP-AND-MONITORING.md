# 07 — Security, Backup and Monitoring

## 1. IAM identity and access

- Root user: MFA enabled; no root access keys; emergency-only.
- Human console access: IAM Identity Center; named identities; MFA.
- Developer permission: least-privilege development resources; no default production data access.
- Billing permission: cost and billing access separated from engineering administration.
- ECS: distinct execution role and task roles for API, submission worker and platform worker.
- CI/CD: use GitHub OIDC federation to assume a narrowly scoped deployment role instead of long-lived AWS access keys, if the CI platform supports it.
- Database: separate runtime and migration credentials; master credential only for controlled administration.

Do not share credentials in chat, GitHub issues, source files or frontend build variables.

## 2. Secrets Manager

Create secrets by environment and purpose, for example:
- dezolver/demo/database-app
- dezolver/demo/judge0-auth-token (self-hosted Judge0 `X-Auth-Token` / `X-Auth-User`)
- dezolver/demo/jwt-signing
- dezolver/demo/email-provider (SES SMTP credentials only if SMTP is used; otherwise the platform worker task role sends through the SES API)
- dezolver/demo/redis-auth only if ElastiCache is added later (OWN-1.9)

Store only values needed by that task. Attach resource-specific secret read permission to the task role/execution path. ECS task definitions can inject secrets by ARN; changing a secret does not automatically change the value inside a running task, so redeploy/restart tasks as required. Plan secret rotation and verify application behavior before enabling automatic rotation.

## 2a. Email: Amazon SES (OWN-10.8)

| Item | Setting |
|---|---|
| Service and region | Amazon SES in `ap-south-1` |
| Sender | `no-reply@dezprox.com` (domain identity `dezprox.com`) |
| Domain authentication | Verify the domain; publish Easy DKIM records; SPF (custom MAIL FROM domain recommended so SPF aligns); DMARC record for `dezprox.com` |
| Bounce and complaint handling | Configuration set with event publishing (or SNS notifications) for bounces and complaints; the platform worker records them and suppresses further sends to hard-bouncing or complaining addresses; alarm on bounce and complaint rates |
| Credentials | Task role permission for the SES API, or SMTP credentials in Secrets Manager; never in code or frontend |
| Environments | Separate dev and prod configuration (configuration sets, identities/sender settings); dev sends only to controlled recipients |
| Production gate | **No production email until DNS verification (domain, DKIM, SPF/MAIL FROM, DMARC) is complete** and the account is out of the SES sandbox |

Amazon SES is the production transactional email provider for all platform email, including invitations, through the SES API or the SES SMTP endpoint; the earlier "existing SMTP" reference is superseded (OWN-12.3). Sender `no-reply@dezprox.com` confirmed (OWN-12.3a). Email is sent by the platform worker (OWN-1.7).

## 3. Encryption

| Service | Starter setting |
|---|---|
| RDS PostgreSQL | Encryption at rest ON; TLS in transit enforced |
| S3 | Default server-side encryption ON; Block Public Access ON |
| ElastiCache (only if added later) | Encryption at rest/in transit ON where supported; TLS clients |
| EBS/ephemeral volumes | AWS-managed encryption where service supports it, including the Judge0 EC2 host volumes |
| CloudWatch logs | Encryption at rest by service; KMS only if policy requires customer control |
| Secrets Manager | Service encryption; customer-managed KMS key only where needed |

Use AWS-managed keys for the simplest demo unless the security policy requires customer-managed key lifecycle and key-level audit. KMS customer-managed keys add policy and cost/operations responsibilities.

**Audit tamper protection (OWN-3.5):** no S3 Object Lock and no dedicated KMS audit key for the pilot. A **mandatory production-readiness gate** applies before production onboarding: Object Lock, a KMS key, access restrictions and retention for audit data must be configured and verified. Absence of Object Lock never permits modifying or deleting audit records (AuditLog stays append-only in PostgreSQL). Gate owner: Dinesh (CTO, Security); deadline: before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13).

## 4. Web and API protection

- TLS for frontend, API and database connections (and cache, if added later).
- ALB security group accepts only 443 from the internet; 80 redirects to 443.
- API security group accepts app port only from ALB security group.
- RDS accepts PostgreSQL port only from API/worker security groups.
- Judge0 host accepts its API port only from the submission worker security group; no public endpoint.
- Cache (if added later) accepts Valkey port only from API/worker security groups.
- CORS allowlist contains exact app origin(s), not wildcard.
- Rate-limit server-side and atomically in PostgreSQL (OWN-1.9): authenticated user 300/min, unauthenticated IP 60/min, public certificate verification 20/min per IP, stricter limits for authentication and invitation endpoints; HTTP 429 with `Retry-After` (OWN-11.6).
- Apply request body size limits, validation and content-type checks.
- Configure AWS WAF for a public pilot if budget/operations permit: associate a web ACL with the regional ALB; start AWS Managed Common Rule Set and Known Bad Inputs in Count mode, tune false positives, then move to Block; add a rate-based rule for abuse-sensitive routes. Review per-request and rule charges.
- Keep admin endpoints behind normal identity and permissions; IP allowlisting can be defense-in-depth, not a replacement for auth.

For a low-cost private demo, WAF may be deferred if the endpoint is access-restricted; before public college pilot, assess WAF and an application security review.

## 5. File security

- Private S3 buckets; public access block at account and bucket level.
- Pre-signed URLs are short-lived and object-specific.
- Validate file signature, size, checksum and ownership.
- Scan uploaded files before making available.
- Keep quarantined files inaccessible to end users.
- Restrict object access by task role and object prefix where appropriate.
- Do not put PII in object keys or logs.

## 6. Student data protection

- Collect minimum student data necessary for academic workflow.
- Define field-level access and staff visibility.
- Apply college, department, section, group and ownership checks on server side.
- Audit privileged viewing/export/download according to M15 rules.
- Define correction, retention, export and deletion processes.
- Validate legal notices, consent/legal basis, processor agreements and applicable Indian data-protection obligations with qualified counsel; this infrastructure guide does not certify legal compliance. OWN-11.1 (DPDP Act 2023 roles, access/correction/erasure workflows) requires legal review before onboarding real students; retention defaults are in OWN-11.2.

## 7. Backups and recovery

### PostgreSQL

Demo: automated backups ON, 7-day retention, manual snapshot before risky migration, test point-in-time restore.

Pilot: Multi-AZ ON, deletion protection ON, backup retention based on approved RPO and policy, cross-region snapshot copy considered for disaster recovery, regular restore drills.

### S3

Versioning ON for student documents and certificates. Restrict DeleteObjectVersion. Define lifecycle only after retention decision. Consider cross-region replication for critical production buckets if recovery objectives justify the cost. Test object restoration and metadata consistency.

### Queue, outbox and cache

The job queue and outbox are PostgreSQL tables (OWN-1.4), so they are covered by RDS backups and point-in-time restore. After a restore, workers recover expired leases; replay dead-letter rows only through the authorized, audited process (ERR-D14). There is no Redis initially (OWN-1.9); if a cache is added later, assume it can be lost and rebuild entries. Never use a cache as the only persistence layer for student or financial data.

### Judge0 host

The self-hosted Judge0 instance holds no authoritative DEZOLVER data; rebuild it from the pinned release and `judge0.conf` rather than restoring it. Keep its configuration (without secrets) under version control.

### Recovery objectives

Pilot engineering targets (OWN-5.4; not contractual SLAs): **RPO 24 h, RTO 8 h**, 99.5% uptime in term time. Document backup, restore and DR procedures and test them before the first live College.

## 8. CloudWatch monitoring

Create log groups:
- /ecs/dezolver/demo/api
- /ecs/dezolver/demo/submission-worker
- /ecs/dezolver/demo/platform-worker
- /ec2/dezolver/demo/judge0 (Judge0 host and container logs)

Retention: 14 days for demo; increase for pilot according to policy and cost. Use structured JSON logs, request IDs, correlation IDs, module and operation names. Never log password, token, source code, hidden testcase input or full sensitive payload.

Create alarms for:
- ECS task stopped/unhealthy and service desired/running mismatch;
- ALB 5xx, target 5xx, unhealthy host count and elevated response time;
- RDS CPU, FreeableMemory, DatabaseConnections and FreeStorageSpace;
- PostgreSQL queue: oldest pending age (per College), pending count, expired leases and dead-letter row count (custom metrics);
- Judge0: queue size and failed workers from `GET /workers`, HTTP 503 rate, timeout rate, host CPU/memory/disk;
- SES bounce and complaint rates;
- submission result latency against the 15 s p95 target and API latency against 500 ms p95 (OWN-5.4);
- worker error count/restarts;
- cache memory, CPU, evictions and connection errors (only if a cache is added later);
- S3 4xx/5xx patterns where observable;
- budget actual/forecasted threshold.

CloudTrail management events should be retained for account operations. S3 data events can be enabled for sensitive buckets, but assess their event charges and volume.

## 9. Cost alerts

Create a monthly AWS Cost Budget and set alert notifications at 50%, 80% and 100% of the approved budget; add forecasted threshold alerts if useful. Budget alerts on their own are notifications, not hard spending caps. AWS Budgets **actions** can, automatically or after approval, apply an IAM policy or SCP or target specific EC2/RDS instances when a threshold is reached; use them only with a deliberate decision, because stopping RDS or the Judge0 host interrupts the service. Configure account-level anomaly detection if appropriate.

## 10. References

- [ECS IAM role model](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-iam-role-overview.html)
- [ECS secrets in task definitions](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/intro.html)
- [AWS KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html)
- [RDS automated backups](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)
- [AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/create-cost-budget.html)
- [AWS Budgets actions](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-controls.html)
- [Amazon SES email authentication (SPF, DKIM, DMARC)](https://docs.aws.amazon.com/ses/latest/dg/email-authentication-methods.html)
- [Amazon SES bounce and complaint notifications](https://docs.aws.amazon.com/ses/latest/dg/monitor-sending-activity-using-notifications.html)
- [CloudWatch log retention](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/Working-with-log-groups-and-streams.html)
