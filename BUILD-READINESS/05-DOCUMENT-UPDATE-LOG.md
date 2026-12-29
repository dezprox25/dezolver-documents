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

---

## 13. Update of 25 November 2026: outside review of the documents

An outside agent's review listed missing details (A1–A14, D1–D8), conflicts (B1–B17), overlaps and QA gaps. Outcome of each item:

**Fixed directly (follow from decisions already made):**
- **B1, B2:** Lab README, decisions (LAB-D01/D05/D12/D32/D33/D36/D38), the fixture list and 30 QA rows rewritten to OWN-16.25 (no Course link, no CourseEnrollment); RBAC alignment now says the source "Courses & Labs" page is split; Blueprint §7 drops `LabAssignment.courseId`; integration matrix and Module 4 updated.
- **B3:** Assessment function specs, ASMT-QA-161, Groups README/specs/QA (GRP-D11 row), Blueprint §8 and the readiness report now use any number of Groups (OWN-16.30, `AssessmentGroup`).
- **B4:** Blueprint §8.1 and SQL comment: `COLLEGE_WIDE` = source `GLOBAL` = College-wide within the owning College.
- **B5:** representation stated (College-wide flag on the revision); who may set it stays question 16.3.
- **B6, D3:** Module 16 specs/README/QA now use OWN-16.15 plus a KPI table built only from adopted decisions (LAB-D17 completed Labs, ASMT-D21–D24 results, finalised Contest standings).
- **B7:** CERT-F001 says Manager has no access (CERT-D06) in Module 12 and the overview.
- **B8–B13:** spec index ranges and counts corrected (AUTH-D35, SUB-D43, PROB-D26 / 26 functions, SUBMIT-D33 / 199 QA, FSM-D27 / 17 functions, ERR-D33); Module 17 says 17 functions; Module 7 says 206 QA; Module 18 says 143 QA; 2,523 totals marked historical (current 2,729).
- **B14:** SQL `contest_problem.points_weight` is now `numeric(6,2)` (source schema).
- **B15:** SQL attempt states now IN_PROGRESS / FINALIZING / RECOVERY_REQUIRED / FINALIZED with an end reason (ASMT-D16/D17/D21); names still provisional until the state catalogue.
- **B16, A10:** no real conflict; one consolidated idempotency rule written in Blueprint §9.3 (ERR-D05/D06, OWN-3.7, OWN-13.10, OWN-15.6) with the demo operation list.
- **B17:** AUTH-D12 carries the OWN-16.13 demo note; v1 is question 16.22.
- **A12:** public `/verify/{code}` row added to the RBAC alignment (OWN-10.7, CERT-D17/D25).
- **D1:** already answered: seat reservation happens in the same database transaction as the invitation (OWN-7.2; demo SQL 001).
- **D5:** already answered: Labs (OWN-16.25) and Assessments (ASMT-D07) never link to Courses; Course certificates per CERT-D01.
- **Overlaps:** precedence rule now names the decision register of every module (ADOPTED-DECISIONS.md for 2–9, README decision log for 1 and 10–18); OWN-16.28 noted on PROB-D16 and the Contest README.
- **A6 (part):** SQL `roadmap_step.is_required` added (ANA-D04/D06).
- **Readiness review 02:** current-status box added; the 16 Nov verdict is marked historical.

**New owner questions (file 04):** 16.32 Contest "valid score" (D6); 16.33 when Contest Problems are released (D7); 16.34 Group department move and member visibility (A11); 16.35 Section deactivation and Manager removal (D8); 16.36 audit details (A8, A9); 16.37 small field details (A13); 16.38 Roadmap steps and demo scope (A6); 16.39 the three held documents (A3, A5).

**Already covered elsewhere (no change):** A1, D2 (planner deliverables, README); A2 (demo audit list drafted, OWN-16.17); A4, D4 (Notifications v1, OWN-16.16); A7 (question 16.1); A14 (production gate after the demo); one M14 QA row already marks ESCALATED as "not applicable"; Certificate `course_id` (after the demo with Courses).

---

## 14. Update of 28 November 2026: Managers manage like the HOD (OWN-16.40)

- **OWN-16.40** (replaces OWN-16.29): Managers create, edit, publish, close, archive and restore Problems, Labs, Assessments and Contests for their own assigned Sections, like the HOD inside the Department.
- **Question 16.41:** first asked about five details; the owner then confirmed "same access level as the HOD" (results release, extra attempts, Contest finalising, several Sections). Still open: (c) Groups, (d) Certificates, (f) releasing Contest Problems for reuse.
- **Updated:** baseline, questions file, overview (roles, Modules 5/9/11, demo screens), banners in Modules 5, 8, 9 and 11, RBAC alignment, roles page. The detailed rewrites were done in the follow-up sweep below.
- **28 Nov, follow-up sweep:** owner confirmed the same access level as the HOD for Labs, Assessments and Contests (answers 16.41 a, b, e). Updated PROB-D01/D02, LAB-D06/D11, ASMT-D01/D10/D19/D24, CON-D02 (both baselines), OWN-9.3, OWN-10.1, OWN-15.8; the README, function specs and QA cases of Modules 5, 8, 9, 11 and 17 that denied Managers publish, archive, release, extra attempts or finalising (PROB-QA-014/046/093/210/223, LAB-QA-030/181, ASMT-QA-014/033/039/108/162); RBAC alignment; Demo Pack API and screens; SQL comments; overview. Lines that only say "the HOD finalises/releases" stay true and were left. Still open: 16.41 (c) Groups, (d) Certificates.
- **28 Nov, check after an outside review:** fixed six lines the earlier search missed (it had excluded any line containing "archive/", which also hid "publish/archive/restore"): Demo Pack bulk import, OWN-14.1, PROB-D26, RBAC alignment (import row and MANAGER scope row), Problem README to-do item, Lab README eligibility line. Corrected the OWN-16.40 amendment list (CON-D02, not CON-D03; PROB-D19, LAB-D01 and ASMT-D26 unchanged). Added QA cases CON-QA-158/159 (Manager publishes and finalises own-Section Contests) and ASMT-QA-193 (Manager grants the extra attempt); QA total now 2,732. Added 16.41 (f) releasing Contest Problems for reuse. Readiness status box dated 28 Nov.
- **28 Nov, second check by the build agent:** RBAC review row "Problems / MANAGER" no longer repeats OWN-15.8's "no publish, archive, restore" (marked replaced by OWN-16.40); ASMT-QA-193 rewritten to the table's five columns with a trace (ASMT-F022, ASMT-D19, OWN-9.3, OWN-16.40); PROB-D01 now opens with the Manager's full Section-only authoring rights; readiness report count note dated 28 Nov.
- **Same day, table check:** 91 rows of the Assessment QA table had six cells under a five-column header (title and steps in separate cells, from the original document). Title and steps are now joined in the "Scenario / steps" cell; no wording changed. All QA tables now match their headers.

---

## 15. Update of 28 November 2026: Session 16 closed and build setup decided

- **Session 16 closed:** the owner accepted the ★ answer for the 21 remaining items (16.1–16.5, 16.10–16.12, 16.14, 16.21–16.23, 16.32–16.39, 16.41). Recorded as OWN-16.x in baseline §15. Questions moved to [archive/04-ANSWERED-SESSION-16.md](archive/04-ANSWERED-SESSION-16.md); file 04 now has no open session.
- **Not yet done:** the module documents listed in each item's "Will be updated" column have not been edited for these 21 items. Until they are, baseline §15 wins (OWN-1.12).
- **Build setup (OWN-17.1–17.8, baseline §16):** code repository `dezprox25/dezolver-app` with `claude/<card ID>` branches; pnpm and Node.js 26 LTS; test and CI tools; Material Design 3 tokens on shadcn/ui (seed `#3FA740`); shadcn setup (Base UI, `maia`, Lucide, Outfit and Geist); responsive and accessibility targets; agent process on Google Drive; architecture sign-off.
- **Architecture sign-off:** ARCHITECTURE/11 §7 approval record filled in (approved 28 Nov 2026, recorded by the owner); ADR-001 marked CLOSED.
- **BUILD-READINESS/README:** current position updated.

---

## 16. Update of 28 November 2026 (second batch): Session 16 decisions applied, held drafts added

- **Applied the 21 Session 16 decisions** (OWN-16.1–16.5, 16.10–16.12, 16.14, 16.21–16.23, 16.32–16.39, 16.41) to the documents in their "Will be updated" column:
  - **Module 1:** AUTH-D12 replaced for v1 (OWN-16.21/16.22) and the Manager bullet updated; AUTH-D34 seat override (OWN-16.4); notes under AUTH-F010 (own profile, full name), AUTH-F012 (break-glass) and AUTH-F013 (own sessions only). **To reconcile:** the function table still lists a SUPER_ADMIN "Security / Sessions" page; under OWN-16.37(c) it may show only the SUPER_ADMIN's own sessions.
  - **Module 3:** SUB-R16 override note (OWN-16.4).
  - **Modules 5, 8, 9:** PROB-D26 (OWN-16.5), PROB-D21 (OWN-16.33), LAB-D32 and ASMT-D06 (OWN-16.2/16.3); the OWN-16.40 banners now state the OWN-16.41 details.
  - **Module 10:** GRP-D02, D03, D12, D16 and notes under GRP-F004/F008 (OWN-16.34, 16.35, 16.41).
  - **Module 11:** CON-D17 (OWN-16.33) and CON-F003 title rule (OWN-16.37).
  - **Module 12:** CERT-F006 "valid score" and Manager rule (OWN-16.32, 16.41).
  - **Module 13:** account emails in the demo (OWN-16.23).
  - **Module 15:** notes under AUD-F002, F003, F005, F009 (OWN-16.36, 16.12).
  - **Module 16:** ANA-D04, ANA-D23 and ANA-F001–F005 note; readiness lines (OWN-16.38).
  - **Module 17:** FSM-D27 and its register row (OWN-16.1); FSM-F017 note.
  - **Overview, Demo Pack, roadmap §2a, Starter Infrastructure 06, RBAC alignment, Target Schema Blueprint:** stale "question 16.x" references replaced; Judge0 timing (OWN-16.10); v1 exclusions list (OWN-16.14); Manager Groups and Contest Problem release (OWN-16.41).
- **Stale text fixed:** ARCHITECTURE/04 now says pnpm and Node.js 26 LTS (OWN-17.2); "not yet drafted" for the state-transition catalogue replaced across Module 17 and the cross-module reviews.
- **Drafts added (not approved, OWN-16.39):** [STATE-TRANSITION-CATALOGUE.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md) (OWN-11.4; 17 OPEN questions) and [TEST-FIXTURE-PLAN.md](../IMPLEMENTATION/TEST-FIXTURE-PLAN.md) (R-F07).
- **Check:** no "question 16.x" reference remains outside the decision baseline, this log and the archive.


---

## 17. Update of 28 November 2026 (third batch): drafts approved, build setup finished

- **Decision baseline §16:** OWN-17.9 to OWN-17.14 added.
  - OWN-17.9: engineering standards approved (Zod, in-house SQL migration runner, Gitleaks, TanStack Query, React Router, AWS Secrets Manager); closes R-F04.
  - OWN-17.10: Material Design 3 token spec approved, including the tertiary container `#FF5C2E`.
  - OWN-17.11: central state-transition catalogue approved with the owner's answers to its 17 questions; closes the Module 17 approval item.
  - OWN-17.12: test fixture plan approved (`.test` emails, load test in the demo environment, single-College demo seed); closes R-F07.
  - OWN-17.13: the SUPER_ADMIN "Security / Sessions" page shows only the SUPER_ADMIN's own sessions.
  - OWN-17.14: the build agents' operating rules (`dezolver-agent-ops`) approved.
- **STATE-TRANSITION-CATALOGUE.md:** answers applied in place; marked approved.
- **TEST-FIXTURE-PLAN.md:** marked approved; §6 records the owner's choices.
- **Module 17 and cross-module reviews:** "drafted, not yet approved" and "OPEN until the central catalogue" replaced with the approved catalogue; Module 17 §9 approval item ticked.
- **Module 1:** the AUTH-F013 "to reconcile" note replaced by the OWN-17.13 rule.
- **BUILD-READINESS README and readiness review:** build inputs marked approved.
- **Still open:** the demo audit event list (OWN-16.17) awaits the owner's review; the full audit manifest (OWN-11.3) is not drafted. Schema follow-ups from the catalogue (Group `status` column, NotificationDelivery with a bounce/complaint flag, template working-draft and versions, MFA fields) still need rows in the migration register.

---

## 18. Update of 28 November 2026 (fourth batch): migration register rows for the catalogue follow-ups

- **SCHEMA-MIGRATION-REGISTER.md (version 0.4):** added MIG-35 (Group `status`), MIG-36 (NotificationDelivery with bounce/complaint flag and address suppression) and MIG-37 (certificate template working draft and versions).
- **Amended:** MIG-29 (final import job state names, `attempts` limit 3, `WORKER_LOST`) and MIG-30 (final MFA state names, recovery code regeneration, break-glass reset) instead of adding duplicate rows.
- **Noted in the rows (demo SQL not changed):** no limit of 3 on import `attempts`; `ck_app_user_mfa_reset` has no way to record a break-glass reset; no delivery table although the demo account emails use the delivery lifecycle; `student_group.is_active` is still present.
- This closes the "still need rows in the migration register" item of §17. No SQL was written or run.

---

## 19. Update of 28 November 2026 (fifth batch): restoring a Group whose name is taken

- **OWN-17.15** (baseline §16): the restore asks for a new name when an ACTIVE Group in the Department already has the archived name. The owner asked the agent to choose the best option.
- **Applied to:** state-transition catalogue §2 and §11 (Q18), Module 10 README (GRP-D05) and migration register MIG-35.

---

## 20. Update of 28 November 2026 (sixth batch): demo audit event list brought up to date

- **DEMO-AUDIT-EVENT-LIST.md (still a draft):** Courses row removed with a note (OWN-16.24); Group events updated to the catalogue (archived, restored, member added, Group Manager unassigned); certificate template restore and Roadmap archive added; account emails (OWN-16.23) clarified.
- **Owner answer:** a Roadmap archive is refused when its audit record cannot be saved. The list still awaits the owner's approval (OWN-16.17).

---

## 21. Update of 28 November 2026 (seventh batch): demo audit event list approved

- **OWN-17.16** (baseline §16): the owner approved the demo audit event list as updated in §20.
- **Status updated in:** the list itself, baseline OWN-16.17, Build Readiness README, project overview, functional specification README, Module 15 README and Demo Implementation Pack.
- **Still open:** the full v1 audit manifest (OWN-11.3).

---

## 22. Update of 28 November 2026 (eighth batch): Build Readiness README status

- **BUILD-READINESS/README.md:** owner questions Sessions 1–16 shown as closed; the owner confirmed the review of the 18 November changes, so that review and its commit are marked done; the demo SQL test is marked as still to do.

---

## 23. Update of 23 December 2026: idempotency key binding and module-owned state history

- **Decision baseline §17:** OWN-18.1 (idempotency key binding; build plan OD-29) and OWN-18.2 (module-owned state history; build plan OD-01/S-03) added first.
- **Module 18:** ERR-D05 and ERR-D25 no longer put route and context inside the unique key; both are bound to the key instead. ERR-QA-098 names the code `IDEMPOTENCY_KEY_REUSED`; its expected result is unchanged.
- **Module 17:** FSM-D20, §11.4 and §11.5: per-owner history tables; actor type added.
- **Target Schema Blueprint §9.3, §10; state-transition catalogue §1; Demo Pack §10:** brought in line.
- **SCHEMA-MIGRATION-REGISTER.md:** MIG-38 and MIG-39 added. No SQL was written or run.
- **Not changed:** the 11 November baseline (the addendum wins), SUBMIT-D10 and OWN-3.7, the bulk import rules, and the demo SQL.

---

## 24. Update of 24 December 2026: audit rule for restoring a Problem

- **Decision baseline §17:** OWN-18.3 (restoring a Problem must succeed in audit; build plan TD-E03-T06-3) added first.
- **DEMO-AUDIT-EVENT-LIST.md §2:** restore added to the must-succeed actions of "Problems and content"; status line updated.
- **Not changed:** the events of the list, the rules of every other area, and the Module 5 lifecycle rules (PROB-F007, PROB-D19).

---

## 25. Update of 24 December 2026: decided build corrections

- **Decision baseline §17:** OWN-18.4 to OWN-18.11 added first; section title and introduction updated.
- **Migrations (OWN-18.4):** Schema Migration Register header and §5, Target Schema Blueprint status and §1, ARCHITECTURE README, 01 §2 and §8, 05 status and §5, 10 Phase 0, 11 §4. `schema_migrations` recorded as a platform table.
- **Module imports (OWN-18.5):** ARCHITECTURE 03 §5, 04 §5. **Table writes (OWN-18.6):** 03 §4, 05 §10.
- **Test passwords (OWN-18.7):** TEST-FIXTURE-PLAN §1 rule 3.
- **Rate-limit subjects (OWN-18.8), audit IP address (OWN-18.9), health pages (OWN-18.10), bulk import keys (OWN-18.11):** Demo Implementation Pack §3, §7; Module 15 AUD-D15; Module 18 ERR-D17; MIG-38; demo README.
- **Code repository name:** `dezprox25/Final-dezolver-development` in OWN-17.1, TEST-FIXTURE-PLAN and the Build Readiness README.
- **Not changed:** the demo SQL files (their import key table and SHA-256 comment are superseded by OWN-18.8 and OWN-18.11), the 11 November baseline, and the earlier entries of this log.

---

## 26. Update of 29 December 2026: five text corrections

- **Decision baseline §16, §17:** OWN-18.7 also covers test codes, tokens and two-factor secrets (owner, 24 December 2026); OWN-17.1 and OWN-17.7: only the owner approves, merges and signs off (owner, 29 December 2026); OWN-17.7: agents write the board and memory files through the synced Google Drive copy (owner, 9 December 2026).
- **TEST-FIXTURE-PLAN §1 rule 3:** brought in line with OWN-18.7.
- **DEMO-AUDIT-EVENT-LIST §1:** the example event name has three parts, like every approved name.
- **Module 5:** the title of PROB-F004 no longer names the academic batch, which v1 does not have (OWN-7.5).
- **Not changed:** product behaviour, the approved events and the earlier entries of this log.
