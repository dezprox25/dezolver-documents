# Module 16 — Student Analytics QA Test Cases

**Document ID:** STUDENT-ANALYTICS-QA-001 | **Version:** 0.3 | **Status:** QA draft; ANA-D01–D23 expected results applied where they decide the outcome; KPI-formula tests blocked on OWN-11.5  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> Tests depending on open decisions are policy-dependent until decisions are approved. Security/scope isolation tests remain mandatory. The prior forensic reconstruction is legacy evidence, not target behavior.

## Test fixtures
- Student A/B with separate progress and tenant records.
- SUPER_ADMIN, HOD-A/HOD-B (different departments), MANAGER-A/MANAGER-B (different sections/groups), FINANCE_TEAM, and any faculty role only if approved.
- Paths with room, optional, non-room, skipped, completed, zero-step, reordered, deleted, and missing-content steps.
- Room progress states and duplicate/out-of-order outbox events.
- Assessment attempts, score thresholds, event registrations/withdrawals/disqualifications/cancellations/ties, contest results, and rating histories.
- Dashboard fixtures with zero, partial, stale, delayed, and failed metrics.
- Analytics data across tenant/department/section and cohort sizes.
- Rating leaderboard pagination, tie, no-rating, and correction fixtures.
- Export fixtures with sensitive fields, large volumes, and retention/legal-hold states.

## Cases

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ANA-QA-001 | ANA-F001 | Student opens personal progress list | Authenticated student with paths → Open My Progress | Only own authorized paths shown | F001 |
| ANA-QA-002 | ANA-F001 | Attempt to query another user’s progress | Student A authenticated → Change user ID in request | Server ignores client identity or denies; Student B data never returned | F001 |
| ANA-QA-003 | ANA-F001 | Student has no paths | Authenticated student with no progress → Open My Progress | Approved empty state; not a server error | F001 |
| ANA-QA-004 | ANA-F001 | Progress API unavailable | API failure fixture → Open My Progress | Error state; mock values not presented as live | F001 |
| ANA-QA-005 | ANA-F001 | Path inclusion rules | Completed/active/archived paths seeded → Load list | Returned path set/order matches approved inclusion policy | F001 |
| ANA-QA-006 | ANA-F001 | Tenant context mismatch | User scoped to tenant A → Request tenant B data | No cross-tenant progress returned | F001 |
| ANA-QA-007 | ANA-F002 | View own path detail | Student with path progress → Open path detail | Correct progress values returned | F002 |
| ANA-QA-008 | ANA-F002 | Guess another learner’s path ID | Student A; path progress belongs to B → Request detail | Denied/safe not-found; no disclosure | F002 |
| ANA-QA-009 | ANA-F002 | Path does not exist | Authenticated student → Request nonexistent path | Defined not-found response | F002 |
| ANA-QA-010 | ANA-F002 | Progress record absent | Accessible path without progress row → Open detail | Approved missing/initialization behavior | F002 |
| ANA-QA-011 | ANA-F002 | Percentage calculation boundary | Progress 0, partial, complete → Load detail | Percent matches approved formula/rounding | F002 |
| ANA-QA-012 | ANA-F002 | Aggregation stale | Progress event pending → Open path detail | Freshness/consistency contract respected | F002 |
| ANA-QA-013 | ANA-F003 | Resolve next room | Path has ordered incomplete rooms → Continue | Correct next eligible room returned | F003 |
| ANA-QA-014 | ANA-F003 | Path fully completed | All required steps complete → Continue | Terminal/no-next-step state; not generic error | F003 |
| ANA-QA-015 | ANA-F003 | Skipped/optional earlier step | Path includes skip/optional → Continue | Resolver follows approved eligibility semantics | F003 |
| ANA-QA-016 | ANA-F003 | Path steps reordered | Progress exists; step ordering changed → Resolve next step | No index drift; canonical order applied | F003 |
| ANA-QA-017 | ANA-F003 | Inaccessible path | Student not enrolled/authorized → Resolve next step | Denied/not-found per policy | F003 |
| ANA-QA-018 | ANA-F003 | Step content missing | Next step references deleted content → Continue | Defined recovery/error; no invalid navigation | F003 |
| ANA-QA-019 | ANA-F004 | Start room | Student authorized for room → Start | State becomes in_progress per approved transition | F004 |
| ANA-QA-020 | ANA-F004 | Complete room | Student authorized; state eligible → Complete | State/timestamp stored; progress event emitted as required | F004 |
| ANA-QA-021 | ANA-F004 | Skip room | Student authorized → Skip | SKIPPED state recorded; SKIPPED never counts toward completion and never grants a Certificate | F004/ANA-D04/D05/FSM-D07 |
| ANA-QA-022 | ANA-F004 | Room belongs to another tenant | Student in tenant A; room tenant B → Attempt complete | Denied; no progress mutation | F004 |
| ANA-QA-023 | ANA-F004 | Room not in enrolled path | Room exists but no eligible path membership → Attempt skip/complete | Denied; no progress mutation | F004 |
| ANA-QA-024 | ANA-F004 | Client forges user ID | Authenticated student A → Submit payload userId=B | Actor remains A; request cannot mutate B’s progress | F004 |
| ANA-QA-025 | ANA-F004 | Repeat complete request | Same action submitted twice → Repeat completion | Idempotent or defined duplicate response; no corrupt state | F004 |
| ANA-QA-026 | ANA-F004 | Invalid room transition | State disallows requested action → Submit transition | Validation/state conflict response; unchanged data | F004 |
| ANA-QA-027 | ANA-F004 | Persistence failure | DB write fails → Complete room | No false success; failure policy applied | F004 |
| ANA-QA-028 | ANA-F004 | Progress event/outbox failure | Room state write succeeds; event insert fails → Complete room | Atomicity/recovery follows approved outbox policy; no silent loss | F004 |
| ANA-QA-029 | ANA-F005 | Aggregate ordinary progress | Room states include complete and in-progress → Trigger aggregator | Path aggregate matches approved counting rules | F005 |
| ANA-QA-030 | ANA-F005 | Duplicate event replay | Same RoomProgressUpdated delivered twice → Consume twice | Idempotent aggregate; no double counting | F005 |
| ANA-QA-031 | ANA-F005 | Out-of-order progress events | Old/new room states/events → Consume in reverse order | Final aggregate reconciles with canonical room states | F005 |
| ANA-QA-032 | ANA-F005 | Skipped room in aggregation | Room state skipped → Aggregate | SKIPPED steps never count; no certificate eligibility | F005/ANA-D04/D05 |
| ANA-QA-033 | ANA-F005 | Optional/non-room path step | Path contains optional/non-room steps → Aggregate | Denominator/count rules follow approved decision | F005 |
| ANA-QA-034 | ANA-F005 | Zero-step path | Path has zero eligible steps → Aggregate | Zero-required-step Roadmap cannot be published; a draft shows "Not configured", never 100% | F005/ANA-D06 |
| ANA-QA-035 | ANA-F005 | Path changes after learner progress | Step added/removed/reordered → Reaggregate | Approved recalculation and historical semantics applied | F005 |
| ANA-QA-036 | ANA-F005 | Room row missing | Step has no room-progress row → Aggregate | Missing room state handled as defined incomplete/unknown | F005 |
| ANA-QA-037 | ANA-F005 | Consumer database failure | DB temporarily unavailable → Consume event | Retry/backoff and error visibility follow Module 18 | F005 |
| ANA-QA-038 | ANA-F005 | Outbox retry exhaustion | Consumer repeatedly fails → Observe job | Dead-letter/alert/recovery follows approved policy | F005 |
| ANA-QA-039 | ANA-F005 | Path completion signal | Progress meets approved completion rule → Aggregate | Completion emitted once and certificate eligibility separately checked | F005 |
| ANA-QA-040 | ANA-F006 | Dashboard with populated metrics | Student has learning data → Open dashboard | Metrics reflect approved authoritative data | F006 |
| ANA-QA-041 | ANA-F006 | Dashboard with zero activity | Student has no activity → Open dashboard | Zero state distinguished from missing data | F006 |
| ANA-QA-042 | ANA-F006 | Dashboard service loading | API slow → Open dashboard | Loading state shown; no misleading values | F006 |
| ANA-QA-043 | ANA-F006 | Dashboard service failure | API unavailable → Open dashboard | Error/retry state; stale/mock data not represented as current | F006 |
| ANA-QA-044 | ANA-F006 | Dashboard data privacy | Two students with different activity → Student A loads dashboard | Only A’s data shown | F006 |
| ANA-QA-045 | ANA-F006 | Dashboard freshness | Metrics are delayed → Load dashboard | As-of/freshness behavior follows approved contract | F006 |
| ANA-QA-046 | ANA-F006 | Dashboard KPI formula | Seed values with known totals → Load KPI | Formula, period, timezone and rounding match approved metric definition | F006 |
| ANA-QA-047 | ANA-F007 | Assessment analytics for authorized viewer | Assessment results seeded → Open analytics | Metrics match canonical score/grade data | F007 |
| ANA-QA-048 | ANA-F007 | Student accesses own assessment analytics | Student with own attempts → Open view | Only own attempts/results exposed | F007 |
| ANA-QA-049 | ANA-F007 | Staff queries out-of-scope assessment | HOD/Manager scope mismatch → Request analytics | Denied or no unauthorized data | F007 |
| ANA-QA-050 | ANA-F007 | Multiple attempts per learner | Learners have retakes → Aggregate assessment | Attempt inclusion follows approved attempt policy | F007 |
| ANA-QA-051 | ANA-F007 | Pass-rate boundary | Scores at pass threshold → Aggregate | Pass/fail calculation matches approved threshold semantics | F007 |
| ANA-QA-052 | ANA-F007 | Small cohort data | Cohort below privacy threshold → Open analytics | Cohort comparison suppressed below 10 Students | F007/ANA-D16 |
| ANA-QA-053 | ANA-F007 | Assessment analytics source failure | Data service fails → Open analytics | Defined error; no client fabricated metric | F007 |
| ANA-QA-054 | ANA-F008 | Event analytics authorized | Event has registrations and results → Open analytics | Counts and summaries match canonical event records | F008 |
| ANA-QA-055 | ANA-F008 | Cross-tenant event analytics | Viewer outside event tenant → Request analytics | Access denied/no disclosure | F008 |
| ANA-QA-056 | ANA-F008 | Withdrawn participant | Event includes withdrawal → Aggregate | Withdrawn status handled according to Module 11/decision | F008 |
| ANA-QA-057 | ANA-F008 | Disqualified participant | Event includes disqualified participant → Aggregate ranks/counts | Disqualification treatment follows approved policy | F008 |
| ANA-QA-058 | ANA-F008 | Cancelled event | Event cancelled → Open analytics | Cancelled event state is reflected correctly | F008 |
| ANA-QA-059 | ANA-F008 | Tied contest ranks | Participants tied → Aggregate rank metrics | Tie behavior follows Module 11 and rating policy | F008 |
| ANA-QA-060 | ANA-F008 | Late submission | Submission after deadline → Aggregate event | Late result inclusion follows event rules | F008 |
| ANA-QA-061 | ANA-F009 | Global analytics admin access | SUPER_ADMIN authenticated → Open platform analytics | Authorized global aggregate returned | F009 |
| ANA-QA-062 | ANA-F009 | Non-admin attempts global analytics | Student/Manager authenticated → Request global analytics | Denied unless explicitly approved role | F009 |
| ANA-QA-063 | ANA-F009 | Date range boundary | Events on start/end dates → Query period | Timezone and inclusivity match approved contract | F009 |
| ANA-QA-064 | ANA-F009 | Growth bucket calculation | Known date-indexed records → Query growth chart | Bucket values match approved definition | F009 |
| ANA-QA-065 | ANA-F009 | Large platform data volume | Large fixture dataset → Load analytics | Server-side aggregation/limits meet agreed performance target | F009 |
| ANA-QA-066 | ANA-F009 | Global metric contains PII | Underlying records contain user details → Request aggregate | Only approved aggregate fields returned | F009 |
| ANA-QA-067 | ANA-F009 | Global analytics query fails | DB/API error → Load analytics | Distinct error state; no misleading partial values | F009 |
| ANA-QA-068 | ANA-F010 | HOD cohort analytics | HOD assigned department → Open cohort dashboard | Only department-authorized cohorts/data returned | F010 |
| ANA-QA-069 | ANA-F010 | Manager cohort analytics | Manager assigned section → Open cohort dashboard | Only permitted section/group data returned | F010 |
| ANA-QA-070 | ANA-F010 | HOD attempts another department | Department B cohort → Query | No cross-department data | F010 |
| ANA-QA-071 | ANA-F010 | Manager attempts another section | Section B cohort outside scope → Query | No cross-section data | F010 |
| ANA-QA-072 | ANA-F010 | Faculty role not mapped | User with undefined faculty role → Request analytics | Denied; no Faculty/Instructor role exists in v1 | F010/ANA-D03 |
| ANA-QA-073 | ANA-F010 | Student drill-down access | Staff opens learner detail → View student | Detail exposed only if explicit permission approved | F010 |
| ANA-QA-074 | ANA-F010 | Small cohort privacy | Cohort below threshold → Open cohort metrics | Suppressed below 10 Students | F010/ANA-D16 |
| ANA-QA-075 | ANA-F010 | Cohort membership changes | Learner moved between sections → Query historical/current cohort | Membership time semantics follow approved definition | F010 |
| ANA-QA-076 | ANA-F011 | Mapped contest leaderboard | Contest has ContestScoreRank records → Open Student Leaderboard | Authorized contest ranking records are shown under approved scope; do not substitute platform ELO | F011/ANA-D12/D23 |
| ANA-QA-077 | ANA-F011 | Contest leaderboard empty | Contest has no eligible ContestScoreRank rows → Open Student Leaderboard | Approved empty state, not API error | F011 |
| ANA-QA-078 | ANA-F011 | Leaderboard query failure | Service unavailable → Open leaderboard | Error state not shown as empty leaderboard | F011 |
| ANA-QA-079 | ANA-F011 | Tied ContestScoreRank values | Several participants have equal contest ranking values → Load leaderboard | Tie rank/order follows approved contest ranking rule | F011/ANA-D12 |
| ANA-QA-080 | ANA-F011 | Pagination stable | Many eligible records → Page through leaderboard | No duplicates/omissions under agreed cursor consistency | F011 |
| ANA-QA-081 | ANA-F011 | Leaderboard privacy | Participant profile contains private fields → Load leaderboard | Only approved display fields shown | F011 |
| ANA-QA-082 | ANA-F011 | Contest leaderboard scope | Scoped contest ranking exists → Query as an authorized/out-of-scope viewer | Only authorized contest ranking data is returned; global platform rating is not inferred | F011/ANA-D02/D12 |
| ANA-QA-083 | ANA-F012 | Optional individual standing | Only if the target individual-standing capability is approved; student has a standing record → Open My Standing | Return approved standing in self scope; otherwise capability remains unavailable | F012/ANA-D12/D13/D23 |
| ANA-QA-084 | ANA-F012 | No standing record | Only if individual standing is approved; student has no standing row → Open My Standing | Approved no-standing state is distinct from not-found/forbidden | F012/ANA-D12/D13 |
| ANA-QA-085 | ANA-F012 | Guess another user standing | Student A requests B → Query standing | Denied or self-only behavior enforced | F012 |
| ANA-QA-086 | ANA-F012 | Unknown person | Invalid person ID → Query standing | Not-found distinct from no-rating/forbidden | F012 |
| ANA-QA-087 | ANA-F012 | Standing differs from contest leaderboard | If individual standing is approved, compare its source with ContestScoreRank leaderboard | Any individual standing must use its own approved metric and must not be silently equated with platform rating | F012/ANA-D12/D13/D23 |
| ANA-QA-088 | ANA-F012 | Standing privacy | User profile includes private attributes → View standing | Only allowed fields returned | F012 |
| ANA-QA-089 | ANA-F013 | Event completion rating update | Eligible event finalized → Run rating consumer | No rating is calculated in v1; no rating consumer runs | F013/ANA-D13/D14 |
| ANA-QA-090 | ANA-F013 | Duplicate completion event | EventCompleted replayed → Process twice | Rating not double-applied | F013 |
| ANA-QA-091 | ANA-F013 | Tie rank event | Final ranks include tie → Update ratings | Tie scoring follows approved policy | F013 |
| ANA-QA-092 | ANA-F013 | Event not rating-eligible | Practice/non-platform event → Process completion | Rating unchanged or adjusted per eligibility policy | F013 |
| ANA-QA-093 | ANA-F013 | Event result correction | Final rank corrected → Reprocess/reconcile | Correction policy prevents inconsistent rating history | F013 |
| ANA-QA-094 | ANA-F013 | Cancelled event | Event cancelled after rating job → Process cancellation | Rating rollback/reversal follows policy | F013 |
| ANA-QA-095 | ANA-F013 | Redis/cache update failure | Rating DB write succeeds; cache fails → Update rating | Cache rebuild/invalidation behavior works; DB remains source of truth | F013 |
| ANA-QA-096 | ANA-F013 | Rating config/version change | Algorithm config updated → Process event | Algorithm version and historical behavior are traceable | F013 |
| ANA-QA-097 | ANA-F014 | Authorized export | Role has export permission → Request scoped export | Only permitted rows/fields exported | F014 |
| ANA-QA-098 | ANA-F014 | Export without permission | User lacks export permission → Request export | Denied for every role in v1 (no CSV/XLSX export); no artifact generated | F014/ANA-D17 |
| ANA-QA-099 | ANA-F014 | Export cross-tenant attempt | Scoped user supplies foreign tenant filter → Export | Server scope prevents foreign records | F014 |
| ANA-QA-100 | ANA-F014 | Sensitive metadata in export | Fixture includes PII/secrets → Export | Fields masked/excluded per approved privacy policy | F014 |
| ANA-QA-101 | ANA-F014 | Export exceeds row/file limit | Large data set → Request export | Limit/async job behavior applied | F014 |
| ANA-QA-102 | ANA-F014 | Export artifact expires | Expired export link/file → Attempt download | Expired artifact inaccessible | F014 |
| ANA-QA-103 | ANA-F014 | Retention expiry | Records exceed retention period → Run retention process | Archive/purge according to approved retention/legal hold policy | F014 |
| ANA-QA-104 | ANA-F014 | Export audit trail | Audit of export enabled → Generate/download export | Module 15 audit event recorded with safe metadata | F014 |

## Historical implementation regression guards

> These are documentation/contract regression checks against the archived implementation. They are not executed and do not approve legacy models, formulas, endpoints or UI behavior as target requirements.

| Test ID | Function | Scenario | Preconditions / steps | Expected result | Trace |
|---|---|---|---|---|---|
| ANA-QA-105 | Crosswalk | Compare Roadmap page mapping with target schema entity list | Read Page–DB Mapping v2 and supplied schema document | Record that Roadmap is mapped but no Roadmap entity is defined in the supplied schema; do not invent schema fields | ANA-D23 |
| ANA-QA-106 | F001/F002 | Attempt to use legacy PathProgress as a target entity | Compare archived Paths Prisma schema with target schema document | Treat PathProgress as legacy evidence only until target data model is approved | ANA-D01/D23 |
| ANA-QA-107 | F004/F005 | Attempt to use legacy paths.room_progress as target model | Inspect archived raw-SQL room mutations and target schema | Do not assume the raw-SQL table or its fields are part of target schema | ANA-D04/D07/D23 |
| ANA-QA-108 | F005 | Target progress calculation includes optional, skipped, content and non-room steps | Seed path steps with mixed kinds/required flags and room states | Apply only approved denominator and completion rules; no legacy counting shortcut is assumed | ANA-D04/D06 |
| ANA-QA-109 | F005 | All rooms in a path are skipped | Seed all room progress as skipped and request aggregation | Skipped state alone must not be silently treated as academic completion or certificate eligibility | ANA-D04/D05/FSM-D07 |
| ANA-QA-110 | F005 | Path contains zero steps | Seed a zero-step path and request progress aggregation | Apply approved zero-step behavior; do not retain stale progress by default | ANA-D06 |
| ANA-QA-111 | F003 | Steps are reordered after progress exists | Reorder path steps and resolve the next step | Use approved canonical step identity/order; do not infer next step from a legacy completed-count index | ANA-D04/D20 |
| ANA-QA-112 | F004 | Student submits legacy /me/rooms/:id/skip endpoint | Call endpoint path from archived controller against target contract | Do not treat archived endpoint or request shape as target API without approval | ANA-D02/D04/D23 |
| ANA-QA-113 | F004 | Room ID is outside the learner's enrolled path | Request a room mutation for an unrelated room | Enforce target ownership/enrollment scope once specified; legacy check is traceability, not assumed target implementation | ANA-D02/D04 |
| ANA-QA-114 | F005 | Duplicate RoomProgressUpdated event is delivered | Replay same legacy event payload against an approved target consumer contract | Apply approved idempotency/event-version strategy; do not assume legacy upsert alone settles all side effects | ANA-D07/D14/D22 |
| ANA-QA-115 | F005 | Legacy aggregator treats non-room/non-content steps as completed | Seed non-room step kind and recompute progress | Do not copy the legacy unconditional completed increment; apply approved step completion rules | ANA-D04 |
| ANA-QA-116 | F006 | Dashboard receives legacy mock KPI payload after artificial delay | Run archived dashboard service behavior in isolation | Historical synthetic values must not be presented as target/live metrics | ANA-D08/D21 |
| ANA-QA-117 | F007 | Assessment metrics are calculated from the current learner's submissions only | Use archived AssessmentAnalyticsPage behavior | Distinguish self-only attempts from cohort/class-wide analytics; do not treat client reductions as authoritative target formulas | ANA-D09/D11/D15 |
| ANA-QA-118 | F007 | Target assessment analytics request requires attempt/grade data | Inspect supplied target Assessment and AssessmentProblem entities | Do not infer an AssessmentAttempt/AssessmentResult source entity or grade formula not listed in supplied schema | ANA-D09/D23 |
| ANA-QA-119 | F008 | Event analytics uses registration records but target participant status fields are not mapped | Compare archived registration page with target ContestParticipant fields | Do not assume withdrawal/disqualification/attendance values exist in target participant schema | ANA-D10/D20/D23 |
| ANA-QA-120 | F009 | Legacy Platform Analytics page is shown as a target requirement | Compare archived platform analytics page with Page–DB Mapping v2 | Standalone Platform Analytics page is not target-mapped in the supplied page document; scope remains a decision | ANA-D01/D02/D08 |
| ANA-QA-121 | F010 | User with faculty role requests cohort analytics | Submit request as a role not in target Role/RBAC list | Deny until an explicit target role mapping and permission are approved | ANA-D02/D03 |
| ANA-QA-122 | F010 | Manager requests student data from another section | Manager scope is Section/Group constrained by RBAC | Backend applies target server-derived scope; frontend filtering alone is insufficient | ANA-D02/D11/D16 |
| ANA-QA-123 | F011 | Student Leaderboard loads ContestScoreRank rows | Open target mapped Student Leaderboard with contest ranking data | Treat ContestScoreRank as the target mapped ranking source; do not substitute platform ELO by assumption | ANA-D12/D23 |
| ANA-QA-124 | F011/F013 | Developer assumes Person.platformRating exists in target schema | Compare target User/schema fields with archived identity.Person | No target platformRating field/model is source-confirmed; keep the rating feature open | ANA-D13/D23/CON-D27 |
| ANA-QA-125 | F013 | EventCompleted triggers legacy ELO update with initial 1200, K=32 and floor 100 | Replay archived PlatformRatingService configuration as a proposal | Do not adopt legacy constants/formula as target rating configuration | ANA-D13/CON-D27 |
| ANA-QA-126 | F011/F012 | Global leaderboard or individual standing uses archived EventsRepository query | Query legacy events.platformRating path | Preserve known legacy empty-list/null defect as historical; define and test a new target repository contract separately | ANA-D12/D13 |
| ANA-QA-127 | F013 | Rating update is replayed or final contest result is corrected | Replay/correct EventCompleted and compare resulting rating | Target idempotency/recalculation policy must be explicit; legacy consumer mechanics are not target contract | ANA-D14/CON-D27 |
| ANA-QA-128 | F014 | Team requests streaks, heatmaps, time-spent or topic mastery | Search supplied schema/page mapping for those primitives | Treat as new capabilities requiring metric definitions and data-source approval; do not imply they exist | ANA-D01/D08/D15/D20/D23 |
| ANA-QA-129 | F014 | Team enables analytics export or retention based only on prior report absence | Inspect target sources and policy decisions | No export/retention capability or rule is approved by absence in legacy implementation | ANA-D17/D18/Module 15 |

## Coverage and gating
- **Total cases:** 129 (ANA-QA-001 through ANA-QA-129; sequential).
- Covers personal progress, path detail/next step, room mutations, aggregation, dashboards, assessment/event/platform/cohort analytics, leaderboard/standing, ELO rating, export/privacy/retention.
- ANA-D01–D23 are adopted (Baseline 2026-11-11); expected results above that cite them reflect the adopted rule. Cases about export (ANA-QA-097–104) and rating (ANA-QA-089–096) now test that the capability is **absent** in v1 (ANA-D13/D17). KPI formula cases (e.g. ANA-QA-046) remain blocked until the OWN-11.5 analytics definitions catalogue is approved; its candidate definitions are not adopted.
- Tests for cross-tenant, cross-department, cross-section, student self-only access, and secret/PII protection are mandatory regardless of unresolved metric definitions.
