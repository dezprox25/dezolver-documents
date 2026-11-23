# 01 — Starter Reference Architecture

**Status:** Recommended starter baseline for demo and first college pilot. Realigned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md): PostgreSQL-backed queue instead of SQS (OWN-1.4), two workers (OWN-1.7), no Socket.IO (OWN-1.8), ElastiCache optional/deferred (OWN-1.9), PostgreSQL 17 (OWN-1.10), self-hosted Judge0 CE on EC2 before real data (OWN-1.5). Updated 23 November 2026 for Baseline §12: provisional demo sizing and load-test target (OWN-14.2), Judge0 cleanup (OWN-13.8).

## 1. Architecture objective

Start with modest, managed infrastructure and preserve a straightforward path to scale. Use a single modular backend, separate background workers, one relational database and object storage. Do not introduce microservices, Kubernetes, a database per module or a separate analytics warehouse at the demo stage.

## 2. End-to-end topology

```mermaid
flowchart TB
  USER[Students / HOD / Manager / Finance / Super Admin]
  DNS[Route 53]
  CF[CloudFront]
  WEB[S3 private frontend bucket]
  ALB[Public Application Load Balancer]
  subgraph VPC[AWS Mumbai VPC]
    subgraph APP[Private application subnets]
      API[ECS Fargate API - 2 tasks]
      SUB[ECS Fargate submission worker - 1 task]
      PLATFORM[ECS Fargate platform worker - 1 task]
    end
    subgraph DATA[Private data subnets]
      RDS[(RDS PostgreSQL 17 - data, outbox, job queue)]
    end
    subgraph EXEC[Private execution subnet]
      JUDGE[Judge0 CE on EC2 - real data]
    end
    FILES[(Private S3 file buckets)]
    SECRETS[Secrets Manager]
    LOGS[CloudWatch]
  end
  JUDGEPUB[Public Judge0 CE - dummy data only, early development]
  PROVIDERS[Amazon SES email]

  USER --> DNS
  DNS --> CF
  CF --> WEB
  DNS --> ALB
  USER --> ALB
  ALB --> API
  API <--> RDS
  API --> FILES
  API --> SECRETS
  RDS -->|claim with lease| SUB
  RDS -->|claim with lease| PLATFORM
  SUB <--> JUDGE
  SUB -.-> JUDGEPUB
  SUB --> RDS
  SUB --> FILES
  PLATFORM --> RDS
  PLATFORM --> FILES
  PLATFORM --> PROVIDERS
  API --> LOGS
  SUB --> LOGS
  PLATFORM --> LOGS
```

Frontend and API are separate origins:
- `app.<your-domain>` → CloudFront → private S3 frontend origin.
- `api.<your-domain>` → Application Load Balancer → ECS API target group.

CloudFront certificate is requested in `us-east-1`; the ALB certificate is requested in `ap-south-1`.

There is no ElastiCache node and no SQS queue in the starter: the job queue and rate-limit state live in PostgreSQL (OWN-1.4, OWN-1.9). ElastiCache can be added later as a cache only when traffic or performance justifies it. Clients use REST polling; there is no Socket.IO (OWN-1.8).

## 3. Starter resource schedule

| Resource | Exact starter setting | Why |
|---|---|---|
| Region | `ap-south-1` | Mumbai region for India-based users |
| Availability zones | Two AZs for the VPC/ALB/database subnet groups | ALB requires subnets from at least two AZs; RDS subnet group spans AZs |
| ECS cluster | One cluster: `dezolver-demo` | Shared container placement/control plane |
| API service | Fargate, Linux x86_64, 1 vCPU, 2 GiB, desired 2 (**provisional**, OWN-14.2) | Demo load-test target of 500 active users and 150 simultaneous submission requests |
| Submission worker | Fargate, Linux x86_64, 0.5 vCPU, 1 GiB, desired 1 | Isolate Judge0 job processing |
| Platform worker | Fargate, Linux x86_64, 0.25 vCPU, 0.5 GiB, desired 1 | Notifications, file scans, scheduled and certificate jobs |
| ALB | Internet-facing, HTTPS 443, HTTP 80 redirects to HTTPS | Stable API endpoint and TLS termination |
| RDS PostgreSQL | PostgreSQL 17 (latest minor), `db.t4g.medium` or larger (**provisional**, OWN-14.2), Single-AZ initially (OWN-1.10) | 2 vCPU / 4 GiB minimum class for the demo load-test target |
| RDS storage | 20 GiB General Purpose SSD gp3 | Initial durable database volume |
| RDS storage autoscaling | Enabled, max threshold 100 GiB | Automatic storage headroom with an explicit cost guard |
| Job queue | PostgreSQL tables in RDS; `FOR UPDATE SKIP LOCKED` claim with renewable lease; submissions claimed round-robin per College (OWN-1.4, OWN-3.4) | Durable async processing without a separate queue service |
| Redis-compatible cache | Not provisioned initially; ElastiCache Valkey optional/later (OWN-1.9) | Rate limiting and OTP/request tracking are PostgreSQL-backed and atomic |
| Judge0 host | One compute-optimised EC2 instance of ≥ 8 vCPU (**provisional**, OWN-14.2) in a private subnet running official Judge0 CE via Docker Compose; required before real data (OWN-1.5, OWN-2.8) | Fargate cannot run the privileged containers Judge0 needs; see 06 §4 |
| S3 frontend | Private bucket, CloudFront OAC | Static web hosting without public S3 access |
| S3 files | Private bucket, versioning and encryption | Student documents, certificates, learning files and attachments |
| S3 execution data | Separate private bucket/prefix restricted to execution workers | Hidden testcase assets and private execution artifacts |
| CloudWatch | Log groups with 14-day demo retention | Debugging and cost-bounded logs |
| Secrets Manager | Database and provider/Judge0 secrets | No committed or frontend secrets |
| Budgets | Monthly cost budget with 50%, 80%, 100% alerts | Cost visibility before scale |

Fargate's valid Linux task sizes include 0.25 vCPU/0.5 GiB, 0.5 vCPU/1 GiB and 1 vCPU/2 GiB. The actual application memory use must be load-tested before finalizing these values.

**Demo load-test target and provisional sizes (OWN-14.2):** the demo is load-tested at **500 active users and 150 simultaneous submission requests**. The API (2 tasks × 1 vCPU / 2 GiB), RDS (`db.t4g.medium` or larger) and Judge0 (one compute-optimised host of ≥ 8 vCPU) sizes above are **provisional** until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency. Bounded execution concurrency and per-College round-robin still apply, and the p95 targets must be proven by test (OWN-5.4, OWN-12.15). Worker sizes are not set by OWN-14.2 and stay as listed.

**Platform worker sizing note (R-G09):** 0.25 vCPU / 0.5 GiB is likely insufficient for ClamAV malware scanning and PDF certificate rendering. The value is not changed here; it must be validated in the load test before the first live College (OWN-5.4) and resized from measured memory and CPU.

## 4. Networking mode

**Recommended secure baseline:** place ECS API and workers in private application subnets, RDS (and ElastiCache, if added later) in private data subnets, the Judge0 EC2 host in a private execution subnet, and use one NAT Gateway for outbound calls during the demo. This has a fixed hourly and data-processing cost. One NAT is a demo compromise and does not provide resilient egress across all AZs.

For a disposable, non-sensitive demo where the NAT fixed cost is unacceptable, a temporary alternative is Fargate tasks in public subnets with public IP enabled and a task security group that accepts inbound only from the ALB security group. This is a less-preferred security posture; do not use broad inbound CIDRs or expose the database/cache. Migrate tasks to private subnets before a real-data pilot.

## 5. Storage responsibilities

| Information | Authoritative location |
|---|---|
| Users, memberships and student profiles | PostgreSQL |
| College/department/section and roles | PostgreSQL |
| Courses, enrollments and problem metadata | PostgreSQL |
| Submission/run metadata and evaluation verdicts | PostgreSQL |
| Source-code snapshots | PostgreSQL initially; private S3 if/when M6 migration is approved |
| Hidden testcase metadata | PostgreSQL |
| Large hidden testcase assets | Restricted S3 execution bucket |
| Certificate ID, student association, verification code and status | PostgreSQL |
| Generated certificate PDF | Private S3 |
| Student uploaded documents | Private S3; metadata/ownership in PostgreSQL |
| Course resources and attachments | Private S3; metadata in PostgreSQL |
| Notification inbox/read state | PostgreSQL |
| Job dispatch | PostgreSQL queue and outbox rows; rows reference IDs, not sensitive documents/code (OWN-1.4) |
| Rate limits, OTP/request tracking | PostgreSQL, atomic (OWN-1.9) |
| Cache acceleration (later, optional) | ElastiCache; never the sole record of student/academic data (OWN-1.9) |
| Application logs | CloudWatch Logs |
| Audit history | M15-owned persistent audit records; archive only under approved retention policy |

## 6. Starter deployment and scale behavior

At launch:
- API desired task count = 2 (provisional, OWN-14.2).
- Submission worker desired task count = 1.
- Platform worker desired task count = 1.
- No application-level student cap.
- Configure alarms first. Enable controlled autoscaling after baseline load tests.
- Infrastructure minimum/maximum task counts are operational guardrails and can be raised.
- RDS (including the queue tables) and S3 remain shared managed infrastructure while usage grows.

## 7. Upgrade triggers

| Signal | Action |
|---|---|
| API CPU or memory sustained above target | Increase Fargate task count or task size |
| Submission queue age/backlog grows | Increase submission worker count and check Judge0 capacity; add separate Judge0 execution hosts sized by concurrent submissions (OWN-1.5) |
| Database CPU, memory or connections consistently high | Tune queries/pools and queue polling; vertically resize RDS; read replica only for read workload |
| Free DB storage falls | RDS storage autoscaling + alert; review retention and growth |
| Rate-limit or cache reads load PostgreSQL measurably | Add ElastiCache as a cache (OWN-1.9); PostgreSQL stays the durable store |
| S3 volume grows | No server resizing; review lifecycle, retention and data transfer |
| API or database downtime unacceptable | Enable production HA: multiple API tasks, Multi-AZ RDS and resilient NAT egress |

## 8. Out of scope for the starter

Do not provision Kubernetes, Kafka, OpenSearch, a data warehouse, database-per-module, database-per-college, read replicas, multi-region active-active, SQS, Redis/ElastiCache or a multi-host Judge0 cluster until measurement and product requirements justify them. A **single** self-hosted Judge0 CE EC2 host is in scope and required before real data (OWN-1.5).
