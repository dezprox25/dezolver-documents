# 09 — Cost, Scaling and Operations

## 1. Pricing principle

This is a resource specification, not a fixed quote. AWS prices vary by region, purchase model, uptime, storage, data transfer, request volume, backup volume and selected options. Use the official AWS Pricing Calculator with region ap-south-1 and the exact quantities below before provisioning: https://calculator.aws/

A 300-student planning scenario is not a technical ceiling. The resources below are a modest first deployment. Their sizing is not a guarantee until load-tested.

## 2. Cost drivers to include in the estimate

| Service | Cost dimension | Why it matters |
|---|---|---|
| ECS Fargate | vCPU-hours, memory GB-hours, ephemeral storage beyond included baseline, task uptime | Always-on API/worker tasks are billed while running |
| ALB | Load balancer hours, capacity units/LCUs, data processed | Fixed cost even at low traffic |
| NAT Gateway | Gateway hours + each GB processed | One of the notable fixed/variable network costs |
| RDS | Instance hours, allocated storage, backups beyond included allowance, I/O depending on storage/config | Runs continuously unless stopped where supported; storage persists |
| ElastiCache | Node hours (and replicas) | A cache node can be a fixed monthly cost even when lightly used |
| S3 | GB-month, PUT/GET/LIST requests, retrieval, lifecycle transitions, data transfer | File volume and downloads drive cost |
| CloudFront | Data transfer, requests, invalidations/other optional features | Certificate distribution and file delivery usage |
| SQS | API requests and payload/chunking | Usually scales with message activity |
| CloudWatch | Log ingestion, storage, metrics, alarms and dashboards | Excessive debug logs can become expensive |
| WAF | Web ACL, rule groups, requests and managed rules | Fixed and usage costs; tune rules |
| Secrets/KMS | Secret count/API calls and customer-managed key usage | Avoid unnecessary keys/secrets while keeping isolation |
| Judge0 | Provider plan or compute capacity | Execution workload can dominate usage cost |

NAT Gateway is charged per hour and per GB processed. Use an S3 Gateway VPC Endpoint for S3 traffic where beneficial, but interface endpoints also have their own hourly/data charges. Price the network design, not just compute.

## 3. Demo cost controls

- Use Single-AZ RDS only for disposable demo; no real records.
- Start with one API task and one worker per active queue group.
- Defer optional platform worker if no platform jobs are used; do not run idle background workers without purpose.
- Defer ElastiCache if the demo code path does not need Redis; audit current app dependencies first.
- Keep CloudWatch log retention at 14 days for demo; use INFO/WARN in normal operation and temporary DEBUG only during investigation.
- Avoid storing generated build artifacts or duplicate files indefinitely.
- Do not enable cross-region replication/backup copies until their value is approved.
- Keep WAF optional for closed demo; assess and enable before a public pilot.
- Keep NAT/data processing and ALB hours in every monthly estimate.
- Stop/delete disposable demo resources when not used, but understand RDS stop windows/limits and do not stop a DB holding expected data without an operational plan.

For the absolute lowest-cost private demonstration, compare the AWS architecture with keeping the currently documented Render deployment. The AWS managed stack adds fixed service/network costs in exchange for a stronger path to the chosen production design.

## 4. Budget settings

Create a monthly cost budget in AWS Budgets. Set alerts to notify the billing owner at 50%, 80% and 100% of the approved amount. Add a forecasted spend alert. Budget alerts are notifications, not guaranteed hard caps and do not automatically stop resources.

Add a cost allocation tag for Project=DEZOLVER and Environment=demo. Review Cost Explorer weekly during initial provisioning.

## 5. Scale triggers

Do not scale merely because enrollment count grows. Scale when the measured metric shows a bottleneck.

| Component | Monitor | First response | Later response |
|---|---|---|---|
| API | CPU, memory, p95 latency, 5xx, active requests | Increase task size or optimize handlers | Add API tasks and tune ALB/autoscaling |
| Submission worker | SQS oldest age, visible count, Judge0 latency | Tune concurrency and retries | Add worker tasks within Judge0 quota |
| Platform worker | Queue age and job duration | Split heavy job classes | Add worker tasks or dedicated worker service |
| PostgreSQL | CPU, free memory, connections, I/O latency, slow queries | Optimize queries/indexes/pools | Upgrade instance class; read replicas for read load if appropriate |
| RDS storage | FreeStorageSpace and allocated storage | Review data retention and autoscaling threshold | Raise max allocation; archive eligible data |
| Valkey | Memory, evictions, CPU, connections | Fix cache TTL/key growth | Resize node; add replica/Multi-AZ for availability |
| S3 | Bytes, request volume, egress | Lifecycle/retention and download optimization | Add CDN/cache or archive classes |
| Queue | Oldest age, DLQ count | Investigate failure causes | Add consumers, not just retries |
| Judge0 | Concurrent runs, latency, timeout rate | Tune execution limits/provider quota | Dedicated cluster/contracted capacity |

## 6. Autoscaling starting policy

After load testing:
- API service: min 1, max 2 demo safety limit; average CPU target around 60%, memory around 70% if metrics are enabled and appropriate. A single-task demo is not highly available.
- Submission worker: min 1 while submissions are enabled; scale using SQS oldest-message age/backlog with safe concurrency. Max task count must not exceed Judge0 concurrency/quota.
- Platform worker: min 0 or 1 depending on scheduled work; scale from its queue backlog.
- Production: remove arbitrary demo max only after budget/quotas and capacity tests approve a larger range. A max task count remains a cost/operational guardrail, not a student count limit.

Scale-in must stop new job claims, complete or release in-flight work and exit gracefully.

## 7. Availability upgrade path

| Capability | Demo | Real-data pilot / production |
|---|---|---|
| API | 1 ECS task | At least 2 tasks across AZs |
| ALB | 2 public subnets | 2+ AZs, WAF and healthy target monitoring |
| RDS | Single-AZ | Multi-AZ and deletion protection |
| Cache | One node/no replica or deferred | Replica/Multi-AZ automatic failover if used for critical coordination |
| NAT egress | One NAT demo compromise | NAT per AZ or approved resilient egress design |
| Backups | 7-day automated + tested restore | Approved RPO/RTO, longer retention, restore drills and DR copy where needed |
| S3 | Versioning/private | Versioning, retention policies, replication where justified |
| Judge0 | External endpoint for dummy demo code only | Managed service contract or isolated self-hosted environment |
| Monitoring | Core alarms/logs | SLO dashboards, alert ownership and incident runbooks |

## 8. Operational runbooks to prepare

- API deployment failure and rollback.
- RDS connection saturation/outage and restore.
- Redis/Valkey outage and cache rebuild.
- SQS backlog, poison message and DLQ redrive.
- Judge0 provider outage and execution recovery.
- S3 accidental deletion/version restore.
- Secret rotation and task redeployment.
- Student data access/security incident.
- Certificate regeneration and artifact integrity.
- Schema migration failure.

## 9. Growth principle

Keep college, student and module records in the same logical DEZOLVER tenant model. Do not create a separate DB or storage server for each new college by default. Increase API tasks, worker concurrency, DB capacity and storage independently. Consider tenant-specific isolation only when contractual, compliance or scale requirements justify it.
