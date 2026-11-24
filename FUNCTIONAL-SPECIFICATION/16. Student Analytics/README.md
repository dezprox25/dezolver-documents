# DEZOLVER — Module 16: Student Analytics

**Document ID:** STUDENT-ANALYTICS-FS-001  
**Version:** 0.3 — Product Decision Baselines applied: ANA-D01–D23 (2026-11-11); OWN-7.5, OWN-11.1/11.2 and OWN-11.5 noted (2026-11-16)  
**Status:** Detailed draft — ANA-D01–D23 adopted; analytics definitions catalogue (OWN-11.5) not yet drafted or approved; implementation pending  

> **Analytics definitions decided 24 Nov 2026 (OWN-16.15), replacing the OWN-11.5 candidates below:** Active Student = membership currently ACTIVE; Inactive = SUSPENDED or ENDED; Solved = at least one finalised submission that passed all test cases (ACCEPTED), counted once per Problem; period = the Student's whole time on the platform (no academic-term setting). Module 16 is in the demo (OWN-16.6).
**Precedence:** the [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over this document (OWN-1.12).  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Source reconstruction:** Earlier Module 16 forensic specification — archived at commit `3b73b7c`: `functional-spec-from-old code/module-16-analytics/SPECIFICATION.md`

> **Evidence caveat:** Scoped legacy findings were rechecked against the archived backend repository dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4 and archived frontend repository dezprox25/Dezolver-frontend at commit 6a4291fae561c02edba5448615317e366c241390. Directly inspected facts are marked LEGACY-SOURCE-VERIFIED; findings retained only from the earlier report are marked LEGACY-SPEC-REPORTED. These snapshots document historical implementation, not target behavior.

## 1. Purpose and mission

Student Analytics provides visibility into learner progress, learning-path completion, academic performance, cohort progression, dashboard indicators, and competitive standing.

The current legacy forensic report describes an incomplete/asymmetric implementation:
- Personal learning-path progress is persisted in the `paths` schema.
- Room progress is reported as raw SQL access to `paths.room_progress`, not mapped as a Prisma model.
- A progress aggregation consumer recomputes path progress.
- Dashboard KPIs and several analytics pages are reported to use mocked or client-side calculations rather than real backend analytics APIs.
- Global leaderboard and individual standing endpoints are reported defective.
- A skip-to-certificate vulnerability is reported because skipped rooms are counted as completed.

**Core distinction:** this module documents observed legacy capabilities/limitations and candidate target behavior. It does not approve new analytics endpoints, dashboard metrics, or grading rules.

## 2. Scope

### In scope
- Personal learning-path progress list and detail.
- Next-step resolution.
- Room start/skip/complete progress mutation.
- Asynchronous path progress aggregation and completion.
- Student dashboard KPI/activity analytics (legacy mock behavior and target decisions).
- Assessment/event/platform analytics surfaces.
- Faculty/cohort progress analytics.
- Global leaderboard and individual standing.
- Platform rating/ELO calculation references.
- Authorization, tenant isolation, data integrity, fraud prevention, privacy, and performance.
- Analytics export, retention, metrics, and learning analytics (decided by ANA-D08/D17/D18 and OWN-11.1/11.2; KPI formulas pending the OWN-11.5 catalogue).

### Out of scope
- Course/path/room content authoring (Modules 4/5).
- Code submission execution and grading mechanics (Modules 6/7); analytics consumes outcomes only.
- Contest participation/scoring lifecycle (Module 11); analytics consumes published/approved ranking inputs.
- Certificate issuance mechanics (Module 12); Module 16 must not independently grant certificates.
- Notification delivery (Module 13).
- Audit event persistence (Module 15), except analytics access/export audit requirements.
- Canonical lifecycle rules (Module 17) and general failure/retry behavior (Module 18), which remain cross-references.

## 3. Sources and evidence

| Source | Evidence used | Limitations |
|---|---|---|
| Prior Module 16 forensic reconstruction — archived at commit `3b73b7c`: `functional-spec-from-old code/module-16-analytics/SPECIFICATION.md` | Legacy analytics findings, defect explanations, proposed remediation and traceability | Secondary forensic artifact; claims not rechecked remain report-only |
| [Archived backend source snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | PathProgress/room SQL, progress aggregation, rating consumer, leaderboard repository/controller | Historical implementation; does not define target contracts |
| [Archived frontend source snapshot](https://github.com/dezprox25/Dezolver-frontend/tree/6a4291fae561c02edba5448615317e366c241390) | Dashboard mock service, assessment/event/platform analytics pages, cohort progress notice | Historical UI behavior; does not define target page/API contracts |
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Student learning path/course/problem/code submission → backend → Judge0 → evaluation → result → score | High-level workflow only |
| [Page–DB Mapping v1](../../docs/source-text/Page%20-%20DB%20Mapping.md) | Role pages and entity associations | Analytics pages/metrics are not fully defined |
| [Page–DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | Current mapped page/entity references | Does not define analytics calculations |
| [RBAC](../../docs/source-text/RBAC.md) | Roles, tenant/department/section/group scope, ownership, server-side checks | Analytics-specific permissions are not fully specified |
| [Schema](../../docs/source-text/scheema.md) | Conceptual entities including Course, CourseEnrollment, CodeSubmission, Assessment, Contest, Certificate, User | Does not define a dedicated Analytics schema |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Required function structure, evidence labels, acceptance criteria, QA and decision gates | Authoring standard |

### Evidence labels
- **Source-confirmed:** explicit in supplied source documentation.
- **LEGACY-SOURCE-VERIFIED:** directly inspected in the archived backend/frontend snapshots identified above.
- **LEGACY-SPEC-REPORTED:** stated in the earlier forensic reconstruction but not independently rechecked in this pass.
- **Derived:** logically inferred from sources.
- **Recommendation:** suggested target behavior, not approved.
- **TBD / Decision Required:** product, academic, security, or architecture decision is unresolved.

## 4. Terminology

| Term | Definition |
|---|---|
| Learning path | Ordered learning steps/rooms associated with a learner. |
| Path progress | Persisted aggregate progress for a user/path pair. |
| Room progress | Per-user state for a room; legacy report describes `in_progress`, `skipped`, `completed`. |
| Progress aggregator | Asynchronous consumer recomputing aggregate path progress from room states. |
| Analytics metric | Aggregated or derived information about learning, performance, participation, or platform activity. |
| Cohort | A group of students scoped by college/department/section/group according to approved academic relationships. |
| Platform rating | Competitive rating reported as ELO-like value in the legacy reconstruction. |
| Leaderboard | Ranked list of users/persons based on a defined rating or score. |
| Skip | Learner action that bypasses a room; whether it satisfies academic completion is a critical unresolved policy. |

## 5. Roles and scope

| Role | Source RBAC scope | Analytics access status |
|---|---|---|
| SUPER_ADMIN | Global | ANA-D02: platform aggregates with personal detail protected; a standalone Platform Analytics page is not listed in Page–DB Mapping v2 |
| FINANCE_TEAM | Assigned College | ANA-D02: billing metrics only; no student-analytics page or academic-data permission |
| HOD | College + Department | ANA-D02: assigned Department; ANA-D16: staff views scope-limited, Student detail self-only, cohort comparisons suppressed below 10 Students |
| MANAGER | College + Department + Section/Group | ANA-D02: assigned Section; ANA-D16 as for HOD |
| STUDENT | Self + permitted academic data | Dashboard, Leaderboard, Career Roadmaps and My Roadmap Progress are mapped; self/competition visibility must follow RBAC |
| Faculty/instructor identity | Not present in target Role enum/RBAC matrix as a separate role | ANA-D03: no Faculty/Instructor role; use HOD/Manager |

**Security rule:** backend must enforce role, tenant, scope, and ownership. UI page visibility must not be the sole control. Analytics responses must not reveal student records outside the viewer’s authorized scope.

## 6. Functional inventory

| ID | Function | Evidence / status |
|---|---|---|
| ANA-F001 | View personal learning paths and progress | Roadmap page mapping exists; PathProgress model is legacy-only in the reviewed source set; target schema mapping gap |
| ANA-F002 | View path progress detail | Legacy API/source only; target progress entity and response contract TBD |
| ANA-F003 | Resolve next learning step | Legacy API/source only; target resolver semantics TBD |
| ANA-F004 | Start, skip, or complete a room | Legacy room-state endpoints verified; target room-progress model and certificate rule are not supplied |
| ANA-F005 | Aggregate room progress into path progress | Legacy consumer verified; skip/non-room/zero-step behavior is not approved target logic |
| ANA-F006 | Display student dashboard KPIs and activity | Archived frontend mock service verified; ANA-D08 KPI list adopted; formulas pending the OWN-11.5 definitions catalogue (candidates, not adopted) |
| ANA-F007 | View assessment analytics | Archived frontend derives own-submission statistics; target aggregate metrics and page mapping TBD |
| ANA-F008 | View event/contest analytics | Archived frontend derives registration statistics; target metrics and lifecycle semantics TBD |
| ANA-F009 | View platform analytics/growth | Archived frontend derives tenant/subscription metrics; standalone target page is not mapped |
| ANA-F010 | View faculty/cohort progress analytics | Archived faculty page reports backend limitation; target HOD/Manager analytics pages are mapped, policy TBD |
| ANA-F011 | View leaderboard / contest ranking | Target Leaderboard maps ContestScoreRank; archived global ELO leaderboard is a separate defective legacy capability |
| ANA-F012 | View individual competitive standing | Legacy endpoint defective; target individual-standing page/API is not separately mapped |
| ANA-F013 | Calculate/update platform rating | Archived ELO consumer verified; ANA-D13: no ELO/platform rating in v1 |
| ANA-F014 | Analytics export, privacy, and retention | ANA-D16/D17/D18: suppression below 10 Students; no CSV/XLSX export in v1; follow source academic-record retention (OWN-11.1/11.2) |

## 7. Legacy architecture summary

The prior forensic report describes the following split:
- **Personal progress:** `MePathsController` reads `PathProgress`; room state uses raw SQL against `paths.room_progress`.
- **Aggregation:** `RoomProgressUpdated` outbox event triggers `ProgressAggregatorConsumer`; it calculates completed steps and upserts path progress.
- **Competitive rating:** `PlatformRatingService` processes `EventCompleted` and updates person rating and Redis leaderboard data.
- **Dashboard:** mock values in browser memory with artificial delay.
- **Analytics pages:** client-side reductions over fetched entity lists.
- **Faculty analytics:** no backend cohort analytics service reported.
- **Leaderboard:** repository query reportedly targets a non-existent Prisma model, returning empty data; individual standing reportedly returns 404.

## 8. Critical legacy defects / discrepancies

| ID | Finding from prior forensic record | Impact | Status |
|---|---|---|---|
| ANA-DEF-01 | Dedicated analytics service/controller/schema reportedly absent | Dashboard and faculty analytics lack authoritative server aggregation | Revalidate source |
| ANA-DEF-02 | Global leaderboard query references non-existent Prisma model | Optional Prisma lookup returns undefined and repository returns an empty list | LEGACY-SOURCE-VERIFIED |
| ANA-DEF-03 | Individual standing query references non-existent Prisma model | Optional Prisma lookup returns null; controller exposes a no-rating not-found response | LEGACY-SOURCE-VERIFIED |
| ANA-DEF-04 | `paths.room_progress` has no Prisma model and is accessed through raw SQL | Type safety, migration and integrity risk | LEGACY-SOURCE-VERIFIED |
| ANA-DEF-05 | Archived aggregator counts skipped rooms as completed | Can allow skip-only path completion and certificate risk; target academic/certificate policy must be explicit | LEGACY-SOURCE-VERIFIED |
| ANA-DEF-06 | Raw SQL errors reportedly swallowed in progress mutation | Lost progress/outbox events may go unnoticed | Revalidate source |
| ANA-DEF-07 | Archived frontend dashboard service returns hardcoded/mock values | KPI values are not authoritative | LEGACY-SOURCE-VERIFIED |
| ANA-DEF-08 | Archived assessment/event/platform analytics pages derive metrics client-side | Scale, privacy, performance, consistency risk | LEGACY-SOURCE-VERIFIED (scoped pages inspected) |
| ANA-DEF-09 | Zero-step path reportedly leaves aggregation without update | Stale/inconsistent completion | Revalidate source |

## 9. Data reference

### 9.1 PathProgress — archived legacy schema inspected
| Field | Meaning |
|---|---|
| id | Progress record ID |
| pathId | Learning path ID |
| userId | Learner ID |
| tenantId | Tenant/college scope |
| stepsCompleted | Aggregate steps counted complete |
| stepsTotal | Total path steps |
| percentComplete | Completion percentage |
| lastActivityAt | Last progress activity |
| completedAt | Completion timestamp, nullable |

Archived backend `prisma/paths/schema.prisma` directly defines Path, PathStep and PathProgress, mapped to `paths.path_progress`. These are historical backend entities and are not present in the supplied target schema document.

### 9.2 Room progress — archived raw SQL implementation inspected
| Field | Meaning |
|---|---|
| id | Record ID |
| room_id | Room |
| user_id | Learner |
| tenant_id | Tenant |
| status | Reported values: `in_progress`, `skipped`, `completed` |
| started_at | Start timestamp |
| skipped_at | Skip timestamp |
| completed_at | Completion timestamp |

Archived `MePathsController` writes and reads `paths.room_progress` using raw SQL; the archived Prisma Paths schema has no RoomProgress model. This is historical implementation evidence, not an approved target data model.

### 9.3 Competitive rating
Archived backend `identity.Person` defines `platformRating` with default 1200. The archived rating service uses K-factor 32, floor 100, pairwise ELO updates, `EventCompleted`, and Redis sorted sets. The supplied target schema document has no platformRating field or rating entity. These values and mechanics are legacy-only. **ANA-D13:** no ELO/platform rating in v1; legacy 1200/K=32/floor are not imported.

### 9.4 Current target source schema and page-map coverage

The following are the available target-source data references. They are inputs that may support future metrics; they do not define the metric formula, aggregation window, role permission, or API.

| Target page / data source | Current source evidence | Limitation / unresolved point |
|---|---|---|
| Student Dashboard | User, CourseEnrollment, LabSubmission, ContestParticipant, ContestScoreRank, Notification | Page/entity mapping only; KPI definitions, periods, freshness, and activity feed are not defined. |
| HOD Department Analytics | Department, Section, User, Course, GroupLab, GroupContest | Page is mapped, but the listed entities do not establish metric formulas, learner drill-down, or small-cohort visibility. |
| Manager Student Performance | User, Section, CourseEnrollment, LabSubmission, CodeSubmission, ContestScoreRank | Page is mapped; score aggregation, attempt inclusion, historical cohort membership, and learner-level permissions are not defined. |
| Student Leaderboard | ContestScoreRank, Contest, GroupContest, User, College | This is contest ranking data in the target mapping; it does not prove a platform-wide ELO rating feature. |
| Career Roadmaps / My Roadmap Progress | Page mapping lists Roadmap and User | The supplied schema document contains no Roadmap, PathProgress, PathStep, or RoomProgress entity definition. Treat as a source gap, not permission to copy the legacy schema. |
| Course and lab progress | CourseEnrollment has enrolledAt/completedAt; LabSubmission has score/feedback/submittedAt; CodeSubmission has verdict and execution timestamps/metrics | These fields do not alone define completion, pass rate, attempts, mastery, time-spent or learning-velocity metrics. |
| Assessment results | Assessment, AssessmentProblem, Problem and CodeSubmission are listed | The supplied target schema does not list an AssessmentAttempt/AssessmentResult entity; attempt and grade aggregation require reconciliation with Module 9. |
| Contest results | ContestParticipant has joinedAt; ContestScoreRank has totalScore, penaltyTime, rank and completedAt | Participant status/withdrawal/disqualification and ranking/tie semantics are not fully represented in the listed fields. |
| Certificates | Certificate lists studentId, courseId, contestId and issuedAt | It does not define Roadmap/PathProgress eligibility. Module 12 owns certificate policy. |
| Platform rating | No platformRating field or dedicated platform-rating entity appears in the supplied target schema | Do not import archived Person.platformRating or ELO parameters as target requirements. |

**Adopted target entities (ANA-D23):** Roadmap, RoadmapStep, StudentRoadmap and RoadmapStepProgress are new target models (not legacy Path/Room aliases), with HOD/SUPER_ADMIN scoped authoring. Field-level design is pending.

**Target-page distinction:** Page–DB Mapping v2 names Department Analytics for HOD, Student Performance for Manager, and Leaderboard for Student. It does not list a standalone Platform Analytics page or a separate Faculty Analytics role/page. The archived frontend's Platform Analytics and Faculty Progress screens are historical implementation evidence, not automatically target surfaces.

## 10. Progress rules and policy warnings

### 10.1 Archived path completion formula — not target policy
`percentComplete = completedSteps / totalSteps × 100` when totalSteps > 0; zero-step paths reportedly cause the aggregator to skip updating the record.

The archived `ProgressAggregatorConsumer` directly implements the following:
- Room status `completed` counts as complete.
- Room status `skipped` also counts as complete.
- Non-room steps are counted complete unconditionally by the aggregator.

**These legacy rules are not adopted.** **ANA-D04:** progress states NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED; only required COMPLETED steps count; SKIPPED never counts; prerequisites are enforced. **ANA-D06:** a Roadmap cannot publish with zero required steps; a draft zero-step Roadmap shows "Not configured", never 100%.

### 10.2 Certificate eligibility
Module 16 does not issue certificates. Module 12 owns issuance; Module 17 owns state-machine coordination. Path completion signals must not bypass certificate eligibility requirements. A skip-only route must not qualify for a completion credential. **ANA-D05:** Roadmap progress does not grant a Certificate; Module 12 eligible sources remain Course and Contest (CERT-D01).

### 10.3 Rating formula (legacy report)
Prior reconstruction describes initial rating 1200, floor 100, K=32, and pairwise ELO calculation for ranked participants. These values are **legacy reported values**, not approved target configuration. **ANA-D13:** no ELO/platform rating in v1; a later rating needs a separate Module 16 decision (CON-D27).

## 11. Cross-module consistency

| Module | Dependency |
|---|---|
| 1 Authentication & User Lifecycle | Self-identity, roles, account state, session authorization |
| 4 Course & Enrollment | Course enrollment, academic membership, course progress relationships |
| 5 Problem Management | Problem metadata and difficulty/tags |
| 6 Code Submission & Judge0 | Submission attempts and execution outcomes |
| 7 Test Case Evaluation | Accepted/rejected verdicts, score, evaluation lifecycle |
| 9 Assessments | Assessment attempts, score/grade, attempts, time window |
| 10 Groups | Group/cohort membership and scope |
| 11 Contests | Event participation, standings, rating inputs |
| 12 Certificates | Eligibility and issuance; analytics cannot directly issue credentials |
| 13 Notifications | Optional analytics threshold/event notifications, if approved |
| 15 Audit Logging | Analytics access/export audit |
| 17 Functional State Machines | Path, room, assessment, contest and certificate transitions |
| 18 Edge Cases & Failure Handling | Queue retries, duplicate events, consistency, partial failures |

### 11.1 Historical implementation crosswalk — legacy behavior is not target policy

**Archived backend:** dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4.  
**Archived frontend:** dezprox25/Dezolver-frontend at commit 6a4291fae561c02edba5448615317e366c241390.

| Area | Legacy source evidence | Current target-source boundary |
|---|---|---|
| Dedicated analytics subsystem | The archived backend tree contains 11 Prisma schema files and no dedicated analytics schema/module path. Existing path progress and event rating logic live in Paths/Events domains. | The supplied target schema likewise has no dedicated Analytics entity; this does not approve an analytics architecture or metric catalogue. ANA-D01/D15/D23. |
| Path progress | Archived prisma/paths/schema.prisma defines Path, PathStep and PathProgress with pathId/userId/tenantId, step counts, percentComplete, lastActivityAt and completedAt. | The supplied target schema document has no Roadmap, PathStep or PathProgress definition, although Page–DB Mapping v2 lists Roadmap pages. ANA-D01/D04/D23. |
| Room progress | Archived MePathsController writes paths.room_progress with raw SQL; no RoomProgress Prisma model is declared in archived paths schema. | No target RoomProgress model/fields are supplied. Do not treat this raw SQL table as the target schema. ANA-D04/D07/D23. |
| Room access | Archived controller checks room tenant and verifies the room is in a learner's enrolled path before start/skip/complete. | Target room/path access and enrollment semantics must be sourced/approved; legacy endpoint behavior is not the target contract. ANA-D02/D04/D23. |
| Path aggregation | Archived ProgressAggregatorConsumer handles RoomProgressUpdated, counts completed and skipped room rows as completed, and counts non-room/non-content steps as completed. | These counting rules are not target academic-completion policy. Target: only required COMPLETED steps count; SKIPPED never counts (ANA-D04/D05, FSM-D07, adopted). |
| Zero-step paths | Archived aggregator continues without upserting progress when a path has zero steps. | Target zero-step behavior remains ANA-D06; do not preserve a stale/implicit result by assumption. |
| Completion event / certificate link | Archived consumer can emit PathCompleted at 100% aggregate progress. Legacy forensic report states skipped rooms can enable skip-only certificate issuance. | Module 16 does not issue certificates. Target Certificate schema links to courseId/contestId; Roadmap eligibility is not defined. Resolve with CERT and FSM-D07. ANA-D05. |
| Dashboard metrics | Archived dashboardService returns role-aware hardcoded stats/activity after 300ms/200ms delays and does not call an analytics API. | Target Dashboard is mapped for all roles, but KPI definitions and data source/freshness are not defined. ANA-D08/D15/D21. |
| Assessment analytics | Archived AssessmentAnalyticsPage calculates metrics in browser memory and explicitly states the view covers the current user's submissions only; class-wide aggregate API is absent. | Target metric formulas, assessment attempt data, cohort views and role access are not defined by Page–DB Mapping/schema alone. Module 9 and ANA-D09/D11. |
| Event analytics | Archived EventAnalyticsPage computes registration counts client-side from the event registrations API; it notes attendance tracking is unavailable. | Target registration/status, participation, completion and attendance semantics must align with Module 11. ANA-D10/D20. |
| Platform analytics | Archived PlatformAnalyticsPage derives metrics from tenant/subscription APIs and states that a dedicated analytics API is unavailable. | A standalone Platform Analytics page is not listed in target Page–DB Mapping v2. Do not assume this legacy page or its metrics are target scope. ANA-D01/D02/D08. |
| Faculty/cohort analytics | Archived FacultyProgressPage states cohort-level progress service is not implemented. | Target page mapping provides HOD Department Analytics and Manager Student Performance; it does not establish a Faculty role. ANA-D02/D03/D11/D16. |
| Target Leaderboard vs platform ELO | Archived Person model has platformRating; PlatformRatingService consumes EventCompleted, applies legacy rating values and updates a Redis global leaderboard. | Target Student Leaderboard maps ContestScoreRank/Contest/GroupContest/User/College. No platformRating field or rating entity appears in the supplied target schema. These are separate concepts. ANA-D12/D13/D23 and CON-D27. |
| Legacy leaderboard query defects | Archived EventsRepository queries this.prisma.events.platformRating, a model not present in the events schema; optional chaining returns undefined, causing global list [] and individual standing null. | Do not import legacy endpoint paths or broken query shape. No platform rating in v1 (ANA-D13); target API in the OpenAPI contract (OWN-5.2). |
| Legacy rating values and lifecycle | Archived service uses initial rating 1200, K-factor 32, floor 100, pairwise result updates, EventCompleted processing and Redis leaderboard storage. | Values, algorithm, scope, tie behavior, correction and idempotency are legacy-only. CON-D27 and ANA-D13/D14 (adopted): no platform rating or rating consumer in v1. |
| Additional learning metrics | Prior report says daily streaks, activity heatmaps, time-spent and concept mastery primitives were absent. | They are not target requirements unless explicitly added and defined. ANA-D01/D08/D15/D20/D23. |

**Evidence boundary:** Archived backend files directly inspected include paths schema/controller/consumer, identity Person schema, rating service, leaderboard repository/controller. Archived frontend files directly inspected include dashboard service, FacultyProgressPage, AssessmentAnalyticsPage, EventAnalyticsPage and PlatformAnalyticsPage. The earlier report's broad codebase-wide negative scans and some secondary defect claims are retained as LEGACY-SPEC-REPORTED unless individually listed above.

**Target source gaps to resolve:** Roadmap is named by Page–DB Mapping but absent from the supplied schema document; path progress/room progress has no target model definition; rating has no target field/model; assessment attempt/result semantics are not represented by a dedicated entity in the supplied schema; contest participation statuses and leaderboard visibility require policy. ANA-D01–D23 were adopted on 2026-11-11 (see §12) and close these gaps at product level; field-level schema remains pending.


## 12. Decision log

| ID | Decision | Considerations | Status |
|---|---|---|---|
| ANA-D01 | Define analytics scope and authoritative metrics | Scopes personal/Section/Department/College; no public global analytics; every metric has source/formula | Adopted — 2026-11-11 |
| ANA-D02 | Define role-to-analytics permission matrix | Student own; Manager assigned Section; HOD assigned Department; Finance billing metrics only; SUPER_ADMIN platform aggregates with personal detail protected | Adopted — 2026-11-11 |
| ANA-D03 | Define faculty/instructor role mapping | No Faculty/Instructor role; use HOD/Manager | Adopted — 2026-11-11 |
| ANA-D04 | Define path completion semantics | NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED; only required COMPLETED counts; SKIPPED never counts; enforce prerequisites | Adopted — 2026-11-11 |
| ANA-D05 | Define certificate eligibility relation to path progress | Roadmap progress does not grant Certificate; M12 eligible sources remain Course/Contest | Adopted — 2026-11-11 |
| ANA-D06 | Define zero-step/empty-path behavior | Roadmap cannot publish with zero required steps; draft zero-step shows Not configured, never 100% | Adopted — 2026-11-11 |
| ANA-D07 | Define progress aggregation consistency | Step writes synchronous/authoritative in PostgreSQL; aggregates recompute idempotently via outbox; UI freshness target 5 minutes | Adopted — 2026-11-11 |
| ANA-D08 | Define dashboard KPI catalogue | KPIs: active Students/Sections, published Problems, accepted submissions, completed Labs, finalized Assessment results; scope/period/source/formula/updatedAt defined; no mocks. Formulas: OWN-11.5 catalogue (candidates, **not adopted until Product Owner approval**) | Adopted — 2026-11-11; definitions pending OWN-11.5 |
| ANA-D09 | Define assessment analytics metrics | Finalized AssessmentAttempt/SubmissionRun only; incomplete operational failures excluded from score/pass rate | Adopted — 2026-11-11 |
| ANA-D10 | Define event/contest analytics metrics | Registration/participation/final standings only after M11 release; no attendance without source | Adopted — 2026-11-11 |
| ANA-D11 | Define cohort analytics | Cohort = College + Department + Section (academicBatch removed by OWN-7.5); HOD Department, Manager Section; no Faculty cohort | Adopted — 2026-11-11; amended by OWN-7.5 (2026-11-16) |
| ANA-D12 | Define leaderboard ranking | ContestScoreRank per Contest, visibility per M11; no global Student leaderboard | Adopted — 2026-11-11 |
| ANA-D13 | Define rating algorithm policy | No ELO/platform rating in v1; legacy 1200/K=32/floor not imported | Adopted — 2026-11-11 |
| ANA-D14 | Define rating update idempotency/recalculation | Aggregate recompute by idempotent eventId + source version; no rating consumer in v1; corrected Contest results trigger recompute | Adopted — 2026-11-11 |
| ANA-D15 | Define analytics aggregation architecture | PostgreSQL aggregates/materialized summaries first; no OLAP; cache never source of truth; limits/pagination enforced | Adopted — 2026-11-11 |
| ANA-D16 | Define privacy/minimum cohort threshold | Suppress cohort comparisons below 10 Students; Student detail self-only; staff views scope-limited | Adopted — 2026-11-11 |
| ANA-D17 | Define export capabilities | No CSV/XLSX export in v1 until permission/audit/rate-limit/redaction design | Adopted — 2026-11-11 |
| ANA-D18 | Define analytics retention and deletion behavior | Follow source academic-record retention; derived aggregates rebuild/remove with source corrections; no independent raw PII copy. Retention defaults OWN-11.2; lawful erasure OWN-11.1 | Adopted — 2026-11-11; OWN-11.1/11.2 apply |
| ANA-D19 | Define progress and analytics observability | Monitor freshness/outbox lag/recompute failures/source completeness/query latency; alert when freshness exceeds 5 minutes | Adopted — 2026-11-11 |
| ANA-D20 | Define metric definitions and versioning | Versioned metric formulas; formula version preserved for historical outputs; no silent rewrite. Formula content: OWN-11.5 catalogue (not yet approved) | Adopted — 2026-11-11 |
| ANA-D21 | Define dashboard loading/failure/empty-state contract | States loading/empty/stale/unavailable/forbidden/error; server values only, no mock fallback | Adopted — 2026-11-11 |
| ANA-D22 | Define cross-module event contract | Shared versioned envelope/outbox with eventId dedupe/checkpoint; domain owner remains source of truth | Adopted — 2026-11-11 |
| ANA-D23 | Reconcile target analytics pages with source schema and rating/progress models | Add target Roadmap/RoadmapStep/StudentRoadmap/RoadmapStepProgress (new models, not legacy aliases); HOD/SUPER_ADMIN scoped authoring | Adopted — 2026-11-11 |

**OWN-11.5 candidate definitions — not adopted until Product Owner approval:** an agent drafts an analytics definitions catalogue (formula, source, date basis, filters, exclusions, aggregation, permissions per KPI) for review. Candidates: Active Student = logged in within the preceding 30 days; Accepted = all applicable test cases passed; default period = current academic term. Student dashboard proposal: problems solved, labs completed, upcoming assignments and assessments, recent contest participation and ranks. The catalogue has not been drafted yet.

## 13. Review status and readiness

- [x] Prior Module 16 forensic reconstruction reviewed.
- [x] Business Flow v2, Page–DB Mapping, RBAC, schema, and authoring standard reviewed.
- [x] Functional inventory and reported defects captured.
- [x] Function-level draft and QA companion prepared.
- [x] Archived backend/frontend source snapshots independently revalidated for the scoped progress, rating, dashboard and analytics UI findings.
- [x] Permission matrix adopted (ANA-D02). [ ] Metric definitions catalogue drafted and approved (OWN-11.5; not yet drafted).
- [x] Completion/certificate rules adopted (ANA-D04–D06, CERT-D01).
- [x] Rating policy adopted: no platform rating in v1 (ANA-D13, CON-D27).
- [x] Privacy, export, retention and aggregation architecture adopted (ANA-D15–D18; OWN-11.1/11.2). [ ] Legal review before real students (OWN-11.1).
- [ ] Product, academic, security/privacy, and architecture sign-off completed.

**Implementation readiness:** Not ready. ANA-D01–D23 are adopted, but the analytics definitions catalogue (OWN-11.5) is not yet drafted or approved, Roadmap field-level schema is pending and no implementation or QA execution exists.

## 14. Review workflow
1. Product/academic owners approve metrics and learning completion semantics.
2. Security/privacy approves student-level visibility, cohort thresholds, and export.
3. Architecture approves aggregation source, freshness, query strategy, and event consistency.
4. Module 11/12/17 owners resolve rating/certificate/state-machine dependencies.
5. QA updates decision-dependent expected outcomes.
6. Only approved decisions are converted into target requirements; legacy formulas, roles, routes, models and mock UI are not adopted by implication.


## 15. Cross-module reconciliation — analytics source of truth, privacy and ownership

**Purpose:** Reuse adopted owner contracts and distinguish source-backed analytics inputs from unapproved metrics, learning-completion logic and rating algorithms. ANA-D01–D23 were subsequently adopted (Baseline 2026-11-11; see §12); this section remains the ownership reconciliation and does not create analytics schema.

### 15.1 Canonical data ownership

| Domain | Owner | Analytics may consume | Analytics must not do |
|---|---|---|---|
| User, membership, role, organization scope | M1/M2 | Authenticated principal, active membership and trusted scope | Maintain duplicate identity, membership or authorization |
| Course/enrollment/completion | M4 | CourseEnrollment and owner-confirmed completion | Infer completion from activity counts or change enrollment state |
| Problem/version/audience | M5 | Approved problem/version references | Change publication, audience, TestCase visibility or version history |
| Submission/evaluation | M6/M7 | Finalized safe result and score projections | Re-evaluate submissions, treat infrastructure failures as wrong answers or expose source/hidden cases |
| Labs/Assessments | M8/M9 | Finalized individual attempts and scores after owner commit/release | Recalculate owner scores differently or expose unreleased results |
| Contests | M11 | Approved ContestParticipant and ContestScoreRank | Treat GroupContest as registration/team entry or infer a global rating |
| Certificates | M12 | Issued certificate facts under M12 access rules | Issue credentials or infer eligibility from analytics |
| Notifications/Audit | M13/M15 | Approved minimal projections where permitted | Treat notification delivery as proof of a business event or analytics as an audit log |
| Lifecycle/recovery | M17/M18 | Persisted owner state and approved projections | Become a second state machine or let replay overwrite owner state |

### 15.2 Page and role boundaries

- Target Page–DB Mapping identifies Student Dashboard, HOD Department Analytics, Manager Student Performance, Student Leaderboard and Career Roadmaps/My Roadmap Progress. These are page/entity mappings, not permission grants or KPI definitions.
- Target RBAC contains SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER and STUDENT. No separate Faculty/Instructor role is present. Do not add one under ANA-D03 without platform-wide approval.
- HOD Department Analytics is bounded by College+Department; Manager Student Performance by explicitly assigned Section/Group membership; Student access is self/permitted academic data. Finance's College scope does not create an Analytics page or academic-data permission by implication.
- Every query and drill-down must resolve active membership server-side. Client-supplied College/Department/Section/Group IDs cannot widen data scope.
- Group membership alone does not authorize access to all members' private Student details; cohort definition and drill-down rules require approval.

### 15.3 Target source inventory vs KPI catalogue

| Source | Existing evidence | Still requires definition |
|---|---|---|
| Dashboard | User, CourseEnrollment, LabSubmission, ContestParticipant, ContestScoreRank, Notification mapped | KPI names/formulas, periods, role scope, freshness and empty/error behavior |
| Course | CourseEnrollment timestamps; M4 completion is HOD-verified | Active/completed/withdrawn counts and historical membership rules |
| Submission/evaluation | M6 runs and M7 finalized results | Attempt denominator, latest vs best, pass rate, rejudge and failure exclusions |
| Labs/Assessments | M8 attempts/scores; M9 AssessmentRevision/Attempt and M7 results | Completion/attempt denominator, pass threshold, score aggregation, incomplete/recovery treatment and release |
| Contests | M11 Participant and ScoreRank | Registration vs participation, eligibility, disqualification, tie and finalization |
| Cohorts | M2 organization + membership; M10 GroupMember | Cohort definition/snapshot, transfer handling, minimum threshold and drill-down |
| Roadmaps | Page mapping names Roadmap/User; supplied schema lacks Roadmap, Path, PathStep, PathProgress and RoomProgress | Whether roadmap is in target v1; model, required/optional steps, progress and aggregation |
| Rating | Target Leaderboard maps to ContestScoreRank; no target platformRating field/entity | Whether a separate cross-Contest rating is wanted and its formula/version/correction policy |

Do not convert a page label or database field into a KPI without a formula and authoritative source. Legacy hardcoded dashboard values, browser reducers, skipped-as-complete logic, ELO constants and Redis leaderboard are historical evidence, not target requirements.

### 15.4 Completion, certificates and progress

- M4 COURSE-D38 makes Course completion HOD-verified. Analytics may display that status; it must not calculate or award Course completion.
- M8 owns Lab completion/score; M9 owns Assessment attempts/results. Neither automatically completes a Course.
- M12 owns certificate eligibility/issuance. CERT-D01/D20 (adopted) limit eligible sources to Course and Contest; analytics progress cannot create certificate entitlement (ANA-D05).
- Legacy progress counted skipped and non-room items as complete. This is not adopted target policy; a skipped activity cannot imply learning completion or certificate eligibility.
- The supplied target schema has no Roadmap/PathProgress/RoomProgress records. Do not treat the legacy model as the target design.

### 15.5 Leaderboard vs platform rating

- The target Student Leaderboard maps to ContestScoreRank and is a Contest standings surface.
- M11 owns Contest ranking, provisional/final release and tie rules (CON-D18/D19 and OWN-2.10, adopted). ANA-D12 aligns with M11 and does not redefine rank semantics.
- Platform-wide rating is a separate product concept. No target field/entity or rating algorithm is approved. Legacy initial rating 1200, K-factor 32, floor 100 and Redis global leaderboard are not adopted.
- If a separate rating is later approved, M16 owns its metric policy, M11 supplies eligible finalized outcomes and M18 governs idempotent recalculation.

### 15.6 Privacy and operational controls

- Student-level analytics needs explicit role/action/ownership permission; a page mapping does not grant unrestricted learner drill-down.
- ANA-D16: cohort comparisons are suppressed below 10 Students; Student detail is self-only.
- ANA-D17: no CSV/XLSX export in v1.
- Retention/deletion follows ANA-D18 and owner-module policy, with OWN-11.2 retention defaults and OWN-11.1 lawful erasure/anonymisation; analytics has no independent retention authority.
- Metric versioning must preserve historical comparability (ANA-D20). Freshness, lag, completeness and failure must be observable (ANA-D19/D21).
- The transactional outbox is adopted (Baseline platform rules). ANA-D07/D15/D22: synchronous step writes, idempotent outbox recompute, PostgreSQL aggregates/materialized summaries (no OLAP), 5-minute freshness target, shared versioned envelope.

### 15.7 Decision boundary

ANA-D01–D23 are adopted (§12). Remaining open items: the analytics definitions catalogue (OWN-11.5; candidate definitions are **not adopted until Product Owner approval**), Roadmap field-level schema, and legal review before real students (OWN-11.1).

**Readiness:** Owner sources and data authority are reconciled. Module 16 remains **not implementation-ready** until the OWN-11.5 catalogue is approved and schema, implementation and QA evidence exist.
