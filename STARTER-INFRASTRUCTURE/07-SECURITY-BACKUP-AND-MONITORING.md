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
- dezolver/demo/redis-auth
- dezolver/demo/judge0-api-key
- dezolver/demo/jwt-signing
- dezolver/demo/email-provider

Store only values needed by that task. Attach resource-specific secret read permission to the task role/execution path. ECS task definitions can inject secrets by ARN; changing a secret does not automatically change the value inside a running task, so redeploy/restart tasks as required. Plan secret rotation and verify application behavior before enabling automatic rotation.

## 3. Encryption

| Service | Starter setting |
|---|---|
| RDS PostgreSQL | Encryption at rest ON; TLS in transit enforced |
| S3 | Default server-side encryption ON; Block Public Access ON |
| SQS | SSE-SQS ON |
| ElastiCache | Encryption at rest/in transit ON where supported; TLS clients |
| EBS/ephemeral volumes | AWS-managed encryption where service supports it |
| CloudWatch logs | Encryption at rest by service; KMS only if policy requires customer control |
| Secrets Manager | Service encryption; customer-managed KMS key only where needed |

Use AWS-managed keys for the simplest demo unless the security policy requires customer-managed key lifecycle and key-level audit. KMS customer-managed keys add policy and cost/operations responsibilities.

## 4. Web and API protection

- TLS for frontend, API, database and cache connections.
- ALB security group accepts only 443 from the internet; 80 redirects to 443.
- API security group accepts app port only from ALB security group.
- RDS accepts PostgreSQL port only from API/worker security groups.
- Cache accepts Valkey port only from API/worker security groups.
- CORS allowlist contains exact app origin(s), not wildcard.
- Rate-limit authentication and submission endpoints.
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
- Validate legal notices, consent/legal basis, processor agreements and applicable Indian data-protection obligations with qualified counsel; this infrastructure guide does not certify legal compliance.

## 7. Backups and recovery

### PostgreSQL

Demo: automated backups ON, 7-day retention, manual snapshot before risky migration, test point-in-time restore.

Pilot: Multi-AZ ON, deletion protection ON, backup retention based on approved RPO and policy, cross-region snapshot copy considered for disaster recovery, regular restore drills.

### S3

Versioning ON for student documents and certificates. Restrict DeleteObjectVersion. Define lifecycle only after retention decision. Consider cross-region replication for critical production buckets if recovery objectives justify the cost. Test object restoration and metadata consistency.

### SQS and Redis

SQS is the durable queue service; messages have retention and DLQ settings. Reconstruct/republish only under the approved outbox/event process. Redis is a cache/coordination layer; assume it can be lost and rebuild cache entries. Never use Redis as the only persistence layer for student or financial data.

### Recovery objectives

Product/operations owners must choose Recovery Point Objective (RPO) and Recovery Time Objective (RTO). This guide does not invent business-approved RPO/RTO values.

## 8. CloudWatch monitoring

Create log groups:
- /ecs/dezolver/demo/api
- /ecs/dezolver/demo/submission-worker
- /ecs/dezolver/demo/platform-worker

Retention: 14 days for demo; increase for pilot according to policy and cost. Use structured JSON logs, request IDs, correlation IDs, module and operation names. Never log password, token, source code, hidden testcase input or full sensitive payload.

Create alarms for:
- ECS task stopped/unhealthy and service desired/running mismatch;
- ALB 5xx, target 5xx, unhealthy host count and elevated response time;
- RDS CPU, FreeableMemory, DatabaseConnections and FreeStorageSpace;
- Redis memory, CPU, evictions and connection errors;
- SQS oldest message age, visible backlog and DLQ visible message count;
- worker error count/restarts;
- S3 4xx/5xx patterns where observable;
- budget actual/forecasted threshold.

CloudTrail management events should be retained for account operations. S3 data events can be enabled for sensitive buckets, but assess their event charges and volume.

## 9. Cost alerts

Create a monthly AWS Cost Budget and set alert notifications at 50%, 80% and 100% of the approved budget; add forecasted threshold alerts if useful. Budgets alerts are notifications, not automatic hard spending caps. Configure account-level anomaly detection if appropriate.

## 10. References

- [ECS IAM role model](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-iam-role-overview.html)
- [ECS secrets in task definitions](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/intro.html)
- [AWS KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html)
- [RDS automated backups](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)
- [AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/create-cost-budget.html)
- [CloudWatch log retention](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/Working-with-log-groups-and-streams.html)
