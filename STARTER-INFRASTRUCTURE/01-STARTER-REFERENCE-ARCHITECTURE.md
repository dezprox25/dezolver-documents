# 01 — Starter Reference Architecture

**Status:** Recommended starter baseline for demo and first college pilot.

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
      API[ECS Fargate API - 1 task]
      SUB[ECS Fargate submission worker - 1 task]
      PLATFORM[ECS Fargate platform worker - 1 task]
    end
    subgraph DATA[Private data subnets]
      RDS[(RDS PostgreSQL)]
      CACHE[(ElastiCache Valkey)]
    end
    QUEUE[SQS Standard queues + DLQs]
    FILES[(Private S3 file buckets)]
    SECRETS[Secrets Manager]
    LOGS[CloudWatch]
  end
  JUDGE[Judge0 external / isolated runtime]
  PROVIDERS[Email and notification providers]

  USER --> DNS
  DNS --> CF
  CF --> WEB
  DNS --> ALB
  USER --> ALB
  ALB --> API
  API <--> RDS
  API <--> CACHE
  API --> QUEUE
  API --> FILES
  API --> SECRETS
  QUEUE --> SUB
  QUEUE --> PLATFORM
  SUB <--> JUDGE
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

## 3. Starter resource schedule

| Resource | Exact starter setting | Why |
|---|---|---|
| Region | `ap-south-1` | Mumbai region for India-based users |
| Availability zones | Two AZs for the VPC/ALB/database subnet groups | ALB requires subnets from at least two AZs; RDS subnet group spans AZs |
| ECS cluster | One cluster: `dezolver-demo` | Shared container placement/control plane |
| API service | Fargate, Linux x86_64, 0.5 vCPU, 1 GiB, desired 1 | Small Node API baseline |
| Submission worker | Fargate, Linux x86_64, 0.5 vCPU, 1 GiB, desired 1 | Isolate Judge0 job processing |
| Platform worker | Fargate, Linux x86_64, 0.25 vCPU, 0.5 GiB, desired 1 | Notifications, file scans, scheduled and certificate jobs |
| ALB | Internet-facing, HTTPS 443, HTTP 80 redirects to HTTPS | Stable API endpoint and TLS termination |
| RDS PostgreSQL | PostgreSQL 15, `db.t4g.small`, Single-AZ initially | 2 vCPU / 2 GiB baseline class |
| RDS storage | 20 GiB General Purpose SSD gp3 | Initial durable database volume |
| RDS storage autoscaling | Enabled, max threshold 100 GiB | Automatic storage headroom with an explicit cost guard |
| Redis-compatible cache | ElastiCache Valkey, `cache.t4g.micro`, one node, cluster mode disabled | Small Redis-protocol cache for existing ioredis usage |
| SQS | Standard queues separated by workload + DLQ per queue | Durable async processing and failure isolation |
| S3 frontend | Private bucket, CloudFront OAC | Static web hosting without public S3 access |
| S3 files | Private bucket, versioning and encryption | Student documents, certificates, learning files and attachments |
| S3 execution data | Separate private bucket/prefix restricted to execution workers | Hidden testcase assets and private execution artifacts |
| CloudWatch | Log groups with 14-day demo retention | Debugging and cost-bounded logs |
| Secrets Manager | Database and provider/Judge0 secrets | No committed or frontend secrets |
| Budgets | Monthly cost budget with 50%, 80%, 100% alerts | Cost visibility before scale |

Fargate's valid Linux task sizes include 0.25 vCPU/0.5 GiB and 0.5 vCPU/1 GiB. The actual application memory use must be load-tested before finalizing these values.

## 4. Networking mode

**Recommended secure baseline:** place ECS API and workers in private application subnets, RDS and ElastiCache in private data subnets, and use one NAT Gateway for outbound calls during the demo. This has a fixed hourly and data-processing cost. One NAT is a demo compromise and does not provide resilient egress across all AZs.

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
| Job dispatch | SQS; message contains IDs/references, not sensitive documents/code |
| Cache/session acceleration | ElastiCache; never the sole record of student/academic data |
| Application logs | CloudWatch Logs |
| Audit history | M15-owned persistent audit records; archive only under approved retention policy |

## 6. Starter deployment and scale behavior

At launch:
- API desired task count = 1.
- Submission worker desired task count = 1.
- Platform worker desired task count = 1.
- No application-level student cap.
- Configure alarms first. Enable controlled autoscaling after baseline load tests.
- Infrastructure minimum/maximum task counts are operational guardrails and can be raised.
- RDS, S3 and queues remain shared managed infrastructure while usage grows.

## 7. Upgrade triggers

| Signal | Action |
|---|---|
| API CPU or memory sustained above target | Increase Fargate task count or task size |
| Submission queue age/backlog grows | Increase submission worker count and check Judge0 capacity |
| Database CPU, memory or connections consistently high | Tune queries/pools; vertically resize RDS; read replica only for read workload |
| Free DB storage falls | RDS storage autoscaling + alert; review retention and growth |
| Redis memory/eviction/latency increases | Resize cache node and review cache policy |
| S3 volume grows | No server resizing; review lifecycle, retention and data transfer |
| API or database downtime unacceptable | Enable production HA: multiple API tasks, Multi-AZ RDS, cache replication/failover and resilient NAT egress |

## 8. Out of scope for the starter

Do not provision Kubernetes, Kafka, OpenSearch, a data warehouse, database-per-module, database-per-college, read replicas, multi-region active-active or a self-hosted Judge0 cluster until measurement and product requirements justify them.
