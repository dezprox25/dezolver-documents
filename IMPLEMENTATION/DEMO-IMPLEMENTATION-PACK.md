# DEZOLVER Demo Implementation Pack

**Demo path:** College → Department → Section → Student → Published Problem → Code Submission → Judge0 → Evaluation.  
**Database:** PostgreSQL 15+. This is a runnable demo slice, not the complete production schema.

## Chosen demo contracts

- User is global; Membership holds role and organization scope.
- CodeSubmission is the stable Student attempt/parent. Each execution/rejudge is a SubmissionRun. **Final verdict and percentage score live only on SubmissionRun.**
- JudgeRun stores one per-testcase execution. Hidden testcase data/raw output never appears in Student DTOs.
- SubmissionQueue is PostgreSQL-backed, persisted in the same transaction as parent + first run. Workers claim with FOR UPDATE SKIP LOCKED and renewable 30-second lease.
- Refresh token is opaque/rotating/hash-only in Secure, HttpOnly, SameSite=Lax cookie. Access token is 15 minutes in app memory. Refresh lifetime 7 days. CSRF/Origin validation for cookie endpoints.
- All routes are /api/v1; IDs UUID; server resolves active Membership and RBAC scope. Require Idempotency-Key for POST /submissions. Same key/same fingerprint replays for 24 hours; same key/different fingerprint is 409.

## Judge0 language allowlist

Target Judge0 CE **v1.13.1**. On deployment, verify the exact ID/name pair against that server's GET /languages response and fail provisioning if it differs. Judge0's API reference documents v1.13.1. citeturn621633search1

| Key | ID | Runtime | CPU | Memory |
|---|---:|---|---:|---:|
| cpp | 105 | C++ GCC 14.1.0 | 2,000 ms | 256 MiB |
| java | 91 | Java JDK 17.0.6 | 2,000 ms | 256 MiB |
| javascript | 102 | Node.js 22.08.0 | 2,000 ms | 256 MiB |
| python | 109 | Python 3.13.2 | 2,000 ms | 256 MiB |

The IDs/runtime labels are corroborated by the Judge0 CE language catalogue update and current catalogue listing. citeturn621633search4turn621633search0 Convert 2,000 ms to Judge0 cpu_time_limit=2 seconds and 256 MiB to memory_limit=262144 KB in one adapter.

## API contract

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| POST | /auth/login | all | email/password; verify email and ACTIVE user; return 15-minute access token and safe identity; set refresh cookie |
| POST | /auth/refresh | cookie | rotate refresh token; return new access token |
| POST | /auth/logout | authenticated | revoke current refresh session; clear cookie; idempotent |
| GET | /auth/me | authenticated | safe identity and active Membership |
| GET | /dashboard | all | server-calculated role-scoped counts; no hardcoded mock data |
| GET | /organization/college | SUPER_ADMIN / scoped read | safe College identity/status projection |
| GET | /organization/departments | SUPER_ADMIN/HOD/Finance | scope-first Department list; Finance sees no Student detail |
| GET | /organization/sections | SUPER_ADMIN/HOD/Manager | scope-first Section list |
| GET | /problems | HOD/Student | HOD authorized draft/published list; Student eligible published list + visible samples only |
| POST | /problems | HOD/SUPER_ADMIN | create DRAFT Problem; validate audience, languages, limits |
| PATCH | /problems/:problemId | HOD/SUPER_ADMIN | edit draft; published content requires new draft/version |
| PUT | /problems/:problemId/test-cases | HOD/SUPER_ADMIN | atomic draft testcase create/update/reorder |
| POST | /problems/:problemId/publish | HOD/SUPER_ADMIN | validate content, languages, limits, audience and cases; freeze immutable ProblemVersion |
| GET | /problems/:problemId | HOD/Student | HOD authoring view; Student statement, constraints, languages and visible cases only |
| POST | /submissions | Student | body problemId, problemVersionId, languageKey, sourceCode, context=PRACTICE; Idempotency-Key; transactionally create parent/run/queue; HTTP 202 |
| GET | /submissions/:id | Student owner/scoped staff | safe submission summary |
| GET | /submissions/:id/runs | Student owner/scoped staff | append-only run history; Student safe aggregate only |
| GET | /submissions/:id/runs/:runId | Student owner/scoped staff/SUPER_ADMIN | Student masks hidden cases/Judge0 output; raw privileged view requires audit |
| POST | /submissions/:id/rejudge | SUPER_ADMIN | reason required; append new SubmissionRun against original ProblemVersion; no new Student attempt |

Submission accepted response: `{ data: { submissionId, runId, processingStatus: "QUEUED", verdict: null, scorePercent: null } }`. Final Student result returns processingStatus, final verdict, scorePercent, passed count, visible-case count and aggregate execution metrics only. Do not return hidden-case count/order/status/output, raw stdout/stderr, source code or Judge0 token.

## Demo screens

| Role | Screens |
|---|---|
| SUPER_ADMIN | Login; Dashboard; College Management; College Details; Profile & Settings |
| HOD | Dashboard; Problems list/create/edit; Test Case Editor (visible/hidden); Publish Confirmation |
| STUDENT | Dashboard; Practice Problems; Problem Detail; Code Editor; Submission Result; Submission History; Profile & Settings |

Finance, Manager, Contests, Assessments, Analytics, Certificates and Tickets are outside the minimal demo path.

## Seed data

The seed SQL inserts one College, one CSE Department, one Section A, batch 2026-27, one DEMO plan and active subscription, three active/email-verified users (SUPER_ADMIN, HOD, STUDENT), one published Sum Two Integers problem, one visible and one hidden test, plus the four language rows. Supply an Argon2id password hash as a psql variable; no plaintext password or password hash is committed.

## Worker/evaluation sequence

1. In one DB transaction validate Student membership, scope, active entitlement, ProblemVersion, language, source size, idempotency key/fingerprint and rate limits; create CodeSubmission, SubmissionRun(QUEUED), SubmissionQueue(PENDING).
2. Commit before returning 202. Duplicate key/fingerprint replays; changed fingerprint returns 409.
3. Worker claims queue row with lease. Mark run RUNNING. Load ordered TestCase snapshot bound to the pinned ProblemVersion.
4. Submit async per testcase to Judge0; persist Judge0 token per JudgeRun; poll tokens server-side (do not resubmit after token issued).
5. Aggregate only after every testcase has terminal result. Score = round(100 × passed / total, 2); verdict precedence follows Module 7. Provider/worker errors remain operationally incomplete with null score, never Wrong Answer or 0%.
6. In one transaction persist SubmissionRun.final_verdict and score_percent, JudgeRun results, queue completion and SubmissionGraded outbox event.
7. Database is result authority; polling hints never replace persisted state. Rejudge adds a run and preserves previous run history.

## Acceptance checklist

- [ ] Seeded users can authenticate; refresh cookie rotates; revoked/expired/reused token rejected.
- [ ] Student cannot access another Student's submission or hidden testcase details.
- [ ] HOD cannot publish outside assigned Department scope.
- [ ] Submit returns 202 only after parent/run/queue commit.
- [ ] Same idempotency key replay creates no second attempt/run; changed payload returns 409.
- [ ] Worker restart recovers leased/queued run.
- [ ] Final verdict/score persist on SubmissionRun, not CodeSubmission.
- [ ] Visible and hidden cases both grade; only visible safe projection goes to Student.
- [ ] Rejudge is append-only and does not increment attempt number.
- [ ] Judge0 IDs verified from the deployed /languages response before demo.

**Implementation boundary:** This pack specifies the demo; it does not claim that an application, Judge0 server, migration or QA execution has been deployed.
