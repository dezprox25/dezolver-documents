# 03 — Frontend, API and Compute

## 1. Frontend hosting

**Use:** Amazon S3 + Amazon CloudFront.

The frontend is a **React + Vite + TypeScript SPA with Tailwind CSS + shadcn/ui**, statically hosted and calling the NestJS API (OWN-1.11). The build output is a static site; no always-on Node server is required just to serve the production bundle.

### S3 frontend bucket

- Name: dezolver-demo-frontend-ACCOUNT-ID.
- Region: ap-south-1.
- Object Ownership: Bucket owner enforced.
- Block Public Access: all four settings ON.
- Default encryption: SSE-S3.
- Versioning: ON for release rollback.
- Static website hosting: OFF; use the S3 REST endpoint as CloudFront origin.
- No public bucket policy.

### CloudFront distribution

- Origin: S3 bucket REST origin.
- Origin access: Origin Access Control (OAC), signing behavior always.
- Viewer protocol policy: Redirect HTTP to HTTPS.
- Default root object: index.html.
- Allowed methods: GET and HEAD; add OPTIONS only if needed.
- Compression: ON.
- Price class: choose based on audience and validate latency/cost.
- Alternate domain: app.your-domain.
- ACM certificate: request/validate in us-east-1.
- S3 bucket policy: permit s3:GetObject only to the named CloudFront distribution through OAC.
- Keep public S3 access disabled.

For React Router/Vite SPA routes, configure CloudFront custom error handling so a 403/404 for an application route returns index.html, or implement a CloudFront rewrite. Test direct navigation and refresh on nested routes.

Official setup: [CloudFront secure static website with S3](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/GettingStarted.SimpleDistribution.html), [OAC](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html), [CloudFront certificate requirements](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cnames-and-https-requirements.html).

## 2. Container image registry

Use Amazon Elastic Container Registry (ECR).

- Repository: dezolver-api.
- Repository: dezolver-submission-worker.
- Repository: dezolver-platform-worker.
- Enable image scanning where available.
- Enable tag immutability for release tags.
- Use AWS-managed encryption or KMS according to security policy.
- Add lifecycle policy to retain current release images and expire untagged images.
- Deploy immutable image digests or unique version tags; do not use latest as production identity.

CI: test → build → scan → push to ECR → deploy ECS → health check → rollback if unhealthy.

## 3. ECS cluster and Fargate

Create ECS cluster named dezolver-demo using AWS Fargate.

### Starter task sizes

AWS documents valid Linux Fargate CPU/memory pairs. 256 CPU units (0.25 vCPU) supports 0.5, 1 or 2 GiB; 512 CPU units (0.5 vCPU) supports 1, 2, 3 or 4 GiB; 1024 CPU units (1 vCPU) supports 2–8 GiB.

| Task family | CPU | Memory | Desired tasks | Port |
|---|---:|---:|---:|---:|
| API | 1024 (1 vCPU) | 2 GiB | 2 (provisional, OWN-14.2) | 3000 |
| Submission worker | 512 (0.5 vCPU) | 1 GiB | 1 | None inbound |
| Platform worker | 256 (0.25 vCPU) | 0.5 GiB | 1 | None inbound |

These are initial test sizes, not a performance guarantee. The API size is the owner-approved **provisional** demo profile (OWN-14.2): 2 tasks × 1 vCPU / 2 GiB for the demo load-test target of **500 active users and 150 simultaneous submission requests**, confirmed or changed only by realistic load testing of API performance, database capacity and Judge0 execution concurrency. A Node API still needs heap limits. Worker sizing depends on the job profile. The platform worker's 0.25 vCPU / 0.5 GiB is likely insufficient for ClamAV scanning and PDF rendering and must be validated in the load test (R-G09; value unchanged here). Do not execute student code inside the Fargate worker; it orchestrates Judge0. Judge0 itself cannot run on Fargate (it needs privileged containers and cgroup v1) and runs on a dedicated EC2 host (06 §4).

Fargate Linux platform 1.4.0 or later provides at least 20 GiB ephemeral task storage. Use it only for temporary files; it is not persistent storage.

### API ECS service options

- Launch type: Fargate.
- Platform version: LATEST.
- Network mode: awsvpc.
- Subnets: private application subnets A and B.
- Assign public IP: Disabled.
- Security group: sg-dezolver-api.
- Desired count: 2 (provisional, OWN-14.2), spread across private application subnets A and B.
- Target group: IP target, port 3000.
- Health check: /health/ready after implementing readiness behavior.
- Health check grace period: match measured startup time.
- Deployment circuit breaker with rollback: Enabled.
- Autoscaling: start fixed at 2; after load testing, target CPU around 60% and memory around 70%; the minimum and maximum are set from the measured results (OWN-14.2). Tune from evidence.

Do not claim high availability until both tasks are deployed, healthy and tested across AZs.

### Worker ECS services

- No load balancer.
- Private application subnets.
- Assign public IP: Disabled.
- Separate security group and task role from API; the submission worker has its own security group because it alone may reach the Judge0 host.
- Outbound access only to required PostgreSQL, S3, Judge0 (submission worker only), Amazon SES (platform worker) and approved providers.
- Configure graceful shutdown: stop claiming new queue rows, finish or release leased rows, then exit.
- Start with one task per worker (two workers: submission, platform; OWN-1.7).
- Scale on PostgreSQL queue age/backlog after duplicate-safe processing is proven.

## 4. ECS IAM roles

Create separate roles:

- Task execution role: pull ECR images, write CloudWatch logs and retrieve ECS-injected secrets as required.
- API task role: only API actions, such as requesting scoped pre-signed S3 URLs and reading required secret ARNs. Queue writes are database writes; no queue-service IAM permissions are needed (OWN-1.4).
- Submission worker role: read permitted execution objects and retrieve Judge0 credentials.
- Platform worker role: write certificate/artifact objects, send email through SES (`ses:SendEmail`/`ses:SendRawEmail` restricted to the verified identity) and call required providers.

Never give every task AdministratorAccess. Limit permissions by action, resource ARN, bucket and environment. The task execution role and task role are different roles.

## 5. Environment variables and secrets

Non-secret environment configuration may include NODE_ENV, PORT, AWS_REGION, bucket names, public app URL, permitted CORS origins, log level, the configurable Judge0 endpoint URL (OWN-2.8) and the SES sender address.

Store these secrets in Secrets Manager and inject them into the relevant task:
- PostgreSQL password/connection secret.
- Judge0 authentication token (`X-Auth-Token`) for the self-hosted instance.
- Email-provider credentials, if SES is used over SMTP rather than through the task role (OWN-10.8).
- Valkey AUTH secret only if ElastiCache is added later (OWN-1.9).
- JWT signing and session secrets.

Never put secrets in React/Vite VITE_ variables; those values are visible in the client bundle.

## 6. API service behavior

- Listen on 0.0.0.0:3000.
- Implement /health/live and /health/ready.
- Liveness must not depend on expensive remote checks.
- Readiness verifies only dependencies required for safe request handling.
- Run migrations as a controlled CI/CD task, not on every API replica startup.
- Keep request handlers bounded; long operations return an operation/submission ID and continue asynchronously.
- Do not store user uploads on Fargate task disk.

## 7. Scaling policy

Start fixed at the provisional two API tasks (OWN-14.2) and one task per worker group. Later use:
- API: CPU/memory target tracking or ALB request count per target.
- Submission workers: age of the oldest pending submission queue row and pending count (published as custom CloudWatch metrics), with safe concurrency within Judge0 capacity.
- Platform workers: platform/outbox queue age and backlog.
- Graceful task draining and scale-in cooldown.

ECS min/max task count is a resource safety setting, not an enrollment limit.

## 8. References

- [ECS task definition](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/create-task-definition.html)
- [Fargate CPU and memory](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-tasks-services.html)
- [Fargate task storage](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-task-storage.html)
- [ECS IAM roles](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-iam-role-overview.html)
- [ECS service auto scaling](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-auto-scaling.html)
