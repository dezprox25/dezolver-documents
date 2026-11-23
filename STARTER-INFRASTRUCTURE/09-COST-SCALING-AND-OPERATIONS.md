# 09 — Cost, Scaling and Operations

## 1. Pricing principle

This is a resource specification, not a fixed quote. AWS prices vary by region, purchase model, uptime, storage, data transfer, request volume, backup volume and selected options. Use the official AWS Pricing Calculator with region ap-south-1 and the exact quantities below before provisioning: https://calculator.aws/

The pilot engineering targets (OWN-5.4; not contractual SLAs) are: 1–3 Colleges; up to 2,000 Students per College; up to 300 concurrent Students in one live contest; submission result within 15 s (p95) under the validated target workload; API under 500 ms (p95); 99.5% uptime in term time; RPO 24 h; RTO 8 h. These are not technical ceilings. The resources below are a modest first deployment; their sizing is not a guarantee until the load and stress test before the first live College (reporting p50/p95/p99) has passed. Reassess before going beyond three Colleges.

**Demo load-test target (OWN-14.2):** 500 active users and 150 simultaneous submission requests. Price the **provisional** profile: API 2 tasks × 1 vCPU / 2 GiB; RDS `db.t4g.medium` or larger; Judge0 on one compute-optimised EC2 host of ≥ 8 vCPU. All three stay provisional until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency.

## 2. Cost drivers to include in the estimate

| Service | Cost dimension | Why it matters |
|---|---|---|
| ECS Fargate | vCPU-hours, memory GB-hours, ephemeral storage beyond included baseline, task uptime | Always-on API/worker tasks are billed while running |
| ALB | Load balancer hours, capacity units/LCUs, data processed | Fixed cost even at low traffic |
| NAT Gateway | Gateway hours + each GB processed | One of the notable fixed/variable network costs |
| Public IPv4 addresses | Hourly charge per public IPv4 address, including addresses on the ALB, the NAT Gateway Elastic IP and any task with a public IP | Applies even when traffic is low; avoid public IPs on tasks and hosts |
| RDS | Instance hours, allocated storage, backups beyond included allowance, I/O depending on storage/config | Runs continuously unless stopped where supported; storage persists; also carries the job queue (OWN-1.4) |
| EC2 (Judge0 host) | Instance hours and EBS volumes | Required before real data (OWN-1.5); provisional one compute-optimised host of ≥ 8 vCPU (OWN-14.2), confirmed by the load test |
| ElastiCache (only if added later) | Node hours (and replicas) | Not provisioned initially (OWN-1.9) |
| S3 | GB-month, PUT/GET/LIST requests, retrieval, lifecycle transitions, data transfer | File volume and downloads drive cost; certificates are delivered through S3 pre-signed URLs |
| CloudFront | Data transfer, requests, invalidations/other optional features | Frontend delivery (certificates are not distributed through CloudFront) |
| SES | Messages sent and data | Transactional email (OWN-10.8) |
| CloudWatch | Log ingestion, storage, metrics (including custom queue metrics), alarms and dashboards | Excessive debug logs can become expensive |
| WAF | Web ACL, rule groups, requests and managed rules | Fixed and usage costs; tune rules |
| Secrets/KMS | Secret count/API calls and customer-managed key usage | Avoid unnecessary keys/secrets while keeping isolation |
| Judge0 | Public CE (dummy data only) during early development; then the EC2 host above | Execution workload can dominate usage cost |

NAT Gateway is charged per hour and per GB processed. Use an S3 Gateway VPC Endpoint for S3 traffic where beneficial, but interface endpoints also have their own hourly/data charges. Price the network design, not just compute.

## 3. Demo cost controls

- Use Single-AZ RDS only for disposable demo; no real records.
- Start with the provisional two API tasks (OWN-14.2) and one task per worker (two workers: submission, platform; OWN-1.7).
- Defer the platform worker only if no platform jobs (notifications, files, certificates) are used; do not run idle background workers without purpose.
- Do not provision ElastiCache; Redis is deferred (OWN-1.9).
- Keep CloudWatch log retention at 14 days for demo; use INFO/WARN in normal operation and temporary DEBUG only during investigation.
- Avoid storing generated build artifacts or duplicate files indefinitely.
- Do not enable cross-region replication/backup copies until their value is approved.
- Keep WAF optional for closed demo; assess and enable before a public pilot.
- Keep NAT/data processing and ALB hours in every monthly estimate.
- Stop/delete disposable demo resources when not used, but understand RDS stop windows/limits and do not stop a DB holding expected data without an operational plan.

Hosting is AWS `ap-south-1` (OWN-1.6). Render hosts only the legacy app and is not an option for DEZOLVER.

## 4. Budget settings

Create a monthly cost budget in AWS Budgets. Set alerts to notify the billing owner at 50%, 80% and 100% of the approved amount. Add a forecasted spend alert. Budget alerts on their own are notifications, not guaranteed hard caps. AWS Budgets actions can apply an IAM policy or SCP, or target specific EC2/RDS instances, when a threshold is reached (automatically or after approval); configure them only deliberately, because stopping RDS or the Judge0 host interrupts service (see 07 §9).

Add a cost allocation tag for Project=DEZOLVER and Environment=demo. Review Cost Explorer weekly during initial provisioning.

## 5. Scale triggers

Do not scale merely because enrollment count grows. Scale when the measured metric shows a bottleneck.

| Component | Monitor | First response | Later response |
|---|---|---|---|
| API | CPU, memory, p95 latency, 5xx, active requests | Increase task size or optimize handlers | Add API tasks and tune ALB/autoscaling |
| Submission worker | PostgreSQL queue oldest pending age per College, pending count, queue wait vs Judge0 execution vs end-to-end latency (measured separately, OWN-12.15) | Tune bounded execution concurrency and retries | Add worker tasks within Judge0 capacity |
| Platform worker | Platform/outbox queue age and job duration; memory during ClamAV/PDF work (R-G09) | Resize task after load test; split heavy job classes | Add worker tasks or a dedicated worker service |
| PostgreSQL | CPU, free memory, connections, I/O latency, slow queries | Optimize queries/indexes/pools | Upgrade instance class; read replicas for read load if appropriate |
| RDS storage | FreeStorageSpace and allocated storage | Review data retention and autoscaling threshold | Raise max allocation; archive eligible data |
| Cache (only if added later) | Memory, evictions, CPU, connections | Fix cache TTL/key growth | Resize node; add replica/Multi-AZ for availability |
| S3 | Bytes, request volume, egress | Lifecycle/retention and download optimization | Add CDN/cache or archive classes |
| PostgreSQL queue | Oldest pending age, expired leases, dead-letter rows | Investigate failure causes | Add consumers, not just retries |
| Judge0 | `GET /workers` queue size and failed workers, 503 rate, latency, timeout rate | Tune `MAX_QUEUE_SIZE`, Judge0 workers and EC2 size from measured results | Separate Judge0 execution hosts sized by concurrent submissions (OWN-1.5, OWN-12.15) |

## 6. Autoscaling starting policy

After load testing:
- API service: start at the provisional 2 tasks (OWN-14.2); set min/max from the load-test results; average CPU target around 60%, memory around 70% if metrics are enabled and appropriate.
- Submission worker: min 1 while submissions are enabled; scale using the PostgreSQL queue's oldest pending age/backlog (custom metrics) with bounded execution concurrency, FIFO within each College and round-robin across Colleges (OWN-3.4, OWN-12.15). Total in-flight Judge0 submissions must stay within Judge0 capacity and `MAX_QUEUE_SIZE`.
- Platform worker: min 0 or 1 depending on scheduled work; scale from its queue backlog.
- Production: remove arbitrary demo max only after budget/quotas and capacity tests approve a larger range. A max task count remains a cost/operational guardrail, not a student count limit.

Scale-in must stop new job claims, complete or release in-flight work and exit gracefully.

## 7. Availability upgrade path

| Capability | Demo | Real-data pilot / production |
|---|---|---|
| API | 2 ECS tasks, provisional (OWN-14.2) | At least 2 tasks across AZs, sized from the load test |
| ALB | 2 public subnets | 2+ AZs, WAF and healthy target monitoring |
| RDS | Single-AZ | Multi-AZ and deletion protection |
| Cache | None (OWN-1.9) | Optional later; replica/Multi-AZ if adopted |
| NAT egress | One NAT demo compromise | NAT per AZ or approved resilient egress design |
| Backups | 7-day automated + tested restore | RPO 24 h / RTO 8 h pilot targets (OWN-5.4), longer retention, restore drills and DR copy where needed |
| S3 | Versioning/private | Versioning, retention policies, replication where justified; audit Object Lock/KMS gate before the first paid College (OWN-3.5, OWN-12.13) |
| Judge0 | Public Judge0 CE, dummy data only | Self-hosted official Judge0 CE on EC2 in a private subnet (OWN-1.5, OWN-12.2) |
| Monitoring | Core alarms/logs | Dashboards for the OWN-5.4 targets, alert ownership and incident runbooks |

## 8. Operational runbooks to prepare

- API deployment failure and rollback.
- RDS connection saturation/outage and restore.
- PostgreSQL queue backlog, expired leases, poison rows and authorized dead-letter replay (ERR-D14).
- Judge0 host outage or HTTP 503 saturation and execution recovery (one automatic recovery run, OWN-8.3).
- SES bounce/complaint spike and sending pause.
- Cache outage and rebuild (only if a cache is added later).
- S3 accidental deletion/version restore.
- Secret rotation and task redeployment.
- Student data access/security incident.
- Certificate regeneration and artifact integrity.
- Schema migration failure.

## 9. Growth principle

Keep college, student and module records in the same logical DEZOLVER tenant model. Do not create a separate DB or storage server for each new college by default. Increase API tasks, worker concurrency, DB capacity and storage independently. Consider tenant-specific isolation only when contractual, compliance or scale requirements justify it.
