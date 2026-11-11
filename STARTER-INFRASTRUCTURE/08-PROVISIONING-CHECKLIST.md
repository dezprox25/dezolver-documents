# 08 — AWS Provisioning Checklist

**Use this in order.** Create resources in the AWS Console or implement them through infrastructure-as-code. Do not click Create until account ownership, region, domain and monthly budget are approved. Console labels can change; verify each selected value on the confirmation screen.

## Phase 0 — Before provisioning

- [ ] Confirm AWS account is company-controlled.
- [ ] Confirm billing owner and payment method.
- [ ] Confirm AWS region is ap-south-1 (Mumbai).
- [ ] Confirm demo domain and DNS ownership.
- [ ] Set an approved monthly budget in AWS Budgets.
- [ ] Confirm whether this is disposable demo data or real student data.
- [ ] Confirm actual app container builds, required environment variables and ports.
- [ ] Confirm current DB migration compatibility with PostgreSQL 15.
- [ ] Confirm Redis client supports Valkey with TLS.
- [ ] Confirm Judge0 demo/production provider terms and allowed workload.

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
5. Create two public, two private application and two private data subnets using CIDRs in 02-AWS-ACCOUNT-AND-NETWORK.md.
6. Create/attach Internet Gateway.
7. Create one NAT Gateway in Public A for the recommended private-task demo design; allocate an Elastic IP. Review the hourly and per-GB charges.
8. Associate public route table with public subnets and route 0.0.0.0/0 to Internet Gateway.
9. Associate private app route table with private subnets and route 0.0.0.0/0 to NAT Gateway.
10. Associate private data route table with data subnets and no general internet route.
11. Create security groups for ALB, API, workers, RDS and cache exactly as documented in 02.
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
13. Create API ECS service in private app subnets, assign public IP disabled, attach API SG and ALB target group, desired count 1.
14. Create worker services in private app subnets, no ALB, no public IP.
15. Verify task startup, logs, health and graceful shutdown.

## Phase 5 — RDS PostgreSQL

1. Open RDS → Databases → Create database → Standard create.
2. Engine: PostgreSQL; choose latest supported PostgreSQL 15 minor in ap-south-1, after validating app compatibility.
3. Template: Dev/Test for a disposable demo; do not select dev/test for real-data production just to save clicks.
4. Identifier: dezolver-demo-db.
5. Class: db.t4g.small, if offered for the selected engine/region.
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

## Phase 6 — ElastiCache Valkey

1. Open ElastiCache → Valkey → create node-based cache.
2. Select compatible engine version and node-based deployment.
3. Select cluster mode disabled.
4. Node type: cache.t4g.micro if available in ap-south-1; otherwise select the smallest supported T4g type and record the actual size.
5. One node/no replica for disposable demo.
6. Select private cache subnet group and sg-dezolver-cache.
7. Enable encryption in transit and at rest where offered.
8. Enable AUTH/RBAC; TLS is required for AUTH.
9. Store auth token in Secrets Manager.
10. Connect from API/worker tasks using TLS and validate ioredis compatibility.

If the application does not require Redis features in the first demo, defer this resource rather than paying for unused capacity. Do not remove Redis from code/config without verifying sessions, Socket.IO, cache and rate-limit dependencies.

## Phase 7 — SQS

1. Create each main queue and DLQ described in 06.
2. Queue type: Standard.
3. Enable SQS-managed server-side encryption.
4. Set receive wait time to 20 seconds.
5. Set visibility timeout to the expected job duration and implement heartbeat/visibility extension for longer processing.
6. Set main retention to 4 days and DLQ retention to 14 days as a starting policy.
7. Attach redrive policy; maxReceiveCount 5 initially.
8. Restrict queue access with IAM roles and queue resource policies.
9. Add DLQ visible message alarms.
10. Test duplicate delivery and worker crash recovery.

## Phase 8 — DNS, TLS and WAF

1. Create app and api DNS records.
2. Verify CloudFront certificate is in us-east-1 and ALB certificate is in ap-south-1.
3. Configure exact frontend CORS origin.
4. For a public pilot, create WAF Web ACL in ap-south-1 and associate it with the ALB.
5. Start managed rule groups in Count mode, examine logs/false positives, then move selected rules to Block.
6. Add a carefully tuned rate-based rule for login/submission abuse.

## Phase 9 — Monitoring and backups

1. Create CloudWatch log groups and retention.
2. Create ECS/ALB/RDS/ElastiCache/SQS alarms.
3. Create monthly budget with actual cost alerts at 50%, 80%, 100%; add forecast alerts.
4. Verify RDS automated backups.
5. Take a manual snapshot before migration.
6. Test point-in-time restore into a separate DB.
7. Verify S3 versioning and restoration of a sample document.
8. Run a worker crash/DLQ recovery exercise.
9. Document RPO/RTO and incident owner before real-data pilot.

## Phase 10 — Demo acceptance tests

- [ ] Frontend loads over HTTPS and nested routes refresh correctly.
- [ ] API health/readiness returns expected status.
- [ ] Login, refresh and logout work with secret configuration.
- [ ] API connects to PostgreSQL over TLS.
- [ ] API connects to Valkey over TLS, if enabled.
- [ ] Direct S3 upload works and object remains private.
- [ ] Authorized download works; unauthorized tenant download is denied.
- [ ] SQS worker receives job, persists completion and acknowledges.
- [ ] Duplicate delivery does not duplicate scores/results.
- [ ] Judge0 demo executes non-sensitive sample code.
- [ ] Logs contain correlation IDs and no sensitive payloads.
- [ ] Budget alerts and database alarms are active.
- [ ] Restore test is complete before real student data is accepted.
