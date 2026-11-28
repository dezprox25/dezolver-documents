# DEZOLVER — Module 11: Contests

**Document ID:** DEZ-CON-FS-001  
**Version:** 0.3 — Product Decision Baselines applied (Baseline 2026-11-11 CON-D01–D28; addendum 2026-11-16 OWN-1.8, 2.10, 7.5, 10.1–10.4, 12.7, 12.11)  
**Status:** Detailed draft aligned to Functional Specification Standard v1.0; CON-D01–D28 adopted (Section 11); Session 12 follow-ups resolved by OWN-12.7 (contest-only problem visibility) and OWN-12.11 (percentage storage)  
**Approval status:** Not approved for implementation (decision adoption is not implementation readiness; physical schema, API contracts and QA execution remain gated)  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Function-level specifications:** [Contest Management Functions](./FUNCTION-SPECIFICATIONS.md)  
**QA companion:** [Contest QA Test Cases](./QA-TEST-CASES.md)

> This module covers Contest management and the six index-defined submodules. The source documents confirm conceptual entities, high-level workflows, role permissions, and page mappings, but do not define all operational rules. Product Owner v1 decisions from [PRODUCT-DECISION-BASELINE-2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and [PRODUCT-DECISION-BASELINE-2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) are now recorded as **Adopted** in Section 11 and applied to the submodules; where the addendum and the 11 November Baseline differ, the addendum wins (OWN-1.12). Source-evidence sections below are kept as evidence and are not rewritten.

> **28 Nov 2026 (OWN-16.40, replaces OWN-16.29):** a Manager now creates, edits, **publishes**, closes, archives and restores Contests for audiences made of their own assigned Sections only, like the HOD inside the Department. Older text below that says Managers draft only or never publish is superseded. Last details (OWN-16.41, 28 Nov 2026): a Manager may create Groups in their own Sections, may release a finalised Contest's Problems for reuse for Contests of their own Sections, and does not issue Certificates (those stay with the HOD, CERT-D06).

## 1. Purpose and outcome

DEZOLVER Contests support a coding activity flow in which a contest is associated with contest problems, students participate, submit code, receive evaluation, and contribute to contest score/rank.

Business Flow v2 describes the following conceptual flow:

Group → Contest → Contest Problem → Student → Participation → Code Submission → Judge0 → Contest Scoring → Score/Rank.

The Student flow also depicts Contest → Contest Problem → Submit → Code Submission → Judge0 → Contest Score → Score → Rank.

This module specifies the available source-supported scope and identifies what must be decided before implementation.

## 2. Scope

### 2.1 Included
- Contest list and details
- Create/edit Contest
- Contest problem association, order, and pointsWeight
- Contest status lifecycle (canonical status only; `isActive` removed — CON-D04)
- Group-to-Contest association context
- Student Contest discovery and participation
- Contest-specific submission linkage and evaluation handoff
- Contest scoring and score aggregation (best attempt per problem — OWN-2.10 S1)
- Penalty: **not applicable in v1** (CON-D16; OWN-2.10 S9); 11.4 kept for traceability
- Contest ranking, leaderboard and results finalisation (CON-D17/D18; OWN-10.1, OWN-10.3)
- Tie-breaking (CON-D19; OWN-2.10 S3)
- Access control, privacy, failure handling, audit/notification dependencies

### 2.2 Excluded / owned elsewhere
- Problem content, test case authoring, testcase secrecy: Module 5
- Code submission processing and Judge0 integration: Module 6
- Verdict/testcase evaluation: Module 7
- Group creation and membership lifecycle: Module 10
- Notification infrastructure and delivery: Module 13
- Audit event catalog and retention: Module 15
- Student analytics/reporting: Module 16
- Canonical state machines: Module 17
- Shared retry, timeout, idempotency, concurrency and failure behavior: Module 18
- Certificate issuance for Contest outcomes: Module 12
- Payment/subscription/seat enforcement: Module 3. Contest entry is free-only in v1 (CON-D26); the Module 3 entitlement is one of the eligibility checks (CON-D08)

## 3. Source and evidence baseline

| Source | Source-supported content | Limits |
|---|---|---|
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Groups mediate collaborative Labs and Contests; Contest Problems, Student participation, code submission, Judge0, evaluation, scoring, score/rank are depicted. | Does not specify registration, team-vs-individual behavior, scoring formula, penalty, ranking, tie-break, contest windows, or submission limits. |
| [Business Flow original](../../docs/source-text/Business%20Flow.md) | Contest and Student coding flow; Contest Problems and participant/score concepts. | Less detail than v2; no scoring/penalty/tie rules. |
| [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | HOD, Manager, Student Contests pages; Leaderboard; Contest, ContestProblem, ContestParticipant, ContestScoreRank, Group, GroupMember, GroupContest, Problem, CodeSubmission. | Page/entity map, not screen behavior or permissions for every operation. |
| [Page-to-DB Mapping original](../../docs/source-text/Page%20-%20DB%20Mapping.md) | HOD/Manager/Student Contests pages; Student Leaderboard; related Contest entities, Problem, Group. | No complete interaction details. |
| [RBAC](../../docs/source-text/RBAC.md) | SUPER_ADMIN global; Finance assigned College; HOD College+Department; Manager College+Department+Section/permitted Group; Student own/permitted academic data. Contest role matrix and Contest Ranking role matrix. | Role scope and Contest-specific direct relationships do not fully align with schema. |
| [Conceptual Schema](../../docs/source-text/scheema.md) | Contest, ContestProblem, ContestParticipant, ContestScoreRank, GroupContest; ContestStatus enum. | Conceptual schema only; not proof of deployed constraints or full target data model. |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Function-level detail, evidence labels, acceptance criteria, QA, decision log, readiness checklist. |
| Historical Module 11 forensic specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-11-contests/SPECIFICATION.md`) and legacy summary (archived at commit `3b73b7c`: `functional-spec-from-old code/module-11-contests/README.md`) | Legacy Event model, routes, state watcher, registration/payment flow, Assessment-proxy submission, scoring/Redis leaderboard, reported defects, ELO and certificate side effects. | Governs authoring; does not itself decide Contest behavior. |

### Evidence labels
- **Source-confirmed:** explicitly present in the supplied source documents.
- **Derived:** logical consequence of source facts, not stated as a complete rule.
- **Recommendation:** suggested target behavior, pending product-owner approval.
- **TBD / Decision Required:** absent, ambiguous, or conflicting source evidence.
- **LEGACY-SPEC-REPORTED:** behavior reported by the historical Module 11 forensic specification. This review inspected that report, not raw legacy application files; findings are not claimed as independently reverified.
- **Legacy-verified:** not claimed here. Raw legacy application source was not independently retrieved during this pass.

### 3.1 Historical Module 11 forensic cross-check — legacy Event is not target Contest

**Evidence status:** LEGACY-SPEC-REPORTED. The historical Module 11 artifact labels its reconstruction `COMPLETED & FORENSICALLY VERIFIED` and cites `src/events/`, `prisma/events/`, billing and frontend files. This review inspected the report artifact only; raw legacy application source files were not independently retrieved.

The historical implementation is an **Event** subsystem. The current target documentation defines a **Contest** entity and separate participation, submission, scoring, penalty, ranking and tie-breaking areas. These concepts overlap, but the schemas, lifecycle, API contracts and side effects are not interchangeable.

| Area | Legacy Event behavior reported | Current target Contest evidence / interpretation |
|---|---|---|
| Main entity | `Event`: tenantId, kind, title, description, startsAt, endsAt, maxParticipants, visibility, paid, registrationFeePaise, string status, createdByUserId, timestamps. Kinds included competition, workshop, hackathon, webinar. | Target `Contest`: id, collegeId, createdById, title, description, startsAt, endsAt, ContestStatus, timestamps (`isActive` removed — CON-D04). Do not import legacy kind, visibility, capacity, paid-fee or tenant fields. |
| Registration | `Registration`: eventId, userId, tenantId, optional teamName, status, registeredAt, cancelledAt; reported unique (eventId,userId). | Target `ContestParticipant`: contestId, studentId, joinedAt, timestamps. Adopted: Student self-registration only (CON-D07); individual participation (CON-D09); no capacity limit, unique Contest/Student, unregister only before start (CON-D10, CON-D23); free-only entry (CON-D26). |
| Event routes | GET/POST `/events`, GET `/events/:id`, PATCH `/events/:id`, publish, cancel, extend; PATCH reported draft-only. | Target CON-F001–F006 define Contest CRUD, Problem configuration and lifecycle. Legacy routes/permission strings are not target API contracts. |
| Problem association | No legacy EventProblem/ContestProblem table or Event config JSON column reported, despite frontend EventConfig/CompetitionProblem types. | Target conceptual schema explicitly defines `ContestProblem(contestId, problemId, pointsWeight, orderIndex, createdAt)`. Publish pins an ordered ProblemVersion per ContestProblem (CON-D11; OWN-8.9). |
| Participation | Legacy registration guard reportedly accepted only `published` while watcher changed to `registration_open`, causing a lockout. Capacity used maxParticipants; audience/cohort scope reportedly not validated. | Target registration opens at publish and stays open until the contest ends (OWN-10.4); eligibility per CON-D08 (as amended by OWN-7.5); scope per CON-D01. Do not reproduce the reported defects. |
| Submission | `POST /events/:id/submissions` was a stub; actual code used Assessment submission with `metadata.eventId`. | Module 6 now defines target `context=CONTEST`, `contextId=Contest.id`, and CodeSubmission → SubmissionRun → JudgeRun. Do not route target Contest submissions through Assessment. |
| Scoring | Legacy consumer accepted `accepted`/`partial`, upserted EventResult.score and updated Redis. | Module 7's adopted evaluation result is the evaluation input. Adopted: problem score = pointsWeight × evaluationPercent / 100, 2 decimals (CON-D15); best-scoring attempt counts (OWN-2.10 S1); per-problem contest result entity (OWN-2.10 S4); totalScore = sum of counted problem scores. |
| Penalty | No ICPC penalty calculation, wrong-attempt counter or cumulative solve-time tracker reported. | Adopted: no wrong-attempt penalty in v1; `penaltyTime` unused (CON-D16; OWN-2.10 S9). Do not assume a 20-minute penalty. |
| Ranking/ties | Redis `leaderboard:event:${eventId}`; ascending `zrank` defect; final grading sorted score descending; equal scores could receive arbitrary order. | Adopted: score descending, then earliest submission time at which the final score was reached, exact ties share competition rank 1,1,3 (CON-D19; OWN-2.10 S3); LIVE leaderboard provisional, final only after finalisation (CON-D18; OWN-10.1). Do not copy `zrank` or arbitrary row-order tie results. |
| Other side effects | Legacy EventCompleted reportedly applied ELO K=32/initial 1200/floor 100; top-three certificate eligibility; global leaderboard query defect; 24h/1h reminders; cancellation refunds. | Not target Contest defaults. Adopted: events per CON-D22; free-only entry (CON-D26); no platform ELO (CON-D27); REST polling, no WebSocket (CON-D28; OWN-1.8); no automatic certificate (CON-D25). Rating Module 16; certificates Module 12; notifications Module 13; lifecycle/recovery Modules 17/18. |

**Historical section numbering differs from target submodule names.**

| Historical report section | Historical topic | Current target destination |
|---|---|---|
| Legacy 11.1 | Event creation/scheduling/state | CON-F003/004/006; Module 17 owns transitions |
| Legacy 11.2 | Event Problem config/submission indirection | CON-F005; CSUB-F001/F002; Module 5 owns Problem versioning |
| Legacy 11.3 | Registration/eligibility | CPART-F001–F004 |
| Legacy 11.4 | Contest window/Judge0/realtime state | CON-F006; CSUB-F001–003; CON-D28 |
| Legacy 11.5 | Score, absent ICPC penalty, Redis leaderboard | CSCORE-F001–003; CPEN-F001/002; CRANK-F001/002 |
| Legacy 11.6 | Final grading/ranking/ELO/certificates | CSCORE-F003; CRANK; CTIE; Modules 12 and 16 |

**Do not transfer these as target requirements:** Event-specific states/cadence; legacy registration guard; Event/Registration/EventResult schema; Assessment proxy; accepted/partial score handling; Redis `zrank`; missing ICPC penalty; arbitrary tie ordering; ELO constants; top-three certificates; Razorpay event fees/refunds; 24h/1h reminders; or legacy WebSocket behavior.
## 4. Terminology

| Term | Source-grounded meaning / status |
|---|---|
| Contest | A coding activity entity with college, creator, title, description, start/end timestamps and ContestStatus. Target: one canonical status DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; source `isActive` removed (CON-D04, FSM-D23); explicit College/Department/Section audience relations (CON-D01). |
| Contest Problem | A Problem associated with a Contest through ContestProblem; has pointsWeight and orderIndex; publish pins an ordered ProblemVersion (CON-D11). Before the contest is complete, reachable only through the authorised contest, never through Practice, Assessment, Course or Lab; afterwards the HOD may publish the same immutable version for Practice (OWN-10.2; OWN-12.7). |
| Participant | Student associated with Contest through ContestParticipant; individual only (CON-D09); eligibility snapshot taken at registration (CON-D21). |
| Group Contest association | GroupContest links Group and Contest. The source does not establish team submission/scoring semantics. |
| Contest submission | Code submission made in the Contest context. Adopted: CodeSubmission with `context=CONTEST`, `contextId=Contest.id`; no separate ContestSubmission (CON-D12; SUBMIT-D07). |
| Contest score | ContestScoreRank.totalScore = sum over Contest problems of the counted (best) problem score; problem score = pointsWeight × evaluationPercent / 100, rounded to 2 decimals (CON-D15; OWN-2.10 S1). |
| Penalty | Not applicable in v1: no wrong-attempt penalty or negative marks; `ContestScoreRank.penaltyTime` unused (CON-D16; OWN-2.10 S9). |
| Rank | ContestScoreRank.rank: totalScore descending, then earliest `completedAt`; exact ties share competition rank 1,1,3 (CON-D19; OWN-2.10 S3). |
| completedAt | ContestScoreRank field: the Student's submission time (`submittedAt`) of the run that first reached the current total score, i.e. the latest best-attempt time among the problems making up the total (OWN-2.10 S3; BUILD-READINESS/03 Section 7). |
| Contest problem result | Per-participant, per-ContestProblem record of the counted best score, its evaluation percent, run, achievement time and attempt counts (OWN-2.10 S4). Entity name and physical schema pending the Target Schema Blueprint / Schema Migration Register. |
| resultsFinalisedAt | Nullable Contest timestamp set when results are finalised (OWN-10.1). Null means standings are provisional. |

## 5. Actors, permissions, and organizational scope

### 5.1 Role scope from RBAC
| Role | Scope |
|---|---|
| SUPER_ADMIN | Global |
| FINANCE_TEAM | Assigned College |
| HOD | Assigned College + Department |
| MANAGER | Assigned College + Department + assigned Section / permitted Group |
| STUDENT | Own records + permitted academic resources |

### 5.2 Contest permissions from source matrices
| Role | Contest management / page matrix | Contest API matrix | Contest Ranking |
|---|---|---|---|
| SUPER_ADMIN | Full CRUD | Full CRUD | View/Manage (platform matrix); V in page matrix |
| FINANCE_TEAM | View | View* | View |
| HOD | Full CRUD | Full CRUD* | View/Manage* |
| MANAGER | Create/Update* (platform matrix) | V/C/U* | View |
| STUDENT | View/Participate | View/Participate | View; own/permitted ranking |

**RBAC conflict/interpretation note:** Platform-level RBAC gives Manager Contest Create/Update*; Page/API matrices show V/C/U*. Delete is not explicit in Manager page/API permissions. Treat Manager Delete as denied/not granted unless later approved. Do not expand permission by inference.

**Adopted v1 permissions (supersede the source matrix where they differ):**

| Role | Adopted Contest permission | Decision |
|---|---|---|
| SUPER_ADMIN | Global; cancel/archive; authorised score corrections with reason and audit | CON-D17, CON-D20; OWN-10.1 |
| FINANCE_TEAM | **No Contest API/page and no participant/academic visibility**; billing stays in Module 3 | CON-D03 |
| HOD | Manages Contests within the assigned Department, including publish and cancel (with reason). "Manage ranking" means only the finalisation action (24 hours after close when runs are unresolved); never editing scores | CON-D02, CON-D20; OWN-10.1 |
| MANAGER | Like the HOD for Contests aimed at their own Sections: create, update, publish, cancel, archive, reopen, finalise after 24 h (OWN-16.40); no hard delete. Leaderboard view only as part of the contest's authorised audience | CON-D02; OWN-10.3 |
| STUDENT | View eligible Contests, self-register, submit, view own results and the full leaderboard of Contests they are in the authorised audience of | CON-D06, CON-D07; OWN-10.3 |

**Backend enforcement:** Every Contest operation must validate authenticated identity, action permission, College/Department/Section/Group scope, membership/eligibility, and ownership where applicable. Frontend visibility is not the security boundary. Do not trust client-supplied role, collegeId, departmentId, sectionId, studentId, or Group membership.

### 5.3 Scope mismatch requiring resolution
- RBAC HOD scope includes College + Department, but Contest schema has only collegeId and createdById; no departmentId.
- Manager scope is Section/Group-based, but Contest schema has no sectionId or manager assignment.
- GroupContest connects a Group to a Contest, and Group has departmentId, but this relation does not by itself define every Contest’s visibility or authorization.
- Finance Contest View is in the RBAC matrices, but Page-to-DB mapping does not show a Finance Contest page and Finance is primarily subscription/billing-focused.

Do not guess the missing relationship or use creator identity as a substitute for explicit scope.

**Resolution (Baseline 2026-11-11):** a College-owned Contest targets the College, a Department or explicit Sections through **explicit audience relations**; no cross-College Contest (CON-D01). Finance has no Contest access (CON-D03). The physical audience relation is a schema item for the Schema Migration Register.

## 6. Module and submodule structure

| Module | Scope | Detailed specification |
|---|---|---|
| 11 — Contest Management | Contest list/detail, create/edit, Contest Problems, status/active lifecycle, Group association | [Contest Management Functions](./FUNCTION-SPECIFICATIONS.md) |
| 11.1 — Contest Participation | Student discovery, eligibility, registration/participation, participant records, Group participation context | [Participation](./11.1%20Contest%20Participation/README.md) |
| 11.2 — Contest Submission | Problem access in Contest context, submission handoff, evaluation result visibility | [Submission](./11.2%20Contest%20Submission/README.md) |
| 11.3 — Contest Scoring | Problem score, weighted Contest score, total-score aggregation/finalization | [Scoring](./11.3%20Contest%20Scoring/README.md) |
| 11.4 — Contest Penalty | Penalty input, calculation, storage and recomputation | [Penalty](./11.4%20Contest%20Penalty/README.md) |
| 11.5 — Contest Ranking | Rank calculation, standings, leaderboard visibility | [Ranking](./11.5%20Contest%20Ranking/README.md) |
| 11.6 — Contest Tie Breaking | Tie detection, tie-break application, final rank handling | [Tie Breaking](./11.6%20Contest%20Tie%20Breaking/README.md) |

**Historical numbering note:** the old-code report's six sections use a different decomposition from the six current target subfolders. Current target folder names/function IDs are authoritative; the historical mapping is traceability only.

## 7. Functional inventory

| Function ID | Function | Actor | Type | Specification |
|---|---|---|---|---|
| CON-F001 | List and filter Contests | Staff/Student | Read | Function specs |
| CON-F002 | View Contest details | Staff/Student | Read | Function specs |
| CON-F003 | Create Contest | SUPER_ADMIN/HOD/conditional Manager | Create | Function specs |
| CON-F004 | Update Contest metadata and schedule | SUPER_ADMIN/HOD/conditional Manager | Update | Function specs |
| CON-F005 | Add/remove/reorder Contest Problems and weights | Authorized staff | Association/workflow | Function specs |
| CON-F006 | Change Contest lifecycle/active state | Authorized staff/system | Lifecycle | Function specs |
| CON-F007 | Associate Group with Contest | Authorized staff | Association | Function specs |
| CPART-F001–F004 | Discover, validate, join, and inspect participants | Student/staff | Workflow/read | Participation |
| CSUB-F001–F003 | View Contest Problem, submit code, view result | Student/system | Workflow/integration | Submission |
| CSCORE-F001–F003 | Score problem, aggregate total, finalize score | System/staff | Calculation/workflow | Scoring |
| CPEN-F001–F002 | Calculate and recompute penalty — **not applicable in v1 (CON-D16)** | — | Retained for traceability | Penalty |
| CRANK-F001–F003 | Calculate rank, view leaderboard, finalise results/standings | System/HOD/student | Calculation/read/workflow | Ranking |
| CTIE-F001–F002 | Detect ties and apply the adopted tie-break (CON-D19) | System | Calculation | Tie Breaking |

## 8. Source-confirmed conceptual data reference

### 8.1 Contest
| Field | Type | Source status / notes |
|---|---|---|
| id | varchar | Schema |
| collegeId | varchar | Schema; owning College. Audience via explicit relations (CON-D01) |
| createdById | varchar | Schema |
| title | varchar(255) | Schema |
| description | text | Schema |
| startsAt | timestamp | Schema |
| endsAt | timestamp | Schema |
| status | ContestStatus | Source enum: UPCOMING, LIVE, ENDED. Target: DRAFT, UPCOMING, LIVE, ENDED, CANCELLED, ARCHIVED; scheduler authoritative (CON-D04) |
| isActive | boolean | Source field; **removed in target** — canonical status only (CON-D04, FSM-D23) |
| createdAt / updatedAt | timestamp | Schema |

### 8.2 ContestProblem
| Field | Type | Source status / notes |
|---|---|---|
| id | varchar | Schema |
| contestId | varchar | Schema |
| problemId | varchar | Schema |
| pointsWeight | decimal(6,2) | Schema; maximum points for the problem: problem score = pointsWeight × evaluationPercent / 100, 2 decimals (CON-D15) |
| orderIndex | int | Schema; ordering field |
| createdAt | timestamp | Schema |

### 8.3 ContestParticipant
| Field | Type | Source status / notes |
|---|---|---|
| id | varchar | Schema |
| contestId | varchar | Schema |
| studentId | varchar | Schema |
| joinedAt | timestamp | Schema |
| createdAt / updatedAt | timestamp | Schema |

### 8.4 ContestScoreRank
| Field | Type | Source status / notes |
|---|---|---|
| id | varchar | Schema |
| contestId | varchar | Schema |
| studentId | varchar | Schema |
| totalScore | decimal(7,2) | Schema; sum of counted best problem scores (CON-D15; OWN-2.10 S1) |
| penaltyTime | int | Schema; **unused in v1** (CON-D16; OWN-2.10 S9) |
| rank | int | Schema; competition rank by totalScore desc, completedAt asc; exact ties share rank 1,1,3 (CON-D19) |
| completedAt | timestamp | Schema; submission time at which the current total was first reached (OWN-2.10 S3) |
| createdAt / updatedAt | timestamp | Schema |

### 8.5 GroupContest
| Field | Type | Source status / notes |
|---|---|---|
| groupId | varchar | Schema |
| contestId | varchar | Schema |
| createdAt | timestamp | Schema |

### 8.5a Target additions adopted by the Baselines (conceptual; physical schema pending)

These are adopted product requirements. Field names below follow the decision texts; physical names, types and migrations belong to the Target Schema Blueprint and the Schema Migration Register.

| Addition | Adopted content | Decision |
|---|---|---|
| Contest audience relations | Contest → College, Department or explicit Sections | CON-D01 |
| Contest status enum | DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; drop `isActive` | CON-D04 |
| ContestProblem pinned version | Ordered ProblemVersion pinned at publish | CON-D11; OWN-8.9 |
| Contest cancellation | Reason and actor for cancel (before/during LIVE) | CON-D20 |
| Contest results finalisation | Nullable `resultsFinalisedAt`; finalising actor (system or HOD), time and the list of excluded unresolved runs | OWN-10.1 |
| Participant snapshot | Eligible membership snapshot at registration; registration timestamp | CON-D21; OWN-10.4 |
| Per-problem contest result (working name `ContestProblemResult`) | One row per participant per ContestProblem: contestId, contestProblemId, studentId (unique together), bestScore, bestEvaluationPercent, bestSubmissionRunId, bestAchievedAt (submission time), attemptCount, wrongAttemptCount (display only), bestMaxTimeMs/bestMaxMemoryKb (display only, never ranked), updatedAt | OWN-2.10 S4; field list from BUILD-READINESS/03 Section 7 |
| Contest-problem reservation | Contest problems hidden from every other activity until the contest ends; afterwards the HOD may publish them for Practice or other activities | OWN-10.2; OWN-12.7: contest-only visibility of the pinned immutable ProblemVersion, enforced by backend APIs; Practice publication after completion reuses the same version; historical contest submissions keep their version |
| Uniqueness | Contest/Problem association and order, Contest/Student participant, Contest/Group link, result keys | CON-D23 |

### 8.6 Related CodeSubmission
The conceptual source reconstruction lists problemId, studentId, language, code, judge0Token, verdict, executionTimeMs, memoryUsageKb, failedTestCaseIndex, stdout, stderr, submittedAt, startedAt and completedAt; it does not show direct Contest context fields.

**Cross-module reconciliation:** Module 6's adopted target contract adds one activity context to CodeSubmission. For Contest work, use `context=CONTEST` and `contextId=Contest.id`; Module 6 persists CodeSubmission → SubmissionRun → JudgeRun. Module 11 validates ContestProblem association and Student eligibility. This resolves generic submission-context ownership at Module 6 level. Contest attempt limits (CON-D13: Module 6 rate limits only, no extra attempt cap) and score/rank semantics (CON-D15/D16/D19; OWN-2.10) are now adopted.

## 9. Source-supported Contest status values and lifecycle caveat

| Enum value | Source definition |
|---|---|
| UPCOMING | Present in ContestStatus enum |
| LIVE | Present in ContestStatus enum |
| ENDED | Present in ContestStatus enum |

The source does not define:
- whether status is manually or automatically transitioned;
- exact start/end boundary behavior;
- whether isActive overrides status;
- whether inactive contests can still be viewed or ranked;
- cancellation, archival, deletion, rescheduling, or reopening;
- whether a contest may be published/visible before start;
- whether the server or a scheduled process changes status.

**Adopted target lifecycle (Baseline 2026-11-11; OWN-10.1, OWN-10.4):**

| Item | Adopted rule | Decision |
|---|---|---|
| Status values | DRAFT, UPCOMING, LIVE, ENDED, CANCELLED, ARCHIVED; one canonical status; `isActive` removed | CON-D04, FSM-D23 |
| Transitions | Publish: DRAFT → UPCOMING (HOD/SUPER_ADMIN; Manager for own Sections, OWN-16.40). Scheduler: UPCOMING → LIVE at startsAt, LIVE → ENDED at endsAt; scheduler authoritative; late jobs reconcile from timestamps. Cancel and archive are explicit actions | CON-D02, CON-D04, CON-D05, FSM-D04 |
| Time boundaries | Persist UTC; start inclusive, end exclusive; College timezone for input/display | CON-D05, FSM-D19 |
| Pre-start visibility | Eligible Students see rules/schedule before start; Problem statements appear at start | CON-D06 |
| Registration window | Opens at publish and stays open until the contest ends; late registrants get only the remaining time | OWN-10.4 (refines CON-D10, FSM-D05) |
| Cancellation | HOD/SUPER_ADMIN may cancel before or during LIVE with a reason; no hard delete, no reopen and no schedule change after LIVE | CON-D20 |
| Results finalisation | Separate from ENDED: `resultsFinalisedAt` set automatically once every eligible in-window run has finished; if runs are unresolved, the HOD (or the Manager for a Contest of their own Sections, OWN-16.40) may finalise 24 hours after close, excluding stuck runs (audited, listed) | CON-D17; OWN-10.1 |

Module 17 owns the shared transition mechanics and the central state-transition catalogue (OWN-11.4). The historical Event report describes a different lifecycle (draft, published, registration_open, registration_closed, live, grading, completed, plus cancellation behavior) driven by a 30-second watcher and delayed final grading. Those reported states/timings do not map directly to the target ContestStatus enum and are not imported.

## 10. Cross-module dependencies

| Module | Dependency / boundary |
|---|---|
| 1 Authentication & User Lifecycle | Authenticated identity, account status, role/session |
| 2 College / Department / Section | Scope assignment and organizational relationships |
| 3 Subscription & Seat Management | Contest entry is free-only in v1; no fee/payment/refund/gateway coupling (CON-D26). Module 3 entitlement is an eligibility check (CON-D08). Legacy Event paid orders/refunds are not imported. |
| 5 Problem Management | Problem definition, visibility, language/runtime settings, hidden testcase protection and immutable ProblemVersion. Publish pins an ordered ProblemVersion per ContestProblem (CON-D11; OWN-8.9). Contest problems are reachable only through the authorised contest until it is complete, enforced server-side; afterwards the HOD may publish the same immutable version for Practice (OWN-10.2; OWN-12.7). |
| 6 Code Submission & Judge0 | Adopted context contract: `context=CONTEST`, `contextId=Contest.id`; CodeSubmission → SubmissionRun → JudgeRun. Contest validates eligibility and Problem association before Module 6 accepts a submission. |
| 7 Test Case Evaluation | Consume completed Module 7 score/verdict results. Do not adopt legacy Event `accepted`/`partial` behavior; Module 7's finalized evaluation contract is authoritative. Problem score = pointsWeight × evaluationPercent / 100, 2 decimals (CON-D15). Percentages use 2 decimals, stored as the official value; contest totals built from stored problem scores (OWN-2.9; OWN-12.11). `MEMORY_LIMIT_EXCEEDED` unused in v1 (OWN-2.10 S7). |
| 10 Groups | Group membership and GroupContest association. Module 10 owns GroupContest writes; a GroupContest link does not automatically create ContestParticipant rows or imply team submission/scoring. |
| 12 Certificates | Owns certificate issuance and award criteria. No automatic Contest certificate; Module 12 may issue after finalised standings (CON-D25; OWN-10.5: "all participants with a valid score" or "top N", never before finalisation). The legacy top-three certificate rule is not target policy. |
| 13 Notifications | Owns notification triggers, recipients and delivery. Contest emits registration/start/cancellation/finalisation/correction events (CON-D22); initial reminder "contest starts in 1 hour" (OWN-10.9, catalogue pending Product Owner approval). Legacy 24h/1h reminders are historical only. |
| 15 Audit Logging | Canonical event names, payload, retention, privacy |
| 16 Student Analytics | Consumes approved Contest standings/metrics. Legacy ELO/global leaderboard behavior is not target policy; Module 16 ANA-D10/D12/D13/D14 owns analytics/rating decisions (CON-D27). |
| 17 Functional State Machines | Owns shared transition mechanics and the central catalogue (OWN-11.4); Contest semantics per CON-D04/D05/D17/D20 and FSM-D04/D05; old Event cron states/cadence are not copied. |
| 18 Edge Cases & Failure Handling | Owns retry, idempotency, concurrency, partial failure, scheduler recovery and outbox behavior; no legacy timing/retry values are reused. |

## 11. Decision log

| ID | Question / conflict | Impact if unresolved | Status / adopted v1 decision |
|---|---|---|---|
| CON-D01 | Contest scope: college-only schema vs HOD Department/Manager Section scope | Authorization/data model | **Adopted** — College-owned Contest targets College, Department or explicit Sections; explicit audience relations; no cross-College Contest (Baseline 2026-11-11). |
| CON-D02 | Manager Contest permission (CRUD* vs V/C/U*) | Delete and management permissions | **Adopted** — ~~Manager may draft/create/update in assigned Section only; cannot publish/cancel/archive/reopen/delete.~~ Manager manages Contests of own Sections like the HOD (OWN-16.40, 28 Nov 2026). HOD manages within Department (Baseline 2026-11-11). |
| CON-D03 | Finance Contest view: purpose, page, allowed fields | UI/data access | **Adopted** — Finance has no Contest API/page or participant/academic visibility; billing stays in Module 3 (Baseline 2026-11-11). |
| CON-D04 | Contest status vs isActive precedence and automatic/manual transitions | Lifecycle | **Adopted** — Canonical status DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; remove redundant isActive; scheduler authoritative (Baseline 2026-11-11). Results finalisation tracked separately by nullable `resultsFinalisedAt` (OWN-10.1 2026-11-16). |
| CON-D05 | Start/end time boundaries, timezone, clock source, scheduled transitions | Participation/submission availability | **Adopted** — Persist schedules UTC; start inclusive/end exclusive; College timezone for input/display; late jobs reconcile from timestamps (Baseline 2026-11-11). |
| CON-D06 | Publish/registration visibility and pre-start details | UX/security | **Adopted** — Eligible Students see rules/schedule before start; Problem statement appears at start; hidden testcases/private execution never exposed (Baseline 2026-11-11). Contest problems are not exposed in any other activity until the contest ends; afterwards the HOD may publish them for Practice or other activities (OWN-10.2 2026-11-16). Mechanism: pinned immutable ProblemVersion with contest-only visibility until the contest is complete, enforced by backend APIs; historical contest submissions keep their version (OWN-12.7 2026-11-16). |
| CON-D07 | Student self-registration vs staff registration/assignment | Participation | **Adopted** — Student self-registration only; no staff-created participants or bulk registration in v1 (Baseline 2026-11-11). |
| CON-D08 | Eligibility: College/Department/Section/Group/enrollment/subscription/batch | Access | **Adopted** — Eligibility requires ACTIVE Student, ACTIVE organizational ancestors, active audience membership and Module 3 entitlement (Baseline 2026-11-11). The optional academicBatch match is withdrawn: no academic batch in v1 (OWN-7.5 2026-11-16). |
| CON-D09 | Individual vs Group/team participation and GroupContest meaning | Participant model/scoring | **Adopted** — Contest participation/scoring are individual; GroupContest is targeting only, not team submission/scoring (Baseline 2026-11-11). |
| CON-D10 | Registration close, unregister, duplicate join, capacity | Participation | **Adopted** — No capacity limit; unique Contest/Student participant; unregister only before start; immutable participation after start (Baseline 2026-11-11). Registration opens at publish and stays open until the contest ends; late registrants get only the remaining time, no extension (OWN-10.4 2026-11-16). |
| CON-D11 | Contest problem snapshot/versioning and problem updates during Contest | Fairness/content integrity | **Adopted** — Publish pins ordered ProblemVersion per ContestProblem; live Contest never silently adopts later Problem edits (Baseline 2026-11-11; OWN-8.9 2026-11-16). |
| CON-D12 | Contest-specific submission association with CodeSubmission | Data model/result attribution | **Adopted** — Reuse CodeSubmission with context=CONTEST and contextId=Contest.id; no separate ContestSubmission (Baseline 2026-11-11). |
| CON-D13 | Submission limits, rate limits, attempts, retries, late submission | Submission | **Adopted** — Use Module 6 limits: 10 accepted submissions/minute and 2 in-flight per Student; no extra attempt cap; reject at/after end (Baseline 2026-11-11). |
| CON-D14 | Judge0 execution time vs Contest duration/time limits | Execution behavior | **Adopted** — CPU/memory limits from pinned ProblemVersion/deployment ceiling; Contest wall-clock window is separate from Judge0 CPU time (Baseline 2026-11-11). |
| CON-D15 | pointsWeight meaning, per-problem points, partial credit, totalScore formula | Scoring | **Adopted** — Problem score = pointsWeight × evaluationPercent / 100, rounded to 2 decimals; incomplete operational runs are not wrong answers/zero (Baseline 2026-11-11). Best-scoring attempt per problem counts (on equal scores the earliest); per-problem contest result entity added; leaderboard = total best scores (OWN-2.10 S1/S4 2026-11-16). Percentages computed from exact counts and stored as the 2-decimal official value; contest totals built from the stored problem scores (OWN-2.9; OWN-12.11 2026-11-16). All 2-decimal values (problem scores, totals, percentages) use **round half up** (amended by OWN-13.13, 2026-11-23) |
| CON-D16 | penaltyTime unit and formula, including wrong answers/compile/runtime failures | Penalty | **Adopted** — No ICPC wrong-attempt penalty in v1; penaltyTime unused; wrong attempts do not reduce score (Baseline 2026-11-11). No negative marks (OWN-2.10 S9 2026-11-16). CPEN-F001/F002 not applicable in v1. |
| CON-D17 | Score recomputation/finalization, manual override, completedAt meaning | Score integrity | **Adopted** — Finalize after end and terminal evaluation of accepted in-window runs; rejudge recomputes; manual correction SUPER_ADMIN-only, reason/audit required (Baseline 2026-11-11). Nullable `resultsFinalisedAt`; automatic once every eligible in-window run has finished; if runs are unresolved, HOD may finalise 24 hours after close excluding stuck runs (audited, listed); HOD never edits scores; no duplicate/conflicting finalisation (OWN-10.1 2026-11-16). **(OWN-16.33, 2026-11-28):** Contest Problems become usable elsewhere only after results are finalised, then are released per OWN-12.7 (by the HOD, or the Manager for Contests of their own Sections, OWN-16.41(f)). |
| CON-D18 | Ranking order, provisional/final standings, leaderboard visibility | Ranking | **Adopted** — LIVE leaderboard is labelled provisional; final standings only after finalization; no global cross-Contest leaderboard (Baseline 2026-11-11). Full leaderboard (name, rank, score) visible only to the contest's authorised audience, subject to result-release rules (OWN-10.3 2026-11-16). |
| CON-D19 | Tie-break rule and equal-rank handling | Rank outcomes | **Adopted** — Rank by score descending, then time final score first achieved; exact ties share competition rank (1,1,3) (Baseline 2026-11-11). The time is the Student's submission time of the counted run (OWN-2.10 S3 2026-11-16). |
| CON-D20 | Contest cancellation/archive/delete/reopen/reschedule and history retention | Lifecycle/history | **Adopted** — HOD/SUPER_ADMIN may cancel before/during LIVE with reason; no hard delete, reopen or schedule change after LIVE (Baseline 2026-11-11). |
| CON-D21 | Member changes/GroupContest unlink during live or ended Contest | Eligibility/history | **Adopted** — Snapshot eligible membership at registration; later Group/assignment changes do not rewrite participant snapshot or results (Baseline 2026-11-11). |
| CON-D22 | Notifications and audit events/recipients/retention | Cross-module | **Adopted** — Emit registration/start/cancellation/finalization/correction events; Module 13 notices, Module 15 audits, Module 18 recovers (Baseline 2026-11-11). Initial reminder "contest starts in 1 hour" (OWN-10.9; notification catalogue pending Product Owner approval). |
| CON-D23 | Unique constraints/indexes for ContestProblem, Participant, GroupContest, ScoreRank | Data integrity | **Adopted** — Enforce unique Contest/Problem association/order, Contest/Student participant, Contest/Group link and result keys; validate scope transactionally (Baseline 2026-11-11). |
| CON-D24 | Hidden testcase/result/score visibility and disclosure timing | Privacy/security | **Adopted** — Apply Module 7 hidden-case masking; expose only authorized aggregate score/rank and visible feedback (Baseline 2026-11-11). Leaderboard never shows code, compiler output, private details or hidden data (OWN-10.3 2026-11-16). |
| CON-D25 | Contest score/rank/certificate eligibility dependency | Module 12/16 integration | **Adopted** — No automatic Contest certificate; Module 12 may issue after final standings and its own eligibility/manual authorization (Baseline 2026-11-11; OWN-10.5 2026-11-16). |
| CON-D26 | Does the target Contest support paid entry, fee collection, refunds on cancellation, or free registration only? If paid, define gateway/order/refund ownership and status linkage. | Participation, billing, cancellation and reconciliation; target Contest schema has no paid/fee fields. | **Adopted** — Contest entry free-only; no fee/payment/refund/gateway coupling in v1 (Baseline 2026-11-11). |
| CON-D27 | Does Contest completion update a platform-wide competitive rating/global leaderboard, or only ContestScoreRank standings? If rating exists, define algorithm, inputs, tie treatment, versioning and idempotency with Module 16. | Rating integrity, cross-event analytics and global standings; legacy ELO values are not target defaults. | **Adopted** — No platform ELO in v1; ContestScoreRank is per Contest; later rating needs a separate Module 16 decision (Baseline 2026-11-11). |
| CON-D28 | Does the target live leaderboard require real-time WebSocket/push updates, or is a read/polling contract sufficient? Define channel authorization and provisional/final payload fields if real-time is required. | Client UX, authorization, infrastructure and stale/rank consistency; legacy Redis/WebSocket behavior is not adopted. | **Adopted** — REST polling authoritative: 3-second initial refresh, backoff to 10 seconds; no WebSocket leaderboard in v1 (Baseline 2026-11-11; OWN-1.8 2026-11-16). |

## 12. Review and readiness status

- [x] Parent module purpose and scope documented.
- [x] Source documents and limitations identified.
- [x] Source role permissions and organizational scope summarized.
- [x] Conceptual schema fields captured without adding fields.
- [x] Contest management functions inventoried and detailed.
- [x] Six submodules linked and separately documented.
- [x] Cross-module boundaries and decision log documented.
- [x] QA companion planned/linked.
- [x] All CON-D01–D28 decisions resolved (Baseline 2026-11-11; addendum 2026-11-16).
- [x] Session 12 follow-ups for Contests resolved: OWN-12.7 (contest-problem visibility) and OWN-12.11 (percentage storage).
- [ ] Target behavior approved by product owner.
- [ ] Technical data model/API contracts approved.
- [ ] Canonical state machine defined in Module 17.
- [ ] Implementation readiness approved.

**Review status:** Source-first Module 11 draft updated after reviewing the target module, all six target submodule notes, the historical old-code Module 11 forensic report, main source documents and cross-module contracts. CON-D01–D28 were adopted by the Product Decision Baseline of 11 November 2026 and refined by the 16 November 2026 addendum (OWN-1.8, 2.10, 7.5, 10.1–10.4); version 0.3 applies them across this README, the function specifications, the six submodules and the QA cases. The historical report was reviewed as a document; raw legacy application source was not independently retrieved in this update.


## 13. Cross-module reconciliation after Modules 1–9 adoption

**Purpose:** Record Contest requirements already fixed by adopted owner-module contracts and distinguish them from genuine Contest product decisions. This section does not close CON-D01–D28 by inference and does not approve new schema fields.

**Update (Baselines applied, version 0.3):** the "Pre-Baseline" columns below record the pre-Baseline position. Each listed choice is now settled by the adopted decision named in Section 11; the Session 12 follow-ups are resolved by OWN-12.7 (contest-problem visibility) and OWN-12.11 (percentage storage).

### 13.1 Owner-authoritative contracts — do not duplicate or contradict

| Contest decision area | Existing owner contract | Required Contest behavior | Pre-Baseline open point → adopted position |
|---|---|---|---|
| Submission association — CON-D12 | SUBMIT-D07/D26/D27 (Module 6) | Contest CodeSubmission uses `context=CONTEST` and `contextId=Contest.id`. Module 6 owns CodeSubmission → SubmissionRun → JudgeRun. Module 11 validates ContestProblem association, participant eligibility and Contest policy before allowing the submission. Do not invent a separate duplicate submission parent. | Adopted: individual participation (CON-D09), no extra attempt cap (CON-D13), scoring per CON-D15 and OWN-2.10. |
| Problem version / integrity — CON-D11 | PROB-D17/D18 (Module 5), LAB-D13/D27 and ASMT-D11/D12 (Modules 8/9) | A Contest submission/evaluation must use a stable published ProblemVersion. New Problem publication must not silently change the inputs used for an existing accepted submission. | Adopted: publish pins the ordered ProblemVersion (CON-D11). Persistence is a schema item; contest-only visibility per OWN-12.7. |
| Judge execution vs Contest duration — CON-D14 | PROB-D11 (Module 5), SUBMIT-D02/D12/D15 (Module 6), ASMT-D15 (Module 9) | Per-testcase CPU/memory limits are ProblemVersion/Judge0 execution settings. Contest start/end and participant availability are separate Contest timing rules; Contest duration is not passed to Judge0 as CPU/memory allowance. | Adopted: limits from pinned ProblemVersion/deployment ceiling; window end exclusive, no grace (CON-D05, CON-D13, CON-D14). |
| Submission request protection — CON-D13 | SUBMIT-D09/D10/D11/D12/D22/D28 (Module 6); ERR-D decisions (Module 18) | Module 6 Idempotency-Key, accepted-submission rate/in-flight defaults, pre-handoff retry and Judge0 polling/reconciliation contracts apply to Contest submissions. | Adopted: no extra attempt cap; reject at/after end (CON-D13). |
| Evaluation/verdict/hidden-case privacy — CON-D24 | EVAL-D01–D17/D22/D24–D27 (Module 7); ASMT-D25 (Module 9) | Module 7 owns final testcase verdict/percentage, hidden testcase masking and infrastructure-failure handling. Contest must not expose hidden inputs/outputs, hidden testcase count/order/status/diagnostics or treat an infrastructure failure as a Student wrong answer. | Adopted: provisional LIVE leaderboard, final after finalisation; full leaderboard for the authorised audience (CON-D18, CON-D24; OWN-10.1, OWN-10.3). |
| Group association — CON-D09/D21 | Module 10 owns GroupContest and Group membership; LAB-D16 and ASMT-D18 establish individual activity attempts in their own domains | A GroupContest link alone must not create ContestParticipant records, team registration, shared submissions, shared scores or ranks. Module 6 submissions remain Student-owned unless a Contest team model is explicitly adopted. | Adopted: individual only (CON-D09); snapshot at registration (CON-D21); Group link unique, no unlink after start except audited SUPER_ADMIN correction (GRP-D09). |
| Audit and notifications — CON-D22 | Module 15 owns audit governance; Module 13 owns notification recipient/channel/delivery; Module 18 owns retry/recovery | Contest owns the decision to emit its domain events; audit payloads must comply with AUD-D01–D06, especially the strict metadata allowlist/default-deny rule. Notification delivery must go through Module 13. | Adopted event list (CON-D22); notification catalogue drafted for Product Owner approval (OWN-10.9); audit manifest drafted for approval (OWN-11.3). |
| Certificates and rating — CON-D25/27 | Module 12 owns certificate eligibility/issue/verification; Module 16 owns analytics/rating | Contest publishes approved final standings/achievement facts to the owning consumers. Legacy top-three certificates and legacy ELO constants are not target defaults. | Adopted: manual Module 12 issuance after finalisation (CON-D25; OWN-10.5); no ELO or global leaderboard (CON-D18, CON-D27). |

### 13.2 What the current Contest schema and source actually settle

- Contest has a College relationship, ContestStatus values UPCOMING/LIVE/ENDED, a separate isActive field, schedule timestamps and related ContestProblem, ContestParticipant, ContestScoreRank, and GroupContest entities.
- ContestProblem includes contestId, problemId, pointsWeight and orderIndex. The source does not define the meaning/range of pointsWeight or how it maps to the Module 7 integer evaluation percentage.
- ContestParticipant identifies a Student through studentId and joinedAt. That is an individual-participant source shape; it does not, by itself, rule out a future team model, but no team entity or team submission contract is provided.
- GroupContest stores a Group–Contest association. It is not equivalent to participant registration.
- The conceptual schema does not provide a ProblemVersion foreign key on ContestProblem, fee/payment fields, explicit registration status/capacity, penalty unit, tie policy, leaderboard release policy or a real-time delivery contract.
- Business Flow v2 confirms the high-level flow from Group → Contest → Contest Problems → Student participation → CodeSubmission → Judge0 → evaluation → score/rank. It does not settle detailed registration, scoring, penalties, ranking, or tie behavior.
- Legacy Event payment, cancellation refund, ELO, top-three certificate and WebSocket behavior is historical evidence only; it must not be imported as target behavior without adoption.

### 13.3 Contest questions narrowed by existing owner decisions

| Decision | Resolved boundary | Pre-Baseline choice (now settled — see Section 11) |
|---|---|---|
| CON-D01 scope | Authentication/membership uses College + role-specific Department/Section/Group scope (AUTH-D11, ORG-D32/D34). | Whether Contest is College-wide, Department-scoped, explicit Section-targeted, or supports selected scope levels; exact persistence model. |
| CON-D02 Manager permission | The canonical RBAC process requires named actions and explicit owner scope, not generic CRUD. | Whether Manager can draft/create/update a Contest and whether any lifecycle actions are allowed; Delete should not be inferred from CRUD*. |
| CON-D03 Finance view | Finance scope is assigned College; it must not receive academic/Student detail by implication. | Whether Contest metadata-only view is granted at all, and exact fields/page. |
| CON-D04/D05 lifecycle/time | UTC/server time and owner-controlled state transitions are platform conventions; Module 17 owns the transition framework. | Status/isActive precedence, manual/scheduled transition rights, start/end inclusivity, publish visibility, cancellation/reopen/reschedule. |
| CON-D07/D10 registration | ContestParticipant is the target participant record; idempotency and duplicate-safety should follow shared patterns. | Student self-registration vs staff assignment, registration windows, unregistration, capacity and duplicate response semantics. |
| CON-D08 eligibility | Active User + valid membership/scope, active College/Section, applicable Module 3 entitlement, Module 5 Problem visibility and optional Group eligibility are separate owner checks. | Settled by CON-D08 as amended: ACTIVE Student, ACTIVE ancestors, active audience membership, Module 3 entitlement; no academic batch in v1 (OWN-7.5). |
| CON-D09 participation model | GroupContest does not auto-register members; Module 6 context is Student-owned. | Individual vs team participation and any team identity, member snapshot, submission or scoring model. |
| CON-D11 snapshot | Published ProblemVersion is immutable and must be the version evaluated. | When Contest pins versions and how published/live Problem list changes are handled. |
| CON-D12 submission context | Resolved by Module 6: `context=CONTEST`, `contextId=Contest.id`. | No duplicate CodeSubmission model; only additional Contest-specific policy fields if justified. |
| CON-D13 limits | Module 6 global submission rate, in-flight, idempotency and retry safeguards apply. | Contest-specific attempt cap, deadline and late-submission policy. |
| CON-D14 runtime | Judge0 CPU/memory belongs to ProblemVersion; Contest time window is separate. | Contest-specific maximum execution configuration, if any. |
| CON-D15/16/17 scoring and penalty | Module 7 provides finalized evaluation percentage/verdict and event identity. | PointsWeight meaning, conversion/total formula, penalty unit/formula, rejudge recomputation, finalization and manual override policy. |
| CON-D18/19 ranking/ties | Module 16 owns platform rating; ContestScoreRank is Contest-owned standings. | Ranking order, provisional/final fields, visibility/release, tie-break and equal-rank behavior. |
| CON-D20/21 lifecycle and membership | Preserve historical submissions/scores and defer to owner modules' state/recovery controls. | Contest cancel/archive/delete/reopen/reschedule, member changes, GroupContest unlink and in-flight participation effects. |
| CON-D22 notifications/audit | Module 13 delivery and Module 15 audit governance; Module 18 recovery. | Domain event list, recipients, schedules, audit catalogue ownership and retention integration. |
| CON-D23 integrity | Database constraints must prevent duplicate logical participation/association/result records. | Exact uniqueness/cardinality/index design after individual-vs-team and re-registration decisions. |
| CON-D24 privacy | Module 7 hidden-case masking and safe evaluation outcomes apply. | Contest leaderboard score disclosure and release time. |
| CON-D25/27 consumers | Modules 12 and 16 are the owners for certificate and platform rating behavior. | Contest-specific award/rating eligibility and whether/how Contest outcomes contribute. |
| CON-D26 paid entry | No paid-entry behavior is established by target Contest schema or source Business Flow v2; legacy paid Event flow is not target. | Explicitly approve free-only v1 or define a paid-entry extension under Module 3. |
| CON-D28 live leaderboard | Module 13 owns delivery channels; Module 18 owns recovery; neither requires WebSocket by default. | Choose real-time push vs polling/read API and define freshness, authorization and payload. |

### 13.4 Readiness boundary

Module 6 has already resolved Contest submission context; Modules 5–9 have resolved important evaluation, version and activity-isolation constraints. These owner contracts should be reused, not re-decided in Module 11. The participation model, scope, lifecycle, scoring/penalty, ranking/ties, paid entry, result release and member-change policies are now adopted (Section 11). Contest remains **not implementation-ready** until the physical schema and migrations are approved and the QA cases are executed.
