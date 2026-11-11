# 03 — Frontend, API and Compute

## 1. Frontend hosting

**Use:** Amazon S3 + Amazon CloudFront.

The existing frontend is React 18 + Vite. The build output is a static site; no always-on Node server is required just to serve the production bundle.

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

AWS documents valid Linux Fargate CPU/memory pairs. 256 CPU units (0.25 vCPU) supports 0.5, 1 or 2 GiB; 512 CPU units (0.5 vCPU) supports 1, 2, 3 or 4 GiB.

| Task family | CPU | Memory | Desired tasks | Port |
|---|---:|---:|---:|---:|
| API | 512 (0.5 vCPU) | 1 GiB | 1 | 3000 |
| Submission worker | 512 (0.5 vCPU) | 1 GiB | 1 | None inbound |
| Platform worker | 256 (0.25 vCPU) | 0.5 GiB | 1 | None inbound |

These are initial test sizes, not a performance guarantee. A Node API with 1 GiB needs heap limits and load testing; increase to 1 vCPU/2 GiB if metrics show insufficient headroom. Worker sizing depends on the job profile. Do not execute student code inside the Fargate worker; it should orchestrate Judge0.

Fargate Linux platform 1.4.0 or later provides at least 20 GiB ephemeral task storage. Use it only for temporary files; it is not persistent storage.

### API ECS service options

- Launch type: Fargate.
- Platform version: LATEST.
- Network mode: awsvpc.
- Subnets: private application subnets A and B.
- Assign public IP: Disabled.
- Security group: sg-dezolver-api.
- Desired count: 1 for disposable demo.
- Target group: IP target, port 3000.
- Health check: /health/ready after implementing readiness behavior.
- Health check grace period: match measured startup time.
- Deployment circuit breaker with rollback: Enabled.
- Autoscaling: start fixed at 1; after testing, target CPU around 60% and memory around 70%, min 1, max 2 as a demo spending guardrail. Tune from evidence.

With a single desired task, deployments may cause brief downtime depending on rolling deployment settings. Do not claim high availability until more than one healthy task is deployed and tested.

### Worker ECS services

- No load balancer.
- Private application subnets.
- Assign public IP: Disabled.
- Separate security group and task role from API.
- Outbound access only to required PostgreSQL, cache, SQS, S3, Judge0 and approved providers.
- Configure graceful shutdown and queue visibility/acknowledgment behavior.
- Start with one worker task per worker group.
- Scale on queue age/backlog after duplicate-safe processing is proven.

## 4. ECS IAM roles

Create separate roles:

- Task execution role: pull ECR images, write CloudWatch logs and retrieve ECS-injected secrets as required.
- API task role: only API actions, such as requesting scoped pre-signed S3 URLs, sending approved SQS messages and reading required secret ARNs.
- Submission worker role: receive/delete from submission queues, read permitted execution objects, write approved outcomes and retrieve Judge0 credentials.
- Platform worker role: consume platform queues, write certificate/artifact objects and call required providers.

Never give every task AdministratorAccess. Limit permissions by action, resource ARN, queue, bucket and environment. The task execution role and task role are different roles.

## 5. Environment variables and secrets

Non-secret environment configuration may include NODE_ENV, PORT, AWS_REGION, queue URLs, bucket names, public app URL, permitted CORS origins and log level.

Store these secrets in Secrets Manager and inject them into the relevant task:
- PostgreSQL password/connection secret.
- Valkey AUTH secret if enabled.
- Judge0 API key.
- Email-provider credentials.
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

Start fixed at one API task and one task per worker group. Later use:
- API: CPU/memory target tracking or ALB request count per target.
- Submission workers: SQS ApproximateAgeOfOldestMessage and visible backlog, with safe concurrency.
- Platform workers: queue age/backlog.
- Graceful task draining and scale-in cooldown.

ECS min/max task count is a resource safety setting, not an enrollment limit.

## 8. References

- [ECS task definition](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/create-task-definition.html)
- [Fargate CPU and memory](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-tasks-services.html)
- [Fargate task storage](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-task-storage.html)
- [ECS IAM roles](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-iam-role-overview.html)
- [ECS service auto scaling](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-auto-scaling.html)
