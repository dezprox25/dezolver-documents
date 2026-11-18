# DEZOLVER Demo Implementation Pack

**Demo path:** SUPER_ADMIN creates a College → activates a DEMO entitlement → invites the Finance Team → Finance invites HOD and Manager and assigns the HOD → HOD creates Sections, assigns Manager Sections and invites Students → Student accepts the invitation → HOD publishes a Problem → Student submits code → Judge0 → Evaluation → Result.
**Database:** PostgreSQL 17 ([001_demo_schema.sql](demo/001_demo_schema.sql), [002_demo_seed.sql](demo/002_demo_seed.sql), [demo/README.md](demo/README.md)). This is a runnable demo slice, not the complete production schema.
**Authority:** [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-x.y, including the Session 12 resolutions OWN-12.x) > [Baseline 2026-11-11](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) > module `ADOPTED-DECISIONS.md`. This pack ranks below those (OWN-1.12).

## 1. Stack

| Area | Choice | Decision |
|---|---|---|
| Backend | NestJS + TypeScript | OWN-1.2 |
| Data access | Hand-written SQL migration files (source of truth) + **Kysely** typed query layer | OWN-1.3, OWN-12.1 |
| Database | PostgreSQL 17 (latest minor) | OWN-1.10 |
| Frontend | React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui; UI reference: Figma prototype at https://dezolver.figma.site/ | OWN-1.11, OWN-5.1, OWN-12.14 |
| Live updates | REST polling only; no WebSocket/Socket.IO | OWN-1.8 |
| Queue | PostgreSQL queue, `FOR UPDATE SKIP LOCKED`, renewable 30 s lease | OWN-1.4, ERR-D28/D29 |
| Cache / rate limiting | Redis deferred; atomic PostgreSQL rate limiting (`rate_limit_counter`) | OWN-1.9 |
| Workers | Submission worker; platform worker (outbox dispatch, notifications) | OWN-1.7 |
| Hosting | AWS ap-south-1 (Mumbai) | OWN-1.6 |
| Email | Amazon SES ap-south-1, sender `no-reply@dezprox.com`; no production email before SPF/DKIM/DMARC verification | OWN-10.8, OWN-12.3, OWN-12.3a |
| Judge0 | Section 4 | OWN-1.5, OWN-2.8, OWN-12.2 |

## 2. Demo contracts

**Identity and organisation**
- User is global; Membership holds role and organisation scope (ORG-D32). No academic batch anywhere (OWN-7.5).
- Membership scope: SUPER_ADMIN platform; FINANCE_TEAM College; HOD College + Department (one HOD per Department, ORG-D30); MANAGER College + Department with HOD-assigned Sections in `manager_section` (OWN-7.11); STUDENT College required, Section optional, Section implies its Department (OWN-7.7).
- Register number: optional, on the membership, unique per College when present, editable only by authorised staff, audited (OWN-7.6).
- Membership status PENDING / ACTIVE / SUSPENDED / ENDED, independent of User status (OWN-7.4).
- **FINANCE_TEAM has no Student membership management and no Student detail**; it sees College-level seat allocation and utilisation counts only (OWN-12.5). Student provisioning, status changes and Section placement belong to the HOD (Department), Manager (assigned Sections, no reactivation) and SUPER_ADMIN.
- College creation in the demo is a direct SUPER_ADMIN action (OWN-2.4). The ORG-D01–D07/D11 onboarding-request flow is outside the demo slice (see Section 10).

**Invitation activation** (OWN-2.1, OWN-12.4, AUTH-D26–D30)
- The creator submits email, name, role and scope. The system creates (or reuses, OWN-7.9) the global User as INVITED, a PENDING membership and an `invitation` with a single-use token (stored as SHA-256 hash only, never logged), valid 7 days.
- Accepting the link sets the password, marks the email verified (the invitation went to that exact normalised address), activates User and membership in one transaction. A later email change uses the separate 24-hour link (OWN-7.13).
- Creator matrix in the demo: SUPER_ADMIN → FINANCE_TEAM (and any role); FINANCE_TEAM → HOD, MANAGER in its College (OWN-2.4); HOD → STUDENT in its Department.

**Entitlements and seats** (OWN-2.2, OWN-7.1, OWN-7.2, Module 3)
- SUPER_ADMIN activates a free **DEMO** entitlement (seat limit + duration), later a time-limited **TRIAL**; **PAID** follows plan → invoice → payment (outside the demo). `subscription.entitlement_type`; College data is preserved on conversion. Unknown/expired entitlement denies paid features (ERR-D27).
- Seats: a Student seat is consumed when the membership becomes ACTIVE. Capacity is checked **at invitation time**: ACTIVE + SUSPENDED Student memberships + live Student invitation reservations + 1 ≤ College seat limit, and ≤ the Department allocation when one exists. Expired, cancelled or revoked invitations release the reservation. Suspension keeps the seat; ENDED releases it once. The check runs under a lock on the College's active subscription row (and the allocation row), so it is concurrency-safe.
- Department allocation is an optional cap (`department_seat_allocation`), set by FINANCE_TEAM or SUPER_ADMIN: sum ≤ College seat limit; never below current usage; changes never deactivate Students.

**Sessions** (OWN-7.8, AUTH-D08)
- Access token 15 minutes, in app memory. Opaque rotating refresh token, hash-only, in a Secure, HttpOnly, SameSite=Lax cookie; refresh session 7 days. Admin-class roles (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER) expire after 30 minutes idle; remember-me (7 days) for STUDENT only. CSRF/Origin validation on cookie endpoints. Logout and membership changes revoke affected sessions.

**Problems** (Module 5, OWN-2.5, OWN-3.6, OWN-8.5, OWN-8.7, OWN-12.6, OWN-12.7, OWN-12.9)
- Every Problem belongs to a College and Department. Audience: DEPT_WIDE, or SECTION_ONLY with one or more Sections of the owning College (`problem_section`). No GLOBAL, no Group targeting.
- Draft test cases live on the Problem (`problem_test_case`). Publishing copies the complete ordered set, the audience Sections and the metadata into an immutable `problem_version` / `test_case` / `problem_version_section`; published rows cannot be updated or deleted (trigger-enforced).
- Publish gate (database-enforced at commit): ≥ 1 visible case; ≤ 50 cases, contiguous order; ≤ 10 MiB combined; audience matches scope. API also validates: statement ≤ 64 KiB; ≤ 10 tags of ≤ 32 characters; input and expected output ≤ 1 MiB per case; at least one enabled allowed language.
- Base time limit 100–5,000 ms; memory 256000 KB (Section 4).
- `problem.contest_reserved`: a contest Problem is reachable only through its authorised Contest until the Contest completes and the HOD releases it; Practice, Course and Lab APIs never expose it (OWN-12.7). Contests themselves are outside the demo; the flag is the backend hook.

## 3. API contract

All routes are under `/api/v1`. IDs are UUIDs. The server resolves the active membership and scope; client-supplied role, College or scope never grants access. Errors use the ERR-D01 envelope; out-of-scope resources return 404 and in-scope forbidden actions 403 (ORG-D36). Side-effecting creates take an `Idempotency-Key` (ERR-D05). The demo schema stores keys only for submissions; a generic idempotency store for the other creates is a schema item for the OpenAPI planner (Section 10).

**Pagination** on every list (OWN-7.14): `page` (default 1), `pageSize` ∈ {20, 50, 100} (default 20, maximum 100, backend-enforced), newest first unless stated, filters/search/sort echoed back; response `meta: { totalRecords, page, pageSize, totalPages }`.

**Rate limits** (OWN-11.6, SUBMIT-D22): authenticated user 300/min; unauthenticated IP 60/min; submissions 10 accepted/min and 2 in flight per Student; stricter Module 1/18 limits for login and invitation acceptance. HTTP 429 with `Retry-After`.

### 3.1 Authentication

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| POST | /auth/login | all | email/password; ACTIVE user with verified email; returns access token and safe identity; sets refresh cookie |
| POST | /auth/refresh | cookie | rotate refresh token; reuse of a rotated token revokes the family |
| POST | /auth/logout | authenticated | revoke current refresh session; clear cookie; idempotent |
| GET | /auth/me | authenticated | safe identity, active membership and the user's other memberships |
| POST | /auth/active-membership | authenticated | `{ membershipId }` switch workspace to another ACTIVE membership; new tokens |
| POST | /auth/invitations/accept | public, rate-limited | `{ token, password }`; validates hash, PENDING, not expired; sets password; email verified (OWN-12.4); User + membership ACTIVE; Student seat consumed; invitation ACCEPTED; audited fail-closed. Invalid, expired or used token → one generic error that does not say which check failed (ERR-D03) |

### 3.2 Organisation (SUPER_ADMIN unless stated)

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /dashboard | all | server-calculated role-scoped counts; Finance gets Student counts only |
| GET | /organization/colleges | SUPER_ADMIN | paginated; search name/domain; status filter |
| POST | /organization/colleges | SUPER_ADMIN | name, optional domain (normalised, unique), timezone; status ACTIVE |
| GET | /organization/colleges/:collegeId | SUPER_ADMIN; FINANCE_TEAM own; HOD limited identity | safe College projection |
| PATCH | /organization/colleges/:collegeId | SUPER_ADMIN | name, domain; optimistic concurrency (409 on stale) |
| POST | /organization/colleges/:collegeId/status | SUPER_ADMIN | `{ status, reason }` SUSPEND/DEACTIVATE/ARCHIVE/restore; revokes College sessions (ORG-D17); audited fail-closed |
| GET | /organization/colleges/:collegeId/departments | SUPER_ADMIN; FINANCE_TEAM own (basic + Section counts); HOD own | paginated |
| POST | /organization/colleges/:collegeId/departments | SUPER_ADMIN | name, code (unique per College) |
| PATCH | /organization/departments/:departmentId | SUPER_ADMIN; HOD (name/code only) | ORG-D20 |
| POST | /organization/departments/:departmentId/status | SUPER_ADMIN | archive/restore with reason |
| POST | /organization/departments/:departmentId/hod/unassign | FINANCE_TEAM own College; SUPER_ADMIN | `{ reason }` ends the HOD membership; sessions revoked; in-app notice (OWN-7.12); audited fail-closed. A new HOD is assigned by inviting role HOD for the Department (ORG-D29/D30) |
| GET | /organization/departments/:departmentId/sections | SUPER_ADMIN; HOD own; MANAGER assigned Sections only | paginated |
| POST | /organization/departments/:departmentId/sections | SUPER_ADMIN; HOD own | name, code (unique per Department) |
| PATCH | /organization/sections/:sectionId | SUPER_ADMIN; HOD own | name, code |
| POST | /organization/sections/:sectionId/status | SUPER_ADMIN; HOD own | archive/restore with reason |

### 3.3 Users, invitations, memberships, Manager Sections

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| POST | /organization/colleges/:collegeId/invitations | per creator matrix (Section 2) | `{ email, fullName, role, departmentId?, sectionId?, registerNumber? }`; email mandatory (OWN-7.3); reuses an existing global User (OWN-7.9) without revealing other memberships; Student capacity + reservation check (409 `SEAT_CAPACITY_EXCEEDED`); 409 on duplicate membership or second HOD; sends the 7-day link via SES; audited fail-closed |
| GET | /organization/colleges/:collegeId/invitations | creator scope | paginated; status filter; never returns tokens |
| POST | /invitations/:invitationId/cancel | creator scope; SUPER_ADMIN | releases any seat reservation; audited |
| GET | /organization/colleges/:collegeId/members | SUPER_ADMIN; FINANCE_TEAM (staff memberships only); HOD (Department); MANAGER (assigned Sections, read-only) | paginated; role/department/section/status filters |
| GET | /memberships/:membershipId | same scope as above | safe projection |
| PATCH | /memberships/:membershipId | HOD (Students in Department); SUPER_ADMIN | `{ registerNumber }` (OWN-7.6); audited |
| POST | /memberships/:membershipId/status | HOD (Students in Department: suspend/reactivate/end); SUPER_ADMIN (all) | `{ status, reason }`; transitions per OWN-7.4/7.10; ENDED is terminal; seat consumed/released exactly once; sessions revoked; audited fail-closed |
| PUT | /memberships/:membershipId/placement | HOD (Sections within its Department); SUPER_ADMIN (any) | `{ departmentId, sectionId, reason }` Student Section assignment/transfer (OWN-7.7/7.10); history via audit; sessions revoked |
| GET | /memberships/:managerMembershipId/sections | HOD; SUPER_ADMIN; the Manager | active and ended assignments |
| POST | /memberships/:managerMembershipId/sections | HOD of the Manager's Department; SUPER_ADMIN | `{ sectionId }`; Section must be in that Department (404 otherwise); 409 duplicate; in-app notice; audited fail-closed (OWN-7.11) |
| POST | /memberships/:managerMembershipId/sections/:sectionId/end | HOD; SUPER_ADMIN | ends the assignment (history kept); sessions refreshed; audited |

### 3.4 Entitlements and seats

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /organization/colleges/:collegeId/entitlement | SUPER_ADMIN; FINANCE_TEAM own | type, status, period, seat limit |
| POST | /organization/colleges/:collegeId/entitlements | SUPER_ADMIN | `{ type: DEMO \| TRIAL, seatLimit, startsAt, endsAt, reason }` (OWN-2.2); audited fail-closed |
| PATCH | /subscriptions/:subscriptionId | SUPER_ADMIN | `{ seatLimit?, endsAt?, reason }`; never deactivates Students or revokes valid invitations (OWN-7.2); audited fail-closed |
| GET | /organization/colleges/:collegeId/seats | SUPER_ADMIN; FINANCE_TEAM own | capacity, active, reserved, available; per Department allocated/used |
| PUT | /organization/departments/:departmentId/seat-allocation | FINANCE_TEAM own College; SUPER_ADMIN | `{ allocatedSeats \| null, version }`; 409 if sum > College limit, below usage, or stale (OWN-7.1); audited fail-closed |
| GET | /organization/departments/:departmentId/seats | HOD own (read-only) | allocation and usage |

### 3.5 Problems and languages

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /languages | authenticated | enabled languages: key, runtime label, starter template (OWN-8.8); never Judge0 IDs |
| GET | /problems | HOD/SUPER_ADMIN; STUDENT | staff: scoped drafts/published; Student: published, `is_public`, not `contest_reserved`, audience-eligible; visible samples only; paginated (PROB-D20) |
| POST | /problems | HOD/SUPER_ADMIN | create DRAFT; validate audience, languages, limits |
| PATCH | /problems/:problemId | HOD/SUPER_ADMIN | edit draft fields; published content changes only by republishing |
| PUT | /problems/:problemId/sections | HOD/SUPER_ADMIN | `{ sectionIds }` draft SECTION_ONLY audience; Sections of the owning College (OWN-3.6) |
| PUT | /problems/:problemId/test-cases | HOD/SUPER_ADMIN | atomic draft create/update/reorder/delete on `problem_test_case`; OWN-8.5 limits |
| POST | /problems/:problemId/test-cases/import | HOD/SUPER_ADMIN | ZIP of paired `.in`/`.out` files, fully validated before acceptance (pairs, names, extensions, sizes, totals); replaces the draft set atomically (OWN-8.5) |
| POST | /problems/:problemId/publish | HOD/SUPER_ADMIN | validate and freeze the next immutable ProblemVersion with copies of test cases and audience; effective limit check per allowed language (Section 4) |
| GET | /problems/:problemId | HOD/SUPER_ADMIN; STUDENT | staff: authoring view incl. draft cases; Student: statement, limits, languages, visible cases and `problemVersionId` of the latest published version |
| GET | /problems/:problemId/versions | HOD/SUPER_ADMIN | version history, paginated |

### 3.6 Submissions

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| POST | /submissions | STUDENT | `{ problemId, problemVersionId, languageKey, sourceCode, context: "PRACTICE" }` + `Idempotency-Key`; Section 5 rules; HTTP 202 after commit |
| GET | /submissions | STUDENT own; HOD Department summary; MANAGER assigned-Section summary; SUPER_ADMIN | paginated history; staff never see source in v1 (SUBMIT-D17) |
| GET | /submissions/:id | Student owner; scoped staff | Section 5.1 result contract for the latest completed run, plus processing status |
| GET | /submissions/:id/runs | Student owner; scoped staff | append-only run history; Student gets safe aggregates only |
| GET | /submissions/:id/runs/:runId | Student owner; scoped staff; SUPER_ADMIN raw | Student masks hidden data; SUPER_ADMIN raw view is audited fail-closed (AUD-D20) |
| POST | /submissions/:id/rejudge | SUPER_ADMIN | `{ reason }` required; `rejudge_request` + REJUDGE run on the original ProblemVersion; no attempt consumed; 409 while any run or recovery is QUEUED/RUNNING (OWN-8.3); audited fail-closed |

Accepted response: `{ data: { submissionId, runId, problemVersionId, processingStatus: "QUEUED", verdict: null, scorePercent: null } }`. Clients poll `GET /submissions/:id` every 3 s backing off to 10 s (SUBMIT-D25, REST only).

## 4. Judge0

- **Hosting** (OWN-1.5, OWN-12.2): public Judge0 CE during early development with dummy, non-sensitive data only. Production target: official upstream Judge0 CE (not Extra CE), pinned tested release, Docker Compose on AWS EC2, security-configured, load-tested and operationally validated before any real College, real Student submission or real hidden test case. The endpoint and credentials are backend configuration; credentials live in secrets management.
- **Language IDs** (OWN-2.8, R-B08): IDs, names and compiler versions are read from `GET /languages` on the connected instance and stored in configuration (`supported_language`), never hard-coded. Seed rows are inserted **disabled and unverified**; provisioning compares them with `GET /languages`, corrects them, then sets `verified_at` and `enabled`. A language cannot be enabled unverified (database check).

| Key | Example Judge0 ID (verify) | Example runtime (verify) | Time multiplier | Memory |
|---|---:|---|---:|---:|
| cpp | 105 | C++ GCC 14.1.0 | ×1 | 256000 KB |
| java | 91 | Java JDK 17.0.6 | ×2 | 256000 KB |
| javascript | 102 | Node.js 22.08.0 | ×1 | 256000 KB |
| python | 109 | Python 3.13.2 | ×3 | 256000 KB |

The example IDs come from the public catalogue and may not exist on a self-hosted image. Reference: the official Judge0 CE API documentation at https://ce.judge0.com/ (documents v1.13.1); the deployed `GET /version`, `/languages`, `/statuses` and `/config_info` are the runtime authority.

- **Memory:** `memory_limit = 256000` KB for every language, within Judge0's default `MAX_MEMORY_LIMIT` (OWN-2.7, R-B07). No memory multipliers.
- **Time** (OWN-8.6, OWN-12.9): Problem base limit ≤ 5,000 ms. Effective CPU limit = MIN(base × multiplier, 15 s), the same for every case of a run and pinned on `submission_run`. The adapter sends `cpu_time_limit` in seconds and a `wall_time_limit` ≥ the effective CPU limit and ≤ the server `MAX_WALL_TIME_LIMIT` (default 20 s). Judge0 `MAX_CPU_TIME_LIMIT` is configured for 15 s. Not Student-changeable.
- **Output size** (OWN-12.10): expected output stays ≤ 1 MiB per case. Send `max_file_size` ≥ 1024 KB per submission (2048 KB recommended, within the 4096 KB default `MAX_MAX_FILE_SIZE`); verify on the deployed version. The application enforces its own output cap and never treats silently truncated output as valid.
- **Starter templates** (OWN-8.8): one per language on `supported_language` (Java uses `public class Main`); loaded when the Student picks a language; Student edits never change it; no per-Problem starter code in v1.
- **Server settings** (S8): network disabled, authentication on, private network only, `ENABLE_WAIT_RESULT=false`; see [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](../BUILD-READINESS/03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) Section 8 and the infrastructure documents.
- **Status mapping** (EVAL-D13/D14): 3 pass; 4, 5, 6, 7–12 fail with a verdict; 13, 14, unknown statuses, timeouts, missing tokens → operational failure. `MEMORY_LIMIT_EXCEEDED` is unused in v1 (S7).

## 5. Submission rules

1. **Version check** (OWN-8.4, OWN-8.9): the client sends the `problemVersionId` it loaded. Practice: must equal the Problem's latest published version, else **HTTP 409 `PROBLEM_VERSION_CHANGED` "Problem updated, please reload."**; a version of another Problem or out of scope → 404. Lab/Assessment/Contest (later): the activity's pinned version is authoritative. Never grade against an unassigned or client-chosen arbitrary version.
2. **Idempotency** (OWN-3.7, SUBMIT-D10): key 16–128 printable ASCII, scoped to Student + context (+ contextId). Same key + same payload within 24 h → original 202 outcome, no new attempt; different payload → 409; after 24 h → a new submission. Implemented by `submission_idempotency` with `expires_at` (no permanent unique key); the concurrency rule is documented in the schema comment.
3. **Limits** (SUBMIT-D08, OWN-8.5): non-empty UTF-8 source ≤ 100 KiB; language enabled and in the Problem's allowed list; ≤ 2 in-flight runs per Student.
4. **Visible case** (OWN-8.7): every published version has ≥ 1 visible case, so the result screen always has feedback.
5. **Deadlines** (OWN-8.2): queue waiting never counts. Each test case has 120 s from the moment Judge0 starts processing it; the whole run has a 15-minute hard cap from dispatch. Exceeding either is an **operational** failure (`TESTCASE_DEADLINE_EXCEEDED` / `RUN_DEADLINE_EXCEEDED`), never TLE. Dispatch, processing start, completion and failure class are recorded.
6. **Recovery** (OWN-8.3): an operational failure sets the run FAILED with null verdict/score and a classification. The worker immediately creates **one** RECOVERY run (QUEUED, made available once Judge0 is healthy). If the recovery also fails, the Student may resubmit; operational failures never count toward attempt limits and are never Wrong Answer, Runtime Error or TLE.
7. **Stale indicator** (OWN-9.6, OWN-12.12): a run unresolved for more than 5 minutes may be shown as "stale", calculated from timestamps; it is not a stored status.
8. **Assessment display** (OWN-12.8, later slice): during an Assessment only neutral statuses (received, queued, processing, evaluation completed) and permitted compiler errors are shown; no verdict, pass/fail or score until result release.

### 5.1 Student result contract (OWN-8.1, Practice)

```json
{ "data": {
  "submissionId": "…", "runId": "…", "problemVersionId": "…", "languageKey": "python",
  "processingStatus": "COMPLETED", "verdict": "WRONG_ANSWER", "scorePercent": 66.67,
  "compileOutput": null, "compileOutputTruncated": false,
  "visibleCases": [ { "ordinal": 1, "passed": true, "input": "…", "expectedOutput": "…",
                      "actualOutput": "…", "errorOutput": "", "truncated": false } ],
  "visiblePassedCount": 1, "submittedAt": "…", "completedAt": "…" } }
```

- Compiler message shown once, only if it reveals no hidden data; each visible-case field ≤ 16 KiB with a truncation flag.
- Never returned to Students: hidden-case count, contents, order, status, outputs, timing or memory; raw Judge0 payload; tokens; other Students' data.
- `scorePercent` = round(100 × passed ÷ total, 2), computed from exact counts and stored as the official 2-decimal value (OWN-2.9, OWN-12.11). Null when not completed.

## 6. Worker / evaluation sequence

1. **Accept (API, one transaction):** authenticate; ACTIVE STUDENT membership in an ACTIVE College with an in-period entitlement; Problem eligible for the Student (published, `is_public`, not `contest_reserved`, audience); version check (5.1); language; source size; rate limit (`rate_limit_counter`) and in-flight limit; reserve the idempotency key; next `attempt_number`; insert `code_submission`, `submission_run` (INITIAL, pinned Judge0 version/language ID, effective time limit, 256000 KB), `submission_queue` (PENDING, College) and a `SubmissionAccepted` outbox event. Commit, then return 202.
2. **Claim (submission worker):** round-robin across Colleges, FIFO within a College, Colleges with nothing pending skipped (OWN-3.4); `FOR UPDATE SKIP LOCKED`; 30 s renewable lease; **bounded execution concurrency** so a burst is never dispatched at once (OWN-12.15). Run → RUNNING.
3. **Load** the ordered test case snapshot of the pinned version; a missing/empty set is `CONFIGURATION_ERROR` (EVAL-D09).
4. **Dispatch** one Judge0 submission per case (or batch) with base64 text, `expected_output`, the pinned language ID, effective CPU/wall limits, 256000 KB and `max_file_size`; persist each token on its `judge_run`; set `dispatched_at`. Up to 3 pre-handoff retries with back-off; HTTP 503 (queue full) → back off. Never resubmit a case once its token is stored.
5. **Poll** tokens server-side (1/2/4/5 s jittered); record `processing_started_at` when a case is first seen processing; enforce the 120 s and 15-minute deadlines.
6. **Aggregate** only when every case is terminal: score as in 5.1; verdict ACCEPTED if all pass, otherwise TLE > CE > RE > WA (EVAL-D03; MLE unused). In one transaction persist the run result, `judge_run` rows, compile output (≤ 64 KiB protected copy), queue COMPLETED and a `SubmissionGraded` outbox event.
7. **Operational failure:** in one transaction set the run FAILED with its class, create the single RECOVERY run and queue row (unless this run is itself a recovery), mark the queue row, and write a `SubmissionFailed` outbox event.
8. **Lease expiry:** another worker reclaims the row and continues polling stored tokens.
9. **Outbox** (platform worker): `FOR UPDATE SKIP LOCKED` + lease; up to 8 attempts with exponential back-off and jitter, then DEAD_LETTER (ERR-D13); consumers de-duplicate through `outbox_consumer_receipt`. Payloads are ID-only.
10. The database is the result authority; polling responses never replace persisted state. Measure queue wait, Judge0 execution time and end-to-end latency separately (OWN-12.15).

## 7. Audit, outbox and rate limiting

- **Audit** uses the shared Module 15 `audit_log` (OWN-2.6): canonical fields per AUD-D01, required `outcome` SUCCESS/FAILURE/DENIED/ERROR (AUD-D21), `event_id` for idempotency, metadata from a per-event allowlist (AUD-D06), ≤ 8 KB and nesting depth ≤ 3, rejected not truncated (OWN-11.3). Append-only (trigger). Never passwords, tokens, source code or hidden test data.
- **Fail-closed in the demo** (OWN-3.1) — the audit row is written in the business transaction: invitation create/cancel/accept, membership status/placement/register-number changes, HOD unassign, Manager Section assign/end, College status, entitlement, seat-limit and allocation changes, rejudge, SUPER_ADMIN raw run view. Other events go through the outbox with durable retry.
- **Outbox** covers `SubmissionAccepted`, `SubmissionGraded`, `SubmissionFailed`, invitation emails and in-app notices (Module 13).
- **Rate limiting** is PostgreSQL-backed and atomic (one upsert per request); subjects are stored as SHA-256 hashes.

## 8. Demo screens

UI reference: the Figma prototype at https://dezolver.figma.site/ (OWN-5.1, OWN-12.14). Significant UI changes need Product Owner approval.

| Role | Screens |
|---|---|
| All | Login; Accept Invitation / Set Password; Profile & Settings; workspace switcher (multiple memberships) |
| SUPER_ADMIN | Dashboard (Colleges, entitlement status, seat usage); College list / create / edit / details / status actions; Department and Section management; Finance Team accounts (invite, list, invitations); Entitlement & seat limits (DEMO/TRIAL); Department seat allocation; Problem authoring; Submission detail with Rejudge |
| FINANCE_TEAM | Dashboard (own College: capacity, active, reserved, available; Department allocations; Student **counts** only); Staff accounts (invite HOD/Manager, list, cancel invitation); Department HOD assignment/unassignment; Department seat allocation; Entitlement (read-only) |
| HOD | Dashboard; Sections (create/edit/archive); Students (invite, list, register number, Section placement, suspend/reactivate/end); Manager Section assignment; Problems list/create/edit; Section audience; Test Case Editor (visible/hidden, ZIP import); Publish Confirmation; Department submissions summary; Department seat summary (read-only) |
| MANAGER | Dashboard (assigned Sections); My Sections (read-only structure); Section Students (read-only in the demo); Section submissions summary |
| STUDENT | Dashboard; Practice Problems; Problem Detail; Code Editor (starter template per language); Submission Result; Submission History |

Outside the demo slice: Courses, Labs, Assessments, Contests, Groups, Analytics, Certificates, Tickets, PAID billing/payments, audit log viewer, Manager Student management and Manager SECTION_ONLY authoring (AUTH-D12, PROB-D01), College onboarding requests.

## 9. Seed data

[002_demo_seed.sql](demo/002_demo_seed.sql) inserts synthetic fixtures: one College, one CSE Department, Section A; five active, email-verified users (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT); their memberships, with the Manager assigned to Section A and a Student register number; a DEMO plan and ACTIVE DEMO entitlement (seat limit 100, 90 days, fixture values); four language rows with multipliers and starter templates, **disabled until verified against `GET /languages`**; one published "Sum Two Integers" Problem with draft and published test cases (one visible, one hidden). Supply the Argon2id hash as `psql -v password_hash=…`; no plaintext password or hash is committed. Re-running is safe. The demo must still show organisation creation through the UI (OWN-2.4).

## 10. Items for the Product Owner or planner

| Item | Why |
|---|---|
| College creation path | OWN-2.4 has SUPER_ADMIN create Colleges; ORG-D11 says creation is onboarding-led with no direct-create bypass. The demo uses direct creation; confirm or route through onboarding. |
| Generic idempotency store | ERR-D05/D25 require keys on all side-effecting creates; the demo schema covers submissions only. |
| DEMO/TRIAL seat-limit reduction below current usage | OWN-7.2 forbids deactivating Students; whether such a reduction is allowed (blocking only new activations) is not stated. The demo rejects it with 409 to stay safe. |
| Audit list pagination | AUD-D12 (cursor, default 50) differs from OWN-7.14 (page, default 20). No audit viewer in the demo. |
| Audience snapshot | The demo freezes the SECTION_ONLY audience into each ProblemVersion (`problem_version_section`); Module 5 to confirm. |

## 11. Acceptance checklist

- [ ] SUPER_ADMIN creates a College, activates a DEMO entitlement and invites a Finance Team user through the UI.
- [ ] FINANCE_TEAM invites an HOD (assigned to a Department) and a Manager; cannot see Student details or manage Student memberships.
- [ ] HOD assigns a Section to the Manager; duplicate or out-of-Department assignment is rejected.
- [ ] HOD invites a Student; capacity counts active seats plus live reservations; cancelled/expired invitations release the reservation; acceptance verifies email, activates and consumes one seat.
- [ ] Invitation link is single-use and expires after 7 days.
- [ ] Department allocation cannot exceed College capacity or drop below usage.
- [ ] Seeded users authenticate; refresh rotates; revoked/expired/reused tokens rejected; admin-class idle expiry 30 minutes.
- [ ] Publishing without a visible case fails; published versions and their cases cannot be modified.
- [ ] Student cannot access another Student's submission or any hidden-case detail.
- [ ] HOD cannot publish outside the assigned Department.
- [ ] Stale `problemVersionId` returns 409 "Problem updated, please reload."
- [ ] Submit returns 202 only after submission, run and queue commit.
- [ ] Same key + same payload within 24 h replays with no new attempt; changed payload → 409; same key after 24 h → new submission.
- [ ] Queue serves Colleges round-robin with bounded concurrency; worker restart recovers leased/queued runs.
- [ ] Final verdict/score persist on SubmissionRun with 2 decimals; operational failure leaves them null and creates exactly one RECOVERY run.
- [ ] Rejudge requires a reason, is append-only, consumes no attempt and is rejected while a run is active.
- [ ] Effective time = MIN(base × multiplier, 15 s); memory 256000 KB; Judge0 IDs verified from the deployed `/languages` before languages are enabled.
- [ ] Privileged actions write `audit_log` rows with an outcome; oversized metadata is rejected.

**Implementation boundary:** This pack specifies the demo. It does not claim that an application, Judge0 server, migration or QA execution exists or has been run. The SQL was reviewed but not executed (see [demo/README.md](demo/README.md)).
