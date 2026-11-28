# DEZOLVER: Project Overview

> **One document to understand the whole project:** what DEZOLVER is, every function it has, how it is architected, and what it runs on.
> Written for anyone (team members, college stakeholders, new developers), in plain language. Details live in the source documents linked in [Section 10](#10-where-to-find-the-details); **if this overview ever differs from them, the source documents win.**
> Prepared 24 November 2026 from the repository's specification, architecture and infrastructure folders.

---

## 1. What is DEZOLVER?

DEZOLVER is an **online coding and learning platform for colleges**. A college uses it to teach programming, give coding practice and lab work, run coding exams (Assessments) and coding competitions (Contests), and track student progress.

Students write code in the browser. DEZOLVER runs that code safely on a separate code-execution engine called **Judge0**, checks it against **test cases** (some visible to the student, some hidden), and gives a score.

**Multi-tenant** means many colleges share one platform, but each college's data is completely separate from every other college's.

Everything is organised as a hierarchy:

**College → Department → Section → Students**
(for example: *ABC Engineering College → Computer Science → Section A → students*)

### The five roles

| Role | Who it is | What they mainly do |
|---|---|---|
| **SUPER_ADMIN** | The DEZOLVER platform team (Dezprox) | Onboard and manage Colleges, subscriptions, platform settings; full oversight |
| **FINANCE_TEAM** | A College's finance/administration staff | Billing, seats, creating HOD and Manager accounts in their College; **no access to Student details** |
| **HOD** (Head of Department) | Academic head of a Department | Manages the Department: Sections, Students, Problems, Courses, Labs, Assessments, Contests, certificates |
| **MANAGER** | Faculty/coordinator assigned to one or more Sections | Works within assigned Sections like an HOD (OWN-16.40): creates and **publishes** Section-only Problems, Labs, Assessments and Contests for their Sections; Groups where assigned; student follow-up |
| **STUDENT** | A learner | Practises, solves Labs, takes Assessments, joins Contests, sees own results and certificates |

---

## 2. How to read this document, and project status

- **Section 3:** all 18 modules on one page. **Section 4:** every function, module by module. **Section 5:** platform-wide rules. **Sections 6–7:** architecture and infrastructure. **Section 8:** what the demo contains. **Section 9:** glossary. **Section 10:** links to details.
- IDs like `AUTH-F001` (functions), `PROB-D12` (decisions) or `OWN-8.5` (Product Owner decisions) let you find the full detail in the source documents.
- **Status:**
  - **Specification stage.** Nothing is built yet; the documents are **not yet implementation-ready**.
  - All Product Owner decisions so far (Sessions 1–15, and the Session 16 decisions OWN-16.6 … OWN-16.31 on the demo scope, Labs and Assessments) are recorded in the [decision baseline addendum](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) and the [11 Nov baseline](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md).
  - Next is Step 2: an AI planner produces the build plan. See [BUILD-READINESS](BUILD-READINESS/README.md).
- **Size of the specification:** 18 modules, **325 functions**, about 2,700 QA test cases, about 700 adopted decisions.

---

## 3. The platform at a glance

| # | Module | In one line | In the demo? |
|---|---|---|---|
| 1 | Authentication & User Lifecycle | Login, sessions, invitations, user accounts, roles, MFA | ✅ Yes |
| 2 | College / Department / Section | Onboarding and managing the organisation hierarchy | ✅ Yes |
| 3 | Subscription & Seats | Plans, DEMO/TRIAL, seats, invoices, payments | ✅ Partly (DEMO/TRIAL entitlement and seats; PAID billing after the demo) |
| 4 | Course & Enrollment | Courses, their Problems, and which students are enrolled | ⏳ After the demo (OWN-16.24) |
| 5 | Problem Management | Coding problems, test cases, versions, bulk import | ✅ Yes |
| 6 | Code Submission & Judge0 | Accepting student code and running it on Judge0 | ✅ Yes |
| 7 | Test Case Evaluation | Checking results against test cases, scoring, verdicts | ✅ Yes |
| 8 | Labs & Lab Scoring | Lab exercises: students solve a lab Problem (not part of any Course) | ✅ Yes: **main feature** |
| 9 | Assessments | Timed coding tests: class tests, exams (not part of any Course) | ✅ Yes: **main feature** |
| 10 | Groups | Groups of students for targeting activities | ✅ Yes: **main feature** |
| 11 | Contests | Coding competitions with leaderboards | ✅ Yes: **main feature** |
| 12 | Certificates | Certificate templates, issuing, public verification | ✅ Yes: **main feature** |
| 13 | Notifications | In-app notices and emails | ⏳ v1, after the demo (OWN-16.16); account emails only (invitation, password reset, email change) via SES (OWN-16.23) |
| 14 | Support Tickets | Help-desk tickets | ⏳ Right after the demo (OWN-16.8) |
| 15 | Audit Logging | Tamper-resistant record of sensitive actions | ✅ Yes: the main events of every demo area (OWN-16.17); the audit viewer screen comes after the demo (OWN-16.12) |
| 16 | Student Analytics | Progress, dashboards, statistics | ✅ Yes: **main feature** |
| 17 | Functional State Machines | The allowed status changes of every entity | ✅ Applies to everything built |
| 18 | Edge Cases & Failure Handling | Errors, retries, rate limits, outages | ✅ Applies to everything built |

**Demo scope (decision OWN-16.6, 24 November 2026):** Labs, Assessments, Groups, Contests, Certificates and Student Analytics are the platform's main features, and the demo includes all of them in full, exactly as specified. They are built **after** the submission and Judge0 pipeline, because students' Lab, Assessment and Contest code runs through it. **Courses are not in the demo** (OWN-16.24), so Certificates come from Contests only and Labs reach Students through their own audience (OWN-16.25). The demo uses **dummy data with internal testers** (OWN-16.9). The build order is in [Section 6.6](#66-deployment-environments-and-roadmap).

---

## 4. All functions, module by module

Each module has a short overview of what it does and the key rules to know, then a table of **every function**. "Who" is the main actor; *System* means it happens automatically.

### 4.1 Module 1: Authentication & User Lifecycle

**What it is:** Who can log in and what they can do. Covers sign-in, sessions, user accounts, roles and scope, account status, credentials, MFA and session management.

**Key rules:**
- Email is mandatory and globally unique. New users are **invited** (7-day single-use link; accepting it also verifies the email). There is no bulk Student CSV import in v1.
- A **User** is global; a **Membership** gives the role and scope in one College. Membership statuses: PENDING / ACTIVE / SUSPENDED / ENDED.
- Access token 15 min; rotating refresh cookie. Admin-class roles (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER) time out after 30 min idle; students may use 7-day remember-me.
- TOTP MFA mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live (10 recovery codes; reset by another SUPER_ADMIN, audited). No impersonation in v1. Nobody can deactivate or demote themselves.
- Optional register/roll number per College. If an email already exists in another College, the same identity gets a new membership; other Colleges are never revealed.
- **Managers and Students (demo, OWN-16.13):** in assigned Sections a Manager can add Students (invite one at a time) and remove them from the Section only (reversible, history kept, audited), and view their profiles, but cannot edit them (OWN-16.21). The same rule applies in v1 and replaces AUTH-D12 (OWN-16.22).

**Functions (16):** [full specification](FUNCTIONAL-SPECIFICATION/1.%20Authentication%20%26%20User%20Lifecycle/README.md)

| ID | Function | Who |
|---|---|---|
| AUTH-F001 | Sign in / establish identity | Any user with ACTIVE status |
| AUTH-F002 | Resolve authorization context and protect resources | System |
| AUTH-F003 | Sign out / end current session | User |
| AUTH-F004 | Refresh/renew session | System/user |
| AUTH-F005 | View/list user records | SUPER_ADMIN, Finance, HOD, Manager, Student |
| AUTH-F006 | Create/provision user | User/System |
| AUTH-F007 | Update user record | SUPER_ADMIN, Finance/HOD/Manager within scope |
| AUTH-F008 | Assign/change role and organization scope | User/System |
| AUTH-F009 | Change account status | User/System |
| AUTH-F010 | View/update own profile and settings | User/System |
| AUTH-F011 | Credential setup, change, recovery, and verification | User (own credential); second active SUPER_ADMIN for SUPER_ADMIN recovery |
| AUTH-F012 | MFA enrollment, challenge, and recovery | Account holder; mandatory for SUPER_ADMIN and FINANCE_TEAM |
| AUTH-F013 | View/manage sessions | Every user (own sessions, AUTH-D19); SUPER_ADMIN Security / Sessions |
| AUTH-F014 | Audit authentication/account/security actions | System; audit readers per RBAC |
| AUTH-F015 | Impersonation session handling (**not in v1**, OWN-13.20) | SUPER_ADMIN |
| AUTH-F016 | Remove user from active use (deactivate/archive; no permanent deletion) | User/System |


### 4.2 Module 2: College / Department / Section Management

**What it is:** The organisation hierarchy: College onboarding, Colleges, Departments, Sections, and placing staff and students in them.

**Key rules:**
- A College is created **only through onboarding → review → approval → create** (one streamlined admin screen is fine, but no bypass).
- FINANCE_TEAM creates HOD and Manager accounts and assigns HODs to Departments; the **HOD assigns Managers to Sections**.
- A Student may start without a Section; once assigned, exactly one active Department + Section per College. Transfers keep history.
- HODs and Managers get **in-app** notices when their assignment changes (no email). Lists: 20 per page by default, maximum 100.

**Functions (20):** [full specification](FUNCTIONAL-SPECIFICATION/2.%20College%20-%20Department%20-%20Section%20Management/README.md)

| ID | Function | Who |
|---|---|---|
| ORG-F001 | Create / capture College onboarding record | SUPER_ADMIN |
| ORG-F002 | View onboarding records and details | SUPER_ADMIN |
| ORG-F003 | Review onboarding record | SUPER_ADMIN |
| ORG-F004 | Create College from an approved onboarding record | SUPER_ADMIN |
| ORG-F005 | List and view Colleges | SUPER_ADMIN; scoped Finance/HOD view where allowed |
| ORG-F006 | Update College details | SUPER_ADMIN |
| ORG-F007 | Change College status | SUPER_ADMIN |
| ORG-F008 | Create Department under College | SUPER_ADMIN |
| ORG-F009 | View/list Department and organization hierarchy | SUPER_ADMIN/Finance/HOD by scope |
| ORG-F010 | Update Department details | SUPER_ADMIN; HOD name/code only |
| ORG-F011 | Delete Department | SUPER_ADMIN |
| ORG-F012 | Create Section under Department | SUPER_ADMIN; assigned HOD |
| ORG-F013 | View/list Sections | SUPER_ADMIN/HOD/Finance/Manager by scope |
| ORG-F014 | Update Section details | SUPER_ADMIN; assigned HOD |
| ORG-F015 | Delete Section | SUPER_ADMIN; assigned HOD |
| ORG-F016 | Assign or change Department HOD | SUPER_ADMIN; FINANCE_TEAM within its College |
| ORG-F017 | Validate user organization placement (Module 1 interface) | Module 1 user provisioning/update with Module 2 constraints |
| ORG-F018 | Resolve and filter organization hierarchy by actor scope | System / authorized actor |
| ORG-F019 | Validate parent-child relationships and prevent cross-scope writes | System |
| ORG-F020 | Handle College status and hierarchy impact | SUPER_ADMIN / system |


### 4.3 Module 3: Subscription & Seat Management

**What it is:** Commercial side: plans, subscriptions, DEMO/TRIAL, seats, quotes, invoices and payments.

**Key rules:**
- **DEMO and TRIAL** entitlements can be granted by SUPER_ADMIN without payment. At the end date the **Subscription** becomes read-only for 30 days, then suspended; College status is unchanged. Extending means moving the end date.
- A **seat** is used when a Student membership becomes ACTIVE. Capacity is checked at **invitation time**, counting pending invitations. Suspended students keep their seat.
- Department seat allocation is an **optional cap** set by Finance. No limit can be lowered below active seats + pending invitations (409).
- A paid subscription follows plan → quote → invoice → payment → seat allocation. FINANCE_TEAM sees College-level seat counts, never Student details.

**Functions (24):** [full specification](FUNCTIONAL-SPECIFICATION/3.%20Subscription%20%26%20Seat%20Management/README.md)

| ID | Function | Who |
|---|---|---|
| SUB-F001 | View and manage Plan catalogue | SUPER_ADMIN |
| SUB-F002 | Configure DEFAULT/CUSTOM plan selection | SUPER_ADMIN; FINANCE_TEAM request/select |
| SUB-F003 | View College subscription | SUPER_ADMIN/FINANCE_TEAM |
| SUB-F004 | Create subscription | SUPER_ADMIN/FINANCE_TEAM |
| SUB-F005 | Update subscription | SUPER_ADMIN; FINANCE_TEAM limited requests |
| SUB-F006 | Change subscription status | System/SUPER_ADMIN |
| SUB-F007 | View active period and renewal dates | SUPER_ADMIN/FINANCE_TEAM |
| SUB-F008 | Renew subscription | FINANCE_TEAM/SUPER_ADMIN |
| SUB-F009 | Apply grace period | System/SUPER_ADMIN override |
| SUB-F010 | Suspend or cancel subscription | System/SUPER_ADMIN; FINANCE_TEAM request |
| SUB-F011 | Create/view/update PricingQuote | SUPER_ADMIN; FINANCE_TEAM request/view |
| SUB-F012 | Calculate quote amounts | System/SUPER_ADMIN configures rules |
| SUB-F013 | Buy More Seats | FINANCE_TEAM/SUPER_ADMIN |
| SUB-F014 | View and reconcile College/Department seats | SUPER_ADMIN/FINANCE_TEAM; HOD summary |
| SUB-F015 | Allocate seats to Department | FINANCE_TEAM; SUPER_ADMIN override |
| SUB-F016 | Determine seat usage | System from Module 1 membership event |
| SUB-F017 | Generate and manage Invoice | System/SUPER_ADMIN |
| SUB-F018 | View/download Invoice | SUPER_ADMIN/assigned FINANCE_TEAM |
| SUB-F019 | Initiate or record PaymentTransaction | FINANCE_TEAM/SUPER_ADMIN/gateway |
| SUB-F020 | Process payment result and reconciliation | Verified gateway/SUPER_ADMIN/system |
| SUB-F021 | Link payment, invoice, quote, and subscription | System |
| SUB-F022 | Enforce billing/seat scope | SUPER_ADMIN/FINANCE_TEAM |
| SUB-F023 | Apply subscription access gating | System |
| SUB-F024 | Audit billing/subscription changes | System/Module 15 |


### 4.4 Module 4: Course & Enrollment

**What it is:** Courses: content containers that group Problems, are assigned to Sections, and track student enrollment and completion. **Built after the demo** (OWN-16.24). Courses hold practice Problems only; **Labs are never part of a Course** (OWN-16.25).

**Key rules:**
- Students are enrolled **automatically through their Section** (adopted option).
- Courses and Practice always use the **latest published** Problem version. Draft Problems can be attached but stay hidden until published.
- Academic batch is **not used in v1**; targeting uses College → Department → Section (and Groups for activities).

**Functions (25):** [full specification](FUNCTIONAL-SPECIFICATION/4.%20Course%20%26%20Enrollment/README.md)

| ID | Function | Who |
|---|---|---|
| COURSE-F001 | List and view Courses | Authorised staff/Student |
| COURSE-F002 | Create Course | SUPER_ADMIN/HOD; Manager SECTION_ONLY own Section |
| COURSE-F003 | Update Course metadata | SUPER_ADMIN/HOD; Manager own Section |
| COURSE-F004 | Archive/delete/restore Course | SUPER_ADMIN/HOD |
| COURSE-F005 | Publish/change Course status | SUPER_ADMIN/HOD |
| COURSE-F006 | Set Course scope | SUPER_ADMIN/HOD; Manager SECTION_ONLY |
| COURSE-F007 | Assign Course to Section | SUPER_ADMIN/HOD; Manager own Section |
| COURSE-F008 | Remove Course-Section assignment | SUPER_ADMIN/HOD; Manager own Section |
| COURSE-F009 | View Course Section assignments | Permitted staff/Student |
| COURSE-F010 | Attach Problem to Course | SUPER_ADMIN/HOD; Manager own Section |
| COURSE-F011 | Remove Problem from Course | SUPER_ADMIN/HOD; Manager own Section |
| COURSE-F012 | View Course Problems | Permitted staff/Student |
| COURSE-F013 | Student My Courses | Student |
| COURSE-F014 | Open Course details/content | Authorized staff/enrolled Student |
| COURSE-F015 | View Course enrollment list/details | HOD/Manager/SUPER_ADMIN; Student own |
| COURSE-F016 | Create/assign enrollment | System automation |
| COURSE-F017 | Automatic Section enrollment (Option A adopted) | System |
| COURSE-F018 | Student self-enrollment (see Module 4 decisions; automatic Section enrollment is the adopted model) | Student |
| COURSE-F019 | Withdraw/remove/re-enroll | Authorized staff/system |
| COURSE-F020 | View enrollment/completion state | Student/staff in scope |
| COURSE-F021 | Determine Course completion and set completedAt | HOD verification |
| COURSE-F022 | Search/filter/sort/paginate Courses | Authorised staff/Student |
| COURSE-F023 | Subscription/seat eligibility | Authorised staff/Student |
| COURSE-F024 | Read GroupCourseProblem | Authorised staff/Student |
| COURSE-F025 | Preserve Course/enrollment history | System/authorized staff |


### 4.5 Module 5: Problem Management

**What it is:** Coding Problems: statements, limits, languages, test cases, publishing and versions, visibility, and bulk import.

**Key rules:**
- **Draft test cases** live on the Problem. **Publishing** creates an **immutable ProblemVersion** with a copy of all test cases. Changes always go through a new version. An audience-only change also creates a new version automatically.
- Publish needs complete fields, at least one language (C++, Java, JavaScript, Python) and **at least one visible test case**.
- Limits:<br>- ≤ 50 test cases; ≤ 1 MiB input and ≤ 1 MiB expected output per case; ≤ 10 MiB per version<br>- statement ≤ 64 KiB; ≤ 10 tags<br>- base time ≤ 5 s (language multiplier, max 15 s); memory 256,000 KB
- Audience: Department-wide or selected Sections of the owning College. No cross-College (GLOBAL) Problems and no Group targeting in v1. Problems are shared by Labs, Assessments and Contests (OWN-16.28). Contest Problems stay hidden from Practice, Courses, Labs and Assessments until the contest is complete and the HOD releases them; after release they may be used anywhere.
- **Bulk Problem import:**<br>- ZIP ≤ 100 MiB with a `problems.csv`/`.xlsx` manifest and per-Problem folders of `01.in`/`01.out` test files, a visible-cases column and an optional `statement.md`; up to 100 Problems<br>- everything is validated first, then all-or-nothing creation as **DRAFT**; runs in the background with a downloadable error report; duplicate-file and idempotency protection<br>- who: SUPER_ADMIN; HOD in their Department; Manager only Section-only Problems in their Section<br>- the import itself never publishes; a Manager then publishes their own Section-only Problems (OWN-16.40)

**Functions (26):** [full specification](FUNCTIONAL-SPECIFICATION/5.%20Problem%20Management/README.md)

| ID | Function | Who |
|---|---|---|
| PROB-F001 | List and view Problem records | Authorised staff |
| PROB-F002 | Create Problem | SUPER_ADMIN/HOD; Manager scoped |
| PROB-F003 | Update Problem metadata | SUPER_ADMIN/HOD; Manager scoped |
| PROB-F004 | Set College and Department ownership (academic batch **not used in v1**) | Authorised staff |
| PROB-F005 | Set scope and public visibility | SUPER_ADMIN/HOD; Manager Section-limited |
| PROB-F006 | Publish/unpublish/lifecycle transition | SUPER_ADMIN/HOD; Manager own Section-only (OWN-16.40) |
| PROB-F007 | Archive/restore Problem | SUPER_ADMIN/HOD; Manager own Section-only (OWN-16.40) |
| PROB-F008 | Edit Problem statement/content | Authorised staff |
| PROB-F009 | Manage difficulty and tags | Authorised staff |
| PROB-F010 | Configure languages and resource limits | Authorised staff |
| PROB-F011 | Create TestCase | Authorised staff |
| PROB-F012 | Update TestCase | Authorised staff |
| PROB-F013 | Delete TestCase | HOD/SUPER_ADMIN; Manager scoped |
| PROB-F014 | Reorder TestCases | Authorised staff |
| PROB-F015 | Set hidden/visible classification | Authorised staff |
| PROB-F016 | Student Practice Problems discovery | Student |
| PROB-F017 | Access Problem through Course | Eligible Student/staff |
| PROB-F018 | Access Problem through Lab | Eligible participant/staff |
| PROB-F019 | Access Problem through Assessment | Eligible attempt/staff |
| PROB-F020 | Access Problem through Contest | Eligible participant/staff |
| PROB-F021 | Search/filter/sort/paginate | Authorized staff/Student |
| PROB-F022 | View Problem-linked submission history | HOD/Manager/SUPER_ADMIN; Student own |
| PROB-F023 | Preserve historical submission/evaluation meaning | System |
| PROB-F024 | Audit and notification integration | System |
| PROB-F025 | Enforce visibility across tenant/activity boundaries | Authorised staff |
| PROB-F026 | Bulk Problem import (ZIP with manifest) | SUPER_ADMIN; HOD in Department; Manager SECTION_ONLY in assigned Sections |


### 4.6 Module 6: Code Submission & Judge0

**What it is:** Accepting student code and running it on Judge0: validation, duplicate protection, queueing, Judge0 calls, status tracking, history, rejudge and retention.

**Key rules:**
- The client sends the Problem version it loaded. Practice/Course submissions get **409 "Problem updated, please reload"** if it changed; Labs/Assessments/Contests use their pinned version.
- Source code ≤ 100 KiB. Idempotency-Key required (24 h). Submission, run and queue entry are saved in one transaction, then **202**.
- **PostgreSQL queue**, round-robin per College, bounded concurrency. Deadlines: 120 s per case once processing starts; 15 min hard cap. Judge0 failures get **one automatic recovery run**, never count as an attempt, never Wrong Answer.
- Rejudge is SUPER_ADMIN-only, with a reason: it creates a new run and keeps history. Results reach the browser by **polling**. "Run with custom input" is deferred. Plagiarism detection is out of scope in v1. Judge0 data is deleted after results are saved.

**Functions (25):** [full specification](FUNCTIONAL-SPECIFICATION/6.%20Code%20Submission%20%26%20Judge0/README.md)

| ID | Function | Who |
|---|---|---|
| SUBMIT-F001 | Initiate formal code submission | Student |
| SUBMIT-F002 | Authenticate and authorize submission | System |
| SUBMIT-F003 | Validate activity and Problem eligibility | System + activity owner |
| SUBMIT-F004 | Validate source code and language | System |
| SUBMIT-F005 | Enforce attempt and resubmission rules | System |
| SUBMIT-F006 | Persist submission record | System |
| SUBMIT-F007 | Prevent duplicate Submit requests | System |
| SUBMIT-F008 | Enqueue execution job | System |
| SUBMIT-F009 | Resolve language mapping | System |
| SUBMIT-F010 | Build Judge0 execution request | System |
| SUBMIT-F011 | Submit execution request to Judge0 | System |
| SUBMIT-F012 | Store and correlate Judge0 references | System |
| SUBMIT-F013 | Track processing and submission state | System |
| SUBMIT-F014 | Handle Judge0 and queue failures | System/Operations |
| SUBMIT-F015 | Retrieve submission status and result | Student/staff |
| SUBMIT-F016 | Enforce submission ownership and staff scope | System |
| SUBMIT-F017 | List submission history and attempts | Student/staff |
| SUBMIT-F018 | Deliver completion updates (REST polling; no WebSocket in v1) | System |
| SUBMIT-F019 | Re-evaluate an existing submission | Authorized staff |
| SUBMIT-F020 | Cancel pending submission (privileged, before hand-off to Judge0 only) | Student/staff |
| SUBMIT-F021 | Run code with custom input (**deferred, not in v1**) | Student |
| SUBMIT-F022 | Apply rate limits and execution capacity controls | System |
| SUBMIT-F023 | Serialize result/output safely | System |
| SUBMIT-F024 | Emit grading and audit integration events | System |
| SUBMIT-F025 | Retain and archive submission history | System/admin |


### 4.7 Module 7: Test Case Evaluation

**What it is:** Grading: running every test case, mapping Judge0 statuses to verdicts, scoring, masking hidden data, and storing results.

**Key rules:**
- All test cases weigh the same. Score = passed ÷ total × 100, **2 decimals, round half up**, stored as the official value.
- Output is compared by Judge0's built-in comparison only (no custom checkers in v1). There is no Memory-Limit verdict in v1 (Judge0 has none).
- **Student result screen:** verdict, score, compiler message, and full details (input, expected, actual, error; ≤ 16 KiB each) **only for visible cases**. Never hidden-case count or details.
- Rejudge keeps full history; a failed rejudge never erases the last good result.

**Functions (25):** [full specification](FUNCTIONAL-SPECIFICATION/7.%20Test%20Case%20Evaluation/README.md)

| ID | Function | Who |
|---|---|---|
| TEST-F001 | Resolve evaluation testcase set | Worker |
| TEST-F002 | Bind testcase set to Problem/run version | System |
| TEST-F003 | Build per-testcase Judge0 executions | Worker |
| TEST-F004 | Batch-submit executions | Worker |
| TEST-F005 | Correlate Judge0 tokens/results | Worker |
| TEST-F006 | Poll and collect execution statuses | Worker |
| TEST-F007 | Map Judge0 status to testcase result | Worker |
| TEST-F008 | Compare program output | System |
| TEST-F009 | Evaluate visible/sample testcases | Worker |
| TEST-F010 | Evaluate hidden testcases | Worker |
| TEST-F011 | Mask hidden testcase details | System |
| TEST-F012 | Persist raw JudgeRun data | Worker |
| TEST-F013 | Build TestCaseResult payload | Worker |
| TEST-F014 | Calculate aggregate score | Worker |
| TEST-F015 | Aggregate final verdict | Worker |
| TEST-F016 | Handle missing/incomplete results | Worker |
| TEST-F017 | Update aggregate submission result | Worker |
| TEST-F018 | Retrieve Student result | Student/API |
| TEST-F019 | Retrieve staff result | Staff/API |
| TEST-F020 | Rejudge submission | Authorized staff |
| TEST-F021 | Preserve rejudge execution history | System |
| TEST-F022 | Emit grading event | Worker/outbox |
| TEST-F023 | Apply testcase identity/order/version | System |
| TEST-F024 | Protect raw output and diagnostics | System |
| TEST-F025 | Monitor stuck evaluation | System |


### 4.8 Module 8: Labs & Lab Scoring

**What it is:** Graded lab exercises built on Problems: creation, scope, student submission, scoring, review and progress. A Lab is **not part of any Course** (OWN-16.25); it is given straight to a Department, Sections or Groups. The app shows Labs and Assessments as separate features, each with a short description of its purpose.

**Key rules:**
- Unlimited attempts by default (optional max ≤ 10); best finalised score counts. Operational failures never use an attempt.
- Audience: College-wide (SUPER_ADMIN only), Department or Sections of the owning College (no cross-College), optionally narrowed by Groups. Max score ≤ 1,000. Due date is inclusive; late policy is a hard cutoff by default, or "accept late, no penalty".
- Eligibility: active Student in an active Section of the Lab audience, plus membership of a linked Group when Groups are linked. No Course enrolment (OWN-16.25).
- Labs and Assessments keep different rules (OWN-16.26). A Lab is for solving lab Problems: its score is feedback for the Student and teacher on that Lab only and is never used for any ranking (OWN-16.31). Any Problem may be used in a Lab; there is no special "Lab problem" type (OWN-16.27).
- Manual score override is **disabled in v1**; rejudge is the only recomputation path. No Lab-level language narrowing.

**Functions (20):** [full specification](FUNCTIONAL-SPECIFICATION/8.%20Labs%20%26%20Lab%20Scoring/README.md)

| ID | Function | Who |
|---|---|---|
| LAB-F001 | List and filter Labs for staff | HOD/Manager/Admin |
| LAB-F002 | Create LabAssignment | HOD/Manager/Admin |
| LAB-F003 | Edit LabAssignment | HOD/Manager/Admin |
| LAB-F004 | Publish/archive Lab | Authorized staff |
| LAB-F005 | Configure Lab scope and GroupLab assignment | Authorized staff |
| LAB-F006 | List eligible Labs for Student | Student |
| LAB-F007 | View Lab details and associated Problem | Student/staff |
| LAB-F008 | Submit code for Lab Problem | Student |
| LAB-F009 | Create/link LabSubmission | System |
| LAB-F010 | Evaluate Lab submission via Judge0 | System |
| LAB-F011 | Convert evaluation to Lab score | System |
| LAB-F012 | Student view of submission history/result | Student |
| LAB-F013 | Staff review Lab submissions/performance | HOD/Manager |
| LAB-F014 | Record/display feedback | Staff/Student |
| LAB-F015 | Manual score adjustment (**disabled in v1**; rejudge only) | Authorized staff |
| LAB-F016 | Enforce dueDate and late policy | System/Student |
| LAB-F017 | Resolve Section/Group eligibility (no Course, OWN-16.25) | System |
| LAB-F018 | Track Lab progress/completion | Student/staff/system |
| LAB-F019 | Rejudge/re-evaluate and refresh Lab score | Staff/system |
| LAB-F020 | Preserve history and integrate audit/notifications | System |


### 4.9 Module 9: Assessments

**What it is:** Timed coding tests (class tests, exams and similar): setup, publishing, student attempts, deadlines, scoring, result release, integrity signals and reports. Not part of any Course or Contest; given to a Department, Sections and optionally any number of Groups. It may use any Problem, including a Contest's Problems once released (OWN-16.28).

**Key rules:**
- Coding-only, percentage-based. One or more Problems, equally weighted. Duration 5–480 min; 1 attempt by default (max 10); pass mark 50 % by default. Code **autosaves to the server every ~30 s** (never auto-submitted).
- **During the exam** students see only neutral statuses (received, queued, processing, completed) and permitted compiler errors. No verdict, pass/fail or score until results are released.
- A disrupted student can be granted **one extra attempt** (HOD, the Manager for own Sections, or SUPER_ADMIN; with reason, audited).
- Audience: College-wide (set by SUPER_ADMIN only, OWN-16.3), the owning Department or selected Sections, optionally narrowed by any number of Groups (OWN-16.30; no cross-College). Managers create **and publish** for their own Sections (OWN-16.40, replaces OWN-16.29).
- Result release: after close, per student (default); other options are immediate (safe details only) or released by staff. Manual score change is disabled in v1.

**Functions (22):** [full specification](FUNCTIONAL-SPECIFICATION/9.%20Assessments/README.md)

| ID | Function | Who |
|---|---|---|
| ASMT-F001 | View Assessment management list | SUPER_ADMIN, HOD, MANAGER |
| ASMT-F002 | Create Assessment draft | SUPER_ADMIN, HOD, MANAGER |
| ASMT-F003 | View/edit Assessment configuration | Authorized staff |
| ASMT-F004 | Add/remove/order Assessment Problems | Authorized staff |
| ASMT-F005 | Configure assignment and eligibility | Authorized staff |
| ASMT-F006 | Publish Assessment | Authorized staff |
| ASMT-F007 | Archive or reschedule Assessment (no CANCELLED status in v1, ASMT-D09) | Authorized staff |
| ASMT-F008 | Browse Student Assessments and details | STUDENT |
| ASMT-F009 | Start Assessment attempt | STUDENT |
| ASMT-F010 | Resume active workspace | STUDENT |
| ASMT-F011 | Submit code for an Assessment Problem | STUDENT |
| ASMT-F012 | Enforce deadline and expiry | System |
| ASMT-F013 | Process evaluation result | System |
| ASMT-F014 | Aggregate Assessment score and pass status | System |
| ASMT-F015 | Release and view Student results | Staff/STUDENT |
| ASMT-F016 | Review roster, attempts, and submissions | HOD/MANAGER/SUPER_ADMIN |
| ASMT-F017 | Re-evaluate submission | Authorized staff/system |
| ASMT-F018 | Adjust Assessment score (**disabled in v1**, ASMT-D28; rejudge only) | Authorized staff |
| ASMT-F019 | Collect/review integrity signals | System/staff |
| ASMT-F020 | Generate Assessment reports (read-only; **no CSV export in v1**) | Authorized staff |
| ASMT-F021 | Emit Assessment notification events | System |
| ASMT-F022 | Enforce attempt count and extra-attempt exceptions | System/staff |


### 4.10 Module 10: Groups

**What it is:** Groups of students used to target activities (Labs, Assessments, Contests; Course Problems once Courses exist).

**Key rules:**
- A Group may belong to a Section; Manager-created Groups contain only that Section's students. The HOD assigns Group Managers.
- A Lab or Assessment may be given to **several Groups**; a student must be in at least one of them, on top of the Section/Department audience (LAB-D05, OWN-16.30). Contests can also be linked to Groups for targeting (CON-D09).
- Students join by **invite code** (20 characters, 30-day expiry, revocable; max 10 joins/hour) or are **added directly/in bulk from a Section** by staff. A Group is never a team: attempts and scores stay individual.

**Functions (11):** [full specification](FUNCTIONAL-SPECIFICATION/10.%20Groups/README.md)

| ID | Function | Who |
|---|---|---|
| GRP-F001 | List and filter Groups | Admin/staff/student |
| GRP-F002 | View Group details | Staff/Student |
| GRP-F003 | Create Group | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F004 | Update Group metadata | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F005 | Activate/deactivate Group | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F006 | View/regenerate invite code | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F007 | Join Group by invite code | Student |
| GRP-F008 | Manage membership / leave Group | Staff/student self |
| GRP-F009 | Associate Group with Labs and Contests | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F010 | Associate Course Problems with Group (after the demo, with Courses) | SUPER_ADMIN/HOD/conditional Manager |
| GRP-F011 | View Group-linked activities and Assessments | Staff/member student |


### 4.11 Module 11: Contests

**What it is:** Coding competitions: setup, registration, submissions, scoring, ranking and leaderboards.

**Key rules:**
- Contest statuses: DRAFT → UPCOMING → LIVE → ENDED (plus CANCELLED/ARCHIVED). Students register themselves from publish until the end (unregister only before start); late joiners get no extra time. Free entry only in v1. Managers create and publish Contests for their own Sections only (OWN-16.40).
- **Scoring:** problem score = points weight × percent ÷ 100, using the student's **best attempt**. **No wrong-attempt penalty in v1.** Total = sum of problem scores.
- **Ranking:** total score (high to low), then earliest time that final score was reached; exact ties share a rank (1, 1, 3). The live leaderboard is "provisional"; results are finalised automatically when all runs finish, or by the HOD (or the Contest's Manager) 24 h after close.
- The full leaderboard (name, rank, score; never code) is visible only to the contest audience. Finance has no contest access. No platform-wide rating (ELO) in v1.

**Functions (24):** [full specification](FUNCTIONAL-SPECIFICATION/11.%20Contests/README.md)

| ID | Function | Who |
|---|---|---|
| CON-F001 | List and filter Contests | Staff/Student |
| CON-F002 | View Contest details | Staff/Student |
| CON-F003 | Create Contest | SUPER_ADMIN/HOD/conditional Manager |
| CON-F004 | Update Contest metadata and schedule | SUPER_ADMIN/HOD/conditional Manager |
| CON-F005 | Add/remove/reorder Contest Problems and weights | Authorized staff |
| CON-F006 | Contest lifecycle and status | Authorized staff/system |
| CON-F007 | Associate Group with Contest | Authorized staff |
| CPART-F001 | Discover contests | Student/Staff |
| CPART-F002 | Validate eligibility | Student/Staff |
| CPART-F003 | Join/register | Student/Staff |
| CPART-F004 | View/manage roster | Student/Staff |
| CPEN-F001 | Calculate penalty (**not applicable in v1**, no penalty) | — |
| CPEN-F002 | Recompute/reconcile penalty (**not applicable in v1**) | — |
| CRANK-F001 | Calculate ranks | System/Contest audience |
| CRANK-F002 | View leaderboard | System/Contest audience |
| CRANK-F003 | Publish/finalize standings | System/Contest audience |
| CSCORE-F001 | Calculate Problem score | System |
| CSCORE-F002 | Aggregate total score | System |
| CSCORE-F003 | Finalize/recompute score | System |
| CSUB-F001 | View Contest Problem | Student |
| CSUB-F002 | Submit code in Contest context | Student |
| CSUB-F003 | View submission history/result | Student |
| CTIE-F001 | Detect tied participants | System |
| CTIE-F002 | Resolve ties and assign ranks | System |


### 4.12 Module 12: Certificates

**What it is:** Certificate templates, issuing certificates (including bulk), student downloads and public verification.

**Key rules:**
- Status: PENDING → ISSUED (only after the PDF is stored) → REVOKED/EXPIRED; FAILED if generation fails.
- Templates are **Department-scoped**: 2–3 built-in A4 layouts edited by form (logo and signature uploads; no raw HTML); titles unique per Department.
- Issued manually by the HOD or SUPER_ADMIN, singly or in bulk from Course/Contest pages (contest: all with a valid score, or top N, after finalisation). **Demo: Contests only** (Courses are not in the demo). Public verification page `/verify/{code}` shows a partly masked name.

**Functions (9):** [full specification](FUNCTIONAL-SPECIFICATION/12.%20Certificates/README.md)

| ID | Function | Who |
|---|---|---|
| CERT-F001 | List and view Certificate Templates | HOD/Super Admin (no Manager access, CERT-D06) |
| CERT-F002 | Create Certificate Template | HOD/Super Admin |
| CERT-F003 | Update Certificate Template | HOD/Super Admin |
| CERT-F004 | Archive Certificate Template (**no hard delete**, CERT-D19) | Super Admin; HOD archive in Department |
| CERT-F005 | Preview/render Certificate Template | HOD/Super Admin |
| CERT-F006 | Issue/generate Certificate | HOD/Super Admin |
| CERT-F007 | View Student’s own Certificates | Student |
| CERT-F008 | Open/download Certificate PDF | Student owner; HOD/Super Admin in scope |
| CERT-F009 | Verify Certificate by code/QR | HOD/SUPER_ADMIN |


### 4.13 Module 13: Notifications

**What it is:** In-app notifications and transactional emails. **Not in the demo** (OWN-16.16); built in v1. In the demo only account emails go out: invitation link, password reset and email-change link, via Amazon SES (OWN-16.23).

**Key rules:**
- Email through **Amazon SES** (`no-reply@dezprox.com`). In-app inbox uses "load more", 20 per page. No WebSocket push in v1.
- HOD/Manager can send **in-app announcements** to their scope (Finance cannot). The full event → recipient → template catalogue is to be drafted for approval.
- Initial reminders: contest starts in 1 hour; assessment due in 24 hours.

**Functions (9):** [full specification](FUNCTIONAL-SPECIFICATION/13.%20Notifications/README.md)

| ID | Function | Who |
|---|---|---|
| NOTIF-F001 | List/view notifications | Finance/HOD/Manager/Student; Super Admin per RBAC |
| NOTIF-F002 | View notification detail | Recipient |
| NOTIF-F003 | Mark notification read/unread | Recipient only |
| NOTIF-F004 | Create notification record | System; HOD/Manager announcements |
| NOTIF-F005 | Update notification | Recipient/System |
| NOTIF-F006 | Delete notification | Recipient |
| NOTIF-F007 | Open notification link | Notification recipient |
| NOTIF-F008 | Student Dashboard notification area | Student |
| NOTIF-F009 | Event-driven notification creation/delivery | Recipient/System |


### 4.14 Module 14: Support Tickets

**What it is:** Help-desk tickets from students and staff.

**Key rules:**
- Statuses: OPEN, IN_PROGRESS, WAITING_FOR_REQUESTER, RESOLVED, CLOSED. Priority LOW/NORMAL/HIGH/URGENT.
- Resolution targets in business days: URGENT 1, HIGH 3, NORMAL 5, LOW 10 (College timezone, holiday calendar). Routing: ACADEMIC → HOD, BILLING → Finance, others → SUPER_ADMIN.
- Manual escalation is a flag plus history (no automatic escalation). A reopened ticket returns to IN_PROGRESS if assigned, else OPEN.

**Functions (13):** [full specification](FUNCTIONAL-SPECIFICATION/14.%20Support%20Tickets/README.md)

| ID | Function | Who |
|---|---|---|
| TICKET-F001 | Submit/create support ticket | Student; staff create permission per RBAC |
| TICKET-F002 | List/view requester’s own tickets | Student / requester |
| TICKET-F003 | View ticket detail and history | Requester / scoped staff |
| TICKET-F004 | Add ticket comment/reply | Requester / authorized staff |
| TICKET-F005 | Staff ticket queue/list and review | Finance/HOD/Manager/Super Admin |
| TICKET-F006 | Assign/reassign ticket | Authorized staff |
| TICKET-F007 | Update ticket status | Authorized staff/requester as approved |
| TICKET-F008 | Set/update category and priority | Requester at creation (LOW/NORMAL); staff after |
| TICKET-F009 | Request more information and respond | Staff/requester |
| TICKET-F010 | Resolve, close, or reopen ticket | Staff resolve; requester close/reopen; system auto-close |
| TICKET-F011 | Escalate ticket | RBAC-restricted staff |
| TICKET-F012 | HOD Ticket Verification | HOD |
| TICKET-F013 | Internal comments and notes | Staff |


### 4.15 Module 15: Audit Logging

**What it is:** A durable record of sensitive actions: who did what, to what, when, and with what outcome.

**Key rules:**
- Each entry has actor, target, scope, action, **outcome** (SUCCESS/FAILURE/DENIED/ERROR), request ID and limited metadata (≤ 8 KB).
- Privileged and security events **fail closed**. Readers see only their scope. Paging: 50 per page by default, maximum 100 ("load more"). Retention 3 years.
- Never stores passwords, tokens, source code or hidden test data. The demo records the main events of each area ([approved list](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md), OWN-16.17, OWN-17.16); the full v1 manifest follows.

**Functions (13):** [full specification](FUNCTIONAL-SPECIFICATION/15.%20Audit%20Logging/README.md)

| ID | Function | Who |
|---|---|---|
| AUD-F001 | Record a sensitive action | System/authorised readers |
| AUD-F002 | Resolve actor, subject, target, and request context | System/authorised readers |
| AUD-F003 | Query and list audit entries | System/authorised readers |
| AUD-F004 | Filter and search audit entries | System/authorised readers |
| AUD-F005 | Paginate and order audit results | System/authorised readers |
| AUD-F006 | View audit entry detail and metadata | System/authorised readers |
| AUD-F007 | Display recent audit activity on dashboard | System/authorised readers |
| AUD-F008 | View security and session events | System/authorised readers |
| AUD-F009 | Enforce audit access permission and scope | System/authorised readers |
| AUD-F010 | Handle audit write failures and durability | System/authorised readers |
| AUD-F011 | Redact and minimize sensitive audit metadata | System/authorised readers |
| AUD-F012 | Record authentication, session and MFA events (no impersonation in v1) | System/authorised readers |
| AUD-F013 | Retain, export, archive, or purge audit records | System/authorised readers |


### 4.16 Module 16: Student Analytics

**What it is:** Dashboards and statistics for students, staff and the platform.

**Key rules:**
- Analytics read finalised results only; operational failures are excluded. Comparisons covering fewer than 10 students are hidden for privacy. No CSV/XLSX export in v1.
- Definitions (OWN-16.15, kept simple): **active student** = membership currently ACTIVE, **inactive** = SUSPENDED or ENDED; **solved** = at least one submission that passed all test cases, counted once per Problem; **period** = the student's whole time on the platform (no term setting).
- Leaderboards are per contest only; no platform rating in v1.

**Functions (14):** [full specification](FUNCTIONAL-SPECIFICATION/16.%20Student%20Analytics/README.md)

| ID | Function | Who |
|---|---|---|
| ANA-F001 | View personal learning paths and progress | Per role (scoped) |
| ANA-F002 | View progress detail for a path | Per role (scoped) |
| ANA-F003 | Resolve next learning step | Per role (scoped) |
| ANA-F004 | Start, skip, or complete a room | Per role (scoped) |
| ANA-F005 | Aggregate room progress into path progress | Per role (scoped) |
| ANA-F006 | Display student dashboard KPIs and activity | Per role (scoped) |
| ANA-F007 | View assessment analytics | Per role (scoped) |
| ANA-F008 | View event/contest analytics | Per role (scoped) |
| ANA-F009 | View platform analytics and growth | Per role (scoped) |
| ANA-F010 | View faculty/cohort progress analytics | Per role (scoped) |
| ANA-F011 | View leaderboard / contest ranking | Per role (scoped) |
| ANA-F012 | View individual competitive standing | Per role (scoped) |
| ANA-F013 | Calculate and update platform rating (**not in v1**, no ELO) | Per role (scoped) |
| ANA-F014 | Protect and retain analytics (**no export in v1**) | Per role (scoped) |


### 4.17 Module 17: Functional State Machines

**What it is:** The rulebook of allowed status changes (state machines) for each kind of record: who can change a status, when, and what happens.

**Key rules:**
- Every transition declares the role, permissions, preconditions and side effects, and is checked on the server.
- Covers Colleges, contests, submissions, users and invitations, subscriptions, content, assessments, certificates, the outbox, tickets, billing, bulk-import jobs and MFA recovery.

**Functions (17):** [full specification](FUNCTIONAL-SPECIFICATION/17.%20Functional%20State%20Machines/README.md)

| ID | Function | Who |
|---|---|---|
| FSM-F001 | College lifecycle (legacy Tenant crosswalk) | System (owner module) |
| FSM-F002 | Contest lifecycle | System (owner module) |
| FSM-F003 | Contest participant registration | System (owner module) |
| FSM-F004 | Code submission, processing and evaluation verdict | System (owner module) |
| FSM-F005 | Learning path and room progress | System (owner module) |
| FSM-F006 | User and invitation lifecycle | System (owner module) |
| FSM-F007 | Subscription, invoice and payment lifecycle | System (owner module) |
| FSM-F008 | Content approval and version publishing | System (owner module) |
| FSM-F009 | Assessment and problem lifecycle | System (owner module) |
| FSM-F010 | Certificate credential | System (owner module) |
| FSM-F011 | Platform launch phase | System (owner module) |
| FSM-F012 | Transactional outbox dispatch | System (owner module) |
| FSM-F013 | AssessmentAttempt and result-release lifecycle | System (owner module) |
| FSM-F014 | SupportTicket lifecycle | System (owner module) |
| FSM-F015 | Plan, PricingQuote and PaymentRefund lifecycle | System (owner module) |
| FSM-F016 | Bulk Problem import job lifecycle | System (owner module) |
| FSM-F017 | MFA enrolment, recovery and reset lifecycle | System (owner module) |


### 4.18 Module 18: Edge Cases & Failure Handling

**What it is:** How the platform behaves when things go wrong: errors, retries, rate limits, outages, timeouts and recovery.

**Key rules:**
- Standard error format (code, safe message, request ID); standard HTTP statuses. A full error-code list comes with the API contract.
- Idempotency for duplicate-sensitive actions; optimistic concurrency (409) for edits; rate limits (429).
- Retries with backoff, failed-job store for review (90 days), outbox recovery, Judge0 timeout handling. Redis is not used initially (added only if load requires it).
- Demo load-test target: 500 active users / 150 simultaneous submissions.

**Functions (12):** [full specification](FUNCTIONAL-SPECIFICATION/18.%20Edge%20Cases%20%26%20Failure%20Handling/README.md)

| ID | Function | Who |
|---|---|---|
| ERR-F001 | Normalize errors into API response envelope | System |
| ERR-F002 | Correlate requests and expose health/readiness | System |
| ERR-F003 | Idempotency for mutation requests | System |
| ERR-F004 | Enforce API rate limits and quotas | System |
| ERR-F005 | Apply tenant fairness to background jobs | System |
| ERR-F006 | Dispatch outbox events and recover failures/DLQ | System |
| ERR-F007 | Redis outage and degraded mode (Redis **not used in v1**) | System |
| ERR-F008 | Handle database pool saturation and DB errors | System |
| ERR-F009 | Handle external service failure, timeout, retry and circuit breaker | System |
| ERR-F010 | Frontend API error, refresh and retry handling | System |
| ERR-F011 | Apply cross-module edge-case and partial-failure handling | System |
| ERR-F012 | Archive/purge resilience records safely | System |



---

## 5. Key rules across the whole platform

- **Tenant isolation:** a user only ever sees data in their own scope (College → Department → Section → own records). Scope is always worked out **on the server** from the logged-in membership, never trusted from the browser or an uploaded file.
- **Hidden test cases are never revealed** to students: not their content, count, order or results, in any screen, API, error, log or export.
- **Operational failures are never the student's fault:** if Judge0 or the system fails, the run is marked failed (one automatic retry); it is never "Wrong Answer" or 0%, and it never uses up an attempt.
- **Audit:** sensitive actions are recorded in the audit log. For privileged and security actions (role changes, account activation, seat/subscription changes, MFA recovery…), **if the audit record can't be saved, the action fails**. Other events are retried until saved. Passwords, tokens, source code and hidden test data are never written to the audit log.
- **Duplicate protection (idempotency):** submissions, payments, refunds, bulk imports and similar actions carry an *Idempotency-Key*, so a double-click or network retry never creates a duplicate. Ordinary edits use a *version* check: if someone else changed the record first, you get "409 – please reload".
- **Errors:** every error has the same shape: a code, a safe message and a request ID. No stack traces or internal details are ever shown. A full error-code list is produced in Step 2.
- **Rate limits** (requests per minute): 300 per logged-in user; 60 per IP when not logged in; certificate verification 20 per IP; Group join 10 per hour; tickets 10 per day; stricter limits on login and submissions. Too many requests → "429, try later".
- **Pagination:** lists show 20 rows by default (choices 20/50/100, maximum 100). Two approved exceptions use "load more": the **audit log** (50 per page, maximum 100) and the **notification inbox** (20 per page, maximum 100).
- **Accounts:**
  - Every user needs a verified email.
  - New users are **invited**: a 7-day, single-use link to set a password; accepting it also verifies the email.
  - Admin sessions expire after 30 minutes idle; students may use "remember me" for 7 days.
- **MFA (two-step login with an authenticator app)** is mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live, with 10 single-use recovery codes. A lost device is reset by another SUPER_ADMIN, audited. No "log in as another user" in v1.
- **Safeguards:** nobody can suspend, deactivate or demote themselves, and the last SUPER_ADMIN cannot be deactivated.
- **Scores:** percentages use **2 decimal places, rounded half up** (e.g. 2 of 3 = 66.67).
- **Data protection (India DPDP Act 2023):**
  - The College is the data owner; DEZOLVER processes data for it.
  - Access, correction and erasure requests are supported; erasure means anonymising personal details where the law allows.
  - Legal review is required before real students are onboarded.
- **Retention:** source code and raw run output are kept 3 years after a student graduates; scores and results follow institutional policy; audit logs 3 years. Colleges may keep data longer with a documented reason.
- **No hard delete:** records are archived, revoked or superseded, so history is never lost.
- **Real-time updates:** none in v1. Screens refresh by **polling** (checking every few seconds), not WebSockets.

---

## 6. Architecture

### 6.1 Technology stack (decided)

| Layer | Choice |
|---|---|
| Backend API | **NestJS + TypeScript** (a modular Node.js framework) |
| Database access | **Kysely** (typed SQL query builder) with **hand-written SQL migrations**; SQL is the single source of truth for the schema |
| Database | **PostgreSQL 17**: the only durable store (data, job queue, outbox, audit, rate limits) |
| Frontend | **React + Vite + TypeScript**, styled with **Tailwind CSS + shadcn/ui**; a single-page app served as static files |
| Code execution | **Judge0 CE** (official open-source build, pinned version) |
| Email | **Amazon SES**, sender `no-reply@dezprox.com` |
| Cloud | **AWS, Mumbai region (ap-south-1)** |
| Cache | **Redis deferred**; not used initially, added only if traffic requires it |
| Updates to the browser | **REST polling**; no WebSockets in v1 |

### 6.2 Overall shape: a "modular monolith"

- **One backend application** split internally into clear modules (the 18 modules above). Each module owns its own rules and data; modules talk through defined interfaces, not by reaching into each other's tables. This keeps it simple to run, while still allowing a module to be split out later if real load demands it.
- **Three running parts:**
  1. **API service:** handles every request from the browser; checks login, permissions and scope; saves data.
  2. **Submission worker:** takes queued code submissions, sends them to Judge0, collects results, and hands them to evaluation.
  3. **Platform worker:** background jobs such as emails/notifications, file scanning, certificate PDFs and bulk Problem imports.
- **Job queue in PostgreSQL.** Workers claim jobs safely with a short renewable lease; failed jobs are retried and parked for review after repeated failure. Claims rotate **round-robin between Colleges** (FIFO within a College) with **bounded concurrency**, so one busy College can't starve others and Judge0 is never flooded.
- **Transactional outbox:** when something important happens (e.g. "submission graded"), the event is saved in the same database transaction as the change itself, then delivered reliably to whoever needs it (notifications, analytics…). Nothing is lost if a worker crashes.

### 6.3 How a code submission works (the core flow)

1. The student clicks **Submit**. The browser sends the code, language and the Problem version it loaded, plus an Idempotency-Key.
2. The API checks login, membership, scope, entitlement/seat, Problem version (409 "Problem updated, please reload" if it changed), language, size and rate limits.
3. In **one transaction** the API saves the submission, a run record (status QUEUED) and a queue entry, then answers **202 Accepted**.
4. The **submission worker** claims the job, marks it RUNNING, and loads the exact pinned set of test cases (visible + hidden).
5. For **each test case** it sends one Judge0 execution (code + input + expected output + time/memory limits), stores the Judge0 token, and polls Judge0 for the result.
6. **Evaluation:** each case passes (Accepted) or fails (Wrong Answer, Time Limit, Compilation Error, Runtime Error). Score = passed ÷ total × 100, 2 decimals. Judge0 or system failures make the run *failed*, never a wrong answer.
7. Results, score, verdict and a "graded" outbox event are saved in **one transaction**. Judge0's copy of the data is then deleted (cleanup).
8. The browser, which has been **polling** (every 3 seconds, slowing to 10 seconds), shows the result. Hidden cases show no details.

```mermaid
flowchart LR
  S[Student browser] -->|Submit| API[API service]
  API -->|save + queue, one transaction| DB[(PostgreSQL 17)]
  W[Submission worker] -->|claim job| DB
  W -->|one run per test case| J[Judge0 CE on EC2]
  J -->|results| W
  W -->|score, verdict, outbox event| DB
  S -->|poll for result| API
```

**Limits:**
- Time: Problem base limit ≤ 5 s, multiplied per language (C++ ×1, Java ×2, JavaScript ×1, Python ×3), never above 15 s.
- Memory: 256,000 KB.
- Deadlines: 120 s per test case once processing starts; 15-minute hard cap per run.
- Problem size: ≤ 50 test cases; ≤ 1 MiB per input/output.
- Languages: C++, Java, JavaScript, Python.

### 6.4 Data architecture (highlights)

- PostgreSQL holds everything durable. Tenant safety is enforced by **composite foreign keys**, so a record can't point to another College's data.
- **Users are global; memberships carry the role and scope.** One person can belong to more than one College, with separate memberships.
- **Problems have drafts and immutable published versions.** Activities (Labs, Assessments, Contests) pin a version, so later edits never change a past exam. Practice and Courses use the latest published version.
- **Submissions keep history:** a submission is the student's attempt; each execution or rejudge is a separate *run*; each test case result is a *judge run*. Nothing is overwritten.

### 6.5 Security and multitenancy

- Every request goes through, in order:
  1. authentication
  2. role and permission
  3. tenant/scope check
  4. ownership check
  5. the action
  6. audit
- Access tokens last 15 minutes and are kept in browser memory. The refresh token is a secure, HttpOnly cookie with rotation; reuse of an old token is detected.
- Secrets live in AWS Secrets Manager, never in code. The Judge0 server is private and has no internet access for student code.

### 6.6 Deployment, environments and roadmap

- **Environments:** local development (Docker, PostgreSQL 17, public Judge0 with dummy data) → staging → production on AWS.
- **CI:** lint, type checks, tests and build on every change (GitHub Actions; detailed in the Step 2 engineering standards).
- **Demo plan** (all main features, OWN-16.6; full table in [roadmap §2a](ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md#2a-demo-plan-own-166-24-november-2026)):

  | Milestone | What is built | Shown when |
  |---|---|---|
  | D1 Foundations | Repository, CI, database migrations, login context, error format, audit and outbox plumbing | Architecture tests pass in CI |
  | D2 Organisation and people | Module 1, Module 2, Module 3 (DEMO/TRIAL and seats) | A College is onboarded through the UI; staff and Students are invited and active |
  | D3 Problems | Module 5: authoring, test cases, versions, bulk import | The HOD publishes a Problem |
  | D4 Code execution | Modules 6 and 7: submission, queue, Judge0, evaluation | A Student's code is judged and the result shown, hidden cases masked |
  | D5 Main activities | Groups (10), Labs (8), Assessments (9), Contests (11), each with its audit events | A Lab, an Assessment and a Contest each run end to end, with scores and the contest leaderboard |
  | D6 Results and insight | Certificates (12), Student Analytics (16) | Certificates are issued and verified; dashboards show finalised results |
  | D7 Demo acceptance | Load test and acceptance checklist | 500 active users and 150 simultaneous submissions handled (OWN-14.2) |

- **After the demo:** Support Tickets first (OWN-16.8); then Courses and Enrollment (OWN-16.24), Notifications (OWN-16.16) and PAID billing and payments; production readiness (backup drills, SLOs, audit tamper-proofing gate before the first paid College); service extraction only if measured load requires it.
- **Architecture phases** (same order): 0 decisions (done) → 1 foundations → 2 identity, organisation, subscription, Problems → 3 submission, Judge0, evaluation → 4 Labs, Assessments, Groups, Contests → 5 Certificates, Notifications, Audit, Analytics → 6 production readiness → 7 service extraction. Phases 1–5 are part of the demo, except Courses and Notifications.
- **Still awaiting formal sign-off:** ADR-001 (overall architecture shape) and ADR-010 (service extraction policy), by the sign-off owners below.

**Sign-off owners:**
- Product and final approval: Bharanidharan (CPO)
- Backend, Security and DevOps: Dinesh (CTO)
- QA: Mohan (COO)
- Platform SUPER_ADMINs: Agnel, Bharanidharan, Mohan, Dinesh

---

## 7. Infrastructure (AWS, Mumbai ap-south-1)

### 7.1 Components

| Component | AWS service | Purpose | Starter size → provisional demo size* |
|---|---|---|---|
| Frontend | S3 + CloudFront | Serves the React app as static files over HTTPS | n/a |
| Load balancer | Application Load Balancer | HTTPS entry point to the API | n/a |
| API service | ECS Fargate | Runs the NestJS API | 1 task × 0.5 vCPU/1 GiB → **2 tasks × 1 vCPU/2 GiB** |
| Submission worker | ECS Fargate | Runs queued submissions through Judge0 | 1 × 0.5 vCPU/1 GiB (scale on queue age) |
| Platform worker | ECS Fargate | Emails, files, certificates, bulk imports | 1 × 0.25 vCPU/0.5 GiB (likely too small for file scanning/PDF; to be load-tested) |
| Database | RDS PostgreSQL 17 | All durable data, queue, outbox, audit | db.t4g.small, 20 GiB (autoscale to 100) → **db.t4g.medium or larger** |
| Code execution | **Judge0 CE on EC2** (private subnet) | Runs student code in a sandbox | Type chosen by load test → **≥ 8 vCPU compute-optimised host** |
| File storage | S3 | Uploads, certificate PDFs, import files, error reports (private; pre-signed links) | n/a |
| Email | Amazon SES | Invitations, verification, notifications | n/a |
| Secrets | Secrets Manager | Database, Judge0, SES credentials | n/a |
| Monitoring | CloudWatch | Logs, metrics, alarms, dashboards | n/a |
| Cache | ElastiCache (Valkey) | **Optional / deferred**; not used initially | n/a |
| Images | ECR | Container images | n/a |

\*Provisional sizes are for the demo load-test target and are confirmed only by testing.

### 7.2 Network layout

One VPC in Mumbai with:
- **public subnets** for the load balancer and NAT gateway
- **private app subnets** for the API and workers
- **private database subnets** for RDS
- a **private execution subnet** for Judge0, reachable **only from the submission worker**, with no public IP and network access for student code switched off

### 7.3 Judge0 hosting

- **Development:** the free public Judge0 CE server, **dummy problems and data only**.
- **Before any real College or student data:** the **official Judge0 CE** (pinned version, Docker Compose) on a dedicated **EC2** host.
  - It can't run on Fargate: its sandbox needs privileged containers and a cgroup v1 host.
  - Key settings: network off; authentication on; synchronous waiting off; compiler options off; memory maximum at least 256,000 KB; CPU-time maximum 15 s; output-file limit at least 1,024 KB; submission deletion enabled.
  - DEZOLVER deletes each Judge0 submission after saving the result, with fallback cleanup for interrupted runs.
  - Language IDs are read from Judge0's `/languages` and stored in configuration, never hard-coded.
- **Later:** separate execution hosts sized by real load.

### 7.4 Security, backup and monitoring

- Least-privilege IAM roles; secrets in Secrets Manager; encryption at rest and in transit.
- Automated RDS backups. **RPO 24 h** (at most one day of data lost); **RTO 8 h** (service restored within 8 hours).
- **Audit tamper-proofing** (S3 Object Lock, KMS keys) is **off for the pilot**, behind a mandatory gate. Owner: Dinesh (CTO). Deadline: before the first paid College goes live.
- CloudWatch alarms on API errors and latency, queue age, worker failures, database CPU/connections/storage, Judge0 health (`/workers`), and SES bounces. AWS Budgets alerts on cost.

### 7.5 Capacity targets

- **Pilot:**
  - 1–3 Colleges; up to 2,000 students per College; up to 300 students in one live contest.
  - Result within 15 s and API under 500 ms (95% of requests).
  - 99.5% uptime in term time.
- **Demo load-test target:** **500 active users and 150 simultaneous submissions**.
  - All sizes are **provisional until load testing** confirms API, database and Judge0 capacity.
  - A burst is never sent to Judge0 all at once; it is queued fairly and processed with bounded concurrency.
- **Main cost drivers:** NAT gateway data, public IPv4 addresses, RDS, Fargate tasks and the Judge0 EC2 host.

### 7.6 Provisioning steps (summary)

1. AWS account, budgets, IAM
2. VPC, subnets, security groups
3. RDS PostgreSQL 17
4. S3 buckets and CloudFront
5. ECR, ECS cluster, API and worker services
6. SES domain verification (SPF, DKIM, DMARC)
7. Judge0 EC2 host (install, configure, verify `/languages`, `/config_info`)
8. Monitoring and alarms
9. Load and stress test before the first live College

---

## 8. What the demo includes

The demo covers the **whole core platform**: organisation set-up → users → entitlement → Problems → code submission → Judge0 → results, **plus all the main features**: Labs, Assessments, Groups, Contests, Certificates and Student Analytics (OWN-16.6). Courses are not in the demo (OWN-16.24). Notifications are not in the demo (OWN-16.16), except account emails (invitation, password reset, email change; OWN-16.23). After the demo: PAID billing (OWN-16.11) and the audit log viewer (OWN-16.12). Self-hosted Judge0 is in place before milestone D7 (OWN-16.10).

**Not built in v1 at all (OWN-16.14):** impersonation; contest penalty; ELO or platform rating; CSV/Excel export of analytics; Lab manual score change; bulk Student import from a file; SSO or passwordless login; live push (WebSocket); an academic batch field; paid contest entry.

| Role | Demo screens and actions |
|---|---|
| **SUPER_ADMIN** | Dashboard; College onboarding (record → review → approve → create College) and College management; Departments and Sections; Finance Team accounts; DEMO/TRIAL entitlement and seat limits; Department seat allocation; Problem authoring and bulk import; submission detail with rejudge; user status actions. **Main features:** Labs and Assessments (including College-wide ones, SUPER_ADMIN only); Groups; Contests; Certificate templates and issuing; platform analytics |
| **FINANCE_TEAM** | Dashboard (College seats and usage; no student details); create HOD and Manager accounts; assign HODs to Departments; Department seat allocation. Labs and Groups: metadata only, such as titles and status (LAB-D36, GRP-D12); no Assessments or Contests (ASMT-D26, CON-D03); never student results (OWN-12.5) |
| **HOD** | Dashboard; Sections; invite Students; assign Managers to Sections; Problems (create, edit, draft test cases, ZIP test-case import, **bulk Problem import**, publish); submission review. **Main features (own Department):** Labs (create, publish, review, feedback); Assessments (create, publish, roster, release results, grant one extra attempt); Groups (create, invite codes, members, Group Managers); Contests (create, Problems and weights, run, finalise results); Certificate templates and issuing (from Contests in the demo); Department analytics |
| **MANAGER** | Dashboard; assigned Sections; **Section-only Problems** (create, edit, import and **publish**, OWN-16.40). **Students (OWN-16.13):** add and remove Students in assigned Sections, view Student profiles, no profile editing. **Main features (assigned Sections, as each specification allows):** Labs, Assessments and Contests for their Sections (create, publish, release results, extra attempts, finalise: the same as the HOD, OWN-16.40); Groups in their own Sections (create, OWN-16.41) and where the HOD made them a Group Manager; release of a finalised Contest's Problems for reuse (OWN-16.41); review of student work; Section analytics (no Certificate pages, CERT-D06) |
| **STUDENT** | Accept invitation; dashboard; Practice Problems; Problem detail; code editor with starter templates (C++, Java, JavaScript, Python); submit; result (visible-case details only); submission history; profile. **Main features:** Labs (view, submit, scores, feedback); Assessments (start, autosave, submit; neutral statuses until results are released); Groups (join by invite code); Contests (register, submit, live provisional leaderboard, final ranks); Certificates (view, download, public verification link); own dashboard, progress and learning paths |

**Demo data:** synthetic only, internal testers (OWN-16.9). MFA may be off for the dummy-data demo; it is mandatory before any real College.

---

## 9. Glossary

| Term | Meaning |
|---|---|
| **Lab** | An exercise: students solve one Problem by a due date; the score is feedback only, never used for ranking. Not part of any Course |
| **Assessment** | A timed test (class test, exam) with one or more Problems, a pass mark and result release. Not part of any Course or Contest |
| **Contest** | A timed competition with points per Problem and a ranked leaderboard; can lead to Certificates |
| **Group** | A set of students used to narrow who gets a Lab, Assessment or Contest; never a team |
| **Course** | A container of practice Problems for Sections, with enrolment and HOD-verified completion (after the demo) |
| **Judge0** | Open-source engine that compiles and runs code safely in a sandbox and reports the output, time and memory |
| **Test case** | An input plus its expected output. *Visible* (sample) cases are shown to students; *hidden* ones are used for grading only |
| **Verdict** | The result of a run: Accepted, Wrong Answer, Time Limit Exceeded, Compilation Error, Runtime Error |
| **Tenant / multi-tenant** | One College's isolated space; many Colleges share the platform without seeing each other's data |
| **RBAC** | Role-Based Access Control: what each role is allowed to do |
| **Membership** | A user's role and scope inside one College |
| **Seat** | One active Student place paid for (or granted) under a subscription |
| **DEMO / TRIAL** | Free, time-limited entitlements a SUPER_ADMIN can grant before a paid subscription |
| **ProblemVersion** | An immutable snapshot of a published Problem and its test cases |
| **Idempotency-Key** | A unique key sent with an action so that repeats don't create duplicates |
| **Optimistic concurrency** | Each record has a version number; saving an outdated copy is rejected with 409 |
| **Outbox** | A table where events are saved with the change itself, then delivered reliably |
| **Queue / worker** | Jobs waiting in the database, processed in the background by worker services |
| **Polling** | The browser asking the server "is it ready yet?" every few seconds |
| **MFA / TOTP** | Two-step login using a 6-digit code from an authenticator app |
| **p95** | 95% of requests are at least this fast |
| **RPO / RTO** | Maximum data loss allowed / maximum time to restore service after a disaster |
| **Fargate / EC2 / RDS / S3 / SES** | AWS services for containers / virtual servers / managed database / file storage / email |
| **ADR** | Architecture Decision Record |
| **DPDP Act** | India's Digital Personal Data Protection Act, 2023 |

---

## 10. Where to find the details

| Topic | Source |
|---|---|
| All Product Owner decisions (latest) | [PRODUCT-DECISION-BASELINE-2026-11-16.md](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) |
| Earlier baseline (Modules 10–18) | [PRODUCT-DECISION-BASELINE-2026-11-11.md](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) |
| Functional specification index (all 18 modules) | [FUNCTIONAL-SPECIFICATION/README.md](FUNCTIONAL-SPECIFICATION/README.md) |
| Cross-module reviews (schema, RBAC, readiness) | [CROSS-MODULE-REVIEW/README.md](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/README.md) |
| Target schema blueprint | [TARGET-SCHEMA-BLUEPRINT.md](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/TARGET-SCHEMA-BLUEPRINT.md) |
| Architecture | [ARCHITECTURE/README.md](ARCHITECTURE/README.md) |
| Infrastructure | [STARTER-INFRASTRUCTURE/README.md](STARTER-INFRASTRUCTURE/README.md) |
| Judge0 host design | [06-CACHE-QUEUES-AND-JUDGE0.md](STARTER-INFRASTRUCTURE/06-CACHE-QUEUES-AND-JUDGE0.md) |
| Demo implementation pack (API, screens, rules) | [DEMO-IMPLEMENTATION-PACK.md](IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md) |
| Demo database schema and seed | [IMPLEMENTATION/demo/README.md](IMPLEMENTATION/demo/README.md) |
| Demo audit event list (approved) | [DEMO-AUDIT-EVENT-LIST.md](FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md) |
| Build plan, readiness, open questions | [BUILD-READINESS/README.md](BUILD-READINESS/README.md) |
| Original source documents (PDF extracts) | [docs/README.md](docs/README.md) |
