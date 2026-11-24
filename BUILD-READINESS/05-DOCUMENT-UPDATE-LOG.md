# Document Update Log: Owner Decisions Applied (16–18 November 2026)

**Scope:** every Product Owner decision from Sessions 1–12 (OWN-1.1 … OWN-12.16), plus the approved mechanical fixes (Session 4) and housekeeping (Session 6), applied across the repository.
**Decision source:** [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)
**Method:** six parallel editing passes, each owning a separate set of folders, followed by a central verification pass. `docs/` (source evidence) was not modified. Nothing has been committed to git yet.

---

## 1. Totals

| Measure | Result |
|---|---|
| Existing files modified | 99 (`git diff --stat`: 5,755 insertions, 4,225 deletions) |
| New files | Decision baseline addendum; `IMPLEMENTATION/demo/README.md`; this `BUILD-READINESS/` folder |
| Relative links checked | 536; **0 broken** after this log was added |
| Links into the deleted legacy folder | **0**; all replaced with plain-text references to archive commit `3b73b7c` |
| Leftover "pending F-n" markers | **0** |
| QA cases | **2,634** (was 2,527); **0 duplicate IDs**. Now 2,692 after the 23 Nov update (Section 5) |

### QA cases per module (recounted 18 Nov 2026)

| Module | Before | After | Module | Before | After |
|---|---:|---:|---|---:|---:|
| 1 Authentication | 68 | 75 | 10 Groups | 140 | 149 |
| 2 Organisation | 90 | 94 | 11 Contests | 148 | 157 |
| 3 Subscription & Seats | 132 | 141 | 12 Certificates | 88 | 98 |
| 4 Course & Enrollment | 180 | 181 | 13 Notifications | 90 | 99 |
| 5 Problem Management | 200 | 208 | 14 Support Tickets | 117 | 124 |
| 6 Code Submission | 180 | 194 | 15 Audit Logging | 127 | 131 |
| 7 Evaluation | 200 | 205 | 16 Student Analytics | 129 | 129 |
| 8 Labs | 188 | 188 | 17 State Machines | 130 | 136 |
| 9 Assessments | 188 | 188 | 18 Edge Cases | 132 | 137 |

Obsolete contest-penalty cases (CON-QA-093–102) and TICKET-QA-050 are kept and marked "Not applicable in v1" rather than deleted.

---

## 2. Changes by folder

### ARCHITECTURE/ (12 files)
- ADR register closed for framework, ORM, queue, workers, Judge0 hosting, hosting, outbox, realtime, cache and frontend (OWN-1.x, 12.1, 12.2). ADR-001 (architecture shape) and ADR-010 (service extraction) remain PROPOSED until the OWN-5.5 sign-offs.
- Two workers, PostgreSQL queue and outbox, REST polling only, Redis deferred, PostgreSQL 17, Kysely + SQL migrations, SES.
- Selective audit fail-closed (OWN-3.1); audit gate owner and deadline (OWN-12.13).
- Render described as the legacy app's host only.
- Sign-off owners filled in from OWN-5.5.

### STARTER-INFRASTRUCTURE/ (11 files)
- SQS design replaced by the PostgreSQL queue, with per-College round-robin and bounded concurrency (OWN-3.4, 12.15). The SQS limit conflict (R-C14) is moot.
- ElastiCache optional and deferred; PostgreSQL 17.
- **New Judge0 EC2 host design** (§4 of `06`) and Phase 7 provisioning checklist (`08`): private execution subnet, security groups, cgroup v1 host, server settings kept separate from per-submission limits, and monitoring endpoints.
- SES setup (OWN-10.8, 12.3); Object Lock deferred behind the production gate (OWN-3.5, 12.13).
- Pilot targets (OWN-5.4).
- Reference and cost corrections (R-G07, R-G08). The worker-size warning is added, but the sizing values are unchanged (R-G09).

### IMPLEMENTATION/ (3 changed + 1 new)
- **Demo Pack rewritten** for the expanded demo scope (OWN-2.4):
  - stack and roles
  - invitation flow and DEMO/TRIAL entitlements
  - full API and screen tables for all five roles
  - result contract, deadlines, recovery, idempotency, limits and Judge0 rules
- **Demo schema:**
  - 13 new tables, 5 new enums, a `RECOVERY` run reason
  - academic batch and GLOBAL scope removed
  - draft test cases; a contest-reserved flag
  - publish requires at least one visible case; time limits enforced by checks
  - immutable published content and audit log
- **Seed:** all five roles, a DEMO entitlement, and language rows disabled until they are verified against `GET /languages`.
- **New `demo/README.md`** explains how to apply the files and how to verify the language mapping.
- **Validation:** checked by script and by hand; **never executed**, because no PostgreSQL is available on this machine.

### FUNCTIONAL-SPECIFICATION/ Modules 1–18 (52 files)
- **Modules 1–4:**
  - invitation activation via SES, with acceptance counting as verification
  - mandatory email; membership statuses; register number
  - Finance has no Student rights; reactivation and transfer rules
  - sessions, pagination, Department-seat cap, invite-time seat reservation, DEMO/TRIAL
  - academic batch dropped; Practice/Course use the latest Problem version
  - new decisions AUTH-D26–D33, ORG-D43, SUB-D41–D42, COURSE-D41
- **Modules 5–9:**
  - draft test cases; no GLOBAL; Section targeting; size limits and ZIP import
  - time multipliers with the 5 s / 15 s caps; 256000 KB memory; at least one visible case
  - contest-only visibility
  - PostgreSQL queue; polling; 24 h idempotency; deadlines and recovery
  - starter templates; plagiarism out of scope; 2-decimal half-up percentages
  - result-screen contract and neutral statuses during exams
  - autosave, disruption attempts, per-Student result release, limits
  - Module 6 requirement IDs migrated SUB → SUBMIT (80 occurrences); `context`/`contextId` naming adopted
  - new decisions SUBMIT-D29–D31, EVAL-D28, LAB-D39, ASMT-D37
- **Modules 10–14:** all 11 November Baseline decisions marked Adopted, plus:
  - Section-linked Groups and invite codes
  - contest best-attempt scoring, tie-break, per-problem result entity, finalisation, leaderboard and registration window
  - penalty sub-module marked not applicable
  - certificate lifecycle, Department-scoped templates, bulk issue and public verification
  - SES, scoped announcements and in-app assignment notices
  - new ticket enums, resolution targets, routing and manual escalation flag
- **Modules 15–18:** all Baseline decisions marked Adopted, plus:
  - selective fail-closed audit; audit gate; metadata limits
  - analytics candidates recorded as *not adopted*
  - full lifecycle tables (invitation, membership, certificate, contest, ticket)
  - Redis dependency replaced by PostgreSQL rate limiting
  - rate-limit defaults; round-robin; deadlines

### FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/ (10 files changed + 1 new)
- **New:** the 16 November decision baseline addendum. The 11 November Baseline only gained a header note saying it is extended and superseded where stated.
- **Target Schema Blueprint:** outbox adopted; entities for Modules 10–18 and all new OWN entities added; the demo schema's new enums and tables listed.
- **Schema Migration Register:** MIG-21–28 added (Ticket, Contest, membership, entitlement, Problem scope/limits, academic batch, certificate, draft test cases).
- **RBAC alignment:** Finance/HOD/Manager rules; SUB-D17 corrected to SUBMIT-D17.
- **Event/integration documents:** outbox, fail-closed rule, no WebSocket, PostgreSQL queue.
- **Implementation Readiness:** module rows rewritten; still **NOT IMPLEMENTATION-READY**.
- **QA traceability:** totals and ranges updated.

### Index and repository README
- **FUNCTIONAL-SPECIFICATION/README:** both baselines linked; precedence rule added; decision ranges and QA counts updated; typo fixed.
- **FUNCTIONAL-SPECIFICATION-STANDARD v1.1:** precedence rule §2a added; "Adopted" status allowed.
- **Root README:**
  - 9.2/10 rating removed; readiness shown separately per area (overall NOT IMPLEMENTATION-READY)
  - chosen stack listed
  - archive commit corrected to `3b73b7c`
  - endpoint over-claims removed

---

## 3. Corrections made during verification

| Item | Correction |
|---|---|
| Judge0 defaults | The earlier review claimed Judge0's default `max_memory_limit` is 256000 KB, so 262144 KB "would always be rejected". The shipped v1.13.1 `judge0.conf` defaults to **512000 KB** (and `ENABLE_NETWORK=false`); the 256000 figure comes from the API documentation's example. Review files 02 and 03 are corrected. The decision (256000 KB, server maximum set explicitly) is unaffected. |
| `contextType` | 7 remaining uses in Module 11 changed to `context` (R-C08). |
| Decision ranges | SUB-D01–D42 in the Implementation Readiness report and the Blueprint. |
| Academic batch | ANA-D11 added to the list of decisions superseded by OWN-7.5. |

---

## 4. Not done here (by design)

- **No git commit.** The owner reviews and approves before committing.
- **Drafts approved for preparation**, each to be written for owner approval in the next step:
  - engineering standards (OWN-5.3)
  - notification catalogue (OWN-10.9)
  - audit event manifest (OWN-11.3)
  - state-transition catalogue (OWN-11.4)
  - analytics definitions (OWN-11.5)
  - test fixture plan (OWN-5.6)
- **Session 13** small follow-ups (21 items) are recorded in [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md). None blocks Step 2.
- **Remaining narrative "TBD" words** in older function narratives of Modules 1, 2 and 4 (UI copy and engineering detail). Each document's precedence statement says the adopted decisions override them; they are cleaned up during Step 2 task planning.

---

## 5. Update of 23 November 2026: Sessions 13–14 applied

**Decision source:** Section 12 of the decision baseline addendum (OWN-13.1 … OWN-13.21, OWN-14.1 … OWN-14.3). Applied by three parallel editing passes, then verified centrally.

| Measure | Result |
|---|---|
| Relative links checked | 549; **0 broken** |
| QA cases | **2,692** (was 2,634); **0 duplicate IDs** |
| QA changes by module | M1 75→86, M2 94→96, M3 141→146, M5 208→224, M6 194→199, M7 205→206, M8 188→190, M9 188→191, M12 98→99, M15 131→132, M17 136→144, M18 137→140 |

Main changes:
- **Module 1:**
  - TOTP MFA with recovery codes, mandatory before go-live (AUTH-D07)
  - no impersonation in v1 (AUTH-D14 narrowed)
  - user reactivation and self-removal safeguards (AUTH-D34, D35)
- **Module 2:** College creation only through onboarding → review → approval (ORG-D11, D43).
- **Module 3:** DEMO/TRIAL end behaviour (SUB-D41); seat-limit reduction rejected (SUB-D43).
- **Module 5:** **bulk Problem import** (PROB-F026, PROB-D26); audience change → new version (PROB-D17).
- **Module 6:**
  - Judge0 cleanup after persistence (SUBMIT-D32)
  - mandatory idempotency + optimistic concurrency (SUBMIT-D33)
  - duplicate §19 validation IDs renumbered to SUBMIT-V32–V46
- **Rounding:** round half up in Modules 7, 8, 9, 11, 16.
- **Labs/Assessments:** no GLOBAL audience; max score ≤ 1,000 for Labs only.
- **Modules 12–18:**
  - certificate titles unique per Department
  - Finance announcements denied
  - ticket reopen/escalation rules; clean start with no legacy data
  - audit pagination exception confirmed
  - bulk-import job states (FSM-F016)
  - load-test target (ERR-D33); error catalogue in Step 2
- **Cross-module:** Blueprint and migration register (MIG-29–33) gain import jobs, MFA fields, version columns, the audience-version rule and a JudgeRun cleanup field. RBAC adds import permissions and self-action safeguards.
- **Demo Pack and SQL:**
  - onboarding workflow and import endpoints
  - new tables `college_onboarding`, `problem_import_job`, `mfa_recovery_code`; `version` columns
  - provisional sizes for 500 users / 150 simultaneous submissions
  - `ENABLE_SUBMISSION_DELETE=true`
  - SQL checked structurally (32 tables, no errors); **still not executed**

New small gaps found during this pass are recorded as **Session 15** (10 items, none blocking) in [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md).

---

## 6. Update of 23–24 November 2026: Session 15 applied, and the project overview

- **Session 15 decisions** (OWN-15.1 … OWN-15.10, Section 13 of the addendum) applied to Modules 1, 3, 5, 8, 9, 13, 15, 17, 18, the cross-module reviews, the architecture and the demo pack and schema. These cover:
  - Subscription-level DEMO/TRIAL expiry
  - seat usage that includes pending invitations
  - the reactivation 409 rule
  - MFA recovery with 10 codes
  - College-wide Lab/Assessment audience kept
  - bulk-import access, duplicate rule and format
  - Manager Problem authoring in the demo
  - the notification paging exception
  - removal of the stale RBAC line
- **QA cases: 2,729** (was 2,692); 0 duplicate IDs. **Links: 0 broken.**
- **New:** [DEZOLVER-PROJECT-OVERVIEW.md](../DEZOLVER-PROJECT-OVERVIEW.md). A plain-language overview of the platform, **all 325 functions** (one line each, with who can use them), key platform rules, architecture and infrastructure; linked from the root README.
- **Session 16** (5 small, non-blocking items) is added to the question file.
- **Still not done by design:** no implementation and no SQL execution (the owner's approvals do not authorise them).

---

## 7. Update of 24 November 2026: main features in the demo (OWN-16.6)

- **Decision OWN-16.6** recorded in Section 14 of the addendum: Labs, Assessments, Groups, Contests, Certificates and Student Analytics are main features and are in the demo in full; built after the submission pipeline. No adopted functional decision changed.
- **Updated:**
  - [DEZOLVER-PROJECT-OVERVIEW.md](../DEZOLVER-PROJECT-OVERVIEW.md): "In the demo?" column, demo scope note, demo plan D1–D7 in §6.6, role-by-role demo scope in §8
  - [Architecture roadmap](../ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md): new §2a demo plan (milestones D1–D7 mapped to Phases 1–6)
  - [Demo Implementation Pack](../IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md): demo path, new §8a (contracts, schema sources and screens for the six modules), §8 scope line, §10 item for the missing SQL, acceptance checklist
  - [demo/README.md](../IMPLEMENTATION/demo/README.md), [01-AGENTIC-BUILD-PLAN.md](01-AGENTIC-BUILD-PLAN.md) task order, root README, this folder's README
- **New questions:** 16.7 (Courses in the demo, ★ yes) and 16.8 (Support Tickets, ★ after the demo).
- **Not done yet:** the demo SQL for the six modules (to be drafted as `003`+ migrations from the Target Schema Blueprint). No SQL executed.

---

## 8. Update of 24 November 2026: demo scope answers (Session 16)

- **Recorded** in the addendum Section 14: OWN-16.7 (Courses in the demo), OWN-16.8 (Support Tickets right after the demo), OWN-16.9 (dummy data and internal testers), OWN-16.13 (Manager add/remove/view Students, no editing), OWN-16.15 (simple analytics definitions), OWN-16.16 (Notifications in v1, not the demo), OWN-16.17 (main audit events only), OWN-16.18 (write the demo SQL), OWN-16.19 (OpenAPI for all demo screens), OWN-16.20 (Figma given at build time).
- **New:** [DEMO-AUDIT-EVENT-LIST.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md) (draft for approval) and [003_demo_main_features.sql](../IMPLEMENTATION/demo/003_demo_main_features.sql) (draft, not executed).
- **Updated:** overview, roadmap §2a, Demo Pack, demo README, build plan, READMEs, Modules 1, 4, 13, 14, 15 and 16.
- **New questions:** 16.21 (what Manager "add"/"remove" means), 16.22 (Manager rule in v1), 16.23 (account emails in the demo); 16.14 rewritten in plain words.
- **Held by the owner:** 16.10 (Judge0 self-hosting timing), the state-transition catalogue, engineering standards and the test data plan.

---

## 9. Update of 24 November 2026: Courses out of the demo (OWN-16.24)

- **OWN-16.24** (supersedes OWN-16.7): Course & Enrollment is not in the demo; built after it. Certificates in the demo come from Contests only; Group–Course Problem links are not shown.
- **New question 16.25:** how Labs work without a Course (★ A: no Course link in the demo; audience + optional Groups).
- **SQL 003:** Course tables removed (course, course_section, course_problem, course_enrollment, group_course_problem); `lab_assignment.course_id` removed; `certificate` keeps a Contest source only in the demo.
- **Updated:** overview, roadmap §2a, Demo Pack, demo README, build plan, READMEs, Modules 4 and 8.

---

## 10. Update of 24 November 2026: Labs are not linked to Courses (OWN-16.25)

- **OWN-16.25** (answers question 16.25, extended beyond the demo): Labs never belong to a Course. Lab eligibility is the Student's Section in the Lab audience plus linked Groups; LAB-D14 amended. Labs and Assessments are separate features, each with a short description (Lab = lab exercises, Assessment = tests).
- **New questions 16.26–16.30:** Lab vs Assessment rules; a "Lab problem" marking kept out of Contests; Assessments using Contest Problems; Manager publishing; several Groups on an Assessment.
- **Updated:** baseline, questions file, Module 8 (LAB-D14 and amendment banner, README note), Module 4 README, overview (Modules 8 and 9), Demo Pack M8 row, SQL 003 comment.
- **Not yet rewritten:** the remaining Course wording inside Module 8 (LAB-D01, LAB-D05, LAB-D12, README data model, LAB-F017 text). It is marked as superseded and will be rewritten once 16.26–16.30 are answered.

---

## 11. Update of 24 November 2026: Labs and Assessments (OWN-16.26–16.30)

- **OWN-16.26:** Labs and Assessments keep different rules; a Lab is for solving lab Problems, not ranking. **New question 16.31:** whether Labs keep a score.
- **OWN-16.27:** no "Lab problem" type. **OWN-16.28:** Problems are shared by Labs, Assessments and Contests; released Contest Problems may be used in Assessments; no Assessment–Contest link. **OWN-16.29:** Manager drafts, HOD publishes.
- **OWN-16.30:** any number of Groups per Assessment (AssessmentGroup). Amended ASMT-D06, D07, D32, D33 and the Module 9 README; SQL 003: `assessment_revision.group_id` replaced by the immutable `assessment_revision_group` table.
- **Also fixed:** Demo Pack §10 still said "milestone D2 (Courses)"; now D5 only.

---

## 12. Update of 24 November 2026: Lab score (OWN-16.31)

- **OWN-16.31:** Labs keep the max score and each Student's best score as feedback on that Lab only; never used for any ranking or Certificate. Updated: baseline, questions file, overview Module 8, Module 8 README note and amendment banner.
- The remaining Course wording inside Module 8 (LAB-D01, LAB-D05, LAB-D12, README data model, LAB-F017) is still marked superseded by OWN-16.25 rather than rewritten.
