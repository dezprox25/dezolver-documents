# DEZOLVER — Product Decision Baseline Addendum (16 November 2026)

**Status:** Product Owner decisions (Sessions 1–15; Sections 12–13 added 23 Nov 2026) recorded from the owner answers to [BUILD-READINESS/04-OWNER-QUESTIONS-AND-DECISIONS.md](../../BUILD-READINESS/04-OWNER-QUESTIONS-AND-DECISIONS.md) (Sessions 1–11).
**Relationship to the 11 November Baseline:** this addendum **extends and, where stated, supersedes** [PRODUCT-DECISION-BASELINE-2026-11-11.md](PRODUCT-DECISION-BASELINE-2026-11-11.md). Where the two disagree, this addendum wins.
**Boundary:** decisions, not evidence of implementation. Items marked **⏳ F-n** were follow-up clarifications (Session 12 of the questions file); **all are resolved in Section 11**, and the Section 11 resolution wins over the marked row.
**Decision IDs:** `OWN-<session>.<item>`, matching the questions file.

---

## 1. Document precedence (OWN-1.12)

When documents disagree, the higher one wins:

1. Product Decision Baselines (newest first: this addendum, then 2026-11-11)
2. Module `ADOPTED-DECISIONS.md`
3. `CROSS-MODULE-REVIEW/TARGET-SCHEMA-BLUEPRINT.md`
4. Module `README.md` / `FUNCTION-SPECIFICATIONS.md` / `QA-TEST-CASES.md`
5. `IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md` and demo SQL
6. `ARCHITECTURE/`
7. `STARTER-INFRASTRUCTURE/`
8. `docs/source-text/` (source evidence; read-only, never rewritten)

Do not silently change approved decisions or schema definitions. Record unresolved conflicts for Product Owner clarification before implementation.

---

## 2. Technology and repository (Session 1)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-1.1 | **New build from these documents.** The existing application repository is not evolved or reused. HR/payroll features of the old app are not in scope (⏳ F-16 confirms). | ADR-001, `ARCHITECTURE/10` Phase 0, `11-OPEN-DECISIONS` |
| OWN-1.2 | Backend: **NestJS + TypeScript**. | ADR-002 (closed) |
| OWN-1.3 | Database access: **SQL migrations are the source of truth**, with a typed query layer (library ⏳ F-1: Drizzle or Kysely). Not TypeORM, not Prisma. | ADR-003 (closed) |
| OWN-1.4 | Queue: **PostgreSQL-backed submission queue** (`FOR UPDATE SKIP LOCKED`, renewable lease). No SQS, no BullMQ for jobs. | ADR-005 (closed); `STARTER-INFRASTRUCTURE` SQS design withdrawn; ERR-D13/D14/D21/D28 stand |
| OWN-1.5 | Judge0 hosting: **public Judge0 CE during early development with dummy, non-sensitive data only; self-hosted official Judge0 CE on AWS EC2 before any real College, real student submission or real hidden test case.** EC2 host must meet Judge0's sandbox, cgroup v1 and privileged-container requirements. Later scaling: separate execution worker hosts sized by concurrent submissions. (⏳ F-2 confirms this over an earlier "managed cloud / VPS" draft answer.) | ADR-007 (closed) |
| OWN-1.6 | Hosting: **AWS ap-south-1 (Mumbai)**. | ADR-008 (closed); Render references withdrawn |
| OWN-1.7 | **Two workers** for the pilot: submission worker; platform worker (notifications, files, certificates). | ARCHITECTURE three-worker topology |
| OWN-1.8 | **REST polling only in v1.** No WebSocket or Socket.IO. | SUBMIT-D03/D25 WebSocket wording; ARCHITECTURE/STARTER Socket.IO plans |
| OWN-1.9 | **Redis deferred for the demo phase.** Rate limiting and OTP/request tracking are PostgreSQL-backed and atomic. No Redis cache initially. The architecture stays ready to add Redis when traffic or performance justifies it. PostgreSQL remains the only durable store. | ERR-D08/D10 Redis dependency and "fail closed without Redis" wording; ElastiCache in STARTER-INFRASTRUCTURE becomes optional/later |
| OWN-1.10 | **PostgreSQL 17**, latest minor release, for demo and v1. | PostgreSQL 15 references |
| OWN-1.11 | Frontend: **React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui**, static hosting, calling the NestJS API. | — |
| OWN-1.12 | Document precedence as in Section 1. | — |

---

## 3. Demo golden path, ranking and Judge0 (Session 2)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-2.1 | **Invitation-based activation.** Admin creates the account as INVITED → the system emails a **single-use activation link valid 7 days** → the user sets a password → ACTIVE. Bulk CSV Student import only if separately approved (not in v1). Email transport ⏳ F-3; relation between invite acceptance and email verification ⏳ F-4. | AUTH-F011 "decision required"; AUTH-D22 (invite emails now permitted); FSM-D08 7-day expiry confirmed; Module 2 "7-day expiry not adopted" withdrawn |
| OWN-2.2 | **DEMO and TRIAL entitlements without payment.** SUPER_ADMIN activates a free DEMO entitlement for a College with configurable seat limit and duration. After evaluation, SUPER_ADMIN may activate a time-limited TRIAL (e.g. 30 days). After the trial, the College moves to a paid subscription through plan → invoice → payment → seat allocation. College data and configuration are preserved on conversion. | ERR-D27 (now defined); SUB-D11 (payment no longer the only path to ACTIVE) |
| OWN-2.3 | Supported languages v1: **C++, Java, JavaScript, Python**, owned by Module 6. | PROB-D10 language owner gap |
| OWN-2.4 | **The demo includes organisation management** (no seed-only organisation): SUPER_ADMIN creates and manages Colleges, sees College dashboards, manages Finance Team accounts, controls subscriptions, Department allocations and seat limits. FINANCE_TEAM (within its College) creates HOD and Manager accounts and assigns HODs to Departments. Hierarchy College → Department → Section → Users. Create, view, update and controlled archive/deactivate workflows required for the demo. Seats enforced through Module 3; permissions per RBAC. | Demo Pack scope ("Finance outside the demo path" withdrawn) |
| OWN-2.5 | **Draft test cases are stored against the Problem**; publishing creates an immutable ProblemVersion and copies the complete ordered test case set into it. Published cases are never modified or deleted; changes go through a new draft and a new version. | Demo schema `test_case` design |
| OWN-2.6 | Demo persistence added: **transactional outbox** (PostgreSQL, retry and duplicate protection); **shared Module 15 AuditLog** integration (no separate audit system); **rejudge request** fields (requesting admin, mandatory reason, run history). Rejudge creates a new SubmissionRun and consumes no Student attempt. | Demo schema and Demo Pack |
| OWN-2.7 | Memory limit **256000 KB per submission**, all four languages; Judge0 `MAX_MEMORY_LIMIT` compatible. | Demo Pack 262144 KB |
| OWN-2.8 | **Official upstream Judge0 CE** (not Extra CE), pinned tested release, Docker Compose on EC2 for real-data use. Language IDs and compiler versions are read from `GET /languages` on the connected instance and stored in **backend configuration**, never hard-coded. The Judge0 endpoint is configurable. | Demo Pack hard-coded IDs 91/102/105/109 become examples to verify |
| OWN-2.9 | **Percentages use 2 decimal places everywhere** (evaluation, labs, assessments, dashboards, reports, analytics). Storage detail ⏳ F-11. | EVAL-D18 (integer rounding withdrawn) |
| OWN-2.10 | Contest ranking: **S1** best-scoring attempt per problem counts; **S3** tie-break = earliest time the final best score was achieved (submission time); **S4** add a per-problem contest result entity; **S7** `MEMORY_LIMIT_EXCEEDED` unused in v1; **S9** no negative marks or wrong-attempt penalty in v1. Leaderboard = total best scores, then the tie-break; full submission history preserved. | CON-D15/D19 detail; 11.3–11.6 TBD text |

---

## 4. Contradictions resolved (Session 3)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-3.1 | **Selective audit fail-closed.** Privileged and security-sensitive events fail the action if the audit record cannot be stored: privileged admin operations, role/permission changes, account activation/deactivation, subscription and seat-limit changes, and other events on a centrally managed list. Ordinary events proceed and go to durable, de-duplicated retry; never silently discarded. Audit records never contain passwords, tokens, source code or hidden test data. Uses the shared Module 15 AuditLog. | AUD-D07 global wording; Module 15, EVENT-STATE-RESILIENCE, PLATFORM-INTEGRATION-MATRIX |
| OWN-3.2 | Certificate lifecycle: **PENDING → ISSUED (only after the PDF is generated, stored and verified) → REVOKED / EXPIRED; FAILED** if generation or storage fails. Status history kept; controlled retry without duplicate issued certificates; verification reflects current status; revocation records reason and actor. | CERT-D18/D26 conflict |
| OWN-3.3 | **Certificate templates are Department-scoped**, not creator-owned. An HOD manages all templates of their assigned Department; a new HOD inherits them. Template history preserved. | CERT-D23 creator wording |
| OWN-3.4 | **Round-robin per College** when claiming submissions; FIFO within a College; skip Colleges with nothing pending; no weights in the pilot; architecture extensible to weighted fair queuing later. | ERR-D12/D28 detail; STARTER single-queue design |
| OWN-3.5 | **No S3 Object Lock / dedicated KMS audit protection for the pilot**, with a **mandatory production-readiness gate** (Object Lock, KMS, access restrictions, retention verified before production onboarding). Absence of Object Lock never permits modifying or deleting audit records. Gate owner and deadline ⏳ F-13. | AUD-D09 timing |
| OWN-3.6 | **No GLOBAL Problem audience in v1.** Every Problem belongs to a College. Add a **Problem–Section** relationship for SECTION_ONLY (one or more Sections of the owning College). No cross-College sharing in v1; model stays extensible. Group targeting ⏳ F-6. | `problem_scope` GLOBAL value; Module 5 audience |
| OWN-3.7 | **Idempotency keys valid 24 hours**, scoped to the Student and submission context. Same key + same payload within 24 h → original outcome, no new attempt. Same key + different payload within 24 h → HTTP 409. After 24 h → treated as a new submission. Expiry and concurrency handled safely. | Demo schema permanent unique index |

---

## 5. Approvals and build inputs (Sessions 4–6)

| ID | Decision |
|---|---|
| OWN-4.1 | **Approved:** apply the Baselines across module documents, decision logs, function specifications, schema references, cross-module reviews and QA expected results; complete the SUB → SUBMIT identifier migration; record enum changes in the migration register; fix outbox, decision-log, contest-document, cross-module and stale-TBD contradictions; correct SUBMIT-QA-062 (PostgreSQL queue, not BullMQ); fix Modules 1–9 stale TBD; produce an inventory of references to the deleted legacy folder. **Constraints:** `docs/` is read-only; no invented decisions; genuinely unresolved items stay Open; minimal, traceable, verified changes; every modified file reported. |
| OWN-5.1 | **UI reference: the existing Figma prototype** (link to be shared ⏳ F-14). Agents keep its design language, identify missing screens and workflows, and design role dashboards (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT) from approved entities and rules only. Significant UI changes need Product Owner approval. |
| OWN-5.2 | **The planner agent designs the OpenAPI contract** from the approved specifications (demo APIs separated from later APIs), for Product Owner approval. Gaps are raised, not invented. |
| OWN-5.3 | **Agent drafts engineering standards** for approval. Preferences: NestJS + TS, React + Vite + TS, PostgreSQL 17, Tailwind + shadcn/ui, **npm**, a documented Node.js LTS version. Cover repository structure (monorepo or not), conventions, lint/format, tests, branching, GitHub Actions CI, environment/secrets, API docs and migrations, environments. Separate mandatory demo standards from production-readiness recommendations. |
| OWN-5.4 | **Pilot targets (engineering targets, not contractual SLAs):** 1–3 Colleges; up to 2,000 Students per College; up to 300 concurrent Students in one live contest; submission result within 15 s (p95); API under 500 ms (p95); 99.5% uptime in term time; RPO 24 h; RTO 8 h. Load and stress testing before the first live College; report p50/p95/p99; document backup/restore/DR; reassess before going beyond three Colleges. |
| OWN-5.5 | **Sign-off owners:** Product — Bharanidharan (CPO); Backend, Security, DevOps — Dinesh (CTO); QA — Mohan (COO); final Product Owner approval — Bharanidharan (CPO). Platform SUPER_ADMIN accounts: Agnel (CEO), Bharanidharan (CPO), Mohan (COO), Dinesh (CTO). SUPER_ADMIN access does not by itself grant approval authority. |
| OWN-5.6 | **Agent drafts a test fixture plan** for approval: ≥2 isolated Colleges; all five roles; visible and hidden cases in all four languages; accepted/compile/runtime/wrong/timeout/memory scenarios; rejudge; contest best-attempt, tie and leaderboard; cross-College queue fairness and duplicate protection; boundary and invalid data; deterministic, resettable, synthetic only; each scenario mapped to specs and QA IDs with expected results. |
| OWN-6.1 | **Approved:** replace the 27 broken links to the deleted legacy folder with plain-text references to archive commit `3b73b7c`; fix the README archive commit reference; verify no broken links remain. |
| OWN-6.2 | **Approved:** remove the README "9.2 / 10" rating; show verified status separately for documentation, architecture/specification, implementation, and testing/deployment readiness, linking the Build Readiness review. Current status: **NOT IMPLEMENTATION-READY**. |
| OWN-6.3 | **Approved:** R-G03 citation tokens, R-G05 QA counts, R-G06 typo, R-G07 references, R-G08 cost/limit text (no new costs or limits), R-G09 worker-size text (no independent sizing changes), S5 contest TBD text, S8 Judge0 server settings into infrastructure documents (server-level settings separate from per-submission limits). No secrets; no runtime changes. |

---

## 6. Users, organisation and seats (Session 7)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-7.1 | **Department seat allocation is an optional cap.** Without an explicit allocation, Students activate against College capacity. Once FINANCE_TEAM sets an allocation it caps that Department. Department used seats are always tracked. Sum of explicit allocations ≤ College total seats. An allocation cannot go below current active usage. Allocation changes never deactivate Students. | SUB-D21/D24 |
| OWN-7.2 | **Capacity is checked at invitation time**, counting active seats plus pending invitation reservations (tracked separately, not in used seats). The seat is consumed at ACTIVE. Expired, cancelled or revoked invitations release their reservation. Suspended Students keep their seat; reactivation consumes no extra seat; deactivation/archival/ENDED releases it exactly once. College and (where set) Department capacity both enforced. Reservation and checks are atomic and concurrency-safe. Capacity changes never deactivate Students or revoke valid invitations. | SUB-D19/D20/D24 |
| OWN-7.3 | **Email is mandatory for every user**, globally unique, and verified before activation. Personal or institutional email accepted. Email + password login only; recovery via verified email. No register-number login and no staff-managed password resets in v1. A Student without email stays pending. AUTH-D05 Student wording becomes "email address and verification required for every Student account". | AUTH-D03/D05/D17 |
| OWN-7.4 | **UserMembership.status = PENDING / ACTIVE / SUSPENDED / ENDED**, independent of User.status. PENDING consumes no seat; ACTIVE Student consumes one; SUSPENDED keeps the seat and blocks access to that membership only; ENDED is terminal (new membership needed) and releases the seat once. SUPER_ADMIN manages all memberships; HOD and MANAGER manage Student memberships in their scope (Manager reactivation restriction of AUTH-D12 kept); Students cannot change their own. FINANCE_TEAM authority ⏳ F-5. Changes are audited and revoke affected membership sessions; transitions validated; no double seat consumption or release. | AUTH-D11; demo schema enum confirmed |
| OWN-7.5 | **Academic batch dropped in v1.** No `academicBatch` field or entity. Use College → Department → Section and Groups. Reconsider only on pilot feedback. | PROB-D09 batch matching; CON-D08 optional batch match; ANA-D11 cohort batch dimension; Module 4/5 batch references; demo schema `academic_batch` columns |
| OWN-7.6 | **Register/roll number: optional, on UserMembership**, unique per College when present (may repeat across Colleges), editable only by authorised staff, audited; never blocks activation; history preserved. | AUTH-D16 field definition |
| OWN-7.7 | **A Student may have no Section at provisioning**; once assigned, exactly **one active Department + Section per College**; Department must match the Section's parent. Transfer ends the old assignment and starts the new one (history kept, audited, sessions revoked). Without a Section, no Section-restricted resources; College-wide resources still available. | ORG-D33; demo schema Student CHECK |
| OWN-7.8 | **HOD and MANAGER follow admin-class sessions** (30-minute idle expiry, like SUPER_ADMIN and FINANCE_TEAM). Remember-me (7 days) for STUDENT only. Logout invalidates immediately; existing revocation rules kept. | AUTH-D08 |
| OWN-7.9 | **Existing email in another College:** reuse the global User identity and create a new College membership; no duplicate user, no password reset; normal activation rules; notify the email owner; the provisioning actor sees only their own scope; responses never reveal other memberships; no duplicate membership in the same College. | AUTH-V011 |
| OWN-7.10 | **Reactivation and transfers:** HOD reactivates SUSPENDED Student memberships and moves Students between Sections within their Department; SUPER_ADMIN reactivates anywhere and moves between Departments or Colleges; MANAGER cannot reactivate. ENDED cannot be reactivated. ARCHIVED (a User-level archival state) is read-only, blocks login, and only SUPER_ADMIN restores it, with validation of account, membership, College and seats; restore does not reactivate SUSPENDED/ENDED memberships. All actions audited with reason; sessions revoked. | Module 1 §12.1 transition table |
| OWN-7.11 | **Managers:** FINANCE_TEAM (or SUPER_ADMIN) creates the Manager at College + Department level; **the HOD assigns Sections** (one or more) within the Department. FINANCE_TEAM gets no Section-level permission. Managers access only assigned Sections and permitted Groups. Changes audited; sessions refreshed; no duplicate or out-of-scope assignments. | ORG-D24/D34; AUTH-D21 |
| OWN-7.12 | **In-app notification only** (no email) when an HOD is assigned/replaced/removed for a Department or a Manager for a Section. General role/permission change notifications remain prohibited (AUTH-D22). Delivered through Module 13; delivery failure does not roll back the assignment; audit is independent. | ORG-D40 vs AUTH-D22 |
| OWN-7.13 | **Email verification links: single-use, 24 hours;** resend invalidates the previous link; unverified staff cannot log in (enforced by the backend). Verification does not by itself activate a PENDING/INVITED account. **SUPER_ADMIN recovery** only through another active SUPER_ADMIN, audited (requester, approver, time, outcome), no unaudited direct reset, no privilege change, email notice afterwards. Tokens securely generated, stored and never logged. Interaction with invitations ⏳ F-4. | AUTH-D05 recovery path; AUTH-F011 |
| OWN-7.14 | **Pagination everywhere: default 20, choices 20/50/100, maximum 100** (backend-enforced); default sort newest first unless a module has an approved alternative; metadata returns total records, page, page size, total pages; filters/search/sort preserved. Exceptions need Product Owner approval. | Module 2 pagination TBD |

---

## 7. Problems, submissions and results (Session 8)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-8.1 | **Student result screen:** overall verdict and score %; compiler message shown once (only if it reveals no hidden data); for **visible cases only**: input, expected output, actual output, error output (each capped at 16 KiB) and the visible-case passed count. Never show hidden-case count, contents, outputs or execution details. | EVAL-D05/D12 detail; Demo Pack response contract |
| OWN-8.2 | **Evaluation deadline: 120 seconds counted from when a test case starts processing in Judge0**, plus a **15-minute hard cap from dispatch** for the whole run (then operational timeout). Queue waiting never counts as a Student time-limit failure. Dispatch, processing start, completion and timeout reason recorded. | SUBMIT-D12, EVAL-D19, ERR-D15 |
| OWN-8.3 | **Operational failures:** classified separately from Student code failures; **one automatic recovery run** once Judge0 is healthy; if that also fails, the Student may resubmit without consuming an attempt. Operational failures never count toward Lab or Assessment attempt limits and are never Wrong Answer/Runtime Error/TLE. Manual rejudge rejected while the run or its recovery is active; SUPER_ADMIN-only rejudge kept; no duplicate recovery or attempt consumption. | EVAL-D14 recovery; LAB-D18; ASMT-D17 |
| OWN-8.4 | **Client sends the ProblemVersion it loaded; the backend validates it.** Practice/Course: if republished since loading → HTTP 409 "Problem updated, please reload." Lab/Assessment/Contest: the activity's pinned version is authoritative. Never grade against a version the Student was not assigned; never trust an arbitrary client version. | Module 6 §25.2 vs Demo Pack |
| OWN-8.5 | **Limits:** ≤ 50 test cases per ProblemVersion; input ≤ 1 MiB and expected output ≤ 1 MiB per case; ≤ 10 MiB combined per version; statement ≤ 64 KiB; ≤ 10 tags of ≤ 32 characters. **Bulk import: ZIP of paired `.in`/`.out` files**, fully validated (pairs, names, extensions, sizes, totals) before acceptance. Same limits for manual edit, publish and import. Judge0 output-file setting ⏳ F-10. | PROB-D12 caps |
| OWN-8.6 | **Per-language time multipliers** on the language configuration: C++ ×1, Java ×2, JavaScript ×1, Python ×3; effective time = Problem base × multiplier, same for all cases of a run. **Memory stays 256000 KB** for all languages (no memory multipliers). Limits enforced by the Judge0 adapter and validated against server maxima (⏳ F-9). Not Student-changeable. | PROB-D11 single limit |
| OWN-8.7 | **At least one valid visible test case** is required to publish any ProblemVersion; hidden cases optional. | PROB-D02 |
| OWN-8.8 | **Default starter-code template per language** on the language configuration (Java uses `public class Main`); loaded when the Student picks a language; Student edits never change the template; no per-Problem starter code in v1. | — |
| OWN-8.9 | **Practice and Course use the latest published ProblemVersion; Lab, Assessment and Contest use their pinned version.** Republishing never changes a pinned activity. Draft Problems may be attached to Courses but stay hidden until published. History and version references preserved. | Module 4 COURSE-D19/D34; Module 5 §25.8 |
| OWN-8.10 | **Plagiarism / similarity detection is out of scope for v1** (no detection, flags or penalties). A future feature needs its own Product Owner decision. | SUBMIT-QA-109 |

---

## 8. Labs and Assessments (Session 9)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-9.1 | **During an active Assessment:** compiler feedback and visible-case results (input, expected, actual, error) are shown; hidden-case information never; total score, score % and overall pass/fail hidden until result release. Whether the overall verdict is shown during the exam ⏳ F-8. | ASMT-D24/D25 |
| OWN-9.2 | **Server-side draft autosave about every 30 seconds** per Student per Problem per Assessment attempt; separate from submissions; never graded or auto-submitted; restored on return; saved/failed indicator; access-controlled; does not extend deadlines or change attempt limits. | ASMT-D16/D18/D33 |
| OWN-9.3 | **Disruption remedy:** HOD (own Department) or SUPER_ADMIN may grant **one additional attempt** per disruption request to a named Student for a named Assessment, with a mandatory reason; recorded separately from the normal allowance, audited, Student notified; earlier attempts preserved. No individual time extensions in v1; Managers and Students cannot grant. | ASMT-F022; ASMT-D19/D36 |
| OWN-9.4 | **Release "after close" per Student:** each Student's result is released once the Assessment has closed and that Student's evaluation is final; pending Students see "pending"; release timestamp recorded per Student. | ASMT-D24 |
| OWN-9.5 | **No Lab- or Assessment-level language narrowing in v1.** | PROB-D10 "activities may narrow" |
| OWN-9.6 | **Limits:** description ≤ 10,000 characters; max score ≤ 1,000; Assessment duration 5–480 minutes; max attempts ≤ 10. A run unresolved for more than 5 minutes is shown as **stale** (operational indicator only: not failed, not cancelled; remains recoverable). Representation ⏳ F-12. | LAB-D02/D04; Module 9 fields; SUBMIT-QA-054 |

---

## 9. Contests, certificates, notifications, tickets and groups (Session 10)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-10.1 | **Contest finalisation:** nullable `resultsFinalisedAt`; automatic once every eligible in-window run has finished; if runs are unresolved, the HOD may finalise **24 hours after the contest closes**, excluding stuck runs (audited, listed). HOD "Manage ranking" means only this action, never editing scores. SUPER_ADMIN keeps authorised corrections. Actor, time and excluded runs recorded; no duplicate/conflicting finalisation. | CON-D04/D17; 11.5; RBAC HOD ranking |
| OWN-10.2 | **Contest problems are not exposed in any other activity until the contest ends**; afterwards the HOD may publish them for Practice or other activities. The contest's pinned version is unaffected. Backend-enforced. Exceptions need a new Product Owner decision. Mechanism ⏳ F-7. | CON-D06/D11; Module 5 publishing |
| OWN-10.3 | **Full leaderboard** (name, rank, score; never code, compiler output, private details or hidden data) visible only to the contest's authorised audience, subject to result-release rules. | 11.5 TBD; CON-D24 |
| OWN-10.4 | **Registration opens at publish and stays open until the contest ends.** Late registrants get only the remaining time; no extension. Eligibility validated; no duplicates; timestamps kept. | CON-D10; FSM-D05 |
| OWN-10.5 | **"Issue certificates" action on Course and Contest pages** with preview and **bulk issue**. Contest eligibility: "all participants with a valid score" or "top N" of finalised standings; never before finalisation. Course eligibility: Course completion requirements. No duplicates per recipient and achievement; actor, recipient, date and source recorded. | CERT-D01/D02/D21/D25 |
| OWN-10.6 | **2–3 built-in A4 landscape templates with form-based editing** (title, body, name format, signatories, institution/Department details); logo and signature image uploads to private storage with validation; Department-scoped; preview; template history kept so issued certificates keep their design. No raw HTML/JavaScript in v1. | CERT-D08/D09/D14/D15 |
| OWN-10.7 | **Public verification page `/verify/{code}`**, no login; unique, unguessable codes; shows validity status, partially masked name (e.g. "R*** K***"), achievement, issuing institution, issue date; never email, phone, IDs, register number, storage paths or private metadata. | Module 12 verification |
| OWN-10.8 | **Amazon SES in ap-south-1**, sender `no-reply@dezprox.com` (domain `dezprox.com`), SPF/DKIM/DMARC, bounce and complaint handling, credentials in secrets management, separate dev/prod configuration; no production email until DNS verification is complete. Relation to "existing SMTP" in OWN-2.1 ⏳ F-3. | Module 13 provider; STARTER placeholder |
| OWN-10.9 | **Agent drafts a notification catalogue** (event, trigger, recipient, channel, English title/message, variables, priority, retry/failure) for Product Owner approval before implementation. Initial reminders: **contest starts in 1 hour; assessment due in 24 hours**; no reminders for cancelled/inapplicable events; no duplicates. | NOTIF-D01 catalogue gap |
| OWN-10.10 | **Scoped in-app announcements:** HOD to individuals, Groups, Sections or the whole Department; MANAGER to individuals, assigned Sections and permitted Groups only. In-app only in v1; content, sender, audience, time and delivery stored; audited; recipients validated. | NOTIF-D04/D15 |
| OWN-10.11 | **Ticket resolution targets** (business days): URGENT 1, HIGH 3, NORMAL 5, LOW 10. National holiday calendar maintained by SUPER_ADMIN; **per-College timezone**. Default routing: ACADEMIC → HOD, BILLING → FINANCE_TEAM, others → SUPER_ADMIN; reassignment allowed. Created, assigned, first-response and resolved times tracked; target date and within/beyond shown; tickets never auto-closed for missing a target. | TICKET-D12/D18 |
| OWN-10.12 | **Manual escalation** = mandatory reason + escalation flag + history entry; no ESCALATED status; lifecycle status unchanged; higher-level owner notified; RBAC-restricted. | TICKET-D01 vs TICKET-F011 |
| OWN-10.13 | **Groups may optionally belong to a Section.** Manager-created Groups must belong to one of the Manager's Sections and contain only that Section's Students. HOD assigns Group Managers within the Department. History preserved; Groups never bypass College/Department/Section restrictions. | GRP-D03/D16; Module 10 schema |
| OWN-10.14 | **Group membership by direct assignment (including bulk from an authorised Section) and by invite code** (unique, revocable, with expiry). Scope validated; no duplicates; source, actor and time recorded; removal preserves history. | GRP-D04/D07 |

---

## 10. Platform-wide rules (Session 11)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-11.1 | **Data protection (India DPDP Act 2023):** the College ordinarily acts as Data Fiduciary and Dezprox/DEZOLVER as Data Processor on the College's documented instructions; actual roles are determined per processing activity. Implement verified **access, correction and erasure** request workflows. Erasure removes or irreversibly anonymises personal identifiers where legally permitted; academic, financial and audit records kept only where a documented legal or institutional retention requirement applies. No promise of unconditional deletion or unconditional permanent retention. Keep consent and verifiable parental-consent records where required, a breach-response and notification runbook, and a College–Dezprox data-processing agreement. **Legal review is required before onboarding real students.** | Baseline "no hard delete" rule now qualified by lawful erasure/anonymisation |
| OWN-11.2 | **Retention defaults** (Colleges may lengthen with a documented reason): source code and raw execution output — 3 years after graduation or final academic exit; scores and academic results — institutional academic records per law and policy; certificates — record and verification status per institutional policy, with only the personal details needed for verification; archived accounts — personal identifiers anonymised after 3 years unless a legal or institutional requirement prevents it. Category-specific, enforceable, auditable; legal holds and statutory retention apply first. | SUBMIT-D19, EVAL-D23, ASMT-D36 "per institution policy" |
| OWN-11.3 | **Agent drafts a central audit event manifest** for approval (event ID, trigger, actor, scope, target, permitted metadata, required fields, sensitivity, retention). **Metadata ≤ 8 KB, nesting depth ≤ 3; oversized or invalid payloads rejected, never truncated.** Prohibited data never stored. Producer modules use the manifest; selective fail-closed (OWN-3.1) preserved. | Module 15 open limits |
| OWN-11.4 | **Agent drafts one central state-transition catalogue** for approval covering Group, GroupManager, contest participant, roadmap, certificate template and notification delivery (states, transitions, actor, permissions, side effects, invalid transitions, audit, retry/terminal behaviour). Nothing invented; unresolved transitions marked **OPEN**. | Module 17 gaps |
| OWN-11.5 | **Agent drafts an analytics definitions catalogue** for review (formula, source, date basis, filters, exclusions, aggregation, permissions per KPI). Candidate definitions: Active Student = logged in within the preceding 30 days; Accepted = all applicable test cases passed; default period = current academic term. Student dashboard proposal: problems solved, labs completed, upcoming assignments and assessments, recent contest participation and ranks. **Not adopted until Product Owner approval.** | ANA-D08/D20 |
| OWN-11.6 | **Rate-limit defaults:** authenticated user 300/min; unauthenticated IP 60/min; public certificate verification 20/min per IP; Group join 10/hour per Student; new tickets 10/day per user. Server-side, atomic, configurable without code changes; HTTP 429 with `Retry-After`; stricter limits for authentication, invitation and other sensitive endpoints per Module 18; rate-limit events recorded without sensitive data; reviewed with pilot data before production. | ERR-D10 general limits |

---

## 11. Session 12 follow-up resolutions (16 November 2026)

These resolve the ⏳ markers above. Where a resolution changes an earlier OWN row, **the resolution wins**.

| ID | Resolves | Decision |
|---|---|---|
| OWN-12.2 | F-2, OWN-1.5 | **Judge0: public Judge0 CE for early development with dummy/non-sensitive data only; official Judge0 CE via Docker Compose on AWS EC2 is the production target**, deployed, security-configured, load-tested and operationally validated before any real College or Student data. The earlier "managed cloud / Linux VPS" wording is superseded; no separate VPS path. Pinned tested release; language IDs from `GET /languages`. |
| OWN-12.3 | F-3, OWN-2.1, OWN-10.8 | **Amazon SES (ap-south-1) is the production transactional email provider**, integrated through the SES API or the SES SMTP endpoint. The earlier "existing SMTP" reference is superseded. SPF, DKIM, DMARC, bounce and complaint handling, secure credentials, separate dev/prod configuration. **Sender address remains OPEN** pending confirmation (`no-reply@dezprox.com` is the proposal from OWN-10.8). |
| OWN-12.4 | F-4, OWN-2.1, OWN-7.3, OWN-7.13 | **Accepting a valid invitation counts as email verification** when the invitation was sent to the exact normalised address. Single-use token, 7-day expiry; acceptance verifies the email and proceeds with membership activation under the normal rules. No second verification for the same invited address. A later email-address change requires separate verification (the 24-hour single-use link of OWN-7.13 applies to that). |
| OWN-12.5 | F-5, OWN-7.4 | **FINANCE_TEAM gets no Student-level membership management and no unrestricted Student detail.** Finance may see permitted College-level seat allocation and utilisation information. Student provisioning, membership status changes and Section assignments stay with the authorised academic roles (HOD in Department; Manager within assigned Sections/Groups, without reactivation); SUPER_ADMIN platform-wide. Any expansion needs a separate Product Owner decision. (OWN-7.4 item 7 is amended accordingly; OWN-2.4 Finance staff provisioning is unchanged.) |
| OWN-12.7 | F-7, OWN-10.2 | **Contest problems use immutable pinned ProblemVersions with contest-specific visibility.** Before the contest is complete, the version is reachable only through the authorised contest, never through Practice, Course or Lab, enforced by backend APIs. After completion, the HOD may publish the problem for Practice using the existing immutable version; historical contest submissions keep their original ProblemVersion. |
| OWN-12.8 | F-8, **revises OWN-9.1** | **During an Assessment, no Accepted/Wrong Answer, no test-case pass/fail (visible or hidden), no score or percentage, no hidden-test information before the configured result release.** Students see neutral statuses only: submission received, queued, processing, evaluation completed. Compiler errors may be shown where the Assessment configuration permits, without exposing hidden data. After release: authorised verdict, score and visible-case feedback. Supersedes OWN-9.1's visible-case feedback during the exam. |
| OWN-12.9 | F-9, OWN-8.6 | **Multipliers kept (C++ 1×, Java 2×, JavaScript 1×, Python 3×). Maximum Problem base time limit 5 seconds; maximum effective execution limit 15 seconds; effective limit = MIN(base × multiplier, 15 s).** Judge0's server CPU-time maximum (`MAX_CPU_TIME_LIMIT` in `judge0.conf`) configured accordingly. The 120-second evaluation-processing deadline and 15-minute dispatch cap (OWN-8.2) are separate operational deadlines, not CPU time. *Implementation note:* each run's wall-time limit must be at least its effective CPU limit and within Judge0's `MAX_WALL_TIME_LIMIT` (default 20 s). |
| OWN-12.10 | F-10, OWN-8.5 | **1 MiB expected-output limit per test case kept.** Judge0's output-file limit is configured to support at least 1024 KB, aligned to the application's exact byte limit. The application enforces its output cap server-side and rejects oversized output safely; output is never silently truncated and treated as valid. Verify the effective setting on the deployed Judge0 version before production. *Implementation note:* in Judge0 CE v1.13.1 this is `max_file_size` per submission and `MAX_MAX_FILE_SIZE` on the server (there is no `MAX_OUTPUT_SIZE` setting). Exactly 1024 KB leaves no margin for a trailing newline, so a slightly higher value (e.g. 2048 KB, within the 4096 KB default maximum) is the safe configuration. |
| OWN-12.14 | F-14, OWN-5.1 | **UI reference: the published Figma prototype at https://dezolver.figma.site/** (the only prototype for the UI). |
| OWN-12.15 | F-15, OWN-5.4 | **Pilot targets kept** (up to 300 concurrent contest Students; result p95 ≤ 15 s **under the validated target workload**). A burst of 300 Students × 50 test cases (up to 15,000 jobs) is never dispatched without concurrency control: **bounded execution concurrency, FIFO within each College, round-robin across Colleges**. Queue wait, Judge0 execution time and end-to-end latency are measured separately. Representative and worst-case load tests before production onboarding; the p95 target must be demonstrated by testing; scale workers and EC2 capacity on measured results. |

### Remaining Session 12 items: recommended answers accepted by the owner (16 November 2026)

| ID | Resolves | Decision |
|---|---|---|
| OWN-12.1 | F-1, OWN-1.3 | **Kysely** typed query layer with **hand-written SQL migration files**; SQL remains the single source of truth for the schema. |
| OWN-12.6 | F-6, OWN-3.6, OWN-7.5 | **No Problem → Group targeting in v1.** A Problem is Department-wide or for selected Sections of its College. Groups are used for Labs, Assessments and Contests as already decided. |
| OWN-12.11 | F-11, OWN-2.9 | Percentages are **computed from exact counts and stored as the 2-decimal value, which is the official value**; contest totals are built from the stored problem scores; no extra precision column. |
| OWN-12.12 | F-12, OWN-9.6 | **"Stale" is a calculated display indicator** (unresolved for more than 5 minutes, from timestamps), **not a stored status value**. |
| OWN-12.13 | F-13, OWN-3.5 | **Audit tamper-proofing production gate:** owner **Dinesh (CTO, Security)**; deadline **before the first paid (non-DEMO/TRIAL) College goes live**. |
| OWN-12.16 | F-16, OWN-1.1 | **HR/payroll features of the old application are out of scope.** |
| OWN-12.3a | OWN-12.3 sender | Email sender address **`no-reply@dezprox.com`** (domain `dezprox.com`) confirmed. |

**All Session 1–12 questions are now decided.** No ⏳ marker in this addendum remains open.

---

## 12. Decisions of 23 November 2026 (Sessions 13 and 14)

Recorded from the Product Owner's approval of the ★ recommendations for Sessions 13 and 14, with the owner's refinements. Within this addendum, **Section 12 wins over earlier sections** where they differ. The owner instructed: do not reopen previously adopted decisions, and cross-check every item against the functional specifications, target schema, RBAC and cross-module contracts before the build plan is finalised. Cross-check notes are given per row.

### 12.1 Session 14: demo-blocking items

| ID | Decision | Cross-check |
|---|---|---|
| OWN-14.1 | **Bulk Problem import (v1).** One upload: a ZIP containing a `problems.csv` or `problems.xlsx` manifest (Problem fields: title, statement, difficulty, tags, limits, allowed languages, audience) plus one folder of paired `.in`/`.out` test files per Problem. **Maximum 100 Problems per file.** Every row and file is **fully validated before any record is created**: fields, limits (OWN-8.5, OWN-12.9), canonical language catalogue (OWN-2.3), audience and Section relationships, at least one visible test case (OWN-8.7). Creation is **atomic**: an invalid import creates nothing. Runs as a **background job** on the platform worker, with job status and a **downloadable row-by-row error report**. **Duplicate-import protection** through a mandatory idempotency key and a file-content hash. All imported Problems are created as **DRAFT only**; nothing is published, archived or restored by the import. **Permissions:** SUPER_ADMIN across Colleges and Departments (platform authorisation); HOD within the assigned College and Department; MANAGER only `SECTION_ONLY` Problems for their explicitly assigned Section(s), with no Department-wide or College-wide Problems and no publish/archive/restore; FINANCE_TEAM and STUDENT have no access. **The backend derives identity, College, Department and Section scope from the authenticated membership and never trusts scope or creator values in the ZIP or spreadsheet.** | Consistent with PROB-D01 (Manager Create/Update for SECTION_ONLY in assigned Section; only HOD/SUPER_ADMIN publish/archive/restore; no Finance access). No new privilege. Extends PROB-D12 (test case ZIP import). |
| OWN-14.2 | **Demo load-test target: 500 active users and 150 simultaneous submission requests.** Proposed infrastructure is **provisional** until realistic load testing confirms API performance, database capacity and Judge0 execution concurrency: API 2 tasks × 1 vCPU/2 GiB; RDS `db.t4g.medium` or larger; Judge0 on one compute-optimised host of ≥ 8 vCPU. | Extends OWN-5.4 / OWN-12.15 (bounded concurrency, per-College round-robin, p95 proven by test). |
| OWN-14.3 | **The planner produces a complete error-code catalogue** (code, HTTP status, safe message, endpoints) together with the OpenAPI contract in Step 2, for Product Owner approval. | Within ERR-D01–D04 envelope and HTTP mapping. |

### 12.2 Session 13: follow-ups

| ID | Decision | Cross-check |
|---|---|---|
| OWN-13.1 | "Remember me" is **7 days**, STUDENT only. | Confirms OWN-7.8 / amended AUTH-D08. |
| OWN-13.2 | **DEMO/TRIAL include all v1 features.** When one ends without conversion, the College becomes **read-only for 30 days** (users can log in and view; no new submissions or content), then **SUSPENDED**; all data is preserved; SUPER_ADMIN may extend. | Extends SUB-D41 / OWN-2.2; College and Subscription statuses stay independent (FSM-D03). |
| OWN-13.3 | Lowering a DEMO/TRIAL seat limit below current usage is **rejected (HTTP 409)**. | Same rule as OWN-7.1 allocations. |
| OWN-13.4 | **Only SUPER_ADMIN reactivates a DEACTIVATED User** (→ ACTIVE). Restoring an **ARCHIVED** User returns it to **DEACTIVATED**; reactivation is a separate, explicit step. | Complements OWN-7.10 (memberships). |
| OWN-13.5 | **Nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated.** | New safeguard; no conflict. |
| OWN-13.6 | **College creation keeps the adopted Module 2 workflow: SUPER_ADMIN onboarding, review, approval and explicit College creation.** A streamlined single administrative interface is acceptable, but **creation must not bypass approval**. | Preserves ORG-D11. Supersedes the Demo Pack's "SUPER_ADMIN creates a College directly" wording; OWN-2.4's College management stays, through this workflow. |
| OWN-13.7 | **Audit log pagination: default 50, maximum 100** (cursor-based, as in AUD-D12). Retention is defined separately (AUD-D10). | Confirms AUD-D12 as an approved exception to OWN-7.14. |
| OWN-13.8 | **Judge0 cleanup:** delete temporary execution data on the Judge0 server **only after results are safely persisted** in DEZOLVER; provide **fallback cleanup** for failed or interrupted executions. | Requires `ENABLE_SUBMISSION_DELETE` and an authorised delete call; complements OWN-2.8. |
| OWN-13.9 | Each published ProblemVersion **freezes its Section audience**; an audience-only change **automatically creates a new version** with unchanged content. | Consistent with PROB-D17 versioning and OWN-8.9 pinning. |
| OWN-13.10 | **Mandatory idempotency for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations; optimistic concurrency (version check, HTTP 409 on stale) for ordinary updates.** | Consistent with ERR-D05/D06 and ERR-D02 (409 stale). Extends OWN-3.7. |
| OWN-13.11 | **No GLOBAL audience for Labs and Assessments in v1** (same reasoning as OWN-3.6). | Amends LAB-D32 and the Assessment audience wording. |
| OWN-13.12 | "Max score ≤ 1,000" (OWN-9.6) applies **to Labs only**; Assessments remain percentage-based. | Clarifies OWN-9.6. |
| OWN-13.13 | **Round half up** for all 2-decimal values. | Matches LAB-D08, ASMT-D21; applies to EVAL-D18 and Module 11. |
| OWN-13.14 | **Renumber the duplicated Module 6 validation IDs** (`SUBMIT-V01–V15` defined twice): the §19 set moves to the next free numbers. | Mechanical; no behaviour change. |
| OWN-13.15 | A reopened ticket returns to **IN_PROGRESS** if it still has an assignee, otherwise **OPEN**. | Within TICKET-D01 statuses. |
| OWN-13.16 | Missing a resolution target **does not** set the escalation flag automatically; the ticket shows "beyond target"; escalation stays manual. | Consistent with OWN-10.12. |
| OWN-13.17 | **FINANCE_TEAM cannot send announcements.** | Consistent with OWN-10.10. |
| OWN-13.18 | **No data migration from the old application in v1** (clean start). | Consistent with OWN-1.1. |
| OWN-13.19 | Certificate template titles are **unique per Department**. | Amends CERT-D07 to match OWN-3.3. |
| OWN-13.20 | **Mandatory authenticator-app (TOTP) MFA for SUPER_ADMIN and FINANCE_TEAM before go-live**, with **secure recovery codes** and **backend enforcement**. **No login-as-another-user (impersonation) functionality in v1.** "Go-live" means before any real College or real Student data. | Amends AUTH-D07 (MFA no longer open-ended). **Narrows AUTH-D14**: the impersonation concept stays approved for a later version, but is not built in v1. |
| OWN-13.21 | The planner proposes **field-level defaults, validation rules and edge cases** for the remaining small details (contest title requiredness, Group Department transfer, member-field visibility, ticket resolution notes, name validation, SUPER_ADMIN profile page, session visibility) **in the build plan, for approval before implementation**. | Build-plan input. |

**All Session 1–14 questions are now decided.**

---

## 13. Decisions of 23 November 2026, second batch (Session 15)

Recorded from the Product Owner's approval of all ★ recommendations for Session 15, with the owner's implementation clarifications. **Section 13 wins over earlier sections** where they differ. These approvals **do not authorise implementation or SQL execution**; the build-plan and approval gates stay intact.

| ID | Decision | Cross-check |
|---|---|---|
| OWN-15.1 | **DEMO/TRIAL expiry applies to the Subscription, not the College.** At the end date the Subscription becomes read-only for 30 days, then SUSPENDED. **Extending = moving the Subscription end date** (SUPER_ADMIN, audited, with reason). **College status is unchanged.** | Clarifies OWN-13.2; keeps FSM-D03 and SUB-D15 (College and Subscription statuses independent). |
| OWN-15.2 | **Current usage = active seats + pending-invitation reservations.** No seat limit (DEMO/TRIAL limit or Department allocation) may be reduced below that combined count. | Clarifies OWN-13.3 and OWN-7.1; consistent with OWN-7.2 reservations. |
| OWN-15.3 | **Reactivating a Student is rejected while no seat is available** (HTTP 409 `SEAT_CAPACITY_EXCEEDED`); it succeeds once a seat becomes available. | Clarifies OWN-13.4 and OWN-7.10; seat rules OWN-7.2. |
| OWN-15.4 | **MFA recovery:** another active SUPER_ADMIN can reset the affected administrator's authenticator access through an **audited recovery process**; the user re-enrols. **10 single-use recovery codes per user**, shown once and stored hashed. **Recovery, code use, reset and device-replacement events are audited.** | Extends OWN-13.20; same dual-control principle as OWN-7.13. |
| OWN-15.5 | **Labs and Assessments: cross-College access is forbidden; a College-wide audience within the owning College is kept** (plus Department and Section audiences). The OWN-13.11 restriction does **not** remove College-wide access. | Clarifies OWN-13.11; amends LAB-D32 / ASMT-D06 wording accordingly. Course scope unchanged (COURSE-D07). |
| OWN-15.6 | **Bulk import job and error-report access:** the uploader, the HOD of that College and Department, and SUPER_ADMIN. One College + Department target per job. **A repeated upload of the same file (content hash) after a successful import is rejected** (HTTP 409 `DUPLICATE_IMPORT`, referencing the existing job); allowed again after a failed job. The idempotency key is valid 24 hours (ERR-D25). Atomic-import and idempotency requirements unchanged. | Extends OWN-14.1 and OWN-13.10. |
| OWN-15.7 | **Bulk import format:** ZIP **up to 100 MiB**; per Problem a folder with paired test files `01.in`/`01.out`, `02.in`/`02.out`… (order = number); a manifest **visible-cases column** listing visible case numbers (at least one); optional `statement.md` for long statements. **The complete archive and its structure are validated before any Problem is created**; an invalid import creates nothing. The exact format is written into the OpenAPI contract. | Extends OWN-14.1, OWN-8.5, OWN-8.7. |
| OWN-15.8 | **Manager manual Problem authoring is in the demo**, exactly per PROB-D01: create and update only SECTION_ONLY Problems and TestCases within the Manager's assigned Section(s); no publish, archive, restore or broader-scope Problems. | Consistent with PROB-D01; no new privilege. |
| OWN-15.9 | **Notification inbox: "load more" (cursor) pagination, 20 per page (maximum 100)**, as an explicit exception to OWN-7.14. API and UI behaviour consistent. | Confirms NOTIF-D08 as an approved exception. |
| OWN-15.10 | **Remove the stale RBAC statement that Managers can bulk-import Students.** RBAC reflects the approved Problem-import permissions (OWN-14.1, OWN-15.6, OWN-15.8). | Consistent with OWN-2.1 (no bulk Student import in v1). |

**All Session 1–15 questions are now decided.**

## 14. Decision of 24 November 2026: demo scope (Session 16)

| ID | Decision | Supersedes / updates |
|---|---|---|
| OWN-16.6 | **The demo includes the platform's main features in full:** Labs & Lab Scoring (Module 8), Assessments (Module 9), Groups (Module 10), Contests (Module 11), Certificates (Module 12) and Student Analytics (Module 16), each exactly as already specified and adopted, together with the notifications and audit events those specifications require (Modules 13 and 15, including the notification inbox, OWN-15.9) and the state rules and failure handling of Modules 17–18. **Build order is unchanged:** these features run student code through the submission → Judge0 → evaluation pipeline, so they are built after it; the demo is complete only when they are done. No adopted functional decision changes and no privilege is added. | Demo Pack §8 "Outside the demo slice" (these six removed from it); Architecture roadmap Phases 4–5 become part of the demo plan (roadmap §2a); OWN-5.2 demo API set expanded; the demo SQL must be extended from Target Schema Blueprint §7, §8 and §10 (not yet drafted). |
| OWN-16.7 | ~~**Course & Enrollment (Module 4) is in the demo**~~ **Superseded by OWN-16.24.**, as specified, so Labs can be assigned to Courses, Certificates can be issued for Course completion and Groups can link Course Problems. | Answers question 16.7; extends OWN-16.6. |
| OWN-16.24 | **Course & Enrollment (Module 4) is NOT in the demo** (owner, 24 Nov 2026); it is built after the demo. Consequences: Certificates in the demo come **from Contests only**; Group ↔ Course Problem links (GRP-F010) are not shown; how Labs work without a Course is question 16.25 (working assumption ★ A). | Supersedes OWN-16.7. |
| OWN-16.25 | **Labs are not linked to Courses**, in the demo and in the full product (owner, 24 Nov 2026; answers question 16.25 and goes beyond the demo). A Lab, like an Assessment, is created on its own and given to an audience in its College (Department, selected Sections, optionally Groups). The Course conditions of LAB-D14 (PUBLISHED Course, Course entitlement, CourseEnrollment, Course scope) are removed; a Lab attempt needs an active Student, an active College with a valid entitlement, an active Section in the Lab audience, and membership of a linked active Group when Groups are linked. Courses (after the demo) hold practice Problems only and never contain Labs. **Labs and Assessments are two separate features**, each shown with a short description of its purpose: a **Lab** is for lab exercises (lab Problems); an **Assessment** is for tests (class tests, exams and similar), created by the HOD or a Manager and optionally given to a Group. The platform does not force how staff use either one. Follow-ups: questions 16.26–16.30. | Answers 16.25 (option A, extended to v1). Amends LAB-D01, LAB-D05, LAB-D12, LAB-D14. |
| OWN-16.26 | **Labs and Assessments keep their different rules** (Lab: one Problem, due date, max score, no timer, unlimited attempts by default; Assessment: one or more Problems, timer, pass mark, 1 attempt by default). Owner's purpose statement: a Lab is for **solving lab Problems**, not for ranking. Whether Labs keep a score at all: question 16.31. | Answers 16.26 (A). |
| OWN-16.27 | **No "Lab problem" type.** Any Problem the staff can see may be used in a Lab; staff choose suitable Problems. The only reuse rule stays OWN-12.7 (Contest Problems hidden until the Contest is complete and released). | Answers 16.27 (A). |
| OWN-16.28 | **Problems are shared by Labs, Assessments and Contests.** An Assessment may use any Problem its creator can see, including a Contest's Problems **after** the Contest is complete and the HOD has released them (OWN-12.7). **There is no link between an Assessment and a Contest.** | Answers 16.28 (A). Clarifies OWN-12.7: a released Contest Problem may be used in Labs and Assessments as well as Practice. |
| OWN-16.29 | **Manager drafts, HOD publishes** for Labs and Assessments (unchanged: LAB-D01, ASMT-D01/D10). | Answers 16.29 (A). |
| OWN-16.30 | **An Assessment may be given to any number of Groups**, like a Lab. Groups narrow the audience: when Groups are linked, a Student must be an active member of **at least one** of them, in addition to the Section/Department checks. The single `groupId` becomes an AssessmentGroup link (one row per Group, part of the published revision). | Answers 16.30 (B). Amends ASMT-D06, ASMT-D07, ASMT-D32, ASMT-D33. |
| OWN-16.8 | **Support Tickets (Module 14) are built right after the demo**, not in it. | Answers question 16.8. |
| OWN-16.9 | **The demo runs on synthetic (dummy) data with internal testers.** A real College joins only after the go-live gates pass: MFA on (OWN-13.20), verified email sending (OWN-10.8), self-hosted Judge0 (OWN-1.5) and the privacy rules in force. | Answers question 16.9. |
| OWN-16.13 | **Manager Student actions in the demo:** within the Manager's assigned Section(s) only, a Manager can **add** Students and **remove** Students, and can **view** a Student's profile. A Manager **cannot edit** a Student's profile. Exact meaning of "add" and "remove" is question 16.21; whether the same rule replaces AUTH-D12 for v1 is question 16.22. | Narrows AUTH-D12 for the demo (AUTH-D12 allowed Managers to edit Student details). |
| OWN-16.15 | **Analytics definitions are kept simple** (replaces the OWN-11.5 candidates): **Active Student** = a Student whose membership is currently ACTIVE; **Inactive Student** = SUSPENDED or ENDED; **Solved** = the Student has at least one finalised submission of the Problem that passed all test cases (ACCEPTED), counted once per Problem; **time period** = the Student's whole time on the platform (no academic-term setting). No other analytics definitions are required for the demo. | Replaces the OWN-11.5 candidate definitions ("logged in within 30 days", "current academic term"). |
| OWN-16.16 | **Notifications are not in the demo; they are built in v1 after the demo.** This covers the notification catalogue (OWN-10.9), in-app notices, the notification inbox (OWN-15.9) and reminders. Whether account emails (invitation link, password reset, email-change link) still go out in the demo is question 16.23. | Amends OWN-16.6 (which had included Module 13 notifications and the inbox). |
| OWN-16.17 | **Demo audit coverage: the main events, grouped by area, not every single action.** Areas: accounts and security, organisation and people, seats and entitlement, Problems and content, submissions and rejudge, Groups, Courses, Labs, Assessments, Contests, Certificates, and major errors and denied actions. The draft list is [DEMO-AUDIT-EVENT-LIST.md](DEMO-AUDIT-EVENT-LIST.md) (for approval). Selective fail-closed (OWN-3.1) and "no secrets in audit" are unchanged. | Scopes the OWN-11.3 manifest for the demo. |
| OWN-16.18 | **Write the demo SQL for the main features** (Courses, Groups, Labs, Assessments, Contests, Certificates, Analytics) from the Target Schema Blueprint, as a draft for review; not executed. | Follow-up to OWN-16.6. |
| OWN-16.19 | **An OpenAPI contract is drafted for all demo screens** (the planner's Step 2 output, OWN-5.2), for approval. | Confirms OWN-5.2 for the full demo scope. |
| OWN-16.20 | **Frontend design input comes from the owner at build time:** the Figma prototype/template and screen descriptions are provided when the frontend is built. No screen designs are drafted before then. | Refines OWN-5.1 / OWN-12.14 timing. |

Still open in Session 16: 16.1–16.5, 16.10, 16.11, 16.12, 16.14, 16.21–16.23 and 16.31. Not yet confirmed by the owner: the state-transition catalogue draft, engineering standards and the test data plan.
