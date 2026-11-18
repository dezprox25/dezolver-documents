# Answered Owner Questions: Sessions 1–12 (archive)

**Status:** closed. All items were answered by the Product Owner on 16 November 2026 and recorded as decisions OWN-1.1 … OWN-12.16 in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md). The decision baseline is authoritative; this archive keeps the original questions and options for traceability.

---

## Session 1: Technology, repository and precedence

Every other fix depends on these. Agents must not choose them.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 1.1 | **R-A01: Build new, or evolve the existing app repository** (github.com/dezprox25/Dezolver)? And is HR/payroll in scope? | **A ★** New repository, built from these documents; HR/payroll out of scope. The documents describe the target, and the legacy forensic reports list known defects. **B** Evolve the existing app. **C** New repository, reusing selected parts of the old code. | | ADR-001, `ARCHITECTURE/10` Phase 0, `11-OPEN-DECISIONS`, root README |
| 1.2 | **R-A02: Backend framework** | **A ★** NestJS + TypeScript, if new (modules map to the 18 modules; guards suit RBAC). **B** Express 4 + TypeScript (best if evolving the old app). | | ADR-002, `ARCHITECTURE/04`, Module 18 error-handling text |
| 1.3 | **R-A03: Database access / ORM** | **A ★** SQL migrations as the source of truth, plus a typed query layer (Drizzle or Kysely). The schema relies on partial and expression indexes, deferrable keys and check constraints. **B** TypeORM. **C** Prisma (needs raw SQL for several indexes). | | ADR-003, `ARCHITECTURE/05` |
| 1.4 | **R-A04: Queue technology** | **A ★** PostgreSQL-backed queue, as the Baseline and Demo Pack already chose. It meets the 30-second lease and the 90-day failed-job retention. **B** Amazon SQS. **C** Redis + BullMQ. | ✅ **A: PostgreSQL queue** (owner, 16 Nov 2026) | ADR-005, `ARCHITECTURE/06`, `09`, `STARTER-INFRASTRUCTURE/01`, `06`, `08`, `09`; closes R-C14 |
| 1.5 | **R-A05: Judge0 hosting** | **A ★** Self-host on EC2 (privileged Docker, cgroup v1 host), private network only. **B** A paid, contracted hosted Judge0. **C** Public ce.judge0.com, for early development with dummy data only, then A or B. | ⏳ Owner unsure: see the [Judge0 hosting explainer](#judge0-hosting-explainer-for-15) below | ADR-007, `STARTER-INFRASTRUCTURE/01`, `06`, `08`, `09`, Demo Pack |
| 1.6 | **R-A06: Hosting platform** | **A ★** AWS ap-south-1, as in Starter Infrastructure. **B** Render. | ✅ **A: AWS ap-south-1** (owner, 16 Nov 2026) | ADR-008, `ARCHITECTURE/09`, `11-OPEN-DECISIONS` |
| 1.7 | **R-A07: Number of background workers** | **A ★** Two for the pilot: submission worker and platform worker (notifications inside the platform worker). **B** Three: submission, notification and platform. | | `ARCHITECTURE/02`, `04`, `09`, `11`, or `STARTER-INFRASTRUCTURE/01`, `03`, `06`, `07` |
| 1.8 | **R-A08: Realtime updates in v1** | **A ★** REST polling only, no WebSocket in v1, matching NOTIF-D27 and CON-D28. **B** WebSocket for submission results and the leaderboard. | | `ARCHITECTURE/02`, `STARTER-INFRASTRUCTURE/README`, `06`; SUBMIT-D03/D25 wording |
| 1.9 | **R-A09: Redis (cache and rate limits)** | **A ★** Provision from day one; it is required for rate limits (ERR-D08/D10). **B** Defer, and define a database fallback for rate limits. | | `ARCHITECTURE/09`, `STARTER-INFRASTRUCTURE/08`, `09` |
| 1.10 | **R-A10: PostgreSQL version** | **A ★** PostgreSQL 17. **B** PostgreSQL 16. **C** Keep 15 (end of life November 2027). | | `STARTER-INFRASTRUCTURE/04`, Demo Pack, schema header |
| 1.11 | **R-A11: Frontend stack** | **A ★** React + Vite single-page app with TypeScript; static hosting as already designed. **B** Next.js (needs a Node server). **C** Other: name it. Also name a UI component library if you have a preference. | | `STARTER-INFRASTRUCTURE/03`, `ARCHITECTURE/09` |
| 1.12 | **R-F01: Document precedence rule.** When documents disagree, which wins? | **A ★** Product Decision Baseline > module ADOPTED-DECISIONS > Target Schema Blueprint > module README / FUNCTION-SPECIFICATIONS > Demo Implementation Pack > Architecture > Starter Infrastructure > source extracts. **B** Your own order. | | Root README, `FUNCTIONAL-SPECIFICATION/README`, agent instruction file |

### Judge0 hosting explainer (for 1.5)

Judge0 runs untrusted student code inside a sandbox (`isolate`). The sandbox needs a **privileged container** on a host with **cgroup v1**. AWS Fargate does not allow privileged containers, so Judge0 cannot run beside the API on Fargate. It needs its own home.

Important for cost: **every test case is one Judge0 submission.** A contest with 300 Students × 20 submissions × 10 test cases = **60,000 Judge0 submissions**.

| | A ★ Self-host on EC2 | B Paid hosted Judge0 | C Public ce.judge0.com |
|---|---|---|---|
| What it is | Your own Judge0 (web + workers) on one or more EC2 instances in your AWS VPC | A provider runs Judge0; DEZOLVER calls their API with a key | Free public demo server |
| Hidden test data | Stays inside your AWS account | Sent to the provider and stored there | Sent to a public server; anyone with a token can read it |
| Cost model | Fixed monthly instance cost (a 2–4 vCPU compute-optimised instance is enough for a pilot); no per-submission fee | Per-submission plans; grows fast with test cases × submissions | Free, with rate limits |
| Work for you | Install, patch and monitor; cgroup v1 host setup; network off; auth on | Least ops work | None |
| Fits adopted rules | ✅ Yes | ⚠️ Needs a data-processing agreement and an approved exception for hidden test data | ❌ Dummy data only (`STARTER-INFRASTRUCTURE/06`) |
| Best for | Pilot and production with real students | Low volume where ops time is the bigger cost | Early development only |

**Recommended path:** use **C** during early development with dummy problems only, then **A** (self-host on EC2) before any real College or real test cases. If you agree, answer 1.5 with "C then A".

If you choose A, the following will be added to `STARTER-INFRASTRUCTURE/`: an EC2 Judge0 host design (private subnet, security group open only to the submission worker), cgroup v1 host setup, `judge0.conf` settings (S8), monitoring through `GET /workers`, and backup expectations.

---

## Session 2: Demo golden path, ranking and Judge0

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 2.1 | **R-B01: How does a new user become ACTIVE?** | **A ★** Admin creates the user as INVITED → single-use invite link by email, valid 7 days → user sets a password → ACTIVE. Requires allowing invite emails in AUTH-D22. **B** Admin sets a temporary password; the user must change it at first login. **C** A, plus bulk CSV import for Students. | | Module 1 (AUTH-F011, AUTH-D22), Module 2, Baseline FSM-D08, schema |
| 2.2 | **R-B02: Demo entitlement** | **A ★** A DEMO/TRIAL plan that SUPER_ADMIN activates without payment, with a seat limit and an end date (e.g. 30 days). **B** The full plan → invoice → payment → seat allocation chain. | | Module 3 decisions, Baseline ERR-D27, seed |
| 2.3 | **R-B03: Supported languages for v1** | **A ★** C++, Java, JavaScript and Python, adopted in Module 6. **B** Add or remove languages: list them. | | Module 6, Module 5 PROB-D10, Demo Pack, seed |
| 2.4 | **R-B04: Organisation setup in the first demo** | **A ★** Seed data only (College, Department, Section, users); the screens show read-only views. **B** Build create/edit endpoints and screens for the demo. | | Demo Pack API table and screens |
| 2.5 | **R-B05: Where do draft test cases live?** | **A ★** A draft test case table on the Problem; publishing copies the cases into the immutable ProblemVersion. **B** Create a draft ProblemVersion row that becomes immutable on publish. | | Demo schema, Module 5, Target Schema Blueprint |
| 2.6 | **R-B06: Add the missing demo tables** (outbox, audit log, rejudge reason/requester) | **A ★** Approve. **B** Leave out of the demo. | | Demo schema, Demo Pack |
| 2.7 | **R-B07 / S6: Memory limit** | **A ★** Use 256000 KB per submission. **B** Keep 256 MiB (262144 KB) and raise `MAX_MEMORY_LIMIT` on the Judge0 server. | | Demo Pack, seed, Module 5/7 wording |
| 2.8 | **R-B08: Judge0 flavour and language IDs** | **A ★** Judge0 CE; confirm the IDs from `GET /languages` once installed. **B** Judge0 Extra CE. *Action for you: tell me which Judge0 image or provider will be used.* | | Demo Pack language table, seed |
| 2.9 | **R-B09 / S2: Percent rounding** | **A ★** 2 decimals everywhere; update EVAL-D18. **B** Whole numbers everywhere; change the Demo Pack and schema. | | Module 7 EVAL-D18, Demo Pack, schema |
| 2.10 | **Contest ranking: S1, S3, S4, S7, S9** | **S1 ★** best attempt counts. **S3 ★** tie-break uses submission time. **S4 ★** add the per-problem contest result entity. **S7 ★** keep `MEMORY_LIMIT_EXCEEDED` unused in v1. **S9 ★** no wrong-attempt penalty in v1. Answer "★ all" or list changes. | | Baseline CON-D15/D19, Module 11 and 11.3–11.6, Module 7, schema, migration register |

---

## Session 3: Contradictions that need a choice

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 3.1 | **R-C02: When audit logging fails, does the action fail too?** | **A ★** Fail closed only for privileged and security events (a named list); other events use durable retry. **B** Fail closed for every required audit event. | | Baseline AUD-D07, Module 15, `EVENT-STATE-RESILIENCE`, `PLATFORM-INTEGRATION-MATRIX` |
| 3.2 | **R-C05: Certificate status lifecycle** | **A ★** PENDING → ISSUED (only after the PDF is stored) → REVOKED / EXPIRED; FAILED if generation fails. **B** Your own lifecycle. | | Baseline CERT-D18/D26, Module 12 |
| 3.3 | **R-C06: Who may edit certificate templates?** | **A ★** By scope: HOD edits templates within their Department, regardless of who created them. **B** By creator: only the person who created the template. | | Baseline CERT-D23, Module 12, RBAC alignment |
| 3.4 | **R-C15: Fair sharing of Judge0 between Colleges** | **A ★** Round-robin claiming per College in the queue for the pilot; weights later. **B** Weighted fair queue from day one. | | `STARTER-INFRASTRUCTURE/06`, Module 18 |
| 3.5 | **R-C16: Audit log tamper-proofing (Object Lock, KMS keys)** | **A ★** Off for the pilot, with a dated gate to enable before production. **B** Enable now. | | `STARTER-INFRASTRUCTURE/05`, `07`, Module 15 AUD-D09 |
| 3.6 | **R-C18: Do v1 problems need a cross-College (GLOBAL) audience?** | **A ★** No: v1 problems belong to a College; add a Problem–Section table for SECTION_ONLY. **B** Yes: allow platform-owned GLOBAL problems with no College. | | Demo schema, Module 5, Blueprint |
| 3.7 | **R-C17: Idempotency key lifetime** | **A ★** Keys valid 24 hours; reuse after that creates a new submission. **B** Keys valid forever. | | Demo schema, Demo Pack |

---

## Session 4: Mechanical document fixes (no decision needed)

These apply decisions that already exist. An agent makes the edits; you review the result.

| # | Approval needed from you | Items covered | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 4.1 | **Approve the agent to apply the Product Decision Baseline and fix the listed contradictions** | R-C01 (outbox adopted everywhere), R-C03 (finish the SUB → SUBMIT ID migration), R-C04 (enum changes into the migration register), R-C07–R-C13, R-D01–R-D05 (Modules 10–18 decision logs, contest sub-documents, cross-module reviews, stale TBD text, QA expected results), and the additional stale text listed in the review's Area H (Modules 1–9 READMEs and QA still showing TBD for adopted decisions; SUBMIT-QA-062 still naming BullMQ) | Approve / Not yet | Modules 1, 5–18, `CROSS-MODULE-REVIEW/*`, `ARCHITECTURE/*` |

---

## Session 5: Build inputs for agents

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 5.1 | **R-F02: UI designs** | **A** Share the Figma link or exported screens. **B ★** (if there is no Figma) The agent drafts written screen specs for the demo screens from the Page–DB mappings, for your approval. | | New `UI-SPECIFICATION/` folder or Figma reference |
| 5.2 | **R-F03: API contracts beyond the demo** | **A ★** The planner agent designs an OpenAPI contract from the specs, for your approval. **B** Write the contracts before planning. | | New API contract file; build plan |
| 5.3 | **R-F04: Engineering standards** | **A ★** The agent drafts them for your approval: repository structure, lint and format, test tools, branching, CI. **B** You provide them. *Tell me any preferences, e.g. a monorepo or a package manager.* | | New engineering standards document; agent instruction file |
| 5.4 | **R-F05: Pilot size and performance targets** | Give your numbers, or accept ★ defaults: 1–3 Colleges; up to 2,000 Students per College; up to 300 Students in one live contest; submission result within 15 s (p95); API p95 under 500 ms; 99.5% uptime in term time; backups RPO 24 h / RTO 8 h. | | `ARCHITECTURE/02`, `09`, `STARTER-INFRASTRUCTURE/09`, Judge0 sizing |
| 5.5 | **R-F06: Sign-off owners** | Names for Product, Backend, Security, DevOps and QA. One person may hold several roles. | | `ARCHITECTURE/11-OPEN-DECISIONS` |
| 5.6 | **R-F07: Test fixtures** | **A ★** The agent drafts a fixture plan: 2 Colleges for tenant-isolation tests, hidden and visible cases, rejudge scenarios. **B** Later. | | New test fixture plan |

---

## Session 6: Housekeeping

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 6.1 | **R-G01 / R-G02: 27 broken links to the deleted old-specification folder** | **A ★** Replace each with a plain-text reference to archive commit `3b73b7c`, and fix the README commit reference. **B** Remove the links. | | Modules 2, 3, 10–18, root README |
| 6.2 | **R-G04: README "9.2 / 10 Demo Readiness" rating** | **A ★** Replace it with the current readiness status and a link to the Build Readiness review. **B** Keep it and correct only the endpoint claims. | | Root README |
| 6.3 | **Approve the remaining housekeeping edits** | R-G03 (citation tokens), R-G05 (QA counts), R-G06 (typo), R-G07 (references), R-G08 (cost and limits), R-G09 (worker size), S5, S8 (Judge0 server settings into the infrastructure docs) | Approve / Not yet | Demo Pack, indexes, `STARTER-INFRASTRUCTURE/*` |

---

## Session 7: Users, organisation and seats (Modules 1–4)

Found in the module-by-module sweep on 16 November 2026. 🎯 = needed for the first demo.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 7.1 🎯 | **Q-M3-1: Must Finance split seats across Departments before Students can be activated?** Read literally, SUB-D21/D24 give every Department 0 seats until Finance allocates, so nobody can be activated. | **A ★** Department allocation is an optional cap; Students use College seats until Finance sets one. Keeps the demo working without a Finance step. **B** Allocation is mandatory first. **C** No Department allocation in v1. | | Module 3 SUB-D21/D24, SUB-F015/F016, demo seed |
| 7.2 🎯 | **Q-M3-2: When are seats checked, and does a suspended Student keep a seat?** SUB-D19 consumes a seat at activation and ignores pending invites, so admins can invite more Students than there are seats. | **A ★** Check capacity at invite time (counting pending invites), consume the seat at activation; a suspended Student keeps the seat. Avoids surprise failures. **B** Check only at activation; suspended keeps the seat. **C** Suspension releases the seat. | | Module 3 SUB-D19/D24, Module 1 AUTH-F006/F009, Module 17 |
| 7.3 🎯 | **Q-M1-1: Can a Student account exist without an email address?** AUTH-D05 says "where an email is available", but login is email and password only. | **A ★** Email is mandatory for every user in v1. **B** Log in with College register number plus password; staff reset passwords. **C** Colleges supply institutional email addresses. | | Module 1 AUTH-D05/D17, AUTH-F006, schema |
| 7.4 🎯 | **Q-M1-2: What statuses can a Membership have, and who changes them?** Not defined; the demo schema invented PENDING/ACTIVE/SUSPENDED/ENDED. | **A ★** Adopt PENDING/ACTIVE/SUSPENDED/ENDED, with the same authority as user status; ENDED releases the seat. **B** Reuse the user statuses. | | Module 1 §11, Module 2 ORG-D32, Module 3 SUB-D19, Module 17 FSM-D08, Blueprint |
| 7.5 🎯 | **Q-M4-1: What is an "academic batch" (e.g. "2024–2028")?** Module 2 says Module 4 owns it; Module 4 has no rule; Module 5 filters Problems by it. | **A ★** Optional text on the Student membership; a Student with no batch cannot see batch-restricted Problems. **B** A controlled list of batches per College. **C** Drop batch filtering in v1. | | Module 4 (new COURSE-D41), Module 1 §11.1, Module 5 PROB-D09, demo schema |
| 7.6 🎯 | **Q-M1-3: Do Students have a register/roll number?** AUTH-D16 names it; no schema defines it. | **A ★** Optional, unique per College when present, editable by staff only. **B** Required for Students. **C** Not in v1. | | Module 1 §11.1, AUTH-F006, schema, bulk import |
| 7.7 🎯 | **Q-M1-5: Can a Student belong to more than one Section, or to none?** The demo schema forces exactly one; ORG-D33 says Section is optional at provisioning. | **A ★** Exactly one active Department and Section per College; a transfer replaces it. **B** Multiple Sections allowed. **C** No Section until assigned. | | Modules 1, 2 (ORG-D33), 3 (SUB-D19), 4, demo schema |
| 7.8 🎯 | **Q-M1-7: Do HOD and Manager follow admin session rules** (30-minute idle timeout) **or Student rules** (7 days)? | **A ★** HOD and Manager are admin-class; "remember me" is for Students only. **B** HOD and Manager follow Student rules. | | Module 1 AUTH-D08 |
| 7.9 | **Q-M1-4: An HOD adds a Student whose email already belongs to a user in another College. What happens?** | **A ★** Attach a new membership to the existing identity and notify the user; never show the actor the other memberships. **B** Reject and route to SUPER_ADMIN. | | Module 1 AUTH-F006, Modules 13, 15 |
| 7.10 | **Q-M1-6: Who can reactivate, restore or move users?** The transition table is still "decision required". | **A ★** HOD (own Department) and SUPER_ADMIN reactivate and move Students; only SUPER_ADMIN restores ARCHIVED; ARCHIVED means read-only history. **B** SUPER_ADMIN only. | | Module 1 §12.1, Module 17 |
| 7.11 | **Q-M2-1: Who assigns a Manager to specific Sections?** Finance can create Managers (AUTH-D21) but cannot see Sections (ORG-D13/D26). | **A ★** Finance or SUPER_ADMIN creates the Manager at Department level; the HOD assigns Sections. **B** Only HOD or SUPER_ADMIN create Managers. | | Module 1 creator matrix, Module 2 ORG-D24/D34, RBAC |
| 7.12 | **Q-M2-2: Notify HODs/Managers when their assignment changes?** ORG-D40 says notify; AUTH-D22 says no notifications for role/scope changes. | **A ★** In-app notification only, no email. **B** No notification. | | Module 1 AUTH-D22, Module 13 |
| 7.13 | **Q-M1-8: Email verification and SUPER_ADMIN account recovery details** | **A ★** Verification link valid 24 hours; unverified staff cannot log in; SUPER_ADMIN recovery through a second SUPER_ADMIN, audited. **B** You define them. | | Module 1 AUTH-F011 |
| 7.14 | **Pagination for College and onboarding lists** (not defined; Modules 4 and 5 use 20 by default, 100 maximum) | **A ★** 20 by default, 100 maximum, everywhere. **B** Your own values. | | Module 2 list functions |

---

## Session 8: Problems, submissions and results (Modules 5–7)

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 8.1 🎯 | **Q-M7-1 (Blocker): What exactly does the Student result screen show?** No document lists the "approved safe details". "Passed X" plus the score % would reveal the hidden-case count, which EVAL-D05 forbids. The demo schema has no column for compiler output. | **A ★** Overall verdict and score %; the compiler message shown once (it never contains test data); for **visible** cases: input, expected output, actual output and error output (capped at 16 KiB); passed count for visible cases only. **B** Verdict and score only. **C** Also show "hidden: X/Y passed" (requires changing EVAL-D05). | | Module 7 EVAL-D05/D12, Module 6 §25.8, Demo Pack line 52, demo schema, EVAL-QA-069/070/150, SUBMIT-QA-097 |
| 8.2 🎯 | **Q-M6-1: When does the 120-second evaluation deadline start?** If it starts at dispatch, every run fails when Judge0 has a queue (e.g. a 300-Student contest). | **A ★** 120 seconds counts from when a case starts processing, plus a hard cap (e.g. 15 minutes) from dispatch. Survives load spikes. **B** 120 seconds from dispatch, as written. **C** Deadline scales with the number of test cases. | | SUBMIT-D12, EVAL-D19, ERR-D15, Module 6/7 QA |
| 8.3 🎯 | **Q-M6-2: What happens after a run fails for operational reasons** (Judge0 down)? Only SUPER_ADMIN can rejudge; Labs count every attempt; Assessments block finalisation. | **A ★** One automatic recovery run once Judge0 is healthy; if that fails, the Student may resubmit and failed runs never count toward Lab/Assessment attempt limits; rejudge is rejected while a run is active. **B** Manual SUPER_ADMIN rejudge only. **C** The Student resubmits and uses an attempt. | | Module 6/7 decisions, LAB-D18, ASMT-D17, Modules 17, 18, QA |
| 8.4 🎯 | **Q-M6-3: If an HOD republishes a Problem while a Student is coding, which version is graded?** The Demo Pack sends `problemVersionId` from the client; Module 6 says never accept a client version. | **A ★** The client sends the version it saw; the server returns 409 "Problem updated, please reload" if it is no longer current. Students are never graded on tests they did not see. **B** The server silently uses the current version. **C** Accept any still-published older version. | | Module 6 §25.2, Demo Pack, Module 6 QA |
| 8.5 🎯 | **Q-M5-1 / Q-M7-2: Size and count limits for Problems and test cases.** PROB-D12 says "configurable caps" with no values; the schema is unbounded. | **A ★** At most 50 test cases per version; input and expected output up to 1 MiB each, 10 MiB total; statement up to 64 KiB; up to 10 tags of 32 characters; bulk import as a ZIP of paired `.in`/`.out` files. **B** 20 cases and 256 KiB each. **C** Your own numbers. | | Module 5 PROB-D12, Module 7, Demo Pack, demo schema checks, Judge0 settings |
| 8.6 🎯 | **Q-M7-3: Different time/memory limits per language?** Java and Python are slower than C++; one shared limit fails correct Java/Python solutions. | **A ★** Per-language multipliers on the language table (e.g. Java ×2, Python ×3). **B** One limit for all languages. **C** HOD sets limits per language per Problem. | | Module 5 PROB-D11, Module 6 Judge0 adapter, seed |
| 8.7 🎯 | **Q-M7-4: Must every Problem have at least one visible (sample) test case to publish?** | **A ★** Yes; otherwise Students get no sample and no feedback. **B** No. | | Module 5 PROB-D02, Module 5 QA |
| 8.8 🎯 | **Q-M6-4: Starter code in the code editor.** Not specified anywhere; Java on Judge0 needs `public class Main`. | **A ★** A default template per language on the language table. **B** Starter code per Problem per language, stored on the ProblemVersion. **C** Empty editor. | | Modules 5, 6, Demo Pack, schema |
| 8.9 | **Q-M5-2: After a republish, do Course and Practice Students see the new version? Can a draft Problem be attached to a Course?** | **A ★** Practice and Course always show the latest published version; only Lab, Assessment and Contest pin a version; drafts may be attached but stay hidden until published. **B** Courses pin a version too (needs a schema field). | | Module 4 COURSE-D19/D34 and §25.4, Module 5 §25.8 |
| 8.10 | **Q-M6-5: Plagiarism or similarity detection in v1?** | **A ★** Explicitly deferred to a later version. **B** Simple exact-match flag. **C** Full similarity engine. | | Module 6 decisions |

---

## Session 9: Labs and Assessments (Modules 8–9)

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 9.1 | **Q-M9-1: During an exam, can a Student see compile errors and visible-case results to fix their code?** ASMT-D24 shows only "receipt/pending" before results are released. | **A ★** Show verdict, visible-case and compiler feedback; hide score % and pass/fail until release. **B** Show nothing until release. **C** Follow each Assessment's release setting. | | ASMT-D24/D25, Module 9 §29, QA |
| 9.2 | **Q-M9-2: Autosave the code editor during an Assessment?** Listed as TBD; lost-draft recovery is undefined. | **A ★** Server-side draft autosave about every 30 seconds per Problem; never graded or auto-submitted. **B** Browser-only autosave. **C** None. | | ASMT-D16/D18/D33, schema |
| 9.3 | **Q-M9-3: Remedy when an exam is disrupted** (outage, laptop crash). ASMT-F022 is "decision required"; ASMT-D36 audits an "attempt exception" no decision creates. | **A ★** HOD or SUPER_ADMIN may grant one extra attempt to a named Student, with a reason, audited. **B** No exceptions; remove the ASMT-D36 wording. **C** Also allow individual time extensions. | | ASMT-D19/D36, ASMT-QA-034 |
| 9.4 | **Q-M9-4: When results release "after close", does each Student's result wait for every other Student's evaluation?** | **A ★** Release per Student as soon as their own evaluation is final. **B** Release for everyone together. | | ASMT-D24 |
| 9.5 | **Q-M8-1: Can a Lab or Assessment restrict a Problem to fewer languages?** PROB-D10 says "activities may narrow", but no snapshot has the field. | **A ★** No narrowing in v1. **B** Add allowed languages to Lab and Assessment revisions. | | PROB-D10, LAB-D27, ASMT-D11 |
| 9.6 | **Q-M8-2: Missing default values** for Lab and Assessment fields | **A ★** Description up to 10,000 characters; max score up to 1000; Assessment duration 5–480 minutes; max attempts up to 10; a run is shown as "stale" after 5 minutes. **B** Your own values. | | LAB-D02/D04, Module 9 fields, SUBMIT-QA-054 |

---

## Session 10: Contests, certificates, notifications, tickets and groups (Modules 10–14)

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 10.1 | **Q-M11-1: How are contest results marked final, and who finalises?** There is no "finalised" field; RBAC gives HOD "Manage" on ranking while corrections are SUPER_ADMIN-only. | **A ★** Add a "results finalised at" field; finalise automatically once every in-window run finishes; after 24 hours an HOD may finalise anyway, with stuck runs excluded and audited; HOD "Manage" means only this action. **B** Add a FINALIZED status. **C** HOD finalises manually every time. | | CON-D04/D17, 11.3, 11.5, Module 17, RBAC |
| 10.2 | **Q-M11-2: Must contest problems stay hidden until the contest starts?** A Problem already published for practice would be visible before the contest. | **A ★** Contest problems may not be published elsewhere until the contest ends; afterwards the HOD may publish them for practice. **B** Allow reuse and accept the leak. | | Modules 5, 11, CON-D11 |
| 10.3 | **Q-M11-3: Do Students see the full leaderboard with names, or only their own rank?** | **A ★** Full leaderboard (name and score, never code), visible only to the contest audience. **B** Own rank plus the top 10. **C** Own rank only. | | 11.5, CON-D24, ANA-D16 |
| 10.4 | **Contest registration window:** can Students register while the contest is LIVE? | **A ★** Registration opens at publish and stays open until the contest ends; late joiners get no extra time. **B** Registration closes at the start. | | CON-D10, FSM-D05 |
| 10.5 | **Q-M12-1: Where does the HOD issue certificates, can they issue in bulk, and who qualifies?** No issuing screen is defined; "finalised standings" is required but eligibility is not. | **A ★** An "Issue certificates" screen on the Course/Contest page with bulk issue; the HOD picks "all who scored" or "top N". **B** One at a time, all participants. | | Module 12 CERT-D01/D02/D25, Page–DB mapping |
| 10.6 | **Q-M12-2: How does an HOD design a certificate** (logo, signatures)? | **A ★** 2–3 built-in A4 landscape layouts edited through a form (title, text, signatory names), with logo and signature images uploaded to private storage. **B** Rich-text editor producing sanitised HTML. **C** Raw HTML editor. | | Module 12 CERT-D08/D09/D14/D15, storage docs |
| 10.7 | **Public certificate verification:** a web page or an API only, and how is the name shown? | **A ★** Public page `/verify/{code}`, name partly masked (e.g. "R*** K***"). **B** API only. | | Module 12 |
| 10.8 | **Q-M13-1: Which email service and sender address?** Only a placeholder exists. (🎯 if invite emails are chosen in 2.1.) | **A ★** Amazon SES in ap-south-1 from `no-reply@<your domain>`, with SPF/DKIM/DMARC. **B** SendGrid or Postmark. *Also tell me the domain name.* | | Module 13, `STARTER-INFRASTRUCTURE/03`, `07`, `08` |
| 10.9 | **Q-M13-2: Which events send a notification, to whom, with what text, and are there reminders?** Only categories exist; there is no certificate or security type in the enum. | **A ★** An agent drafts an event → recipient → channel → template catalogue (English) for your approval, with two reminders: contest starts in 1 hour, assessment due in 24 hours. **B** Event notices only, no reminders. | | Module 13, source modules' event lists, enum migration |
| 10.10 | **Q-M13-3: Can an HOD or Manager send one announcement to a whole Section, Group or Department?** | **A ★** Yes, within their scope, in-app only, audited. **B** Single recipient only. | | Module 13, schema |
| 10.11 | **Q-M14-1: Support ticket resolution targets, holidays and default assignee** | **A ★** Resolve URGENT within 1 business day, HIGH 3, NORMAL 5, LOW 10; national holidays maintained by SUPER_ADMIN; per-College timezone; default queue: ACADEMIC → HOD, BILLING → Finance, others → SUPER_ADMIN. **B** Measure resolution time, no targets in v1. | | Module 14 TICKET-D12/D18 |
| 10.12 | **Q-M14-2: Is there a manual "Escalate" button?** TICKET-D01 removed the ESCALATED status, but the escalate function and fields remain. | **A ★** Yes: a flag plus history entry with a reason, not a status. **B** Remove the function and fields. | | Module 14, schema |
| 10.13 | **Q-M10-1: Does a Group belong to a Section, and who assigns Group managers?** | **A ★** Optional Section on Group; Manager-created Groups contain only that Section's Students; HOD assigns Group managers. **B** Department-wide Groups; HOD assigns. | | Module 10, schema |
| 10.14 | **Q-M10-2: Can staff add Students to a Group directly** (including a whole Section), or only through invite codes? | **A ★** Both. **B** Invite code only. | | GRP-D04/D07, Module 10 |

---

## Session 11: Platform-wide rules (privacy, retention, audit, state machines, analytics, limits)

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 11.1 | **Q-X-1 (Blocker before real students): India's DPDP Act 2023.** Students have rights to access, correct and erase their data; under-18 users need verifiable parental consent; data breaches must be reported. The documents never mention it and forbid hard delete. Who is legally responsible, and how is an erasure request handled? | **A ★** The College is the data owner; DEZOLVER processes data for it. Erasure anonymises personal fields while academic and audit records stay. Add a consent record and a breach-response runbook. **B** Real hard delete on request. **C** Defer until after the pilot (legal risk). *Recommend a short legal review either way.* | | Baseline platform rules, Modules 1, 6, 15, 16, new privacy section, `STARTER-INFRASTRUCTURE/07` |
| 11.2 | **Q-X-2: How long is data kept?** SUBMIT-D19, EVAL-D23 and ASMT-D36 all say "per institution policy" with no default. | **A ★** Platform defaults that a College can lengthen: source code and raw output 3 years after graduation; scores and certificates permanently; archived accounts anonymised after 3 years. **B** Keep everything forever. | | Modules 6, 7, 9, 12, 14, Baseline |
| 11.3 | **Q-M15-1: The audit event list and size limits.** The exact list of audit events, what each may store, and size limits are not written. | **A ★** An agent drafts the manifest from the existing decisions for your approval; metadata up to 8 KB, nesting depth 3; anything larger is rejected. **B** Each module writes its own during the build. | | Module 15, all producer modules |
| 11.4 | **Q-M17-1: Missing state-transition tables** for Group, GroupManager, contest participant, roadmap, certificate template and notification delivery. | **A ★** An agent drafts one transition catalogue from the Baseline for your approval. **B** Each module writes its own during the build. | | Module 17, owner modules |
| 11.5 | **Q-M16-1: Analytics definitions.** KPIs are named without formulas or periods; nothing defines what a Student sees on their own dashboard. | **A ★** Active Student = logged in within 30 days; Accepted = all test cases passed; default period = current term; the Student dashboard shows problems solved, labs completed, upcoming work and recent contest ranks. **B** An agent drafts definitions for your review. | | Module 16 ANA-D08/D20 |
| 11.6 | **Q-M18-1: Rate limits for everything other than login and submissions** | **A ★** 300 requests/minute per user; 60/minute per IP when not logged in; certificate verification 20/minute per IP; Group join 10 per hour per Student; new tickets 10 per day. **B** Your own numbers. | | Module 18, Modules 10, 12, 14 |

---

## Session 12: Follow-ups from your answers (added 16 November 2026)

Your Session 1–11 answers are recorded in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md). Reviewing them found two answers that conflict with each other, a few that leave one detail open, and three technical limits in Judge0 that affect your chosen values. Until these are answered, the affected details stay **Open** in the documents.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 12.1 (F-1) | **Which typed query library?** You chose 1.3 A, which named two options. | **A ★** Kysely with hand-written SQL migration files: SQL stays the single source of truth, and the schema's partial indexes, deferrable keys and check constraints need no workarounds. **B** Drizzle (schema in TypeScript; several constraints would still need raw SQL). | ✅ **A: Kysely + SQL migrations** (OWN-12.1)
| 12.2 (F-2) | **Judge0 hosting: two answers conflict.** Your first 1.5 text says "development: Judge0 managed cloud; initial production: self-hosted Linux VPS". Your second 1.5 text and 2.8 say "public Judge0 CE in development, then self-hosted on AWS EC2". | **A ★** The second: public CE (dummy data) → official Judge0 CE on AWS EC2. It matches 1.6 (AWS) and 2.8. **B** The first: managed cloud → a non-AWS VPS. | ✅ **A: public CE → Judge0 CE on AWS EC2** (OWN-12.2)
| 12.3 (F-3) | **Email transport: 2.1 says "reuse the existing SMTP email infrastructure"; 10.8 says Amazon SES.** Is there an existing SMTP server (e.g. a company mail server)? | **A ★** Amazon SES for all platform email (SES can be used over SMTP or its API); no other SMTP server. **B** Use the existing SMTP server for invites and SES for the rest. *If B, tell me which SMTP service.* | ✅ **A: Amazon SES** (API or SMTP endpoint); sender address still open (OWN-12.3)
| 12.4 (F-4) | **Do users verify email twice?** 7.3 requires email verification before activation; 7.13 adds a separate 24-hour verification link; 2.1 already sends a 7-day invitation link to the same address. | **A ★** Accepting the invitation (7-day link sent to that address) **counts as email verification**. The 24-hour verification link is used only when a user changes their email address. **B** Two separate steps: accept the invitation, then verify email with a 24-hour link. | ✅ **A** (OWN-12.4)
| 12.5 (F-5) | **FINANCE_TEAM and Student memberships.** 7.4 says Finance "can manage membership administration within its College". The adopted rules say Finance never sees Student details (Demo Pack, CON-D03). | **A ★** Finance manages **staff** memberships (HOD, Manager) only; Student memberships are managed by HOD, Manager (no reactivation) and SUPER_ADMIN. Finance sees Student **counts** only. **B** Finance may also manage Student memberships (changes the Finance privacy rule). | ✅ **A: no Student-level access for Finance** (OWN-12.5)
| 12.6 (F-6) | **Can a Problem be targeted at a Group?** 3.6 adds Problem → Section targeting; 7.5 mentions "Group/Section assignment" for Problems but also says not to add a Group rule without aligning RBAC. | **A ★** No: in v1 a Problem is Department-wide or for selected Sections. Groups are used for Labs, Assessments and Contests as already decided. **B** Yes: also add Problem → Group targeting. | ✅ **A: no Group targeting in v1** (OWN-12.6)
| 12.7 (F-7) | **How is a contest problem kept hidden before the contest ends (10.2)?** A contest needs a published, pinned version, but "published" normally makes a Problem visible in Practice. | **A ★** Add a "reserved for contest" flag: the Problem can be published (version pinned for the contest) but stays hidden from Practice and Course until the contest ends; afterwards the HOD can release it. **B** Contest problems are a separate kind of Problem that never appears in Practice. | ✅ **Contest-specific visibility, pinned version, backend-enforced** (OWN-12.7)
| 12.8 (F-8) | **Does the overall verdict show during an exam (9.1)?** 9.1 shows the verdict but hides pass/fail; a verdict of "Accepted" or "Wrong Answer" already reveals pass/fail. | **A ★** During the exam show only compiler errors and visible-case results; the overall verdict appears with the score at release. **B** Show the verdict during the exam (pass/fail is then effectively visible). | ✅ **A, stricter: neutral statuses only until release; revises 9.1** (OWN-12.8)
| 12.9 (F-9) | **Python ×3 can exceed Judge0's maximum time.** Judge0's default maximum CPU time is 15 s and wall time 20 s. The schema allows a base limit up to 60 s, so Python could request 180 s and be rejected. The default wall limit (5 s) is also below Python's effective 6 s. | **A ★** Cap the Problem base time limit at 5,000 ms (Python ×3 = 15 s, the Judge0 maximum); set wall time = effective CPU time + 5 s, at most 20 s. **B** Raise the Judge0 server maxima instead (more load per run). | ✅ **A: base ≤ 5 s, effective = MIN(base × multiplier, 15 s)** (OWN-12.9)
| 12.10 (F-10) | **1 MiB expected outputs vs Judge0's output limit.** Judge0's default `max_file_size` is 1024 KB, which also limits program output; a correct 1 MiB output could fail as a runtime error (SIGXFSZ). | **A ★** Set `max_file_size` to 2048 KB on every submission and on the server (Judge0's default maximum allows 4096 KB). **B** Lower the expected-output limit to 512 KiB. | ✅ **Keep 1 MiB; Judge0 output limit ≥ 1024 KB** (OWN-12.10)
| 12.11 (F-11) | **How are 2-decimal percentages stored (2.9)?** You asked for full precision in calculations and rounding at output; the schema stores 2 decimals. | **A ★** Compute from exact counts (passed ÷ total), **store the 2-decimal result** as the official value, and build contest totals from the stored problem scores. No extra precision column. **B** Store full precision and round only for display (schema change). | ✅ **A: store the 2-decimal value** (OWN-12.11)
| 12.12 (F-12) | **Is "stale" (9.6) a stored status?** | **A ★** A display indicator calculated from timestamps (unresolved > 5 minutes), not a new status value. **B** A stored status value. | ✅ **A: calculated indicator** (OWN-12.12)
| 12.13 (F-13) | **Production gate for audit tamper-proofing (3.5):** owner and deadline. | **A ★** Owner: Dinesh (CTO, Security). Deadline: before the first paid (non-DEMO/TRIAL) College goes live. **B** A specific date: give it. | ✅ **A: Dinesh (CTO); before the first paid College** (OWN-12.13)
| 12.14 (F-14) | **Figma prototype (5.1):** please share the Figma link or exported screens. | *Action:* paste the link here, or put exported screens in a folder and give the path. | ✅ **https://dezolver.figma.site/** (OWN-12.14)
| 12.15 (F-15) | **Load risk to note (no decision needed unless you disagree):** up to 50 test cases × 300 concurrent Students gives up to 15,000 Judge0 runs per wave, against a 15 s p95 target. | **A ★** Keep the targets; the load test before the first live College decides Judge0 sizing; demo problems use ≤ 20 test cases. **B** Lower the test case limit now. | ✅ **Keep targets; bounded concurrency; prove by load test** (OWN-12.15)
| 12.16 (F-16) | **HR/payroll features of the old app:** out of scope? | **A ★** Out of scope. **B** In scope (needs new modules). | ✅ **A: out of scope** (OWN-12.16)
