# 08 — AWS Provisioning Checklist

**Use this in order.** Create resources in the AWS Console or implement them through infrastructure-as-code. Do not click Create until account ownership, region, domain and monthly budget are approved. Console labels can change; verify each selected value on the confirmation screen.

## Phase 0 — Before provisioning

- [ ] Confirm AWS account is company-controlled.
- [ ] Confirm billing owner and payment method.
- [ ] Confirm AWS region is ap-south-1 (Mumbai).
- [ ] Confirm demo domain and DNS ownership.
- [ ] Set an approved monthly budget in AWS Budgets.
- [ ] Confirm whether this is disposable demo data or real student data.
- [ ] Confirm the new application's container builds, required environment variables and ports.
- [ ] Confirm the SQL migrations run on PostgreSQL 17 (OWN-1.10).
- [ ] No Redis/ElastiCache, SQS or Socket.IO is provisioned (OWN-1.4, OWN-1.8, OWN-1.9).
- [ ] Confirm public Judge0 CE terms for dummy-data development; confirm the self-hosted Judge0 EC2 host (Phase 7) is in place before any real College data (OWN-1.5, OWN-12.2).

## Phase 1 — Account security

1. Sign in as root and enable MFA.
2. Do not create root access keys.
3. Create IAM Identity Center users/groups and permission sets for administrators, developers/read-only, billing and operations.
4. Require MFA for human console access.
5. Enable CloudTrail management-event logging.
6. Activate Cost Explorer and AWS Budgets.
7. Add Project, Environment, Owner and ManagedBy tags to resources.

## Phase 2 — Network

1. Open VPC Console; choose Create VPC → VPC and more.
2. Name: dezolver-demo-vpc.
3. IPv4 CIDR: 10.20.0.0/16.
4. Select two Availability Zones in Mumbai.
5. Create two public, two private application, two private data subnets and one private execution subnet (Judge0 host) using CIDRs in 02-AWS-ACCOUNT-AND-NETWORK.md.
6. Create/attach Internet Gateway.
7. Create one NAT Gateway in Public A for the recommended private-task demo design; allocate an Elastic IP. Review the hourly and per-GB charges.
8. Associate public route table with public subnets and route 0.0.0.0/0 to Internet Gateway.
9. Associate private app route table with private subnets and route 0.0.0.0/0 to NAT Gateway.
10. Associate private data route table with data subnets and no general internet route.
11. Create security groups for ALB, API, platform worker, submission worker, Judge0 host and RDS exactly as documented in 02 (cache SG only if ElastiCache is added later).
12. Verify data subnets have no public IP assignment and no public route.

## Phase 3 — S3 and frontend

For each bucket:
1. Open S3 → Create bucket.
2. Select ap-south-1.
3. Enter globally unique bucket name.
4. Keep Object Ownership = Bucket owner enforced.
5. Keep all Block Public Access options enabled.
6. Enable default encryption (SSE-S3 initially; SSE-KMS only where required).
7. Enable versioning for documents/certificates.
8. Add tags and approved lifecycle policy (do not add automatic deletion before retention approval).
9. Create frontend bucket separately; static website hosting remains OFF.
10. Build frontend and upload build output.
11. Create CloudFront distribution with S3 REST origin and OAC; configure index.html and SPA route fallback.
12. Request CloudFront ACM certificate in us-east-1, validate DNS and attach it.
13. Add app subdomain alias and test HTTPS, route refresh and direct navigation.

## Phase 4 — ECR and ECS

1. Create ECR repositories: dezolver-api, dezolver-submission-worker and dezolver-platform-worker.
2. Enable image scanning and immutable release tags where available.
3. Build and push application images.
4. Create ECS cluster dezolver-demo (Fargate).
5. Create task execution role with ECR pull and CloudWatch logging permissions.
6. Create separate API, submission-worker and platform-worker task roles with minimum required service permissions.
7. Create CloudWatch log groups and set 14-day demo retention.
8. Create task definitions using valid Fargate CPU/memory combinations in 03-FRONTEND-API-AND-COMPUTE.md.
9. Inject secrets through Secrets Manager ARNs; do not bake secrets into Docker images.
10. Create ALB target group (target type IP, port 3000) and health check.
11. Create internet-facing ALB across Public A and Public B.
12. Add HTTPS listener with ACM certificate in ap-south-1; HTTP 80 redirects to HTTPS.
13. Create API ECS service in private app subnets, assign public IP disabled, attach API SG and ALB target group, desired count 2 (1 vCPU / 2 GiB per task, provisional, OWN-14.2).
14. Create worker services in private app subnets, no ALB, no public IP.
15. Verify task startup, logs, health and graceful shutdown.

## Phase 5 — RDS PostgreSQL

1. Open RDS → Databases → Create database → Standard create.
2. Engine: PostgreSQL; choose the latest supported PostgreSQL 17 minor in ap-south-1 (OWN-1.10).
3. Template: Dev/Test for a disposable demo; do not select dev/test for real-data production just to save clicks.
4. Identifier: dezolver-demo-db.
5. Class: db.t4g.medium or larger (provisional, OWN-14.2), if offered for the selected engine/region.
6. Availability: Single-AZ only for the disposable demo; Multi-AZ for real-data pilot.
7. Storage: gp3, 20 GiB, storage autoscaling ON, maximum 100 GiB.
8. Encryption ON.
9. VPC/subnet group: private data subnets.
10. Public access: No.
11. Security group: sg-dezolver-db, inbound 5432 from API/worker SG only.
12. Initial database: dezolver.
13. Backup retention: 7 days for demo; approved policy for pilot.
14. Set deletion protection ON when storing valuable/real data.
15. Store master credential in Secrets Manager; create separate runtime/migration users.
16. Wait for Available; record endpoint privately in configuration/secret store.
17. Test TLS connection from a temporary task inside VPC; do not whitelist a developer laptop on the public internet.
18. Run approved schema migrations through a one-off CI/CD task.

## Phase 6 — ElastiCache Valkey: deferred

**Not provisioned initially** (OWN-1.9). Rate limiting and OTP/request tracking are PostgreSQL-backed. Add ElastiCache later only when measured traffic or performance justifies it, using the settings in 06 §1.

## Phase 7 — Judge0 EC2 host (replaces the withdrawn SQS phase)

The PostgreSQL queue needs no AWS resource beyond RDS (OWN-1.4); its tables come from the SQL migrations. This phase provisions the self-hosted Judge0 host required before any real College data (OWN-1.5, OWN-2.8). Design: 06 §4.

1. Launch one x86_64 EC2 instance in the private execution subnet; no public IP; IMDSv2 required; encrypted EBS; SSM Session Manager for access (no internet SSH). Instance type: one compute-optimised instance of ≥ 8 vCPU (provisional, OWN-14.2), confirmed by the load test (OWN-5.4, OWN-12.15).
2. Attach `sg-dezolver-judge0` (Judge0 API port from `sg-dezolver-submission-worker` only).
3. Configure the host for **cgroup v1** and install Docker with Docker Compose; Judge0 server and workers run as **privileged** containers.
4. Download the **official upstream Judge0 CE** release files (not Extra CE) for the pinned, tested release; record the version.
5. Generate Judge0 authentication tokens; store them in Secrets Manager (`dezolver/<env>/judge0-auth-token`); grant read only to the submission worker task role and host bootstrap.
6. Set `judge0.conf` per 06 §4.3: `ENABLE_NETWORK=false`, `ALLOW_ENABLE_NETWORK=false`, `AUTHN_TOKEN`/`AUTHZ_TOKEN` set, `ENABLE_WAIT_RESULT=false`, `ENABLE_COMPILER_OPTIONS=false`, `ENABLE_COMMAND_LINE_ARGUMENTS=false`, `ENABLE_SUBMISSION_DELETE=true` (OWN-13.8; authorised delete only after results are persisted, plus fallback cleanup, 06 §4.8), `MAX_MEMORY_LIMIT` ≥ 256000, `MAX_QUEUE_SIZE` from the load test. `MAX_CPU_TIME_LIMIT=15`, `MAX_WALL_TIME_LIMIT` ≥ the largest wall-time limit the adapter sends (OWN-12.9); `MAX_FILE_SIZE` about 2048 KB and `MAX_MAX_FILE_SIZE` ≥ that value (OWN-12.10).
7. Start Judge0 with Docker Compose; ship logs to CloudWatch.
8. From a submission worker task, verify: `GET /version` and `GET /isolate` (pinned release), `GET /config_info` (network off, auth on, memory/queue values), `GET /workers` (workers idle, none failed), `GET /statuses`.
9. Read `GET /languages` and load the IDs for C++, Java, JavaScript and Python into backend configuration (OWN-2.3, OWN-2.8); do not hard-code them.
10. Set the backend's configurable Judge0 endpoint to the private host; confirm the public CE endpoint is no longer configured for any environment holding real data.
11. Verify unauthenticated requests are rejected and that the host is unreachable from the API, platform worker and internet.
12. Test: network call from student code fails; memory limit 256000 KB accepted for all four languages; HTTP 503 at `MAX_QUEUE_SIZE` is throttled and retried by the worker; worker crash during a run recovers via lease expiry; duplicate claim does not double-score; after a run's result commits, its Judge0 submissions are deleted with the authorised call and `GET /submissions/{token}` no longer returns them; an interrupted run's tokens are removed by the fallback cleanup (OWN-13.8).

## Phase 8 — DNS, TLS, email and WAF

1. Create app and api DNS records.
1a. Create the SES domain identity for `dezprox.com` in `ap-south-1`; publish DKIM, SPF (custom MAIL FROM) and DMARC records; set sender `no-reply@dezprox.com`; configure bounce/complaint handling; separate dev/prod configuration; request production access. No production email until DNS verification is complete (OWN-10.8, OWN-12.3, OWN-12.3a; SES API or SMTP endpoint). Details: 07 §2a.
2. Verify CloudFront certificate is in us-east-1 and ALB certificate is in ap-south-1.
3. Configure exact frontend CORS origin.
4. For a public pilot, create WAF Web ACL in ap-south-1 and associate it with the ALB.
5. Start managed rule groups in Count mode, examine logs/false positives, then move selected rules to Block.
6. Add a carefully tuned rate-based rule for login/submission abuse.

## Phase 9 — Monitoring and backups

1. Create CloudWatch log groups and retention.
2. Create ECS/ALB/RDS alarms, PostgreSQL queue custom-metric alarms, Judge0 host and `GET /workers` alarms, and SES bounce/complaint alarms.
3. Create monthly budget with actual cost alerts at 50%, 80%, 100%; add forecast alerts.
4. Verify RDS automated backups.
5. Take a manual snapshot before migration.
6. Test point-in-time restore into a separate DB.
7. Verify S3 versioning and restoration of a sample document.
8. Run a worker crash / lease-expiry / dead-letter replay exercise on the PostgreSQL queue.
9. Document backup/restore/DR against the pilot targets RPO 24 h and RTO 8 h (OWN-5.4) and name the incident owner before the real-data pilot.
10. Record the audit production-readiness gate (Object Lock, KMS, access restrictions, retention) as a blocking item before production onboarding (OWN-3.5; owner Dinesh (CTO), before the first paid College goes live, OWN-12.13).
11. Run the load and stress test before the first live College (OWN-5.4): demo target **500 active users and 150 simultaneous submission requests** (OWN-14.2); up to 300 concurrent Students in one contest; report p50/p95/p99 for submission result (target 15 s p95) and API (target 500 ms p95); use it to confirm or change the provisional API (2 × 1 vCPU / 2 GiB), RDS (`db.t4g.medium` or larger) and Judge0 (≥ 8 vCPU compute-optimised) sizes (OWN-14.2) and to size `MAX_QUEUE_SIZE` and the platform worker (R-G09).

## Phase 10 — Demo acceptance tests

- [ ] Frontend loads over HTTPS and nested routes refresh correctly.
- [ ] API health/readiness returns expected status.
- [ ] Login, refresh and logout work with secret configuration.
- [ ] API connects to PostgreSQL over TLS.
- [ ] Direct S3 upload works and object remains private.
- [ ] Authorized download works; unauthorized tenant download is denied.
- [ ] Submission worker claims a PostgreSQL queue row, persists completion and marks it complete; claims rotate round-robin across two test Colleges (OWN-3.4).
- [ ] Duplicate claim/redelivery does not duplicate scores/results.
- [ ] Public Judge0 CE executes non-sensitive sample code (dummy data only).
- [ ] Self-hosted Judge0 passes the Phase 7 verification before any real data.
- [ ] Rate limits return HTTP 429 with `Retry-After` (OWN-11.6).
- [ ] SES sends from `no-reply@dezprox.com` to a controlled recipient; bounce handling recorded.
- [ ] Logs contain correlation IDs and no sensitive payloads.
- [ ] Budget alerts and database alarms are active.
- [ ] Restore test is complete before real student data is accepted.
