# DEZOLVER — Module 11: Contest Management — Function-Level Specifications

**Document ID:** DEZ-CON-FS-002 | **Version:** 0.3 | **Status:** Detailed draft; CON-D01–D28 adopted (Baseline 2026-11-11) with OWN-1.8/2.10/7.5/10.1–10.4 (2026-11-16) applied, with Session 12 resolutions OWN-12.7 and OWN-12.11  
**Parent:** [Module 11 README](./README.md) | **Standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)

> Source facts, recommendations, and adopted decisions are distinct. Adopted Product Owner decisions are cited by ID (see [README Section 11](./README.md#11-decision-log)). Session 12 follow-ups are resolved by OWN-12.x (Baseline addendum Section 11).

## 1. Shared evidence and authorization

**Source-confirmed:** Contest schema and enum in docs/source-text/scheema.md; Contest page/entity mappings in both Page-to-DB mappings; high-level workflow in both Business Flow diagrams; role permission/scope in RBAC.md.  
**Derived:** List/detail/mutation must respect actor scope.  
**Recommendation:** Backend rechecks permissions/scope for every operation.  
**Adopted:** explicit College/Department/Section audience relations (CON-D01); Manager manages Contests of own Sections like the HOD (CON-D02 as amended by OWN-16.40); Finance has no Contest access (CON-D03); canonical status, `isActive` removed (CON-D04); UTC, start inclusive/end exclusive (CON-D05); rules/schedule visible before start, statements at start (CON-D06); registration from publish until contest end (OWN-10.4).

### Shared permission matrix
| Role | View/list | Create | Update | Delete | Scope |
|---|---|---|---|---|---|
| SUPER_ADMIN | Allow | Allow | Allow | Cancel/archive only; no hard delete (CON-D20) | Global |
| FINANCE_TEAM | **Deny** — no Contest API/page (CON-D03) | Deny | Deny | Deny | None for Contests |
| HOD | Allow | Allow | Allow | Cancel/archive only; no hard delete (CON-D20) | College+Department via audience relations (CON-D01) |
| MANAGER | Allow* (assigned Section audience) | Create in assigned Section(s) | Update in assigned Section(s) | No hard delete; publish/cancel/archive/reopen allowed for own Sections (OWN-16.40) | Assigned Section(s) |
| STUDENT | View/Participate | Deny | Deny | Deny | Own/permitted academic Contest |

RBAC matrices differ on Manager delete; no role hard-deletes (CON-D20); a Manager publishes, cancels, archives and reopens Contests of own Sections (OWN-16.40). No Contest is hard-deleted (CON-D20). Frontend visibility is not authorization. Client-supplied role, tenant, Student, or scope IDs are never authoritative.

### Conceptual entities
Contest: id, collegeId, createdById, title, description, startsAt, endsAt, status, isActive, createdAt, updatedAt. ContestStatus: UPCOMING, LIVE, ENDED. **Target:** status DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, `isActive` removed (CON-D04); nullable `resultsFinalisedAt` (OWN-10.1); explicit audience relations (CON-D01).  
ContestProblem: id, contestId, problemId, pointsWeight, orderIndex, createdAt.  
ContestParticipant: id, contestId, studentId, joinedAt, createdAt, updatedAt.  
ContestScoreRank: id, contestId, studentId, totalScore, penaltyTime, rank, completedAt, createdAt, updatedAt (`penaltyTime` unused in v1 — CON-D16). **Target addition:** per-problem contest result entity (OWN-2.10 S4; see README Section 8.5a).  
GroupContest: groupId, contestId, createdAt.  
Conceptual schema does not show a Contest-specific CodeSubmission relation or a team submission/score model. Adopted: CodeSubmission `context=CONTEST`, `contextId=Contest.id` (CON-D12); individual participation only (CON-D09).

---

## 1.1 Historical function crosswalk — Event subsystem is not Contest implementation

**Evidence status: LEGACY-SPEC-REPORTED.** The old-code Module 11 forensic specification claims that the following behavior was traced in legacy source. This pass reviewed the report artifact only; raw application source files were not independently fetched. These findings are not approved target behavior.

| Current target function(s) | Legacy routes / functions reported | Target treatment |
|---|---|---|
| CON-F001 / CON-F002 | `GET /events`; `GET /events/:id`; old guard permission `read:cohort`. | Historical list/detail analogue only. Do not copy route or permission strings; use target Contest RBAC and current scope. |
| CON-F003 | `POST /events`; legacy Event create initialized status `draft`. | Create workflow analogue only. Legacy kind, visibility, maxParticipants and paid fee fields are not target Contest fields. |
| CON-F004 | `PATCH /events/:id`; report says edits were draft-only. | Target schedule policy adopted: no schedule change after LIVE (CON-D05/D20). |
| CON-F005 | No EventProblem/ContestProblem table or Event config JSON field was reported, despite frontend EventConfig/CompetitionProblem types. | Target ContestProblem is current conceptual-schema evidence. Publish pins ProblemVersion (CON-D11). |
| CON-F006 | publish/cancel/extend routes; old EventStateWatcherService reported a 30-second watcher and multi-state lifecycle. | Target status DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED, `isActive` removed; scheduler authoritative (CON-D04/05/20; Module 17 mechanics). |
| CON-F007 | No GroupContest relation was reported in old Event schema. | No legacy equivalent. Target GroupContest exists in current schema; Module 10 owns relation writes. |
| CPART-F001–F004 | POST registration, DELETE self-unregister, organizer roster GET; legacy Registration had unique (eventId,userId), optional teamName, capacity and payment/cancel statuses. | Historical participation analogue. Target uses ContestParticipant: self-registration only, unique per Contest/Student, no capacity, unregister only before start, individual, free-only (CON-D07/D09/D10/D23/D26). |
| CSUB-F001–F003 | `/events/:id/submissions` was a stub; actual code used Assessment submission with `metadata.eventId`. | Do not use Assessment proxy for target Contests. Module 6 adopted `context=CONTEST`, `contextId=Contest.id`, CodeSubmission → SubmissionRun → JudgeRun. |
| CSCORE-F001–F003 | SubmissionGradedConsumer accepted `accepted`/`partial`, upserted EventResult.score and updated Redis. | Module 7's adopted evaluation result is authoritative. Target scoring per CON-D15/D17/D23 and OWN-2.10 S1/S4; finalisation per OWN-10.1. |
| CPEN-F001/F002 | No ICPC penalty calculation, wrong-attempt counter or cumulative solve-time tracker was reported. | Not applicable in v1: no penalty; `penaltyTime` unused (CON-D16). Do not assume a 20-minute penalty. |
| CRANK-F001–F003 | Redis `leaderboard:event` used ascending `zrank`; final grading sorted score descending and assigned sequential ranks; equal scores could receive arbitrary order. | Target ordering and visibility adopted (CON-D18/D19; OWN-2.10 S3; OWN-10.3). Do not copy `zrank` or arbitrary row-order tie results. |
| CTIE-F001/F002 | No deterministic tie-break algorithm reported; equal scores could receive arbitrary sequential positions from DB row order. | No arbitrary target tie assignment. Earlier submission time breaks score ties; exact ties share competition rank; no manual adjudication (CON-D19; OWN-2.10 S3). |

**Other legacy side effects, not target defaults:** Razorpay paid registration/refunds; 24h/1h reminders; top-three certificate eligibility; pairwise ELO parameters K=32/initial 1200/floor 100; WebSocket/Redis broadcasts. Adopted target position: CON-D22 events; free-only entry (CON-D26); no ELO (CON-D27); REST polling only, no WebSocket (CON-D28; OWN-1.8); no automatic certificate (CON-D25).
## CON-F001 — List and filter Contests
**Requirement status:** Source page mapping/RBAC; scope and Finance access adopted (CON-D01/D03); pagination per OWN-7.14. **Actors:** SUPER_ADMIN, HOD, MANAGER, STUDENT. FINANCE_TEAM has no Contest access (CON-D03).

### Purpose
Show only Contests the actor may discover; do not disclose foreign-scope Contest existence/count/details.

### Preconditions/entry
Authenticated actor; role/scope resolved. Entry: HOD/Manager/Student Contests page; SUPER_ADMIN route per the OpenAPI contract (OWN-5.2). No Finance page (CON-D03).

### UI
Page mapping identifies Contests, not layout. Proposed fields: title, schedule, status, actions. Pagination default 20, choices 20/50/100, maximum 100, newest first unless approved otherwise (OWN-7.14). No Finance view (CON-D03). No hidden Problem data, source code, private scores, or other Student details in list.

### Inputs
| Input | Type | Required | Constraint |
|---|---|---|---|
| Search | String | No | Proposed; only authorized rows |
| Status | ContestStatus | No | DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED (CON-D04); DRAFT visible to staff only |
| isActive | Boolean | No | Not applicable: field removed in target (CON-D04) |
| College/Department/Section/Group filter | ID | No | Must not widen scope |
| Page/sort | Integer/enum | No | Page size 20/50/100, max 100 (OWN-7.14) |

### Main flow
1. Actor opens Contests page.
2. UI requests list.
3. Backend derives identity, role, and scope.
4. Backend evaluates view permission.
5. Backend queries authorized Contest records.
6. Filters apply only within scoped results.
7. Return privacy-safe fields.
8. Render results/empty/failure state.

### Rules/validation
- HOD Department and Manager Section scope come from the explicit Contest audience relations (CON-D01); creator identity is never scope.
- Finance has no Contest API/page; requests are denied (CON-D03).
- Invalid status/sort/page filters rejected with HTTP 400 (ERR-D02); page size above 100 rejected (OWN-7.14).
- Never trust client role or tenant ID.

### Backend/data
Read Contest and any approved scope relation. No mutations; creatorId alone must not substitute for explicit scope.

### Success/failure/edge
Authorized list. Empty state without foreign counts. Foreign scope denied/filtered. Expired session follows Module 1. Detail/action reauthorizes after list. Status is the single lifecycle field (CON-D04).

### Audit/privacy
Read logging Module 15. Do not expose private participants/results/code.

### Acceptance
1. Only permitted Contest records returned.
2. Client scope cannot widen results.
3. Student list limited to permitted Contests.
4. Finance request denied (CON-D03).
5. Only canonical status is used; no `isActive` filter (CON-D04).

QA: CON-QA-001–006.

---

## CON-F002 — View Contest details
**Requirement status:** Source page/entity mapping; visibility adopted (CON-D06); fields/UI derived. **Actors:** SUPER_ADMIN, HOD, MANAGER (assigned Section audience) and eligible Students.

### Purpose
Display Contest metadata and associated ordered Problems without bypassing Problem, participant, or submission permissions.

### Preconditions/entry
Authenticated actor; Contest exists and is in scope. Entry from Contest list, Group, or academic page.

### UI
Recommendation: title, description, dates, status, ordered Problem list, and permitted participant/leaderboard links. Eligible Students see rules/schedule before start; Problem statements appear only at start (CON-D06). Exact routes per the OpenAPI contract (OWN-5.2).

### Inputs
contestId required; optional activity tab/filter per the OpenAPI contract (OWN-5.2).

### Main flow
1. Actor selects Contest.
2. Backend authenticates and authorizes.
3. Load Contest.
4. Load ContestProblem associations/order.
5. Independently authorize Problem, participation, ranking.
6. Display permitted details/actions.

### Rules/validation
- GroupContest does not imply team participation.
- Contest detail does not grant registration, submission, hidden testcase, or private score access.
- Unknown/out-of-scope ID safe not-found/deny.
- Problem visibility follows Module 5.

### Backend/data
Read Contest, ContestProblem, authorized Problem metadata, and permitted Group/participant data. No write.

### Alternate/edge
No Problems; hidden/archived Problem; Group association outside actor scope; CANCELLED/ARCHIVED Contest (read-only history, CON-D20). Follow owning modules/decisions.

### Acceptance
- Foreign Contest not disclosed.
- Problem authorization is separate.
- No hidden testcase/private data leakage.
- Group link does not imply team mode.

QA: CON-QA-007–010.

---

## CON-F003 — Create Contest

> **Decided 28 Nov 2026 (OWN-16.37(a)):** a Contest title is required, 1–255 characters.
**Requirement status:** Create adopted for SUPER_ADMIN/HOD and for Manager in an assigned Section (CON-D02). Schedule rules adopted (CON-D04/D05); other field rules are recommendations.

### Purpose
Create a Contest record in authorized College scope.

### Permissions/preconditions
SUPER_ADMIN global; HOD College+Department audience (CON-D01); Manager assigned Section(s) only, may publish (OWN-16.40); Finance/Student deny (CON-D03). Authenticated actor, authorized College, and required eligibility checks. Entry: Contests → Create.

### Inputs
| Field | Type | Required | Source/constraint |
|---|---|---|---|
| title | varchar(255) | Requiredness TBD; recommend required | Schema length 255 |
| description | text | Optional TBD | Length/markup TBD |
| collegeId | ID | System/authorized | Derived from actor scope |
| createdById | ID | System | Authenticated actor; never client override |
| audience | College / Department / Section IDs | Required | Within actor scope; Manager only own Section (CON-D01/D02) |
| startsAt | timestamp | Required to publish | Entered in College timezone, stored UTC, inclusive (CON-D05) |
| endsAt | timestamp | Required to publish | Stored UTC, exclusive; must be after startsAt (CON-D05) |
| status | ContestStatus | System | Created as DRAFT (CON-D04) |
| isActive | Boolean | Not applicable | Removed in target (CON-D04) |

### Main flow
1. Actor opens Create.
2. UI displays approved fields and College selection if applicable.
3. Actor enters metadata.
4. Backend rechecks permission/scope.
5. Validate fields, College, schedule and approved lifecycle rules.
6. Create Contest with server-controlled creator/timestamps.
7. Return ID/details and show success.

### Rules
- Audience is stored through explicit audience relations (CON-D01), not Department/Section columns on Contest.
- No ContestProblem, participant, Group, or score created implicitly.
- New Contest status is DRAFT (CON-D04). Title uniqueness is not decided; do not enforce one without approval. Entry is free-only (CON-D26).

### Validation
Unauthorized → deny/no record. Missing/blank title → reject (recommendation). >255 → reject. Foreign College → deny. End not after start → reject (CON-D05). Client creator/scope override → reject/ignore. Retry duplication → Module 18.

### Backend/data
Create Contest only; atomic write; no participant/score rows.

### Failure/edge
Validation/auth failure leaves no record; duplicate names not restricted unless approved; concurrent create/retry follows ERR-D05/D07 idempotency; schedule per CON-D05.

### Audit/privacy
CONTEST_CREATED recommended; Module 15 defines event fields.

### Acceptance
Authorized creation; College scope enforced; schema limits enforced; no implicit association/participant; unapproved defaults not treated as final.

QA: CON-QA-011–016.

---

## CON-F004 — Update Contest metadata and schedule
**Requirement status:** Update adopted for SUPER_ADMIN/HOD and Manager (assigned Section, CON-D02); no schedule change after LIVE (CON-D20).

### Purpose
Edit approved Contest metadata without silently changing creator, College scope, participant, submission, score, or rank history.

### Preconditions/entry
Contest exists and is in scope; actor update permission. Contest detail → Edit.

### Inputs/field policy
| Field | Draft handling | Decision |
|---|---|---|
| title/description | Editable | Length/content policy is a recommendation, not adopted |
| startsAt/endsAt | Dedicated schedule edit; not after LIVE | CON-D05/D20 |
| collegeId | Not editable | No cross-College Contest (CON-D01) |
| createdById | Immutable | System |
| status | Dedicated lifecycle operation (F006) | CON-D04 |
| ContestProblem | Separate F005 | Do not mutate implicitly |

### Main flow
1. Open Edit; backend authorizes and returns editable fields.
2. Actor submits changed fields.
3. Backend rechecks scope, state, schedule, and validation.
4. Update approved fields and updatedAt.
5. Return updated Contest.

### Rules
- General edit cannot change College, creator, or lifecycle state.
- Schedule edit allowed before LIVE only; never after LIVE (CON-D20).
- Concurrent updates use Module 18.

### Validation
Foreign Contest denied; title length/requiredness; end after start (CON-D05); stale edit returns HTTP 409 (FSM-D16); unsupported field change. Failed update must not partially mutate.

### Backend/data
Update approved Contest fields only; no participant/submission/score/rank mutation by default.

### Failure/edge
Unauthorized; stale record; live Contest schedule change rejected (CON-D20); ended Contest; invalid date; partial backend failure. History must be preserved.

### Acceptance
Authorized metadata edit works; scope enforced; creator/College/status protected; no schedule change after LIVE; history intact.

QA: CON-QA-017–021.

---

## CON-F005 — Add/remove/reorder Contest Problems and weights
**Requirement status:** ContestProblem schema source-confirmed; weight meaning adopted (CON-D15); pinning adopted (CON-D11); contest-only visibility adopted (OWN-10.2; OWN-12.7).

### Purpose
Maintain Problem association list/order for a Contest.

### Preconditions/permissions
Actor can manage Contest and selected Problem. Manager only for Contests of assigned Section(s) (OWN-16.40); Problems are editable only while DRAFT. Entry Contest → Problems.

### Inputs
contestId, problemId, pointsWeight (decimal 6,2; the problem's maximum points, CON-D15), orderIndex (integer, unique within Contest, CON-D23), action (add/remove/reorder/edit weight). Positive pointsWeight is a recommendation; no range is adopted.

### Main flow
1. Open configuration; backend lists permitted Problems.
2. Actor selects Problem and weight/order/action.
3. Backend reauthorizes both records.
4. Check duplicate, compatibility, Contest state.
5. Create/update/delete ContestProblem.
6. Refresh list.

### Rules
- ContestProblem has id, contestId, problemId, pointsWeight, orderIndex, createdAt.
- Problem itself is not copied/modified.
- Problem score = pointsWeight × evaluationPercent / 100, 2 decimals, round half up (CON-D15; OWN-13.13, 2026-11-23).
- Publish pins the ordered ProblemVersion per ContestProblem; a live Contest never silently adopts later Problem edits (CON-D11; OWN-8.9).
- Contest/Problem association and order are unique (CON-D23).
- Problem list, order and weights are frozen at publish; changes are allowed only in DRAFT (derived from CON-D11; no live change).
- Before the contest is complete, a contest problem's pinned ProblemVersion is reachable only through the authorised contest, never through Practice, Course or Lab, enforced by backend APIs. After completion the HOD may publish the problem for Practice using the same immutable version; historical contest submissions keep their original ProblemVersion (OWN-10.2; OWN-12.7).

### Validation
Foreign Contest/Problem denied; duplicate association rejected (CON-D23); weight precision 2 decimals (schema); duplicate order rejected (CON-D23); changes after publish rejected (CON-D11/D20); Problem lifecycle follows Module 5.

### Backend/data
Association row only; no Problem/submission deletion. Transaction if multirow ordering.

### Alternate/edge
Concurrent reorder, duplicate request, Problem archive, live Contest update (rejected); follow decision log.

### Audit
CONTEST_PROBLEM_ADDED/REMOVED/UPDATED recommended; Module 15.

### Acceptance
Only authorized Problem linked; no Problem mutation; weight/order persisted and unique; version pinned at publish; history preserved; lifecycle enforced.

QA: CON-QA-022–027.

---

## CON-F006 — Contest lifecycle/status and active flag
**Requirement status:** Adopted lifecycle (CON-D04/D05/D20; FSM-D04; OWN-10.1). Source `isActive` removed.

### Purpose
Control Contest availability while retaining history.

### Actors/preconditions
SUPER_ADMIN/HOD, Manager for own-Section Contests (OWN-16.40), or trusted scheduler. Contest exists/in scope. Entry lifecycle control or scheduled trigger.

### Inputs
contestId; requested operation (publish, cancel, archive); reason required for cancel (CON-D20). Client cannot assign arbitrary lifecycle state.

### Main flow
1. Staff/system requests transition.
2. Backend identifies actor/trusted scheduler.
3. Validate permission, current state, schedule, and participant/submission impact.
4. Apply approved transition.
5. Persist status and state history according to Module 17 (FSM-D20).
6. Emit approved audit/notification.
7. Return state.

### Rules
- ContestStatus (target): DRAFT, UPCOMING, LIVE, ENDED, CANCELLED, ARCHIVED; `isActive` removed (CON-D04).
- Publish DRAFT → UPCOMING by HOD/SUPER_ADMIN; registration opens at publish (OWN-10.4).
- Scheduler is authoritative: UPCOMING → LIVE at startsAt (inclusive), LIVE → ENDED at endsAt (exclusive); late jobs reconcile from timestamps (CON-D05, FSM-D04).
- Cancel before or during LIVE by HOD/SUPER_ADMIN with reason; no hard delete, reopen or schedule change after LIVE (CON-D20).
- ENDED does not imply results are final; finalisation sets `resultsFinalisedAt` (OWN-10.1, see CRANK-F003).

### Validation
Unauthorized transition denied; invalid enum rejected; invalid current-state transition blocked; scheduler/manual race Module 18; repeated transition is idempotent with no duplicate side effects (FSM-D16); no grace period: submissions at/after endsAt rejected (CON-D13).

### Backend/data
Approved state transition only; no participant/score deletion.

### Failure/edge
Invalid transition unchanged; scheduler delay reconciled from timestamps (CON-D05); repeated event idempotent; submissions accepted before endsAt are evaluated and count (CON-D17).

### Audit
CONTEST_STATUS_CHANGED recommended; Module 15.

### Acceptance
Only authorized transitions; invalid transition no mutation; state semantics consistent; history retained; start inclusive/end exclusive.

QA: CON-QA-028–033.

---

## CON-F007 — Associate Group with Contest
**Requirement status:** GroupContest schema source-confirmed; targeting-only meaning adopted (CON-D09, GRP-D09).

### Purpose
Link Group and Contest for documented Group-mediated workflow.

### Preconditions/permissions
Actor can manage both Group and Contest; both records in scope. Entry from Group or Contest detail.

### Inputs
groupId, contestId, associate/unassociate action.

### Main flow
1. Open assignment UI; server returns permitted Groups/Contests.
2. Actor selects pair.
3. Backend validates role, scope, eligibility, state.
4. Create GroupContest relation.
5. Show association.

### Rules
- GroupContest fields groupId, contestId, createdAt.
- Business Flow says Group mediates Contest; it does not define team participation, shared submission, Group score, or rank.
- GroupContest is targeting only, not team submission/scoring (CON-D09); it never creates ContestParticipant rows (CON-D07).
- Eligible membership is snapshotted at registration; later Group changes do not rewrite participant snapshot or results (CON-D21).
- Link is unique; no unlink after the Contest starts except an audited SUPER_ADMIN correction preserving history (GRP-D09, CON-D23).

### Validation
Group/Contest permission failure or foreign scope → deny; duplicate association rejected (CON-D23); archived Group blocks new links (GRP-D02); Group changes during live Contest do not alter snapshots (CON-D21).

### Backend/data
Create/delete GroupContest only. No automatic participants/score.

### Failure/edge
Duplicate, cross-scope, archived Group, Contest live/ended, membership changes, unlink after start (SUPER_ADMIN correction only): handled per GRP-D02/D09 and CON-D21/D23.

### Audit
GROUP_CONTEST_LINKED/UNLINKED recommended; Module 15.

### Acceptance
Both entities authorized; relation persists; no team mode inferred; unlink retains Contest history.

QA: CON-QA-034–038.

### Cross-module contract reconciliation

- **Module 5 — Problems:** ContestProblem selects a Problem. Source ContestProblem has no ProblemVersion reference, while Module 5 provides immutable ProblemVersion snapshots. Publish pins the ProblemVersion (CON-D11); contest-only visibility is enforced server-side with contest-only visibility of the pinned ProblemVersion (OWN-12.7).
- **Module 6 — Code Submission & Judge0:** each formal CodeSubmission has one activity context. Contest uses `context=CONTEST`, `contextId=Contest.id`; persistence is CodeSubmission → SubmissionRun → JudgeRun. Module 11 validates ContestParticipant, ContestProblem and schedule eligibility; Module 6 owns intake/Judge0. The old Assessment-proxy route is not the target contract.
- **Module 7 — Test Case Evaluation:** consume the completed canonical evaluation result and finalized score/verdict. Infrastructure/incomplete runs are not wrong answers or zero scores. Contest scoring adopted: CON-D15, best attempt (OWN-2.10 S1), finalisation (CON-D17; OWN-10.1).
- **Module 10 — Groups:** Group membership/GroupContest is not equivalent to ContestParticipant or team submission. A GroupContest link never creates participants or shared submissions (CON-D09).
- **Module 9 — Assessments:** Contest submissions use CONTEST context and Contest-owned timing/participation policies. Do not inherit AssessmentAttempt/duration/result-release rules or retain the legacy Assessment proxy.
- **Modules 12/13/15/16/17/18:** certificate criteria, notification triggers, audit fields/retention, platform rating, state transitions and recovery policies remain with those modules. Legacy ELO, reminder, WebSocket and cron settings are not adopted (CON-D27/D28; OWN-1.8).

## Cross-reference
Submodule specs:
- [11.1 Participation](./11.1%20Contest%20Participation/README.md)
- [11.2 Submission](./11.2%20Contest%20Submission/README.md)
- [11.3 Scoring](./11.3%20Contest%20Scoring/README.md)
- [11.4 Penalty](./11.4%20Contest%20Penalty/README.md) (not applicable in v1, CON-D16)
- [11.5 Ranking](./11.5%20Contest%20Ranking/README.md)
- [11.6 Tie Breaking](./11.6%20Contest%20Tie%20Breaking/README.md)
