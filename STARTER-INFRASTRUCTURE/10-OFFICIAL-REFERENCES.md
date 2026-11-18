# 10 — Official References and Product Links

The links below point to official vendor documentation and pricing tools: AWS (most links), PostgreSQL, and the upstream Judge0 project (in "Database" and "Code execution"). AWS Console labels and service availability can change; verify the selected option in ap-south-1 before provisioning.

## AWS regions and infrastructure

- [AWS global infrastructure](https://aws.amazon.com/about-aws/global-infrastructure/)
- [AWS region and service availability](https://aws.amazon.com/about-aws/global-infrastructure/regional-product-services/)
- [AWS Regions list (includes `ap-south-1` Asia Pacific (Mumbai), 3 AZs)](https://docs.aws.amazon.com/global-infrastructure/latest/regions/aws-regions.html)
- [AWS Regions and Availability Zones overview (generic page; not Mumbai-specific)](https://aws.amazon.com/about-aws/global-infrastructure/regions_az/)
- [AWS VPC](https://aws.amazon.com/vpc/)
- [VPC user guide](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html)
- [NAT Gateway pricing](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-pricing.html)
- [Amazon VPC pricing, including public IPv4 address charges](https://aws.amazon.com/vpc/pricing/)

## Compute and containers

- [Amazon ECS](https://aws.amazon.com/ecs/)
- [AWS Fargate](https://aws.amazon.com/fargate/)
- [Fargate pricing](https://aws.amazon.com/fargate/pricing/)
- [Create ECS Fargate task definition](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/create-task-definition.html)
- [Fargate CPU/memory combinations](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-tasks-services.html)
- [Fargate ephemeral storage](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/fargate-task-storage.html)
- [ECS task IAM roles](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-iam-role-overview.html)
- [Amazon EC2 (Judge0 host)](https://aws.amazon.com/ec2/)
- [ECS service autoscaling](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-auto-scaling.html)
- [Amazon ECR](https://aws.amazon.com/ecr/)
- [Application Load Balancer](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/introduction.html)

## Database

- [Amazon RDS](https://aws.amazon.com/rds/)
- [RDS PostgreSQL](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html)
- [Create RDS database](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_CreateDBInstance.html)
- [RDS storage and gp3](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Storage.html)
- [RDS storage autoscaling](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIOPS.Autoscaling.html)
- [PostgreSQL 17 `SELECT … FOR UPDATE SKIP LOCKED` (queue claiming)](https://www.postgresql.org/docs/17/sql-select.html#SQL-FOR-UPDATE-SHARE)
- [RDS automated backups](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)
- [RDS Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.html)
- [RDS instance classes](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.DBInstanceClass.Types.html)

## Object storage and CDN

- [Amazon S3](https://aws.amazon.com/s3/)
- [S3 bucket setup](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingBucket.html)
- [S3 Block Public Access](https://docs.aws.amazon.com/AmazonS3/latest/userguide/configuring-block-public-access-bucket.html)
- [S3 encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingEncryption.html)
- [S3 versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html)
- [S3 pre-signed URLs](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ShareObjectPreSignedURL.html)
- [S3 CORS](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ManageCorsUsing.html)
- [S3 lifecycle](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)
- [CloudFront](https://aws.amazon.com/cloudfront/)
- [CloudFront OAC for private S3](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)
- [CloudFront ACM certificate region requirement](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cnames-and-https-requirements.html)

## Cache (optional, later — OWN-1.9)

The job queue is PostgreSQL-backed (OWN-1.4); see the PostgreSQL link under "Database".

- [Amazon ElastiCache](https://aws.amazon.com/elasticache/)
- [ElastiCache supported node types](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/CacheNodes.SupportedTypes.html)
- [Valkey node-based cluster creation](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/SubnetGroups.designing-cluster-pre.valkey.html)
- [ElastiCache in-transit encryption](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/in-transit-encryption-enable.html)

## Email

- [Amazon SES email authentication (SPF, DKIM, DMARC)](https://docs.aws.amazon.com/ses/latest/dg/email-authentication-methods.html)
- [Amazon SES bounce and complaint notifications](https://docs.aws.amazon.com/ses/latest/dg/monitor-sending-activity-using-notifications.html)

## Security and operations

- [IAM Identity Center](https://aws.amazon.com/iam/identity-center/)
- [AWS Secrets Manager](https://aws.amazon.com/secrets-manager/)
- [ECS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- [AWS KMS](https://aws.amazon.com/kms/)
- [AWS WAF](https://aws.amazon.com/waf/)
- [Amazon CloudWatch](https://aws.amazon.com/cloudwatch/)
- [CloudWatch Logs retention](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/Working-with-log-groups-and-streams.html)
- [AWS CloudTrail](https://aws.amazon.com/cloudtrail/)
- [AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/create-cost-budget.html)
- [AWS Budgets actions (apply IAM/SCP policies or target EC2/RDS instances at a threshold)](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-controls.html)
- [AWS Pricing Calculator](https://calculator.aws/)

## Code execution (upstream Judge0 project, not AWS)

- [Judge0 repository and releases](https://github.com/judge0/judge0)
- [Judge0 release notes and deployment procedure (CHANGELOG)](https://github.com/judge0/judge0/blob/master/CHANGELOG.md)
- [Judge0 `judge0.conf` (v1.13.1)](https://github.com/judge0/judge0/blob/v1.13.1/judge0.conf)
- [Judge0 API docs](https://github.com/judge0/judge0/blob/master/docs/api/docs.md)

## Verification record

Before creating billable resources, check the selected instance class, engine version, feature availability, service quota, pricing and account eligibility in the AWS console and Pricing Calculator. The docs intentionally avoid hardcoded monthly prices because they vary by region, usage, uptime and account-specific discounts.
