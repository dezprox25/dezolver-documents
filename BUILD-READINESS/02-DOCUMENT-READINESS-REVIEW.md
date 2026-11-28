# DEZOLVER Document Readiness Review (Step 1)

**Date:** 16 November 2026
**Repository state reviewed:** commit `e159237` (line numbers refer to this commit)
**Scope:** every folder: `ARCHITECTURE/`, `STARTER-INFRASTRUCTURE/`, `FUNCTIONAL-SPECIFICATION/` (Modules 1–18 and `CROSS-MODULE-REVIEW/`), `IMPLEMENTATION/`, `docs/`
**Purpose:** decide whether the documents are ready for a planner agent to produce a build plan **without guessing** (see [01-AGENTIC-BUILD-PLAN.md](01-AGENTIC-BUILD-PLAN.md)).

> **Status update, 18 November 2026:** all owner decisions (Sessions 1–12) are recorded in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) and have been applied across the repository; see [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md). Areas A–H below are **resolved in the documents**, except: the SQL has not been executed; the six approved drafts (OWN-5.3, 5.6, 10.9, 11.3, 11.4, 11.5) are still to be written; and the Session 13 follow-ups are open. The findings below are kept as the original review record.

---

> **Current status (28 November 2026). This box replaces the verdict and checklist below, which describe 16 November.** Since 25 November: OWN-16.40 (Managers manage like the HOD inside their own Sections) is applied across the documents; open owner questions are listed in file 04.
>
> | # | Checklist item | Status now |
> |---|---|---|
> | 1 | Technology and repository decisions | ✅ Done (Sessions 1–12: new build, NestJS, PostgreSQL 17 + PostgreSQL queue, AWS, React/Vite) |
> | 2 | Golden-path blockers | ✅ Done (applied 18 Nov) |
> | 3 | Contradictions | ✅ Done for all known items, including the 25 Nov outside review (update log §13) |
> | 4 | Decision Baseline applied to Modules 10–18 | ✅ Done |
> | 5 | Contest ranking and Judge0 suggestions S1–S9 | ✅ Decided (OWN-2.10 and later) |
> | 6 | Document precedence rule | ✅ Written (Functional Specification Standard §2a, OWN-1.12) |
> | 7 | Demo schema corrected | ✅ Drafted and structure-checked; ⏳ not yet run on PostgreSQL (needs your go-ahead) |
> | 8 | Build inputs | ⚠️ Partly: Figma at build time (OWN-16.20); non-functional targets decided (OWN-14.2); engineering standards, test data plan and state-transition catalogue **approved 28 Nov 2026** (OWN-17.9, 17.11, 17.12; closes R-F04, R-F07) |
> | 9 | Housekeeping | ✅ Done (counts and ranges corrected 25 Nov) |
> | 10 | Module-level open questions | ⚠️ Session 16 open (non-blocking; the planner uses the ★ answers) |
>
> **Verdict now:** ready for the Step 2 planner, using the ★ answers for open Session 16 questions. The build agents (Step 3) still need the three held documents. Work the planner itself must produce is listed in [README.md](README.md#planner-step-2-deliverables).

## 1. Verdict (16 November 2026, historical)

**Not build-ready yet.**

The documents **explain the project well**:
- 18 modules, roles, RBAC, schema and business flows
- 2,500+ QA cases, with every function covered by at least one QA case and no QA case citing a missing function or decision (checked by script)
- a careful demo schema: tenant-safe composite keys, append-only rejudge, idempotent submission, failures never stored as Wrong Answer

They are **not yet consistent or complete enough for agents**:
- Core technology choices are still open, and different folders assume different answers.
- Three gaps block the demo golden path itself.
- The 11 November Product Decision Baseline has not been applied back to Modules 10–18 or to the cross-module reviews.
- UI designs, engineering standards and performance targets are not in the repository.

The repository's own [Implementation Readiness report](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md) also says **"NOT IMPLEMENTATION-READY"**, which contradicts the root README's "9.2 / 10 for Demo Readiness" (R-C12).

---

## 2. Readiness checklist

| # | Checklist item | Status | Open items |
|---|---|---|---|
| 1 | Technology and repository decisions made | ❌ Not done | R-A01 – R-A11 |
| 2 | Golden-path blockers closed | ❌ Not done | R-B01 – R-B09 |
| 3 | No contradictions | ❌ Not done | R-C01 – R-C18 |
| 4 | Product Decision Baseline applied to Modules 10–18 | ❌ Not done | R-D01 – R-D05 |
| 5 | Contest ranking and Judge0 suggestions S1–S9 decided | ⚠️ Proposed | [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) |
| 6 | Document precedence rule written | ❌ Not done | R-F01 |
| 7 | Demo schema corrected | ❌ Not done | R-B05 – R-B07, R-C17, R-C18 |
| 8 | Build inputs present (UI, standards, NFRs) | ❌ Not done | R-F02 – R-F07 |
| 9 | Housekeeping | ⚠️ Partly | R-G01 – R-G09 |
| 10 | Module-level open questions answered | ❌ Not done | Area H: 50 questions in [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md) Sessions 7–11 |

**Owner decisions recorded so far (16 Nov 2026):** queue = PostgreSQL-backed (closes the choice in R-A04 and makes R-C14 moot); hosting = AWS ap-south-1 (R-A06). The documents have not been updated yet; that happens when Session 1 closes.

### Item types

- **Decision:** the project owner must choose. Agents must not decide these.
- **Edit:** mechanical correction. An agent can apply it once approved.

### Severity

- **Blocker:** the planner cannot plan the demo golden path without it.
- **Major:** the planner or build agent would have to guess.
- **Minor:** cleanup; does not change behaviour.

---

## 3. Area A: Technology and repository decisions

| ID | Severity | Type | Issue | Evidence | Needed |
|---|---|---|---|---|---|
| R-A01 | Blocker | Decision | **New build or evolve the existing app?** An application repository already exists (github.com/dezprox25/Dezolver: Express 4, TypeORM, React/Vite). Its README also describes HR/payroll features outside the 18 modules. | [ARCHITECTURE/01](../ARCHITECTURE/01-ARCHITECTURE-DECISION-RECORD.md) line 24; [11-OPEN-DECISIONS](../ARCHITECTURE/11-OPEN-DECISIONS.md) line 25; [10-IMPLEMENTATION-ROADMAP](../ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md) Phase 0 "Confirm implementation repository and target product scope" | Choose greenfield or migration, and the product scope |
| R-A02 | Blocker | Decision | **Backend framework open:** Express vs NestJS (ADR-002 OPEN). Module 18 legacy evidence mentions a `GlobalErrorFilter` mapping Prisma errors, which implies NestJS + Prisma, while the ADR says Express + TypeORM. | ADR-002 in `11-OPEN-DECISIONS.md` line 12; [18 FUNCTION-SPECIFICATIONS](../FUNCTIONAL-SPECIFICATION/18.%20Edge%20Cases%20&%20Failure%20Handling/FUNCTION-SPECIFICATIONS.md) line 25 | Pick the framework |
| R-A03 | Blocker | Decision | **ORM:** TypeORM is PROPOSED, not approved. | ADR-003 | Approve or choose |
| R-A04 | Blocker | Decision | **Three different queue technologies.** Architecture says Redis/BullMQ (OPEN). Starter Infrastructure provisions SQS. The Baseline and Demo Pack chose a PostgreSQL-backed queue. | `ARCHITECTURE/01` line 77, `06` line 123, `11` line 13; `STARTER-INFRASTRUCTURE/01` line 81, `06` line 45; Demo Pack line 11; Baseline line 9, ERR-D08, ERR-D29 | One queue technology everywhere |
| R-A05 | Blocker | Decision | **No buildable Judge0 hosting path.** Starter Infrastructure excludes self-hosted Judge0 and allows the public endpoint for dummy data only. The only compute specified is ECS Fargate, which does not support the privileged containers Judge0's sandbox needs. Judge0 1.13.x also needs cgroup v1. | `STARTER-INFRASTRUCTURE/01` lines 3, 143; `06` lines 108–125; ADR-007 OPEN | Choose contracted provider or self-hosted on EC2 (or similar), and document it |
| R-A06 | Major | Decision | **Hosting:** Architecture describes Render (ADR-008); Starter Infrastructure selects AWS ECS in ap-south-1. | `ARCHITECTURE/09` line 3; `11` lines 16, 96 | Confirm AWS and update Architecture |
| R-A07 | Major | Decision | **Worker topology:** Architecture has three workers (submission, notification, platform); Starter Infrastructure has two. | `ARCHITECTURE/02` lines 12–14; `STARTER-INFRASTRUCTURE/01` lines 20–22 | Pick two or three |
| R-A08 | Major | Decision | **Realtime:** Architecture and Starter Infrastructure plan Socket.IO. NOTIF-D22/D27 and CON-D28 say no WebSocket in v1, while SUBMIT-D03/D25 mention WebSocket hints. | `ARCHITECTURE/02` lines 154–156; `STARTER-INFRASTRUCTURE/README` line 75 | Polling only, or WebSocket in v1 |
| R-A09 | Major | Decision | **Redis role:** Architecture uses Redis as job transport; the Baseline says cache and coordination only. Starter Infrastructure suggests deferring ElastiCache, but ERR-D08/D10 make auth and submission fail closed without Redis, and no database fallback is defined. | `ARCHITECTURE/09` lines 27, 39; `STARTER-INFRASTRUCTURE/08` line 112, `09` line 33 | Provision Redis from day one, or define a fallback |
| R-A10 | Minor | Decision | **PostgreSQL 15** reaches community end of life in November 2027. | `STARTER-INFRASTRUCTURE/04` lines 17, 42 | Consider PostgreSQL 16 or 17 for a new build |
| R-A11 | Major | Decision | **Frontend stack** is inferred from the existing app (React 18 + Vite), not decided. | `STARTER-INFRASTRUCTURE/03` line 7 | Confirm the frontend framework and UI library |

---

## 4. Area B: Demo golden-path blockers

Golden path: College → Department → Section → Student → Published Problem → Code Submission → Judge0 → Evaluation.

| ID | Severity | Type | Issue | Evidence | Needed |
|---|---|---|---|---|---|
| R-B01 | Blocker | Decision | **No invitation, activation or first-password flow.** Only ACTIVE users may log in (AUTH-D09), the invite flow is "decision required", and AUTH-D22 limits email to password/email change. A new Student can never become ACTIVE. FSM-D08 adds a 7-day invite rule that Module 1 does not have, and Module 2 calls 7-day expiry legacy. | [Module 1 README](../FUNCTIONAL-SPECIFICATION/1.%20Authentication%20&%20User%20Lifecycle/README.md) lines 780, 1128, 1805; Baseline line 225; Module 2 README line 92 | Define the onboarding flow |
| R-B02 | Blocker | Decision | **No demo entitlement.** ERR-D27 requires an explicit free/demo entitlement; Module 3 never defines one. SUB-D11 activates a subscription only after payment, and SUB-D21/D24 block Students until seats are allocated. | Baseline line 274; [Module 3 ADOPTED-DECISIONS](../FUNCTIONAL-SPECIFICATION/3.%20Subscription%20&%20Seat%20Management/ADOPTED-DECISIONS.md) line 26 | Define the demo/free entitlement |
| R-B03 | Blocker | Decision | **No owner for the supported language list.** PROB-D10 requires a language to publish. Module 5 defers it to Module 6; Module 6 defers it to "implementation design". The Demo Pack lists four languages, but no module adopts them. | Module 5 README line 1187; Module 6 README line 201; Demo Pack lines 19–24 | Adopt the language list in Module 6 |
| R-B04 | Major | Decision | **No onboarding API in the demo.** The Demo Pack has no endpoints to create Colleges, Departments, Sections or users, so the first half of the golden path exists only as seed data, yet "College Management" is listed as a demo screen. | [Demo Pack](../IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md) lines 30–50, 58 | Seed-only, or add the endpoints |
| R-B05 | Blocker | Edit | **Draft test cases cannot be stored.** `test_case.problem_version_id` is NOT NULL, but a version exists only after publishing, so `PUT /problems/:id/test-cases` on a draft has nowhere to write. | [001_demo_schema.sql](../IMPLEMENTATION/demo/001_demo_schema.sql) lines 127–132; PROB-D17 | Add a draft revision / draft test case table |
| R-B06 | Major | Edit | **Missing demo tables and columns:** no outbox table (Demo Pack step 6 writes a `SubmissionGraded` event); no rejudge reason or requester column; no audit table for privileged raw views. | Demo Pack lines 49–50, 75; schema | Add outbox, audit and rejudge-request fields |
| R-B07 | Blocker | Edit | **Memory limit vs Judge0's maximum.** The Demo Pack converts 256 MiB to `memory_limit = 262144` KB. *Corrected 17 Nov 2026:* the Judge0 API documentation shows a `max_memory_limit` of 256000 KB, but the shipped v1.13.1 `judge0.conf` defaults to 512000 KB, so rejection depends on the deployed setting, not a certainty. Resolved by OWN-2.7 (256000 KB per submission, server maximum set explicitly). | Demo Pack line 26; Judge0 CE `/config_info` | 256000 KB, or raise the server maximum (S6) |
| R-B08 | Major | Decision | **Judge0 language IDs may not exist on a self-hosted 1.13.1.** IDs 91/102/105/109 appear to come from the hosted catalogue. The linked API page documents v1.13.0. | Demo Pack line 17; `STARTER-INFRASTRUCTURE/06` line 167 | Confirm the Judge0 image/flavour and its `/languages` |
| R-B09 | Major | Decision | **Percent rounding conflict.** EVAL-D18 uses a whole number; the Demo Pack and schema use 2 decimals. With 2 of 3 cases passed: 67 vs 66.67. | Module 7 ADOPTED-DECISIONS line 30; Demo Pack line 74 | Choose one (S2) |

---

## 5. Area C: Contradictions between documents

| ID | Severity | Type | Issue | Evidence |
|---|---|---|---|---|
| R-C01 | Major | Edit | **Outbox adopted in one place, "proposed" in others.** FSM-D15, AUD-D07 and NOTIF-D25 adopt it, as do the Baseline's platform rules. | `ARCHITECTURE/06` line 35 ("candidate"); `11` line 17 (ADR-009 PROPOSED); `STARTER-INFRASTRUCTURE/06` line 93; `TARGET-SCHEMA-BLUEPRINT.md` line 147 |
| R-C02 | Major | Decision | **Audit fail-closed rule contradicts itself.** AUD-D07 makes required audit events fail closed platform-wide; several documents say it must not be applied globally. | Baseline line 170; Module 15 README lines 268, 279, 320, 406; `EVENT-STATE-RESILIENCE.md` lines 57, 146, 164; `PLATFORM-INTEGRATION-MATRIX.md` line 102 |
| R-C03 | Major | Edit | **SUB → SUBMIT ID migration incomplete, but reported done.** Old `SUB-D` IDs still cite Module 6 meanings, which now collide with Module 3. Example: `RBAC-PAGE-DB-ALIGNMENT.md` line 30 cites SUB-D17 for submissions, but SUB-D17 is Module 3's invoice rule. Requirement IDs SUB-V/R/### clash between Modules 3 and 6. | `TARGET-SCHEMA-BLUEPRINT.md` lines 19, 98; Module 17 README line 135; Module 18 files; Module 11 README line 340; `QA-AND-ID-TRACEABILITY.md` line 160 vs `IMPLEMENTATION-READINESS.md` line 152 |
| R-C04 | Major | Edit | **Ticket and Contest enum changes not in the migration register.** TICKET-D01/D08 replace statuses, priorities and categories; CON-D04 adds DRAFT/CANCELLED/ARCHIVED. Module 14 README still says "use only these current enum values". | Baseline lines 142, 149; Module 14 README lines 69, 328; Module 17 README lines 82, 138, 256; `SCHEMA-MIGRATION-REGISTER.md` line 80 |
| R-C05 | Minor | Decision | **Certificate status:** CERT-D18 allows ISSUED/REVOKED/EXPIRED; CERT-D26 keeps PENDING/FAILED until the artifact is stored. | Baseline line 101 |
| R-C06 | Minor | Decision | **Creator-based permission:** CERT-D23 lets an HOD edit "own/created templates"; the RBAC alignment says authority must not come from who created a record. | `RBAC-PAGE-DB-ALIGNMENT.md` lines 52, 74 |
| R-C07 | Minor | Edit | **Audit QA cases contradict:** AUD-QA-104 says "do not add a dedicated result/status column"; AUD-QA-124 expects a dedicated outcome column (AUD-D21). | Module 15 QA lines 134, 176 |
| R-C08 | Minor | Edit | **Field name:** `contextType/contextId` vs `context/contextId`. | Module 6 README line 1300; Module 9 ADOPTED-DECISIONS line 46; `TARGET-SCHEMA-BLUEPRINT.md` line 138 |
| R-C09 | Minor | Edit | **Units:** "MB" in PROB-D11 vs "MiB" in SUBMIT-D15/EVAL-D17. | Module 5 and Module 7 decisions |
| R-C10 | Minor | Edit | **Judge0 MLE:** Module 7 README line 750 says "12 MLE"; EVAL-D13 says there is no MLE status. The demo schema enum includes `MEMORY_LIMIT_EXCEEDED`. | Module 7 README line 750; schema line 14; S7 |
| R-C11 | Minor | Edit | **FINANCE_TEAM discrepancy still flagged** in Architecture, though the Baseline and Blueprint resolve it. INVITED is still open in `08` though FSM-D08 settles it. | `ARCHITECTURE/05` line 116, `08` lines 31, 81, `10` line 29, `11` line 24 |
| R-C12 | Major | Edit | **Readiness status contradictions.** The root README says "9.2/10 demo ready"; the Implementation Readiness report says "NOT IMPLEMENTATION-READY". The readiness report also lists Module 17 as "FSM-D01–D25 open", while the Baseline adopts FSM-D01–D25. | [README](../README.md); `IMPLEMENTATION-READINESS.md` Module 17 row; Baseline lines 218+ |
| R-C13 | Minor | Edit | **Error envelope:** ERR-D01–D04 adopt the envelope and HTTP codes, but Module 18 README says "target envelope/mapping open". | Baseline lines 248–251; Module 18 README line 80 |
| R-C14 | Major | Decision | **SQS settings break adopted retry rules** (only if SQS stays): DLQ retention 14 days max vs 90 days required (ERR-D14/D21); maxReceiveCount 5 vs up to 8 retries (ERR-D13); visibility 300 s vs 30 s lease (ERR-D28). | `STARTER-INFRASTRUCTURE/06` lines 60, 67, 68 |
| R-C15 | Major | Decision | **Per-College fairness not designed in infrastructure.** ERR-D12/D28 require a weighted fair queue per College; Starter Infrastructure has a single submissions queue. | `STARTER-INFRASTRUCTURE/06` line 53 |
| R-C16 | Major | Decision | **Audit immutability not provisioned.** AUD-D09 requires a daily signed Object-Lock manifest and KMS keys; Object Lock is "OFF initially" and AWS-managed keys are the default. | `STARTER-INFRASTRUCTURE/05` line 29, `07` line 38 |
| R-C17 | Minor | Edit | **Idempotency window:** the contract says replays last 24 hours; the unique index makes a key permanent. | Demo Pack line 13; schema lines 148–149 |
| R-C18 | Major | Decision | **Problem audience in the schema:** `GLOBAL` scope still requires a College and Department; `SECTION_ONLY` has no table listing the Sections. | Schema lines 99–111 |

---

## 6. Area D: Product Decision Baseline not applied

The [Product Decision Baseline](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) settled 219 decisions for Modules 10–18. The module documents were not updated. All items are **Edit** and can be applied by an agent once approved.

| ID | Severity | Issue | Evidence |
|---|---|---|---|
| R-D01 | Major | **Module decision logs still say "Open".** Contests marks CON-D03/D16/D19 open; Module 17 has 25 "Open" rows; the specification index says Modules 10–18 "remain open". | Module 11 README lines 286, 299, 302; Module 17 README; [FUNCTIONAL-SPECIFICATION/README](../FUNCTIONAL-SPECIFICATION/README.md) lines 32–49 |
| R-D02 | Major | **Contest sub-documents contradict the Baseline.** 11.4 keeps the penalty TBD (CON-D16: none). 11.6 calls tie-breaking "entirely unresolved" (CON-D19 settles it). 11.5 grants Finance "View" (CON-D03: none). 11.3 leaves the counted attempt TBD. | [11.3](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.3%20Contest%20Scoring/README.md) line 19; [11.4](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.4%20Contest%20Penalty/README.md) line 19; 11.5 lines 11, 26; [11.6](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.6%20Contest%20Tie%20Breaking/README.md) line 11 |
| R-D03 | Major | **Cross-module reviews are stale.** RBAC alignment lists Group/Contest/Certificate/Ticket/Notification decisions as open; the Blueprint covers only AUD-D01–D06 and calls the outbox "recommendation only". | `RBAC-PAGE-DB-ALIGNMENT.md` lines 24–29, §7.5; `TARGET-SCHEMA-BLUEPRINT.md` lines 144, 147, 151 |
| R-D04 | Minor | **Stale TBD text under "adopted" headers.** "Adopted" and "Source-first draft" are not status values allowed by the Specification Standard §10–11. | Module 9 FUNCTION-SPECIFICATIONS lines 57–64; Module 1 README line 339 |
| R-D05 | Major | **QA expected results still expect TBD behaviour,** so tests built from them would test the wrong thing. | CON-QA-084, CON-QA-089, CON-QA-093–102, CON-QA-121 |

---

## 7. Area E: Contest ranking and Judge0

Covered in full in [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md).

| ID | Suggestion | Type |
|---|---|---|
| S1 | Best attempt counts per contest problem | Decision |
| S2 | Percent with 2 decimals everywhere (same as R-B09) | Decision |
| S3 | Tie-break uses the Student's submission time | Decision |
| S4 | Add a per-problem contest result entity | Decision |
| S5 | Remove stale TBD text in contest sub-documents (same as R-D02) | Edit |
| S6 | Fix the demo memory limit (same as R-B07) | Edit |
| S7 | Handle the missing Memory Limit Exceeded status (same as R-C10) | Decision |
| S8 | Document Judge0 server settings: network off, private, auth, queue size, submission deletion | Edit |
| S9 | Wrong-attempt tie-breaker, v2 only | Decision |

---

## 8. Area F: Missing build inputs for agents

| ID | Severity | Type | Issue | Needed |
|---|---|---|---|---|
| R-F01 | Blocker | Decision | **No document precedence rule.** The README names three governing sources (modules, Blueprint, Baseline) but not which wins when they disagree. Module 1 has its own local "Section 16 supersedes" rule. | One written order, e.g. Baseline > module ADOPTED-DECISIONS > Blueprint > module README > Architecture > Starter Infrastructure > source extracts |
| R-F02 | Blocker | Decision | **No UI designs in the repository.** Page–DB mappings reference Figma, but there are no screen designs, wireframes or component specs. A build agent cannot build the frontend from text alone. | A Figma link/export or written screen specs, at least for the demo screens |
| R-F03 | Major | Decision | **API contracts exist only for the demo (19 endpoints).** Modules 1–5, 8, 9, 13, 14 and 17 define no endpoints. | Either the planner designs an OpenAPI contract from the specs for owner approval (recommended), or contracts are written first |
| R-F04 | Major | Decision | **No engineering standards.** No repository structure, coding/lint rules, test stack, branching or CI document. These feed the agent instruction file. | An engineering standards document |
| R-F05 | Major | Decision | **No non-functional targets.** p95 latency, concurrent users per College and contest, Judge0 throughput, and RPO/RTO are all left to owners. | Numeric targets, at least for the pilot |
| R-F06 | Minor | Decision | **No sign-off owners.** All approval owners in the architecture register are "TBD / Pending". | `ARCHITECTURE/11-OPEN-DECISIONS.md` lines 104–108 |
| R-F07 | Minor | Edit | **Test data:** only one demo seed exists; QA cases need fixtures (multiple Colleges for tenant-isolation tests, hidden and visible cases, rejudge scenarios). | A test fixture plan |

---

## 9. Area G: Housekeeping

All **Edit**.

| ID | Issue | Evidence |
|---|---|---|
| R-G01 | **27 broken links** into the deleted `functional-spec-from-old code/` folder | Modules 2, 3, 10–18 READMEs (e.g. Module 10 README lines 46, 66, 796) |
| R-G02 | **Wrong archive commit.** The README says the history is at commit `ea5d624`, but that is the commit that deleted it; the files are at `ea5d624^` (`3b73b7c`). | [README](../README.md) "Historical specifications" |
| R-G03 | **Leftover AI citation tokens** (`citeturn621633search1…`) | Demo Pack lines 17, 26 |
| R-G04 | **README over-claims the API:** "18 endpoints" (the table lists 19); request bodies and status codes "fully defined" (only `POST /submissions` is) | Root README "Executive Assessment" |
| R-G05 | **QA counts wrong:** Module 15 has 127 QA rows, not 123, so the total is 2,527, not 2,523. `QA-AND-ID-TRACEABILITY.md` line 48 ("2,391 unique") contradicts line 116 ("2,523 distinct"). | Specification index; CROSS-MODULE-REVIEW README line 77 |
| R-G06 | **Typo:** "the Module 3/6 Module 3/6 identifier collision" | FUNCTIONAL-SPECIFICATION README line 52 |
| R-G07 | **Reference errors:** "all links AWS official" but Judge0 links are included; mislabelled RDS autoscaling link; "Mumbai region" links to a generic page; "budgets cannot stop resources" (AWS Budgets actions can) | `STARTER-INFRASTRUCTURE/10` lines 3, 9, 77–78; `04` line 126; `07` line 117; `09` line 45 |
| R-G08 | **Cost and limit details:** public IPv4 charges missing; "certificate distribution" listed under CloudFront though certificates use S3 pre-signed URLs; SQS size given as 256 KiB, though the limit is now 1 MiB | `STARTER-INFRASTRUCTURE/09` lines 19, 32; `06` line 63 |
| R-G09 | **Platform worker undersized:** 0.25 vCPU / 0.5 GiB for ClamAV scans and PDF rendering will run out of memory | `STARTER-INFRASTRUCTURE/01` line 75 |

---

## 9a. Area H: Module-level open questions (sweep of 16 November 2026)

A second, module-by-module pass looked for behaviour a developer would still have to guess **after** applying every adopted decision and the Baseline. It found 50 genuine open questions. They are written as owner questions, with options and recommendations, in [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md):

| Session in file 04 | Area | Questions | Needed for first demo | Most important |
|---|---|---|---|---|
| 7 | Users, organisation and seats (Modules 1–4) | 14 | 8 | Department seat allocation could block every activation (7.1); membership statuses undefined (7.4) |
| 8 | Problems, submissions and results (Modules 5–7) | 10 | 8 | Student result screen contents undefined (8.1, blocker); 120 s deadline fails under load (8.2) |
| 9 | Labs and Assessments (Modules 8–9) | 6 | 0 | Exam disruption remedy (9.3) |
| 10 | Contests, certificates, notifications, tickets, groups (Modules 10–14) | 14 | 0–1 | Contest finalisation (10.1); email provider (10.8) |
| 11 | Platform-wide | 6 | 0 | **India DPDP Act 2023 compliance not addressed anywhere (11.1); blocker before real students** |

### Additional stale text found (Edit; covered by Session 4 approval)

These still show "TBD", "open" or "decision required" although an adopted decision answers them:

- **Module 1 README:**
  - lines 1613–1621 (AUTH-BR-003/004/011/012)
  - §11.1, §11.4, §12.2 and §15 (around lines 1633–1758)
  - AUTH-QA-012/041/042 still "decision-gated"
- **Module 2 README:**
  - ORG-F008/F012 inputs (lines 422–424, 553)
  - §11 tables (lines 756–830)
  - pagination TBD at lines 280, 360, 469
- **Module 3 README:** lines 923 and 971
- **Module 4 README:** lines 826 and 986
- **Module 5 README:** lines 154, 173–175, 483, 976
- **Module 6 README:** lines 170–366, 625, 676; SUBMIT-QA-062 still names BullMQ, though the queue is PostgreSQL
- **Module 7 README:** 18 "[OPEN DECISION]" markers (lines 105–487) and line 597
- **Module 8 README:** line 701 ("LAB-D06 remains open") and lines 802–894
- **Module 9:**
  - README line 17
  - FUNCTION-SPECIFICATIONS lines 77, 92, 426
  - ASMT-QA-016/026/028/036/043/047/049 still expect TBD
  - README line 763 has a literal `\n\n` in a heading

---

## 10. Recommended order to work through

| Session | Items | Who | Why first |
|---|---|---|---|
| 1 | **R-A01 – R-A11** (technology and repository) and **R-F01** (precedence rule) | Owner decides | Every other fix depends on these |
| 2 | **R-B01 – R-B09** (golden path) and **S1 – S4, S7, S9** | Owner decides; agent edits | Unblocks the demo |
| 3 | **R-C** decisions (R-C02, C05, C06, C14, C15, C16, C18) | Owner decides | Removes ambiguity for the planner |
| 4 | **R-C** edits and **R-D01 – R-D05** (apply the Baseline) | Agent edits; owner reviews | Mechanical once decisions are made |
| 5 | **R-F02 – R-F07** (build inputs) | Owner supplies; agent drafts | Needed before Step 2 planning |
| 6 | **R-G01 – R-G09** (housekeeping), **S5, S6, S8** | Agent edits | Low risk, can run any time |

When every item is closed or explicitly deferred, Step 1 is complete and Step 2 (planner agent) can start.

---

## 11. Method and limits

- Checked by reading the documents, scripted ID and link checks, and parallel review passes over the functional specifications and the architecture and infrastructure documents. A sample of findings was re-verified against the files.
- The SQL was reviewed by reading only. It has not been executed against PostgreSQL.
- Judge0 behaviour is taken from the official Judge0 CE v1.13.1 API documentation. Deployed `/config_info`, `/languages` and `/statuses` remain the runtime authority.
- No existing document was modified by this review.
