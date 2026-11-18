# 02 — AWS Account, Region and Network

## 1. AWS account setup

Use a dedicated AWS account for DEZOLVER production infrastructure. Do not mix personal experiments, unrelated client workloads and DEZOLVER production resources in the same account without a deliberate account-governance decision.

### Required account controls

1. Register the AWS account under a company-controlled email address.
2. Set an account alias such as `dezprox-dezolver`.
3. Enable MFA on the root user; do not create root access keys.
4. Use IAM Identity Center for human access; grant named people only the access they need.
5. Create separate permission sets for administrator, developer/read-only, billing and operations duties.
6. Use IAM roles for ECS tasks; do not place static AWS access keys in application environment variables.
7. Enable CloudTrail management-event logging across all regions and protect the log destination.
8. Activate Cost Explorer and create monthly AWS Budgets alerts.
9. Use tags on every billable resource.

Suggested tags:

| Tag | Example |
|---|---|
| `Project` | `DEZOLVER` |
| `Environment` | `demo`, `staging`, `production` |
| `Owner` | `platform-team` |
| `Module` | `api`, `submission`, `storage`, `database` |
| `ManagedBy` | `terraform` or `manual` |

## 2. Region

Set the AWS Console region to:

```text
Asia Pacific (Mumbai)
ap-south-1
```

AWS `ap-south-1` is the decided hosting region (OWN-1.6). AWS lists Mumbai as an India region with three Availability Zones. The core services used in this starter architecture—ECS, Fargate, EC2 (Judge0 host), RDS, S3, SES, VPC, IAM, KMS, Secrets Manager and CloudWatch (ElastiCache only if added later, OWN-1.9)—are available in AWS regions, but confirm the specific instance class/engine/feature in the Mumbai console at creation time.

CloudFront and Route 53 are global services. ACM certificates for CloudFront are a special case and must be requested in `us-east-1`.

## 3. VPC design

Create one VPC:

| Setting | Value |
|---|---|
| Name | `dezolver-demo-vpc` |
| IPv4 CIDR | `10.20.0.0/16` |
| IPv6 | Disabled initially |
| DNS resolution | Enabled |
| DNS hostnames | Enabled |
| Availability Zones | Two AZs in Mumbai |
| Internet gateway | One attached IGW |
| NAT gateway | One NAT for demo private-subnet egress |
| Flow logs | Enable if budget/security monitoring supports it |

### Subnet map

Choose the actual AZ identifiers shown in the AWS account; AZ letters can map differently between accounts.

| Subnet | AZ | CIDR | Route |
|---|---|---|---|
| Public A | AZ-1 | `10.20.0.0/24` | Internet Gateway |
| Public B | AZ-2 | `10.20.1.0/24` | Internet Gateway |
| Private App A | AZ-1 | `10.20.10.0/24` | NAT Gateway |
| Private App B | AZ-2 | `10.20.11.0/24` | NAT Gateway |
| Private Data A | AZ-1 | `10.20.20.0/24` | No public route |
| Private Data B | AZ-2 | `10.20.21.0/24` | No public route |
| Private Execution A | AZ-1 | `10.20.30.0/24` | NAT Gateway (host image pulls and OS patching only; executed code has networking disabled by Judge0 configuration) |

Public subnets host the internet-facing ALB and demo NAT Gateway. Private application subnets host ECS tasks. Private data subnets host RDS (and ElastiCache, if added later). The private execution subnet hosts the self-hosted Judge0 EC2 instance (see 06 §4). Do not put the database, cache or Judge0 host into public subnets.

### Route tables

- Public route table: local VPC route plus `0.0.0.0/0 → Internet Gateway`.
- Private app route table: local VPC route plus `0.0.0.0/0 → NAT Gateway`.
- Private data route table: local VPC route only. Add specific VPC endpoints if needed, not a general internet route.

A single NAT Gateway is a cost/availability compromise for the demo. AWS charges for NAT Gateway hours and processed data. For a resilient production setup, use a NAT Gateway per AZ or design and test a different egress architecture.

## 4. Security groups

Create separate security groups; never use one broad group for every service.

| Security group | Inbound allowed | Outbound |
|---|---|---|
| `sg-dezolver-alb` | 443 from approved public ranges; 80 for redirect | To API SG on port 3000 |
| `sg-dezolver-api` | 3000 from ALB SG only | PostgreSQL 5432, HTTPS 443 and required AWS endpoints (Redis 6379 only if ElastiCache is added later) |
| `sg-dezolver-workers` (platform worker) | No public inbound; management via ECS | PostgreSQL, HTTPS to SES/providers/AWS |
| `sg-dezolver-submission-worker` | No public inbound; management via ECS | PostgreSQL, Judge0 API port (default 2358) to `sg-dezolver-judge0`, HTTPS to AWS endpoints (and to public Judge0 CE during dummy-data development only) |
| `sg-dezolver-judge0` | Judge0 API port (default 2358) from `sg-dezolver-submission-worker` only; no SSH from the internet (use SSM Session Manager) | HTTPS 443 for image pulls/patching and SSM; no route to RDS, Secrets Manager or internal admin endpoints |
| `sg-dezolver-db` | 5432 from API SG and worker SGs only | Default/required RDS behavior; no public ingress |
| `sg-dezolver-cache` (only if ElastiCache is added later, OWN-1.9) | 6379 from API SG and worker SGs only | Default/required ElastiCache behavior |

Security groups are stateful. Keep source references to other security groups instead of hardcoding task IPs.

## 5. Application Load Balancer

Create an internet-facing Application Load Balancer:

- Name: `dezolver-demo-alb`.
- Scheme: Internet-facing.
- IP address type: IPv4 initially.
- VPC: `dezolver-demo-vpc`.
- Subnets: Public A and Public B (at least two AZs).
- Security group: `sg-dezolver-alb`.
- Listener HTTP 80: redirect to HTTPS 443.
- Listener HTTPS 443: ACM certificate for `api.<your-domain>`.
- Default action: forward to target group `tg-dezolver-api`.
- Target type: IP (Fargate `awsvpc` mode).
- Protocol to target: HTTP.
- Target port: 3000.
- Health check path: `/health` or a dedicated readiness endpoint that is implemented and verified.
- Healthy threshold/unhealthy threshold: use a conservative initial setting and verify against application startup time.

AWS requires an Application Load Balancer to use subnets from at least two Availability Zones. Leave sufficient free IP addresses in each selected subnet.

## 6. DNS and TLS

Use Route 53 only if Dezprox controls the domain's DNS zone there. Otherwise, create the required records at the existing DNS provider.

Recommended records:
- `app.<your-domain>` → CloudFront distribution alias.
- `api.<your-domain>` → ALB alias.
- Do not create public DNS names for RDS, the Judge0 host, a cache (if added later) or private S3 objects.
- For email, publish the SES domain-verification, DKIM, SPF and DMARC records for `dezprox.com` (OWN-10.8; see 07 §2a).

Request two ACM certificates:
1. `app.<your-domain>` in `us-east-1` for CloudFront.
2. `api.<your-domain>` in `ap-south-1` for the ALB.

Use DNS validation and retain the validation records so ACM can renew certificates automatically.

## 7. Outbound network and VPC endpoints

Private Fargate tasks need a route to retrieve container images and reach Amazon SES (and the public Judge0 CE endpoint during dummy-data development only). The demo plan uses one NAT Gateway for general outbound access.

Consider the S3 Gateway VPC Endpoint to keep S3 traffic on the AWS network without NAT data processing. Secrets Manager, SES and SSM interface endpoints can be evaluated later against their hourly and data charges. Do not assume an endpoint exists until its route table/security group/policy configuration has been verified.

## 8. Network exit checklist

- [ ] VPC and subnets created in two AZs.
- [ ] Internet Gateway attached.
- [ ] One demo NAT Gateway and Elastic IP created.
- [ ] Correct route tables associated.
- [ ] Data subnets have no public route.
- [ ] ALB spans two public subnets.
- [ ] API/worker tasks use private app subnets.
- [ ] RDS uses the private data subnet group (ElastiCache too, if added later).
- [ ] Judge0 EC2 host is in the private execution subnet; `sg-dezolver-judge0` accepts only the submission worker SG.
- [ ] Security groups reference source security groups only.
- [ ] DNS and both ACM certificates validate.
- [ ] No public database, cache or Judge0 endpoints.
