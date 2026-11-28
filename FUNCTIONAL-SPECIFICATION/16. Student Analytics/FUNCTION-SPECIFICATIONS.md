# Module 16 — Student Analytics: Function-Level Specifications

**Document ID:** STUDENT-ANALYTICS-FUNCTIONS-001 | **Version:** 0.3 | **Status:** Draft; ANA-D01–D23 adopted (2026-11-11); KPI definitions decided by OWN-16.15 (table below)  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> Archived backend/frontend behaviors below were rechecked for the scoped findings and remain historical evidence, not target requirements. Target-source facts come from Business Flow v2, Page–DB Mapping v2, RBAC and the supplied schema. Unknown metrics, mappings, permissions and business rules remain decisions.

## Adopted decisions applied (2026-11-16)

ANA-D01–D23 were adopted in the [Product Decision Baseline 2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md). Where a function block below still says "TBD", "candidate" or "decision required" for a point listed here, the adopted rule wins (precedence OWN-1.12).

| Function(s) | Adopted rule |
|---|---|
| ANA-F001–F005 | Target models Roadmap/RoadmapStep/StudentRoadmap/RoadmapStepProgress (ANA-D23); states NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED, only required COMPLETED counts, SKIPPED never counts, prerequisites enforced (ANA-D04); no Certificate from Roadmap progress (ANA-D05); zero-required-step Roadmap cannot publish (ANA-D06); synchronous step writes, idempotent outbox recompute, 5-minute freshness target (ANA-D07) |
| ANA-F006 | KPI list ANA-D08; states loading/empty/stale/unavailable/forbidden/error, no mock fallback (ANA-D21). Definitions: OWN-16.15 KPI table below |
| ANA-F007 | Finalized AssessmentAttempt/SubmissionRun only; operational failures excluded from score/pass rate (ANA-D09) |
| ANA-F008 | Registration/participation/final standings only after M11 release; no attendance metric (ANA-D10) |
| ANA-F009 | No public global analytics; SUPER_ADMIN platform aggregates with personal detail protected (ANA-D01/D02) |
| ANA-F010 | Cohort = College + Department + Section (ANA-D11 as amended by OWN-7.5: academicBatch dropped); no Faculty role (ANA-D03); suppression below 10 Students (ANA-D16) |
| ANA-F011/F012 | ContestScoreRank per Contest, visibility per M11; no global Student leaderboard (ANA-D12) |
| ANA-F013 | No ELO/platform rating and no rating consumer in v1 (ANA-D13/D14) |
| ANA-F014 | No CSV/XLSX export in v1 (ANA-D17); retention follows source academic records (ANA-D18) with OWN-11.2 defaults and OWN-11.1 lawful erasure |

**KPI definitions (OWN-16.15, 24 Nov 2026; replaces the OWN-11.5 candidates).** Each row is taken from an adopted decision; nothing new is decided here. Period for every KPI: the Student's whole time on the platform (no academic-term setting).

| KPI (ANA-D08) | Definition | Source decision |
|---|---|---|
| Active / inactive Students | Active = Student membership currently ACTIVE; inactive = SUSPENDED or ENDED | OWN-16.15 |
| Active Sections | Sections whose status is ACTIVE | Module 2 |
| Published Problems | Problems with at least one published ProblemVersion, in the viewer's scope | Module 5 |
| Accepted submissions / Problems solved | At least one finalised submission of the Problem that passed all test cases (ACCEPTED), counted once per Student and Problem | OWN-16.15 |
| Completed Labs | A Lab is COMPLETED for a Student when at least one accepted attempt has a complete evaluation, regardless of score; pending or failed infrastructure runs do not count | LAB-D17 |
| Finalised Assessment results | Official score = the highest finalised attempt score; passed when score ≥ pass mark; Students see it only after release | ASMT-D21–D24 |
| Contest participation and ranks | Finalised standings only (after `resultsFinalisedAt`) | OWN-10.1, CON-D18/D19, ANA-D10 |

Analytics read finalised results only; operational failures are excluded; comparisons covering fewer than 10 Students are hidden (ANA-D16).

## Shared authorization and privacy invariants
- Personal /me access derives identity from trusted principal, never client user IDs.
- Backend authorization, tenant/department/section/group scope, and ownership checks are mandatory.
- Scoped analytics apply server-derived scope before aggregation, filtering, pagination, and export.
- Aggregate results can still expose individual data; privacy review is required.
- Analytics are derived data. Freshness and source-of-truth definitions must be explicit.
- Legacy behavior does not automatically become target behavior.

## Historical implementation crosswalk — not target behavior

| Function area | Archived source evidence | Current target boundary |
|---|---|---|
| Personal paths / PathProgress | Archived Paths schema defines Path, PathStep and PathProgress; MePathsController exposes personal path/progress/next-step functions. | Page mapping names Career Roadmaps/My Roadmap Progress; target schema document does not define Roadmap/PathStep/PathProgress. ANA-D23. |
| Room mutations / RoomProgress | Archived controller performs tenant/enrolled-path validation and writes room_progress through raw SQL; states include in_progress, skipped and completed. | No target room-progress entity or endpoint contract is supplied. ANA-D04/D07/D23. |
| Path aggregation | Archived consumer processes RoomProgressUpdated and upserts PathProgress. It counts skipped and selected non-room steps as completed; zero-step paths are skipped. | Do not import these completion/denominator semantics. Target rules: ANA-D04/D05/D06/D07 and FSM-D07 (adopted). |
| Certificate impact | Archived 100% path completion can emit PathCompleted; previous report describes skip-to-certificate risk. | Module 12 owns certificates; target Certificate source fields list courseId/contestId, not Roadmap eligibility. ANA-D05. |
| Dashboard | Archived frontend dashboard service returns hardcoded role-aware mock KPIs/activity after artificial delays. | Dashboard is mapped for all roles, but metrics, formula, source, period and freshness are not specified. ANA-D08/D21. |
| Assessment/event/platform analytics | Archived frontend pages derive assessment metrics from personal submissions, event counts from registrations, and platform counts from tenant/subscription APIs. | These client reducers and legacy APIs are not target metric/API requirements. ANA-D08–D11/D15/D20. |
| Cohort analytics | Archived faculty page explicitly reports missing cohort progress service. | Target Page–DB Mapping names HOD Department Analytics and Manager Student Performance; separate Faculty role is not present in target RBAC list. ANA-D02/D03/D11/D16. |
| Leaderboard / rating | Archived Person.platformRating and EventCompleted ELO consumer exist; archived global and person-standing repository queries point to nonexistent events.platformRating and return empty/null. | Target Student Leaderboard maps ContestScoreRank/Contest/GroupContest/User/College. It is not automatically a platform ELO leaderboard. ANA-D12/D13/D23; CON-D27. |
| Additional metrics | Prior report says streaks, heatmaps, time-spent and concept mastery are absent. | No such target metric is defined by current schema/page mapping. Do not create one by implication. ANA-D01/D08/D15/D20/D23. |

Archived source references: backend commit 1225202b5f463309f22c638cf48c10001a61a6c4; frontend commit 6a4291fae561c02edba5448615317e366c241390. The earlier report's global-negative search statements remain report-only unless individually verified in the rows above.

## ANA-F001 — View personal learning paths and progress

> **Decided 28 Nov 2026 (OWN-16.38), applies to ANA-F001–F005:** a step is one Problem, completed when the Student solves it (OWN-16.15); a required step opens only after the previous required step is completed; a Roadmap is for the owning Department or selected Sections, like Problems; Roadmaps are in the demo.
**Status:** Archived personal-path implementation verified; target Roadmap/PathProgress model mapping TBD. **Actor:** Student.
**Purpose:** Show paths associated with the learner and their aggregate progress.
**Entry:** My Progress page; legacy report references GET /me/paths.
**Preconditions:** Authenticated student; progress/path records available.
**Inputs:** Authenticated principal ID and tenant context; filters/pagination TBD.
**Candidate flow:** (1) Student opens page. (2) UI requests personal paths. (3) Backend derives identity/scope. (4) Backend queries authorized progress/path records. (5) UI renders list, loading, empty, or error state.
**Rules:** Never trust client-supplied user ID. Inclusion/order (active/completed/archived), freshness, and pagination TBD.
**Failures:** Authentication failure; empty state; service failure must not be presented as current data.
**Acceptance:** Student A cannot fetch Student B’s progress; list follows approved inclusion/order; loading/empty/error are distinct.
**QA:** ANA-QA-001–006. **Decisions:** ANA-D01, D02, D07, D21.

## ANA-F002 — View progress detail for a path
**Status:** Archived progress-detail function verified; target data/API contract TBD. **Actor:** Student.
**Purpose:** Display progress for one authorized path.
**Entry:** Select path; legacy report references GET /me/paths/:id/progress.
**Inputs:** Path ID; user and tenant from auth context.
**Flow:** Validate path/access → query progress scoped to user/tenant → return count, percentage, activity/completion timestamps as approved → render.
**Rules:** No cross-user progress. Percentages use 2 decimals (OWN-2.9) with **round half up** (OWN-13.13, 2026-11-23). Inclusion, denominator, and missing-progress behavior TBD.
**Failures:** Inaccessible path safe denial/not-found; missing progress follows initialization policy; stale aggregation follows freshness policy.
**Acceptance:** Scope enforced; percentage/counts match approved metric definition; missing data handled consistently.
**QA:** ANA-QA-007–012. **Decisions:** ANA-D01, D04, D07, D20.

## ANA-F003 — Resolve next learning step
**Status:** Archived next-step function verified; target completion semantics and API TBD. **Actor:** Student.
**Purpose:** Resume at next eligible path step.
**Entry:** Continue/Resume; legacy report references GET /me/paths/:id/next-step.
**Inputs:** Path ID, principal, canonical path order and progress.
**Flow:** Validate access → load path/progress → resolve next eligible step → return descriptor or terminal state → UI navigates.
**Rules:** Legacy report says stepsCompleted index is used; this can drift with optional/skipped/reordered steps. Do not assume target logic. Prerequisites/locked content TBD.
**Failures:** Completed path/no next step; deleted/hidden step; invalid content reference; unauthorized path.
**Acceptance:** Resolver matches approved state, handles ordering and skipped/optional steps, distinguishes terminal from failure.
**QA:** ANA-QA-013–018. **Decisions:** ANA-D04, D06, D07, D20.

## ANA-F004 — Start, skip, or complete a room
**Status:** Archived room mutation functions verified; target room-progress model and academic completion policy TBD. **Actor:** Student.
**Entry:** Room Start/Skip/Complete actions; prior report describes POST /me/rooms/:roomId/{start,skip,complete}.
**Inputs:** Room ID from route; principal/tenant from server; action; server timestamp.
**Preconditions:** Authenticated student; room belongs to tenant and authorized/enrolled path (reported legacy check).
**Flow:** Authenticate → validate room/path membership and action → validate current state → persist transition → emit progress event under approved consistency strategy → return state → UI updates.
**Rules:** Legacy states: in_progress, skipped, completed. Repeated actions/transitions require Module 17 rules. Skip must not bypass certificate eligibility unless expressly approved (Modules 12/17).
**Failures:** Unauthorized room, invalid transition, duplicate request, persistence/event failure; no false success.
**Acceptance:** Scope/ownership enforced; correct state/time stored; transitions are idempotent as approved; skip cannot silently bypass credential requirements.
**QA:** ANA-QA-019–028. **Decisions:** ANA-D04, D05, D07, Module 17/18.

## ANA-F005 — Aggregate room progress into path progress
**Status:** Archived asynchronous aggregation consumer verified; target event/model and consistency policy TBD. **Actor:** Background consumer.
**Trigger:** Prior report describes RoomProgressUpdated → ProgressAggregatorConsumer.
**Inputs:** Event identity/version, user/tenant/path/room, path steps, room states.
**Flow:** Persist mutation + event per approved outbox strategy → consume event → validate scope → load canonical steps/states → calculate aggregate → upsert progress → emit completion only if approved → record processing status.
**Rules:** Reported formula completed/total × 100. Definitions of complete, optional, skipped, non-room, zero-step and completion must be approved. Skip should not count as academic completion by default.
**Failures:** Duplicate/out-of-order event, DB failure, retry exhaustion, path edit, zero steps, missing room, partial commit.
**Acceptance:** Replay safe; aggregation reconciles with canonical states; lag observable; no skip-only certificate eligibility.
**QA:** ANA-QA-029–039. **Decisions:** ANA-D04–D07, D14, D22, Module 18.

## ANA-F006 — Display student dashboard KPIs and activity
**Status:** Archived frontend mock dashboard service verified; target metric catalogue/data contract TBD. **Actor:** Student; other roles only if approved.
**Purpose:** Present concise learning/activity summary.
**Candidate metrics:** Active paths, completion, solved problems, upcoming events, certificates, recent activity. Not approved until definitions are set.
**Flow:** Dashboard loads → authorized API request → server scopes and aggregates approved source records → returns metric values/freshness → UI renders.
**Rules:** Archived getStats/getActivity functions return static role-aware data after artificial delays; no API request is made in those methods. Target metric formulas, period, timezone, refresh and empty states are ANA-D08/D20/D21.
**Acceptance:** Metrics backed by approved data; scoped/privacy-safe; loading/zero/unavailable/stale states distinct; mocks never appear as real values.
**QA:** ANA-QA-040–046. **Decisions:** ANA-D02, D08, D15, D16, D21.

## ANA-F007 — View assessment analytics
**Status:** Archived frontend own-submission calculation verified; target metrics and cohort view TBD. **Actors:** Student self-view; authorized staff/cohort viewers.
**Inputs:** Assessment attempts, scores, grades, assessment ID, time period, cohort scope.
**Flow:** Open analytics → authorize assessment/scope → retrieve canonical outcomes → aggregate using approved definitions → render metrics and allowed drill-downs.
**Rules:** Mean/median/pass rate/attempts/percentile/distribution are candidate metrics only. Module 9 owns assessment grading/attempt rules. Cohort privacy threshold TBD.
**Acceptance:** Metrics agree with canonical grades; scope enforced; formulas/attempt filtering documented; frontend does not redefine metrics.
**QA:** ANA-QA-047–053. **Decisions:** ANA-D02, D09, D11, D16, D20.

## ANA-F008 — View event/contest analytics
**Status:** Archived frontend registration aggregation verified; target event metrics and lifecycle semantics TBD. **Actors:** Event organizer/staff/student per permission.
**Inputs:** Event ID, registrations, participation, scores/ranks, completion status.
**Flow:** Open event analytics → authorize event/scope → retrieve canonical event records → aggregate → render summary and permitted details.
**Rules:** Module 11 owns event lifecycle. Definitions for registered/started/submitted/completed/disqualified/withdrawn, ties, cancellation, and late submissions must align.
**Acceptance:** Metrics match final event state; tenant boundaries enforced; cancelled/withdrawn/disqualified treatment is explicit.
**QA:** ANA-QA-054–060. **Decisions:** ANA-D02, D10, D12, D16, D20.

## ANA-F009 — View platform analytics and growth
**Status:** Archived frontend tenant/subscription reductions verified; target page/API scope not confirmed by Page–DB Mapping v2. **Actor:** SUPER_ADMIN unless approved otherwise.
**Candidate metrics:** user/tenant growth, active users, content/problem activity, event participation. Metric definitions TBD.
**Flow:** Admin opens analytics → global permission checked → backend aggregates approved sources/time period → returns metrics/trends → UI renders.
**Rules:** Global metrics restricted to authorized role; raw global data downloads not presumed acceptable; timezone, active definition, bucket, and backfill TBD.
**Acceptance:** Global access enforced; metric formulas and date buckets documented; response limits defined; no unauthorized PII.
**QA:** ANA-QA-061–067. **Decisions:** ANA-D02, D08, D15, D16, D20.

## ANA-F010 — View faculty/cohort progress analytics
**Status:** Archived FacultyProgressPage limitation notice verified; target HOD/Manager analytics pages are mapped, separate faculty role is not. **Actors:** HOD, MANAGER; faculty/instructor only if approved.
**Preconditions:** Staff identity, assigned scope, cohort definition, and analytics permission established.
**Flow:** Staff selects cohort/range → backend checks role/scope → aggregates authorized learners → UI displays overview/distribution and permitted drill-downs.
**Rules:** RBAC has HOD college+department and Manager college+department+section; separate faculty role is not confirmed. Individual learner drill-down vs aggregate-only and small-cohort masking TBD.
**Acceptance:** HOD/Manager cannot cross assigned scope; student-level data only under explicit permission; cohort membership reproducible.
**QA:** ANA-QA-068–075. **Decisions:** ANA-D02, D03, D11, D16.

## ANA-F011 — View leaderboard / contest ranking
**Status:** Target Student Leaderboard maps ContestScoreRank and related contest entities; archived global ELO query is defective and is a separate legacy capability. **Actors:** RBAC permits contest-ranking View, with Student V OWN / PERMITTED.
**Inputs:** Contest ID, limit/cursor, ranking scope and filters; platform-wide rating parameters only if a separate rating feature is approved.
**Flow:** Open mapped Student Leaderboard → determine contest visibility/scope → retrieve authorized ContestScoreRank records → apply approved rank/tie ordering → paginate → display privacy-approved fields.
**Rules:** The target page mapping is ContestScoreRank-based; it does not establish a global platformRating leaderboard. The archived query references nonexistent events.platformRating and returns an empty list. Eligibility, tie, privacy, scope and pagination rules are undecided.
**Acceptance:** Contest ranking follows approved eligibility/tie rules; no unauthorized participant data; empty state differs from error; only approved fields. A global ELO ranking is not inferred from this function.
**QA:** ANA-QA-076–082. **Decisions:** ANA-D12, D13, D16.

## ANA-F012 — View individual competitive standing
**Status:** Archived individual-standing query defect verified; target individual-standing page/API is not separately mapped and remains optional pending approval. **Actors:** Student (self); staff/public only if explicitly approved.
**Inputs:** Self identity derived from principal; person ID only for staff/public access if approved.
**Flow:** If an individual-standing capability is approved, open My Standing → derive/check identity → retrieve approved standing data within scope → return standing or no-standing state → render.
**Rules:** No-standing vs nonexistent vs forbidden must not be conflated. Any standing must use the same approved eligibility/scope as the relevant leaderboard. Public visibility and even the existence of this target view remain TBD.
**Acceptance:** Student cannot query another person by changing ID; rank aligns with leaderboard; no-rating state distinct.
**QA:** ANA-QA-083–088. **Decisions:** ANA-D02, D12, D13, D16.

## ANA-F013 — Calculate and update platform rating
**Status:** Archived EventCompleted rating consumer and Person.platformRating updates verified; target rating entity/algorithm not defined in supplied target schema. **Actor:** System consumer after event completion.
**Inputs:** Event completion/version, final ranks/scores, eligible participants, current ratings.
**Flow:** Event finalizes (Module 11) → validate eligibility/finality → load prior ratings → compute under approved algorithm → persist → update/invalidate leaderboard cache → record event/version.
**Archived values:** initial rating 1200, floor 100, K=32, pairwise ELO. These are legacy implementation values, not target-approved.
**Rules:** Tie handling, event scope, floor/K, rating version, duplicate completion, corrections/cancellation, cache rebuild are TBD.
**Acceptance:** Final results only; replay does not double-apply; cache converges; corrected results follow policy; algorithm version traceable.
**QA:** ANA-QA-089–096. **Decisions:** ANA-D13, D14, D19, Modules 11/18.

## ANA-F014 — Export, protect, and retain analytics
**Status:** Not source-confirmed; decision required. **Actors:** Authorized staff/admin/system retention worker.
**Candidate:** CSV/XLSX export, aggregate or row-level, async job, limits, expiry, retention, redaction.
**Flow:** Request export → check permission/scope/filters/size → generate approved output → secure delivery → expire artifact → audit export where required.
**Rules:** Do not enable until policy approved. Educational performance and PII are sensitive; minimize and redact. Export access and retention are Module 15 dependencies.
**Acceptance:** Unauthorized export denied; output scope is server-enforced; sensitive fields masked; limits/expiry enforced; export auditable per policy.
**QA:** ANA-QA-097–104. **Decisions:** ANA-D02, D16–D18.

## Function coverage
ANA-F001–F014 drafted. ANA-D01–D23 are adopted (see "Adopted decisions applied"). Roadmap step details decided by OWN-16.38 (28 Nov 2026). Remaining items: implementation and QA execution.
