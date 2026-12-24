# DEZOLVER Demo Implementation Pack

**Demo path:** SUPER_ADMIN records a College onboarding, reviews and approves it, then explicitly creates the College (OWN-13.6) → activates a DEMO entitlement → invites the Finance Team → Finance invites HOD and Manager and assigns the HOD → HOD creates Sections, assigns Manager Sections and invites Students → Student accepts the invitation → HOD publishes a Problem → Student submits code → Judge0 → Evaluation → Result. **Then the main features (OWN-16.6):** Groups, Labs, Assessments, Contests, Certificates and Student Analytics, built on the same pipeline (§8a). Dummy data and internal testers only (OWN-16.9).
**Database:** PostgreSQL 17 ([001_demo_schema.sql](demo/001_demo_schema.sql), [002_demo_seed.sql](demo/002_demo_seed.sql), [demo/README.md](demo/README.md)). This is a runnable demo slice, not the complete production schema. It does **not yet** contain the tables for the OWN-16.6 main features (§8a).
**Authority:** [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-x.y, including the Session 12 resolutions OWN-12.x the Section 12 decisions of 23 November 2026, OWN-13.x / OWN-14.x, and the Section 13 decisions of the same day, OWN-15.x) > [Baseline 2026-11-11](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) > module `ADOPTED-DECISIONS.md`. This pack ranks below those (OWN-1.12).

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
| Workers | Submission worker (Judge0 orchestration and cleanup); platform worker (outbox dispatch, notifications, Problem bulk import) | OWN-1.7, OWN-13.8, OWN-14.1 |
| Hosting | AWS ap-south-1 (Mumbai) | OWN-1.6 |
| Email | Amazon SES ap-south-1, sender `no-reply@dezprox.com`; no production email before SPF/DKIM/DMARC verification | OWN-10.8, OWN-12.3, OWN-12.3a |
| Judge0 | Section 4 | OWN-1.5, OWN-2.8, OWN-12.2 |
| Load-test target | 500 active users and 150 simultaneous submission requests; infrastructure sizes provisional until load-tested (API 2 tasks × 1 vCPU / 2 GiB; RDS `db.t4g.medium` or larger; Judge0 one compute-optimised host ≥ 8 vCPU; see STARTER-INFRASTRUCTURE) | OWN-14.2 |

## 2. Demo contracts

**Identity and organisation**
- User is global; Membership holds role and organisation scope (ORG-D32). No academic batch anywhere (OWN-7.5).
- Membership scope: SUPER_ADMIN platform; FINANCE_TEAM College; HOD College + Department (one HOD per Department, ORG-D30); MANAGER College + Department with HOD-assigned Sections in `manager_section` (OWN-7.11); STUDENT College required, Section optional, Section implies its Department (OWN-7.7).
- Register number: optional, on the membership, unique per College when present, editable only by authorised staff, audited (OWN-7.6).
- Membership status PENDING / ACTIVE / SUSPENDED / ENDED, independent of User status (OWN-7.4).
- **FINANCE_TEAM has no Student membership management and no Student detail**; it sees College-level seat allocation and utilisation counts only (OWN-12.5). Student provisioning, status changes and Section placement belong to the HOD (Department), Manager (assigned Sections, no reactivation) and SUPER_ADMIN.
- **College creation follows the adopted Module 2 workflow** (OWN-13.6, ORG-D01–D07/D11): SUPER_ADMIN records a `college_onboarding` (on behalf of the College contact), reviews it (SUBMITTED → UNDER_REVIEW → NEEDS_INFORMATION / APPROVED / REJECTED), and after APPROVED explicitly selects **Create College**, which creates the ACTIVE College and links it to the onboarding in one transaction. Approval never creates the College; a repeated conversion returns the linked College. One streamlined administrative screen may drive all steps, but creation never bypasses approval (database-enforced). OWN-2.4 College management works through this workflow.
- **User safeguards** (OWN-13.4, OWN-13.5): only SUPER_ADMIN reactivates a DEACTIVATED User (→ ACTIVE); restoring an ARCHIVED User returns it to DEACTIVATED and reactivation is a separate, explicit step (restore never reactivates SUSPENDED/ENDED memberships, OWN-7.10). Nobody can suspend, deactivate, archive or demote themselves (User or own membership); the last active SUPER_ADMIN cannot be deactivated. Backend-enforced, under a row lock. **Reactivating a DEACTIVATED Student** consumes a seat again and runs the invitation capacity check; while no seat is available it is rejected with **409 `SEAT_CAPACITY_EXCEEDED`** and succeeds once a seat is free (OWN-15.3).

**Invitation activation** (OWN-2.1, OWN-12.4, AUTH-D26–D30)
- The creator submits email, name, role and scope. The system creates (or reuses, OWN-7.9) the global User as INVITED, a PENDING membership and an `invitation` with a single-use token (stored as SHA-256 hash only, never logged), valid 7 days.
- Accepting the link sets the password, marks the email verified (the invitation went to that exact normalised address), activates User and membership in one transaction. A later email change uses the separate 24-hour link (OWN-7.13).
- Creator matrix in the demo: SUPER_ADMIN → FINANCE_TEAM (and any role); FINANCE_TEAM → HOD, MANAGER in its College (OWN-2.4); HOD → STUDENT in its Department.

**Entitlements and seats** (OWN-2.2, OWN-7.1, OWN-7.2, Module 3)
- SUPER_ADMIN activates a free **DEMO** entitlement (seat limit + duration), later a time-limited **TRIAL**; **PAID** follows plan → invoice → payment (outside the demo). `subscription.entitlement_type`; College data is preserved on conversion. Unknown/expired entitlement denies paid features (ERR-D27).
- **DEMO/TRIAL rules** (OWN-13.2, OWN-13.3, OWN-15.1, OWN-15.2): DEMO and TRIAL include all v1 features. **Expiry applies to the Subscription, not the College.** When `subscription.ends_at` passes without conversion, the Subscription is **read-only for 30 days** (`subscription.read_only_until` = `ends_at` + 30 days, database-checked): users can log in and view; no new submissions or content. Then a scheduled platform-worker job sets the Subscription **SUSPENDED** (`suspended_at`); all data is preserved. **Extending = SUPER_ADMIN moves the Subscription end date** (reason required, audited fail-closed); the read-only window moves with it and a SUSPENDED DEMO/TRIAL whose new end date is in the future returns to ACTIVE. **College status is never changed** (ORG-D18, FSM-D03, SUB-D15). Lowering a DEMO/TRIAL seat limit below current usage (active seats + live reservations, OWN-15.2) is **rejected with HTTP 409**.
- Seats: a Student seat is consumed when the membership becomes ACTIVE. Capacity is checked **at invitation time**: ACTIVE + SUSPENDED Student memberships + live Student invitation reservations + 1 ≤ College seat limit, and ≤ the Department allocation when one exists. Expired, cancelled or revoked invitations release the reservation. Suspension keeps the seat; ENDED releases it once. The check runs under a lock on the College's active subscription row (and the allocation row), so it is concurrency-safe.
- Department allocation is an optional cap (`department_seat_allocation`), set by FINANCE_TEAM or SUPER_ADMIN: sum ≤ College seat limit; never below current usage = the Department's active seats + live reservations (OWN-15.2); changes never deactivate Students.

**Sessions** (OWN-7.8, AUTH-D08)
- Access token 15 minutes, in app memory. Opaque rotating refresh token, hash-only, in a Secure, HttpOnly, SameSite=Lax cookie; refresh session 7 days. Admin-class roles (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER) expire after 30 minutes idle; remember-me (7 days) for STUDENT only. CSRF/Origin validation on cookie endpoints. Logout and membership changes revoke affected sessions.

**MFA** (OWN-13.20, amends AUTH-D07)
- Authenticator-app **TOTP MFA is mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live**, with secure single-use **recovery codes** and **backend enforcement**: while `app_user.mfa_enforced` is true, login returns an MFA challenge and no session or refresh cookie is issued until a valid TOTP code or unused recovery code is presented; the client cannot skip the step. TOTP secrets are encrypted at rest (`mfa_totp_secret_ref`), shown only once at enrolment and never logged or audited; recovery codes are stored as hashes only (`mfa_recovery_code`), **10 per set**, shown once (OWN-15.4). "Go-live" means before any real College or real Student data.
- **MFA recovery** (OWN-15.4): another active, MFA-verified SUPER_ADMIN (never the user themselves) can reset a user's authenticator access with a reason: the TOTP enrolment is cleared, unused recovery codes and sessions are revoked, `app_user.mfa_reset_at` / `mfa_reset_by_user_id` are set, and the user re-enrols at the next sign-in. Recovery-code use, the reset, re-enrolment and device replacement are audited fail-closed without secrets.
- **The demo with dummy data may run without MFA.** The seeded SUPER_ADMIN and FINANCE_TEAM fixtures have `mfa_enforced = false`; enforcement must be switched on, and tested, before any real College or real Student data is loaded.
- **No impersonation** (login-as-another-user) in v1 (OWN-13.20 narrows AUTH-D14). No impersonation endpoint, screen or session type exists.

**Problems** (Module 5, OWN-2.5, OWN-3.6, OWN-8.5, OWN-8.7, OWN-12.6, OWN-12.7, OWN-12.9, OWN-13.9, OWN-14.1, OWN-15.6–15.8)
- Every Problem belongs to a College and Department. Audience: DEPT_WIDE, or SECTION_ONLY with one or more Sections of the owning College (`problem_section`). No GLOBAL, no Group targeting.
- **Manager manual authoring is in the demo** (OWN-15.8, exactly per PROB-D01): a MANAGER creates and updates only SECTION_ONLY Problems, their draft test cases and their draft audience, within its assigned Section(s); no DEPT_WIDE or broader Problems. **Since OWN-16.40 the Manager also publishes, archives and restores these Problems and may change a published audience within its assigned Sections** (an audience-only change creates a new ProblemVersion, OWN-13.9).
- Draft test cases live on the Problem (`problem_test_case`). Publishing copies the complete ordered set, the audience Sections and the metadata into an immutable `problem_version` / `test_case` / `problem_version_section`; published rows cannot be updated or deleted (trigger-enforced).
- Publish gate (database-enforced at commit): ≥ 1 visible case; ≤ 50 cases, contiguous order; ≤ 10 MiB combined; audience matches scope. API also validates: statement ≤ 64 KiB; ≤ 10 tags of ≤ 32 characters; input and expected output ≤ 1 MiB per case; at least one enabled allowed language.
- Base time limit 100–5,000 ms; memory 256000 KB (Section 4).
- `problem.contest_reserved`: a contest Problem is reachable only through its authorised Contest until the Contest completes and the HOD releases it; Practice, Course and Lab APIs never expose it (OWN-12.7). Contests themselves are outside the demo; the flag is the backend hook.
- **Audience changes** (OWN-13.9): each published ProblemVersion freezes its Section audience. An audience-only change on a published Problem automatically creates a **new ProblemVersion** with the content and test cases of the latest published version unchanged and the new audience; pending draft content edits are not published by it. Pinned activities keep their version (OWN-8.9); a Practice client holding the previous version receives the normal 409 reload response (OWN-8.4).
- **Bulk Problem import** (OWN-14.1, OWN-15.7): one ZIP of **at most 100 MiB** with a `problems.csv` or `problems.xlsx` manifest (title, statement, difficulty, tags, limits, allowed languages, audience, and a **visible-cases column** listing at least one visible case number) and one folder per Problem of numbered pairs `01.in`/`01.out`, `02.in`/`02.out`… (number = order), with an optional `statement.md` for a long statement; **at most 100 Problems**. The complete archive and its structure are validated before anything is created; the exact format goes into the OpenAPI contract. Every row and file is fully validated before anything is created (fields, OWN-8.5 and OWN-12.9 limits, enabled languages OWN-2.3, audience and Section relationships, ≥ 1 visible case OWN-8.7). Creation is **atomic** (an invalid import creates nothing) and **DRAFT only** (nothing is published, archived or restored). It runs as a **background job on the platform worker** (`problem_import_job`) with job status and a downloadable row-by-row error report. Duplicate protection (OWN-15.6): mandatory `Idempotency-Key`, valid 24 hours (ERR-D25), plus file-content SHA-256; the same file for the same College + Department after a **successful** import → **409 `DUPLICATE_IMPORT`** referencing the existing job; after a failed (REJECTED or FAILED) job it may be uploaded again. **One College + Department target per job.** Job status and error report: the uploader, the HOD of that College + Department, and SUPER_ADMIN (OWN-15.6). **Permissions:** SUPER_ADMIN across Colleges and Departments (platform authorisation); HOD within its assigned College and Department; MANAGER only `SECTION_ONLY` Problems for its explicitly assigned Section(s), no Department-wide or College-wide Problems; the import never publishes, and the Manager may publish, archive and restore its own Section-only Problems afterwards (OWN-16.40); FINANCE_TEAM and STUDENT no access. **The backend derives identity, College, Department and Section scope from the authenticated membership and never trusts scope or creator values in the ZIP or spreadsheet.**

## 3. API contract

All routes are under `/api/v1`, except the health pages `/health/live` and `/health/ready` at the root (OWN-18.10). IDs are UUIDs. The server resolves the active membership and scope; client-supplied role, College or scope never grants access. Errors use the ERR-D01 envelope; out-of-scope resources return 404 and in-scope forbidden actions 403 (ORG-D36). Side-effecting creates take an `Idempotency-Key` (ERR-D05).

**Idempotency and concurrency** (OWN-13.10):
- Idempotency is **mandatory** for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations. The demo schema stores 24-hour keys for submissions (`submission_idempotency`, OWN-3.7) and bulk imports (`problem_import_idempotency`, OWN-15.6); the build keeps bulk import keys in the general record instead (OWN-18.11); payments and refunds are outside the demo; a generic store for the other creates is a schema item for the OpenAPI planner (Section 10).
- **Optimistic concurrency** for ordinary updates: every PATCH/PUT and status change of a mutable admin record (College, onboarding, Department, Section, User, membership, subscription, seat allocation, language, draft Problem) carries the `version` the client read; a stale version returns **HTTP 409** and writes nothing.

**Error codes** (OWN-14.3): the complete catalogue (code, HTTP status, safe message, endpoints) is produced with the OpenAPI contract in Step 2 for Product Owner approval. Codes named in this pack (`SEAT_CAPACITY_EXCEEDED`, `PROBLEM_VERSION_CHANGED`, …) are provisional until then.

**Pagination** on every list (OWN-7.14): `page` (default 1), `pageSize` ∈ {20, 50, 100} (default 20, maximum 100, backend-enforced), newest first unless stated, filters/search/sort echoed back; response `meta: { totalRecords, page, pageSize, totalPages }`. Approved exceptions: audit log lists use cursor pagination, default 50, maximum 100 (OWN-13.7, AUD-D12); the notification inbox uses "load more" cursor pagination, 20 per page, maximum 100, with API and UI consistent (OWN-15.9, NOTIF-D08). Neither the audit viewer nor the notification inbox is in the demo.

**Rate limits** (OWN-11.6, SUBMIT-D22): authenticated user 300/min; unauthenticated IP 60/min; submissions 10 accepted/min and 2 in flight per Student; stricter Module 1/18 limits for login and invitation acceptance. HTTP 429 with `Retry-After`.

### 3.1 Authentication

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| POST | /auth/login | all | email/password; ACTIVE user with verified email; returns access token and safe identity; sets refresh cookie. When `mfa_enforced`: returns only a short-lived MFA challenge, no tokens or cookie (OWN-13.20) |
| POST | /auth/mfa/verify | MFA challenge holder, rate-limited | `{ challengeId, totpCode \| recoveryCode }`; on success issues tokens and cookie; a recovery code is consumed once; generic error on failure; audited |
| POST | /auth/mfa/totp/enrol | authenticated (SUPER_ADMIN, FINANCE_TEAM; required at first login once enforced and after an MFA reset) | starts enrolment; returns the provisioning URI once; `.../confirm` with a valid code activates TOTP and returns the 10 recovery codes once (OWN-15.4); for an enrolled, MFA-verified user this is **device replacement** (the old secret stops working after confirm); audited fail-closed |
| POST | /auth/mfa/recovery-codes | authenticated, MFA-verified | regenerates the 10-code recovery set (old unused codes revoked); codes shown once; audited fail-closed |
| POST | /users/:userId/mfa/reset | SUPER_ADMIN, active and MFA-verified, not the target | `{ reason, version }` (OWN-15.4): clears the TOTP enrolment, revokes unused recovery codes and all sessions, records `mfa_reset_at`/`mfa_reset_by_user_id`; the user re-enrols at next sign-in; self-reset → 403; audited fail-closed |
| POST | /auth/refresh | cookie | rotate refresh token; reuse of a rotated token revokes the family |
| POST | /auth/logout | authenticated | revoke current refresh session; clear cookie; idempotent |
| GET | /auth/me | authenticated | safe identity, active membership and the user's other memberships |
| POST | /auth/active-membership | authenticated | `{ membershipId }` switch workspace to another ACTIVE membership; new tokens |
| POST | /auth/invitations/accept | public, rate-limited | `{ token, password }`; validates hash, PENDING, not expired; sets password; email verified (OWN-12.4); User + membership ACTIVE; Student seat consumed; invitation ACCEPTED; audited fail-closed. Invalid, expired or used token → one generic error that does not say which check failed (ERR-D03) |

### 3.2 Organisation (SUPER_ADMIN unless stated)

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /dashboard | all | server-calculated role-scoped counts; Finance gets Student counts only |
| GET | /organization/college-onboardings | SUPER_ADMIN | paginated; status filter; likely-duplicate flag (ORG-D02) |
| POST | /organization/college-onboardings | SUPER_ADMIN | `{ collegeName, contactPerson, contactEmail, phone?, address?, studentCount?, departmentDetails? }` (ORG-D01/D02); status SUBMITTED; no payment fields (ORG-D05); audited |
| GET / PATCH | /organization/college-onboardings/:onboardingId | SUPER_ADMIN | details; edit while not converted, with `version` |
| POST | /organization/college-onboardings/:onboardingId/review | SUPER_ADMIN | `{ status: UNDER_REVIEW \| NEEDS_INFORMATION \| APPROVED \| REJECTED, note, version }`; stores the latest reviewer and time (ORG-D03/D04); approval does not create the College; audited fail-closed |
| POST | /organization/college-onboardings/:onboardingId/college | SUPER_ADMIN | **Create College** from an APPROVED onboarding only (409 otherwise): name, optional domain (normalised, unique), timezone; College ACTIVE; links `college_id` in the same transaction; a repeat returns the linked College (ORG-D07); audited fail-closed. There is no direct College create (OWN-13.6) |
| GET | /organization/colleges | SUPER_ADMIN | paginated; search name/domain; status filter |
| GET | /organization/colleges/:collegeId | SUPER_ADMIN; FINANCE_TEAM own; HOD limited identity | safe College projection |
| PATCH | /organization/colleges/:collegeId | SUPER_ADMIN | name, domain; optimistic concurrency (409 on stale) |
| POST | /organization/colleges/:collegeId/status | SUPER_ADMIN | `{ status, reason, version }` SUSPEND/DEACTIVATE/ARCHIVE/restore; revokes College sessions (ORG-D17); audited fail-closed |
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
| POST | /users/:userId/status | SUPER_ADMIN | `{ status, reason, version }`; DEACTIVATED → ACTIVE only by SUPER_ADMIN (OWN-13.4); ARCHIVED → restore returns DEACTIVATED (OWN-13.4, OWN-7.10); 409 for self-suspend/deactivate/archive and for deactivating the last active SUPER_ADMIN (OWN-13.5); reactivating a DEACTIVATED Student with no free seat → 409 `SEAT_CAPACITY_EXCEEDED`, nothing changed (OWN-15.3); sessions revoked; audited fail-closed |
| GET | /organization/colleges/:collegeId/members | SUPER_ADMIN; FINANCE_TEAM (staff memberships only); HOD (Department); MANAGER (assigned Sections, read-only) | paginated; role/department/section/status filters |
| GET | /memberships/:membershipId | same scope as above | safe projection |
| PATCH | /memberships/:membershipId | HOD (Students in Department); SUPER_ADMIN | `{ registerNumber }` (OWN-7.6); audited |
| POST | /memberships/:membershipId/status | HOD (Students in Department: suspend/reactivate/end); SUPER_ADMIN (all) | `{ status, reason, version }`; transitions per OWN-7.4/7.10; never on the actor's own membership (OWN-13.5); ENDED is terminal; seat consumed/released exactly once; sessions revoked; audited fail-closed |
| PUT | /memberships/:membershipId/placement | HOD (Sections within its Department); SUPER_ADMIN (any) | `{ departmentId, sectionId, reason }` Student Section assignment/transfer (OWN-7.7/7.10); history via audit; sessions revoked |
| GET | /memberships/:managerMembershipId/sections | HOD; SUPER_ADMIN; the Manager | active and ended assignments |
| POST | /memberships/:managerMembershipId/sections | HOD of the Manager's Department; SUPER_ADMIN | `{ sectionId }`; Section must be in that Department (404 otherwise); 409 duplicate; in-app notice; audited fail-closed (OWN-7.11) |
| POST | /memberships/:managerMembershipId/sections/:sectionId/end | HOD; SUPER_ADMIN | ends the assignment (history kept); sessions refreshed; audited |

### 3.4 Entitlements and seats

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /organization/colleges/:collegeId/entitlement | SUPER_ADMIN; FINANCE_TEAM own | type, Subscription status, period, `readOnlyUntil`, derived access state (FULL / READ_ONLY / SUSPENDED), seat limit |
| POST | /organization/colleges/:collegeId/entitlements | SUPER_ADMIN | `{ type: DEMO \| TRIAL, seatLimit, startsAt, endsAt, reason }` (OWN-2.2); `readOnlyUntil` = `endsAt` + 30 days, set by the server (OWN-13.2, OWN-15.1); audited fail-closed |
| PATCH | /subscriptions/:subscriptionId | SUPER_ADMIN | `{ seatLimit?, endsAt?, reason, version }`; **extension = moving `endsAt`** (reason required); the server recomputes `readOnlyUntil` = `endsAt` + 30 days and returns a SUSPENDED DEMO/TRIAL with a future `endsAt` to ACTIVE; College status untouched (OWN-15.1); a DEMO/TRIAL `seatLimit` below current usage (active + live reservations) → 409 (OWN-13.3, OWN-15.2); never deactivates Students or revokes valid invitations (OWN-7.2); stale version → 409; audited fail-closed |
| GET | /organization/colleges/:collegeId/seats | SUPER_ADMIN; FINANCE_TEAM own | capacity, active, reserved, available; per Department allocated/used |
| PUT | /organization/departments/:departmentId/seat-allocation | FINANCE_TEAM own College; SUPER_ADMIN | `{ allocatedSeats \| null, version }`; 409 if sum > College limit, below the Department's active seats + live reservations (OWN-7.1, OWN-15.2), or stale; audited fail-closed |
| GET | /organization/departments/:departmentId/seats | HOD own (read-only) | allocation and usage |

### 3.5 Problems and languages

| Method | Endpoint | Actor | Contract |
|---|---|---|---|
| GET | /languages | authenticated | enabled languages: key, runtime label, starter template (OWN-8.8); never Judge0 IDs |
| GET | /problems | HOD/SUPER_ADMIN; MANAGER (assigned Sections); STUDENT | staff: scoped drafts/published (MANAGER: SECTION_ONLY Problems of its assigned Sections); Student: published, `is_public`, not `contest_reserved`, audience-eligible; visible samples only; paginated (PROB-D20) |
| POST | /problems | HOD/SUPER_ADMIN; MANAGER (OWN-15.8) | create DRAFT; validate audience, languages, limits; MANAGER: SECTION_ONLY with Sections among its assigned Sections only (PROB-D01) |
| PATCH | /problems/:problemId | HOD/SUPER_ADMIN; MANAGER (own-scope SECTION_ONLY, OWN-15.8) | edit draft fields with `version` (409 stale, OWN-13.10); published content changes only by republishing |
| PUT | /problems/:problemId/sections | HOD/SUPER_ADMIN; MANAGER (SECTION_ONLY within assigned Sections, draft or published, OWN-16.40) | `{ scope, sectionIds, version }` audience; Sections of the owning College (OWN-3.6). Draft-only Problem: updates the draft audience. Published Problem: an audience-only change **automatically creates a new ProblemVersion** with unchanged content (OWN-13.9); audited |
| PUT | /problems/:problemId/test-cases | HOD/SUPER_ADMIN; MANAGER (own-scope SECTION_ONLY) | atomic draft create/update/reorder/delete on `problem_test_case`; OWN-8.5 limits |
| POST | /problems/:problemId/test-cases/import | HOD/SUPER_ADMIN; MANAGER (own-scope SECTION_ONLY) | ZIP of paired `.in`/`.out` files, fully validated before acceptance (pairs, names, extensions, sizes, totals); replaces the draft set atomically (OWN-8.5) |
| POST | /problems/:problemId/publish | HOD/SUPER_ADMIN; MANAGER for own SECTION_ONLY Problems (OWN-16.40) | validate and freeze the next immutable ProblemVersion with copies of test cases and audience; effective limit check per allowed language (Section 4) |
| GET | /problems/:problemId | HOD/SUPER_ADMIN; MANAGER (own scope); STUDENT | staff: authoring view incl. draft cases; Student: statement, limits, languages, visible cases and `problemVersionId` of the latest published version |
| GET | /problems/:problemId/versions | HOD/SUPER_ADMIN; MANAGER (own scope, read-only) | version history, paginated |
| POST | /problems/imports | SUPER_ADMIN; HOD; MANAGER (SECTION_ONLY, assigned Sections only) | multipart ZIP ≤ 100 MiB (larger → rejected, no job; OWN-15.7) + mandatory `Idempotency-Key` valid 24 h (OWN-14.1, OWN-15.6). One College + Department target: SUPER_ADMIN names `collegeId` and `departmentId`; HOD and MANAGER scope comes from the active membership. Stores the file privately, records its SHA-256 and queues a `problem_import_job`; **HTTP 202** `{ jobId, status: "QUEUED" }`. Same key + same file within 24 h → the original job; same key + different file → 409; the same file already imported successfully for that College + Department → **409 `DUPLICATE_IMPORT`** with the existing `jobId` (also while one is queued or running); after a REJECTED/FAILED job the file is accepted again. FINANCE_TEAM / STUDENT denied |
| GET | /problems/imports | uploader; HOD; SUPER_ADMIN | own jobs; HOD: all jobs of its College + Department; SUPER_ADMIN: all; paginated, newest first (OWN-15.6) |
| GET | /problems/imports/:jobId | uploader; HOD of the job's College + Department; SUPER_ADMIN (others 404, OWN-15.6) | status QUEUED / PROCESSING / COMPLETED / REJECTED / FAILED, Problem count, created count, error count, timestamps; created DRAFT Problem IDs when COMPLETED |
| GET | /problems/imports/:jobId/error-report | uploader; HOD of the job's College + Department; SUPER_ADMIN (others 404, OWN-15.6) | downloadable row-by-row report (row, file, field, safe message) via a short-lived private URL; available when REJECTED |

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

- **Timing** (OWN-16.10, 28 Nov 2026): self-hosted Judge0 CE on AWS EC2 is in place before milestone D7; the load test and demo acceptance run on it.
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
- **Server settings** (S8): network disabled, authentication on, private network only, `ENABLE_WAIT_RESULT=false`, `ENABLE_SUBMISSION_DELETE=true` (OWN-13.8); see [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](../BUILD-READINESS/03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) Section 8 and the infrastructure documents.
- **Cleanup** (OWN-13.8): Judge0 temporary execution data is deleted with an authorised delete call **only after the run's result (or operational failure) is safely persisted** in DEZOLVER (`judge_run.judge0_deleted_at`). A fallback cleanup job in the submission worker removes data left by failed or interrupted executions (terminal runs whose tokens were not deleted); tokens of QUEUED/RUNNING runs are never deleted. Cleanup failures never change a verdict, score or attempt.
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
- `scorePercent` = 100 × passed ÷ total **rounded half up** to 2 decimals (OWN-13.13), computed from exact counts in decimal (never floating-point) arithmetic and stored as the official 2-decimal value (OWN-2.9, OWN-12.11). Null when not completed.

## 6. Worker / evaluation sequence

1. **Accept (API, one transaction):** authenticate; ACTIVE STUDENT membership in an ACTIVE College with an in-period entitlement; Problem eligible for the Student (published, `is_public`, not `contest_reserved`, audience); version check (5.1); language; source size; rate limit (`rate_limit_counter`) and in-flight limit; reserve the idempotency key; next `attempt_number`; insert `code_submission`, `submission_run` (INITIAL, pinned Judge0 version/language ID, effective time limit, 256000 KB), `submission_queue` (PENDING, College) and a `SubmissionAccepted` outbox event. Commit, then return 202.
2. **Claim (submission worker):** round-robin across Colleges, FIFO within a College, Colleges with nothing pending skipped (OWN-3.4); `FOR UPDATE SKIP LOCKED`; 30 s renewable lease; **bounded execution concurrency** so a burst is never dispatched at once (OWN-12.15). Run → RUNNING.
3. **Load** the ordered test case snapshot of the pinned version; a missing/empty set is `CONFIGURATION_ERROR` (EVAL-D09).
4. **Dispatch** one Judge0 submission per case (or batch) with base64 text, `expected_output`, the pinned language ID, effective CPU/wall limits, 256000 KB and `max_file_size`; persist each token on its `judge_run`; set `dispatched_at`. Up to 3 pre-handoff retries with back-off; HTTP 503 (queue full) → back off. Never resubmit a case once its token is stored.
5. **Poll** tokens server-side (1/2/4/5 s jittered); record `processing_started_at` when a case is first seen processing; enforce the 120 s and 15-minute deadlines.
6. **Aggregate** only when every case is terminal: score as in 5.1; verdict ACCEPTED if all pass, otherwise TLE > CE > RE > WA (EVAL-D03; MLE unused). In one transaction persist the run result, `judge_run` rows, compile output (≤ 64 KiB protected copy), queue COMPLETED and a `SubmissionGraded` outbox event.
7. **Operational failure:** in one transaction set the run FAILED with its class, create the single RECOVERY run and queue row (unless this run is itself a recovery), mark the queue row, and write a `SubmissionFailed` outbox event.
8. **Lease expiry:** another worker reclaims the row and continues polling stored tokens.
8a. **Judge0 cleanup** (OWN-13.8): after the step 6 or 7 transaction commits, delete each Judge0 submission of the run with the authorised call and set `judge0_deleted_at`; never before the commit. The fallback job retries failed deletes and removes tokens of interrupted runs once the run is terminal.
9. **Outbox** (platform worker): `FOR UPDATE SKIP LOCKED` + lease; up to 8 attempts with exponential back-off and jitter, then DEAD_LETTER (ERR-D13); consumers de-duplicate through `outbox_consumer_receipt`. Payloads are ID-only.
10. The database is the result authority; polling responses never replace persisted state. Measure queue wait, Judge0 execution time and end-to-end latency separately (OWN-12.15).
11. **Bulk import** (platform worker, OWN-14.1): claim a QUEUED `problem_import_job` with `FOR UPDATE SKIP LOCKED` and a renewable lease; re-check the actor membership and scope; validate the complete archive and its structure (manifest ↔ folders, numbered `NN.in`/`NN.out` pairs, visible-cases column, optional `statement.md`, OWN-15.7), then the manifest and every file (≤ 100 Problems). Any error → REJECTED with the error report, nothing created. Otherwise one transaction inserts every Problem as DRAFT (creator = job actor, College/Department from the job, Sections validated against scope; MANAGER: SECTION_ONLY in assigned Sections only), their `problem_section` and `problem_test_case` rows, and sets COMPLETED with counts. An operational error → FAILED, nothing created. Lease expiry lets another worker restart the job from the stored file.

## 7. Audit, outbox and rate limiting

- **Audit** uses the shared Module 15 `audit_log` (OWN-2.6): canonical fields per AUD-D01, required `outcome` SUCCESS/FAILURE/DENIED/ERROR (AUD-D21), `event_id` for idempotency, metadata from a per-event allowlist (AUD-D06), ≤ 8 KB and nesting depth ≤ 3, rejected not truncated (OWN-11.3). Append-only (trigger). The IP address is encrypted by the application with AES-256-GCM, also in a queued event (OWN-18.9). Never passwords, tokens, source code or hidden test data.
- **Fail-closed in the demo** (OWN-3.1) — the audit row is written in the business transaction: College onboarding review and Create College (OWN-13.6, ORG-D04), User status changes (OWN-13.4, OWN-15.3), MFA enrolment, recovery-code regeneration and use, MFA reset by another SUPER_ADMIN and device replacement (OWN-13.20, OWN-15.4), invitation create/cancel/accept, membership status/placement/register-number changes, HOD unassign, Manager Section assign/end, College status, entitlement, Subscription end-date extension (OWN-15.1), seat-limit and allocation changes, rejudge, SUPER_ADMIN raw run view. Other events go through the outbox with durable retry.
- **Outbox** covers `SubmissionAccepted`, `SubmissionGraded`, `SubmissionFailed`, invitation emails and in-app notices (Module 13). Bulk import job outcomes are audited through the outbox path as ordinary events unless the audit event manifest (OWN-11.3) classifies them as fail-closed.
- **Rate limiting** is PostgreSQL-backed and atomic (one upsert per request); subjects are stored as HMAC-SHA-256 with a secret held only on the server (OWN-18.8).

## 8. Demo screens

UI reference: the Figma prototype at https://dezolver.figma.site/ (OWN-5.1, OWN-12.14). Significant UI changes need Product Owner approval.

| Role | Screens |
|---|---|
| All | Login (with MFA challenge where enforced); Accept Invitation / Set Password; Profile & Settings (SUPER_ADMIN/FINANCE_TEAM: MFA enrolment and recovery codes, OWN-13.20); workspace switcher (multiple memberships) |
| SUPER_ADMIN | Dashboard (Colleges, entitlement status, seat usage); **College onboarding** — one streamlined screen: record → review → approve → Create College, no direct create (OWN-13.6); College list / edit / details / status actions; User status actions (OWN-13.4/13.5/15.3); MFA reset of another user (OWN-15.4); Problem bulk import; Department and Section management; Finance Team accounts (invite, list, invitations); Entitlement & seat limits (DEMO/TRIAL; extension by moving the Subscription end date, OWN-15.1); Department seat allocation; Problem authoring; Submission detail with Rejudge |
| FINANCE_TEAM | Dashboard (own College: capacity, active, reserved, available; Department allocations; Student **counts** only); Staff accounts (invite HOD/Manager, list, cancel invitation); Department HOD assignment/unassignment; Department seat allocation; Entitlement (read-only) |
| HOD | Dashboard; Sections (create/edit/archive); Students (invite, list, register number, Section placement, suspend/reactivate/end); Manager Section assignment; Problems list/create/edit; Section audience; Test Case Editor (visible/hidden, ZIP import); Problem bulk import (upload; job status and error reports for its own and its Department's imports, OWN-14.1/15.6); Publish Confirmation; Department submissions summary; Department seat summary (read-only) |
| MANAGER | Dashboard (assigned Sections); My Sections (read-only structure); Section Students: add and remove Students and view profiles, no profile editing (OWN-16.13; add = invite one Student at a time, remove = from the Section only, OWN-16.21); Section submissions summary; **Problems list/create/edit/publish of SECTION_ONLY Problems, Section audience and Test Case Editor for assigned Sections (OWN-15.8, OWN-16.40)**; Problem bulk import of SECTION_ONLY Problems for assigned Sections, with own job status and error reports (OWN-14.1, OWN-15.6) |
| STUDENT | Dashboard; Practice Problems; Problem Detail; Code Editor (starter template per language); Submission Result; Submission History |

In the demo since OWN-16.6 (24 Nov 2026): Labs, Assessments, Groups, Contests, Certificates and Student Analytics; their screens are listed in §8a. Outside the demo: Courses and Enrollment (OWN-16.24), Notifications and the notification inbox (v1, OWN-16.16; only account emails go out in the demo: invitation, password reset, email change, OWN-16.23), Support Tickets (right after the demo, OWN-16.8), PAID billing/payments, audit log viewer (when built: cursor pagination, default 50, maximum 100, OWN-13.7), Manager Student profile editing (OWN-16.13). Not in v1 at all: impersonation (OWN-13.20).

## 8a. Main features in the demo (OWN-16.6)

Decided 24 November 2026 (OWN-16.6; Courses excluded by OWN-16.24): the demo includes these modules in full, exactly as their adopted specifications define them. This section only lists what the build needs; the functional detail stays in each module.

| Module | Specification (authority) | Key demo contracts | Schema source (not yet in the demo SQL) | Screens |
|---|---|---|---|---|
| M10 Groups | [Module 10](../FUNCTIONAL-SPECIFICATION/10.%20Groups/README.md) | Optional Section; Manager-created Groups only within the Manager's Sections; invite code (20 characters, hash only, 30-day expiry, revocable, max 10 joins/hour); direct and bulk-from-Section add | Blueprint §10: Group, GroupManager, GroupMember, invite code | Staff: Groups list/create/edit, members, invite code, Group Managers. Student: join by code, my Groups |
| M8 Labs | [Module 8](../FUNCTIONAL-SPECIFICATION/8.%20Labs%20%26%20Lab%20Scoring/README.md) | LabStatus DRAFT/PUBLISHED/CLOSED/ARCHIVED; immutable published revisions pinning the ProblemVersion; unlimited attempts by default (optional max ≤ 10), best finalised score; max score ≤ 1,000; due date and late policy; no manual override in v1 (rejudge only); audience College-wide (SUPER_ADMIN only), Department or Sections of the owning College ; **no Course link** (OWN-16.25: audience + optional Groups only, in the demo and v1) | Blueprint §7: LabAssignment, LabAssignmentRevision, LabSection, LabSubmission, LabScoreHistory | Staff: Labs list/create/edit/publish, submissions review, feedback. Student: my Labs, Lab detail, submit, scores and feedback |
| M9 Assessments | [Module 9](../FUNCTIONAL-SPECIFICATION/9.%20Assessments/README.md) | Coding-only, percentage-based; duration 5–480 min; max attempts ≤ 10; server autosave about every 30 s, never auto-submitted; neutral statuses only until results are released per student after close; one extra attempt (HOD/SUPER_ADMIN, reason, audited); integrity signals off by default | Blueprint §8: Assessment, AssessmentRevision, AssessmentRevisionProblem, AssessmentAttempt, AssessmentAttemptProblem, AssessmentSection, AssessmentGroup (OWN-16.30), AssessmentScoreHistory, AssessmentIntegritySignal | Staff: Assessments list/create/edit/publish, roster and attempts, release results, reports. Student: my Assessments, start/resume workspace, submit, released results |
| M11 Contests | [Module 11](../FUNCTIONAL-SPECIFICATION/11.%20Contests/README.md) | DRAFT → UPCOMING → LIVE → ENDED (+ CANCELLED/ARCHIVED); registration from publish to end; problem score = weight × best percent ÷ 100; no penalty; rank by total, then earliest time the final score was reached, ties share a rank (1, 1, 3); provisional live leaderboard; finalised automatically or by the HOD 24 h after close; contest Problems reserved (OWN-12.7); free entry only | Blueprint §10: Contest, ContestProblem, ContestParticipant, Contest per-problem result | Staff: Contests list/create/edit, Problems and weights, roster, finalise. Student: discover, register, contest workspace, leaderboard, my results |
| M12 Certificates | [Module 12](../FUNCTIONAL-SPECIFICATION/12.%20Certificates/README.md) | PENDING → ISSUED (only after the PDF is stored) → REVOKED/EXPIRED, or FAILED; Department-scoped templates (2–3 built-in A4 layouts, form-edited, no raw HTML); bulk issue from a finalised Contest (all with a valid score, or top N) (Course certificates come after the demo, OWN-16.24); public `/verify/{code}` with a partly masked name | Blueprint §10: Certificate, CertificateTemplate (versions), status history | Staff: templates, preview, issue/bulk issue, revoke. Student: my Certificates, download. Public: verification page |
| M16 Student Analytics | [Module 16](../FUNCTIONAL-SPECIFICATION/16.%20Student%20Analytics/README.md) | Definitions OWN-16.15: active = membership ACTIVE, inactive = SUSPENDED/ENDED, solved = passed all test cases (once per Problem), period = whole time on the platform; finalised results only; operational failures excluded; cohorts under 10 students suppressed; no CSV/XLSX export in v1; no platform rating (ELO) in v1; leaderboards per contest only | Blueprint §10: Roadmap, RoadmapStep, StudentRoadmap, RoadmapStepProgress; read models over finalised results | Student dashboard and learning paths; Assessment and Contest analytics; Section, Department and platform dashboards per role |
| M15 audit | [Module 15](../FUNCTIONAL-SPECIFICATION/15.%20Audit%20Logging/README.md) | The main audit events of each area (OWN-16.17, OWN-17.16; [approved list](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md)). Notifications are not in the demo (OWN-16.16). | Existing `audit_log` and outbox | None in the demo (audit viewer after the demo, OWN-16.12) |

**Every activity submission** uses the existing pipeline: a `code_submission` with context LAB, ASSESSMENT or CONTEST, pinned to the activity's ProblemVersion (OWN-8.4), judged by the same worker; the activity module converts the finalised percentage into its own score.

**SQL:** drafted in [003_demo_main_features.sql](demo/003_demo_main_features.sql) (OWN-16.18), reviewed structurally, **not executed**.

## 9. Seed data

[002_demo_seed.sql](demo/002_demo_seed.sql) inserts synthetic fixtures: one College, one CSE Department, Section A; five active, email-verified users (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT); their memberships, with the Manager assigned to Section A and a Student register number; a DEMO plan and ACTIVE DEMO entitlement (seat limit 100, 90 days, fixture values); four language rows with multipliers and starter templates, **disabled until verified against `GET /languages`**; one published "Sum Two Integers" Problem with draft and published test cases (one visible, one hidden); an APPROVED `college_onboarding` linked to the fixture College (OWN-13.6). The SUPER_ADMIN and FINANCE_TEAM fixtures have `mfa_enforced = false`, allowed only for this dummy-data demo (OWN-13.20). Supply the Argon2id hash as `psql -v password_hash=…`; no plaintext password or hash is committed. Re-running is safe. The demo must still show organisation creation through the UI, via onboarding (OWN-2.4, OWN-13.6).

## 10. Items for the Product Owner or planner

| Item | Why |
|---|---|
| Demo SQL for the main features (OWN-16.18) | Drafted in `003_demo_main_features.sql`; must be executed and tested on PostgreSQL 17 before milestone D5. Seed data for one Group, Lab, Assessment, Contest and Certificate template is still to be added. |
| Generic idempotency store | ERR-D05/D25 require keys on all side-effecting creates and OWN-13.10 makes them mandatory for duplicate-sensitive operations; the demo schema covers submissions and bulk imports only. **Key binding decided: OWN-18.1** (unique per principal and membership; bound to method, route, context and fingerprint). |
| Import duplicate details | OWN-15.6 rejects the same file after a successful import. Demo assumptions to confirm in the OpenAPI/error-catalogue step: the duplicate check is per College + Department target; the same file is also rejected (409 `DUPLICATE_IMPORT`) while a job for it is QUEUED or PROCESSING; "failed job" covers both REJECTED (validation) and FAILED (operational). |

## 11. Acceptance checklist

- [ ] SUPER_ADMIN records a College onboarding, reviews and approves it, then explicitly creates the College; a College cannot be created without an APPROVED onboarding; a repeated Create College returns the same College (OWN-13.6).
- [ ] SUPER_ADMIN activates a DEMO entitlement and invites a Finance Team user through the UI.
- [ ] FINANCE_TEAM invites an HOD (assigned to a Department) and a Manager; cannot see Student details or manage Student memberships.
- [ ] HOD assigns a Section to the Manager; duplicate or out-of-Department assignment is rejected.
- [ ] HOD invites a Student; capacity counts active seats plus live reservations; cancelled/expired invitations release the reservation; acceptance verifies email, activates and consumes one seat.
- [ ] Invitation link is single-use and expires after 7 days.
- [ ] Department allocation cannot exceed College capacity or drop below usage (active seats + live reservations, OWN-15.2).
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
- [ ] Stale `version` on an admin update returns 409 and changes nothing (OWN-13.10).
- [ ] Lowering a DEMO/TRIAL seat limit below current usage (active + live reservations) returns 409; after `endsAt` without conversion the Subscription is read-only (view only, no submissions or content) until `readOnlyUntil` = `endsAt` + 30 days, then SUSPENDED with data preserved; SUPER_ADMIN extends by moving `endsAt` with a reason; College status never changes (OWN-13.2, OWN-13.3, OWN-15.1, OWN-15.2).
- [ ] Self-suspend/deactivate/archive/demote and deactivating the last active SUPER_ADMIN are rejected; only SUPER_ADMIN reactivates a DEACTIVATED User; restoring an ARCHIVED User yields DEACTIVATED; reactivating a Student with no free seat returns 409 `SEAT_CAPACITY_EXCEEDED` (OWN-13.4, OWN-13.5, OWN-15.3).
- [ ] Bulk import: a valid ZIP (≤ 100 Problems) creates only DRAFT Problems in the actor's derived scope; any invalid row creates nothing and yields a row-by-row error report; a replayed key returns the same job; a duplicate file is rejected; a MANAGER cannot import Department-wide Problems or Problems for unassigned Sections; FINANCE_TEAM and STUDENT are denied; scope or creator values in the file are ignored (OWN-14.1). A ZIP over 100 MiB, a missing visible-cases value or a structural error creates nothing; the same file after a successful import returns 409 `DUPLICATE_IMPORT`, after a failed job it is accepted; a key is replayable for 24 hours; the uploader, the Department's HOD and SUPER_ADMIN (only) see job status and error reports (OWN-15.6, OWN-15.7).
- [ ] A MANAGER creates, edits and publishes SECTION_ONLY Problems and test cases for its assigned Sections only; DEPT_WIDE and other Sections are rejected (OWN-15.8, OWN-16.40).
- [ ] An audience-only change on a published Problem creates a new ProblemVersion with unchanged content (OWN-13.9).
- [ ] Judge0 submissions are deleted only after their run's result is committed; the fallback cleanup removes tokens of an interrupted run (OWN-13.8).
- [ ] Score percentages round half up to 2 decimals (OWN-13.13).
- [ ] Before go-live: SUPER_ADMIN and FINANCE_TEAM cannot obtain a session without TOTP or an unused recovery code; a used recovery code is rejected; exactly 10 codes are issued; another SUPER_ADMIN's audited reset forces re-enrolment and a self-reset is rejected (OWN-13.20, OWN-15.4). The dummy-data demo may pass without this item.
- [ ] **Main features (OWN-16.6):** a Student joins a Group by invite code; completes a Lab (best finalised score counts, due date and late policy applied); takes an Assessment (autosave, neutral statuses only, results visible only after release); competes in a Contest (provisional leaderboard, final ranks 1, 1, 3 for ties, no penalty); receives a Certificate that verifies publicly; and sees the results on the analytics dashboards (finalised results only, cohorts under 10 suppressed, OWN-16.15 definitions). Each module's own QA cases are the detailed acceptance tests.
- [ ] Load test at 500 active users and 150 simultaneous submission requests confirms or corrects the provisional API, database and Judge0 sizes (OWN-14.2).

**Implementation boundary:** This pack specifies the demo. It does not claim that an application, Judge0 server, migration or QA execution exists or has been run. The SQL was reviewed but not executed (see [demo/README.md](demo/README.md)); the Section 13 approvals (OWN-15.x) do not authorise implementation or SQL execution.
