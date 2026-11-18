# 05 — File and Object Storage (Amazon S3)

## 1. Storage decision

Use Amazon S3 for binary files and PostgreSQL for file metadata, ownership, relationships and lifecycle state. Do not store large PDFs, images, videos, source bundles or attachments as PostgreSQL blobs by default.

## 2. Bucket layout

Create separate private buckets where sensitivity, access policy, retention or lifecycle differ. Replace ACCOUNT-ID with the AWS account ID.

| Bucket | Purpose | Access |
|---|---|---|
| dezolver-demo-frontend-ACCOUNT-ID | React/Vite build assets | CloudFront OAC only |
| dezolver-demo-student-documents-ACCOUNT-ID | Student uploaded documents | API-issued pre-signed access after authorization |
| dezolver-demo-learning-content-ACCOUNT-ID | Course PDFs, permitted images and resources | Authenticated or approved CDN delivery |
| dezolver-demo-certificates-ACCOUNT-ID | Generated certificate PDFs | Authenticated download; verification metadata via API |
| dezolver-demo-submission-assets-ACCOUNT-ID | Private source snapshots/large testcase assets if adopted | Submission/evaluation roles only |
| dezolver-demo-support-attachments-ACCOUNT-ID | Ticket uploads | Ticket scope authorization |
| dezolver-demo-audit-archive-ACCOUNT-ID | Approved long-term audit exports | Restricted archive role |

For an early demo, use fewer buckets if managing all of these is excessive, but do not mix public website assets with private student documents. Private data must not inherit public read permissions.

## 3. Settings to enable on private buckets

- Block Public Access: all four settings ON at account and bucket levels.
- Object Ownership: Bucket owner enforced (ACLs disabled).
- Default encryption: SSE-S3 for standard data; SSE-KMS with customer-managed key only where key-control/audit requirements justify it.
- Versioning: ON for student documents, certificates and important learning content; choose separately for temporary execution objects.
- Object Lock: OFF for the pilot (OWN-3.5). The audit archive bucket must pass the **mandatory production-readiness gate** (Object Lock, KMS key, access restrictions and retention verified) before production onboarding. Absence of Object Lock never permits modifying or deleting audit records. Gate owner: Dinesh (CTO, Security); deadline: before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13). Note that Object Lock can be enabled on an existing bucket, but plan the audit archive bucket with versioning ON so the gate can be met without data migration.
- Server access logging or CloudTrail S3 data events: selectively enable for sensitive buckets after cost review.
- Lifecycle: define transitions/expiry only after retention approval.
- CORS: allow only required app origin, methods and headers. CORS is not authorization.
- Tags: Project, Environment, DataClass, Owner, RetentionClass.

Do not grant anonymous/public access to student documents, certificates or submissions. A public certificate verification page can return limited metadata through the API; the PDF can remain private.

## 4. Object naming convention

Use opaque identifiers, not register numbers, student names, phone numbers or emails.

~~~text
college/<college-id>/
  students/<student-id>/
    profile/<document-id>/<version>
    documents/<document-id>/<version>
  courses/<course-id>/resources/<resource-id>/<version>
  certificates/<certificate-id>/<version>.pdf
  support/<ticket-id>/<attachment-id>
  submissions/<submission-id>/<run-id>/source
  test-assets/<problem-version-id>/<testcase-id>
~~~

The key structure helps operations but does not enforce tenant isolation. Backend authorization and IAM/bucket policies must enforce access.

## 5. Upload architecture

1. Browser requests upload with file metadata.
2. API authenticates actor and checks tenant/resource permission.
3. API validates category, maximum size and allowed content type.
4. API creates a PENDING_UPLOAD metadata record (illustrative lifecycle name; owner module must approve actual state).
5. API creates a short-lived pre-signed PUT or multipart upload URL for a specific object key.
6. Browser uploads directly to S3.
7. S3 event or explicit completion API starts validation.
8. Worker verifies object existence, checksum, size, file signature, ownership and malware scan.
9. Database record changes to the approved available/quarantined state.
10. Download is permitted only when record status and authorization allow it.

Do not trust browser-declared MIME type, extension or success message. Validate the object itself.

## 6. Download architecture

1. User requests a document by internal ID.
2. API loads metadata from PostgreSQL.
3. API verifies college, membership, role, ownership, status and retention.
4. API creates a short-lived pre-signed GET URL or streams through a controlled service.
5. Browser downloads directly from S3 over TLS.
6. Sensitive downloads are audited according to M15 policy.

Never save a pre-signed URL as a permanent field. Store the object key and generate a new URL only after access is granted.

## 7. CORS example

For browser uploads, configure only the real frontend origin and required methods. Example shape; replace domain and headers with actual signed request requirements.

~~~json
[
  {
    "AllowedOrigins": ["https://app.example.com"],
    "AllowedMethods": ["PUT", "POST", "GET", "HEAD"],
    "AllowedHeaders": ["Content-Type", "x-amz-checksum-sha256"],
    "ExposeHeaders": ["ETag", "x-amz-version-id"],
    "MaxAgeSeconds": 300
  }
]
~~~

Do not use wildcard origins in production. S3 pre-signed authorization and backend checks control access; CORS only controls browser cross-origin behavior.

## 8. Student documents and retention

Before real document uploads, decide accepted types/size, whether identity documents are necessary, staff viewing rights, download audit, retention/deletion, legal basis/notice/consent, vendor processing terms, malware scan/quarantine and correction/export/deletion handling. Collect the minimum data required. Do not create an unrestricted generic file repository.

## 9. Certificates

PostgreSQL stores certificate ID, student ID, college ID, certificate type, related activity, template/version, issue status, verification reference, issue/revoke dates and S3 key. S3 stores the generated PDF.

When a template changes, preserve existing issued artifacts. Do not silently overwrite old PDFs. Public verification should expose only minimal authenticity data.

## 10. Lifecycle policies

- Frontend: retain current and recent release versions; expire obsolete versions after a defined rollback window.
- Student documents: no automatic expiry until student-document retention is approved.
- Certificates: retain for the approved certificate lifetime; keep versioning.
- Submission artifacts: retention must be decided by M6 and assessment/contest policies.
- Support attachments: follow ticket retention.
- Audit archive: M15 owns retention/legal hold decisions; Object Lock/KMS per the OWN-3.5 production-readiness gate.
- Retention defaults for source code, results, certificates and archived accounts follow OWN-11.2; legal holds and statutory retention apply first.

Do not apply blanket expiry to the entire student bucket.

## 11. References

- [S3 bucket settings](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingBucket.html)
- [Block Public Access](https://docs.aws.amazon.com/AmazonS3/latest/userguide/configuring-block-public-access-bucket.html)
- [S3 encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingEncryption.html)
- [S3 versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html)
- [Pre-signed URLs](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ShareObjectPreSignedURL.html)
- [S3 CORS](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ManageCorsUsing.html)
- [Lifecycle management](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html)
- [CloudFront OAC for private S3](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)
