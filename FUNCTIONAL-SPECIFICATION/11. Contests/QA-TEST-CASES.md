# DEZOLVER — Module 11 Contests QA Test Cases

**Version:** 0.3 | **Status:** Detailed QA draft; expected results updated to the adopted decisions (Baseline 2026-11-11; OWN addendum 2026-11-16). Penalty cases CON-QA-093–102 are not applicable in v1 (CON-D16)  
**Standard:** Functional Specification Standard v1.0  
**Related:** [Module 11 README](./README.md) · [Function Specs](./FUNCTION-SPECIFICATIONS.md)

> Expected results follow the adopted decisions in the [Module 11 decision log](./README.md#11-decision-log). Obsolete cases are kept and marked "Not applicable in v1" rather than deleted. Session 12 follow-ups are resolved by OWN-12.x (Baseline addendum Section 11).

## Test fixtures
- SUPER_ADMIN global.
- Finance-A assigned College A.
- HOD-A College A / Department A; HOD-B Department B.
- Manager-A Section A; Manager-B other section; Contest access only through explicit audience relations (CON-D01).
- Student-A eligible College/Department A; Student-B another Student; Student-C outside College/Department.
- Contest-A College A; Contest-B foreign College/Department; Contest-DRAFT; Contest-UPCOMING; Contest-LIVE; Contest-ENDED (provisional and finalised); Contest-CANCELLED.
- Problem-A authorized; Problem-B foreign/hidden; CP-A ContestProblem link.
- Participant-A Student-A; Participant-B Student-B.
- Score-A has approved evaluation data. Scoring fixtures follow BUILD-READINESS/03 Section 4.1 (Problem A 100 points/4 cases; Problem B 200 points/5 cases). No penalty fixtures (CON-D16).

## QA cases

| ID | Function | Scenario | Expected result | Trace |
|---|---|---|---|---|
| CON-QA-001 | CON-F001 | HOD-A lists Contests | Only Contests whose audience relations fall in Department A (CON-D01) | RBAC/CON-D01 |
| CON-QA-002 | CON-F001 | Manager-A lists Contest without explicit Group/Section mapping | No inferred access; Manager sees only Contests targeting an assigned Section (CON-D01/D02) | CON-D01 |
| CON-QA-003 | CON-F001 | Finance-A requests Contest list | Denied; Finance has no Contest API/page (CON-D03) | CON-D03 |
| CON-QA-004 | CON-F001 | Student-A lists Contests | Permitted academic Contests only | RBAC |
| CON-QA-005 | CON-F001 | Client supplies foreign collegeId | Cannot widen scope | RBAC |
| CON-QA-006 | CON-F001 | Invalid status/page/sort filter | HTTP 400 (ERR-D02); page size above 100 rejected (OWN-7.14) | Module 18 |
| CON-QA-007 | CON-F002 | HOD-A opens in-scope Contest | Permitted detail shown | RBAC |
| CON-QA-008 | CON-F002 | Student-A opens foreign Contest-B | Denied/safe not-found | RBAC |
| CON-QA-009 | CON-F002 | Contest detail contains hidden Problem | Hidden data not exposed | Module 5 |
| CON-QA-010 | CON-F002 | GroupContest link is visible | No automatic team mode implied | CON-D09 |
| CON-QA-011 | CON-F003 | HOD-A creates Contest in College A | Created in authorized scope | RBAC/schema |
| CON-QA-012 | CON-F003 | Student-A attempts create | Denied | RBAC |
| CON-QA-013 | CON-F003 | HOD/Manager submits foreign College ID | Denied; no record | RBAC |
| CON-QA-014 | CON-F003 | title blank/over 255 | Over 255 rejected; blank title rejected as recommended (requiredness not set by the Baselines) | Schema/decision |
| CON-QA-015 | CON-F003 | end time earlier than start | Rejected (CON-D05) | CON-D05 |
| CON-QA-016 | CON-F003 | client sets createdById/role | Server auth identity used | Security |
| CON-QA-017 | CON-F004 | HOD edits allowed title/description | Approved fields persist | RBAC |
| CON-QA-018 | CON-F004 | Manager edits foreign Contest | Denied | RBAC |
| CON-QA-019 | CON-F004 | Client edits collegeId/creator | Reject/ignore; scope unchanged | Security |
| CON-QA-020 | CON-F004 | Live Contest schedule edit | Rejected after LIVE; no schedule change (CON-D20) | CON-D05/20 |
| CON-QA-021 | CON-F004 | Concurrent/stale update | HTTP 409 stale write; no overwrite (FSM-D16) | Module 18 |
| CON-QA-022 | CON-F005 | HOD adds Problem-A to Contest-A | ContestProblem link created | Schema |
| CON-QA-023 | CON-F005 | Foreign Problem-B added | Denied | RBAC |
| CON-QA-024 | CON-F005 | Duplicate ContestProblem | Rejected; Contest/Problem association unique (CON-D23) | CON-D23 |
| CON-QA-025 | CON-F005 | Invalid pointsWeight | Rejected unless a valid decimal(6,2); no silent coercion (range not set by the Baselines) | CON-D15 |
| CON-QA-026 | CON-F005 | Reorder linked Problems | Approved order persists | Schema/orderIndex |
| CON-QA-027 | CON-F005 | Remove Problem after submissions exist | Removal rejected after publish (problem list pinned, CON-D11); submission history preserved | CON-D11 |
| CON-QA-028 | CON-F006 | Contest reaches start time | Scheduler moves UPCOMING → LIVE at startsAt, start inclusive (CON-D04/D05) | CON-D04/05 |
| CON-QA-029 | CON-F006 | Contest reaches end time | Scheduler moves LIVE → ENDED at endsAt, end exclusive; results remain provisional until finalised (CON-D04/D05; OWN-10.1) | CON-D04/05 |
| CON-QA-030 | CON-F006 | Unauthorized Manager/Student status change | Denied | RBAC |
| CON-QA-031 | CON-F006 | isActive false while status LIVE | No `isActive` field accepted or stored; status alone governs (CON-D04) | CON-D04 |
| CON-QA-032 | CON-F006 | Scheduler and staff transition race | Consistent/idempotent state; scheduler authoritative (CON-D04) | Module 17/18 |
| CON-QA-033 | CON-F006 | Repeated end event | No duplicate side effects (FSM-D16; CON-D22 events deduplicated) | Module 18 |
| CON-QA-034 | CON-F007 | Authorized staff links Group-A/Contest-A | GroupContest created | Schema |
| CON-QA-035 | CON-F007 | Foreign Group or Contest selected | Denied | RBAC |
| CON-QA-036 | CON-F007 | Duplicate GroupContest link | Rejected; Contest/Group link unique (CON-D23) | CON-D23 |
| CON-QA-037 | CON-F007 | Group link created | Does not auto-create ContestParticipant | CON-D09 |
| CON-QA-038 | CON-F007 | Unlink Group during/after Contest | Unlink after start rejected except audited SUPER_ADMIN correction; participation/submission/score history preserved (GRP-D09; CON-D21) | CON-D21 |
| CON-QA-039 | CPART-F001 | Student-A browses Contest catalog | Only permitted contests | RBAC |
| CON-QA-040 | CPART-F001 | Student search matches foreign Contest | Foreign row omitted | Tenant isolation |
| CON-QA-041 | CPART-F001 | Student opens inactive/unpublished Contest | DRAFT Contest not visible to Students (CON-D04/D06) | CON-D04/06 |
| CON-QA-042 | CPART-F001 | Student account suspended | Deny according to Module 1 | Auth |
| CON-QA-043 | CPART-F001 | status/isActive inconsistent | Not applicable: `isActive` removed; status alone governs (CON-D04) | CON-D04 |
| CON-QA-044 | CPART-F002 | Eligible Student validates join | True when Student, College/Department/Section and audience membership are ACTIVE and the Module 3 entitlement is valid (CON-D08) | CON-D08 |
| CON-QA-045 | CPART-F002 | Student outside College scope | Denied; no cross-College Contest (CON-D01/D08) | CON-D08 |
| CON-QA-046 | CPART-F002 | Student not enrolled in course | Allowed: no Course enrollment or academic batch check (CON-D08; OWN-7.5) | CON-D08 |
| CON-QA-047 | CPART-F002 | Student not member of linked Group | Denied when the Group link is the Student's only audience relation; membership snapshotted at registration (CON-D08/D09/D21) | CON-D09 |
| CON-QA-048 | CPART-F002 | Contest outside registration/time window | Registration accepted from publish until endsAt; rejected for DRAFT and at/after endsAt (OWN-10.4) | CON-D05/10 |
| CON-QA-049 | CPART-F003 | Student joins eligible Contest | One participant record created (CON-D07) | CON-D07 |
| CON-QA-050 | CPART-F003 | Student joins twice | No duplicate; existing participation returned (CON-D10/D23) | CON-D10/23 |
| CON-QA-051 | CPART-F003 | Student submits other Student ID | Auth identity used | Security |
| CON-QA-052 | CPART-F003 | Student joins after cutoff | Rejected at/after endsAt; during LIVE accepted with only the remaining time (OWN-10.4) | CON-D10 |
| CON-QA-053 | CPART-F003 | GroupContest association exists | Members not auto-registered (CON-D07/D09) | CON-D09 |
| CON-QA-054 | CPART-F003 | Join request retried after timeout | No duplicate participant (ERR-D05/D07) | Module 18 |
| CON-QA-055 | CPART-F004 | Student views own participation | Own row shown | RBAC |
| CON-QA-056 | CPART-F004 | Student requests full roster | No roster; only the leaderboard projection (name, rank, score) for the authorised audience (OWN-10.3; CON-D24) | CON-D24 |
| CON-QA-057 | CPART-F004 | Staff views roster in scope | Permitted fields only | RBAC |
| CON-QA-058 | CPART-F004 | Foreign Contest roster requested | Denied | RBAC |
| CON-QA-059 | CSUB-F001 | Student opens linked permitted Problem | Pinned statement shown from startsAt (CON-D06/D11) | Module 5 |
| CON-QA-060 | CSUB-F001 | Problem not linked to Contest | Denied | ContestProblem relation |
| CON-QA-061 | CSUB-F001 | Nonparticipant opens Problem workspace | Eligible Student may view the statement from start; submission requires registration (CON-D06/D07) | CON-D07/08 |
| CON-QA-062 | CSUB-F001 | Student views hidden testcase | Denied | Module 5 |
| CON-QA-063 | CSUB-F001 | Problem edited after Contest publish | Contest keeps its pinned ProblemVersion; later edits not adopted (CON-D11; OWN-8.9) | CON-D11 |
| CON-QA-064 | CSUB-F002 | Eligible Student submits code | Accepted/queued via Module 6 | Business Flow |
| CON-QA-065 | CSUB-F002 | Nonparticipant submits | Denied | RBAC/participation |
| CON-QA-066 | CSUB-F002 | Submit after Contest deadline | Rejected at/after endsAt; no grace period (CON-D05/D13) | CON-D05/13 |
| CON-QA-067 | CSUB-F002 | Contest context missing from submission | Rejected; `context=CONTEST`, `contextId=Contest.id` required (CON-D12) | CON-D12 |
| CON-QA-068 | CSUB-F002 | Unsupported language | Module 5/6 validation | Modules 5/6 |
| CON-QA-069 | CSUB-F002 | Submission limit exceeded | HTTP 429 with Retry-After above 10 accepted submissions/minute or 2 in flight; no attempt cap (CON-D13) | CON-D13 |
| CON-QA-070 | CSUB-F002 | Judge0 service unavailable | Operational error; not automatic wrong answer/zero | Module 6/18 |
| CON-QA-071 | CSUB-F002 | Client retry submits same payload | Original outcome replayed within 24 hours; no new attempt (OWN-3.7) | Module 18 |
| CON-QA-072 | CSUB-F003 | Student views own submission result | Permitted result shown | RBAC |
| CON-QA-073 | CSUB-F003 | Student views another Student code | Denied | Ownership |
| CON-QA-074 | CSUB-F003 | Evaluation pending | Pending status shown, not final verdict | Module 7 |
| CON-QA-075 | CSUB-F003 | Hidden testcase failed | Do not reveal hidden input/output | Module 7 |
| CON-QA-076 | CSUB-F003 | Staff views submission in foreign scope | Denied | RBAC |
| CON-QA-077 | CSCORE-F001 | Accepted/failed verdict score calculated | problemScore = pointsWeight × evaluationPercent / 100, 2 decimals (CON-D15) | CON-D15 |
| CON-QA-078 | CSCORE-F001 | pointsWeight changes | Weight change rejected after publish; scores use the published weight (CON-D11/D15) | CON-D15 |
| CON-QA-079 | CSCORE-F001 | Partial-credit evaluation | Partial credit from the Module 7 percentage, e.g. 3/5 passed on a 200-point problem = 120.00 (CON-D15) | CON-D15 |
| CON-QA-080 | CSCORE-F001 | Duplicate evaluation callback | No double scoring | Module 18 |
| CON-QA-081 | CSCORE-F001 | Judge operational error | No zero; problem result unchanged; recovery per OWN-8.3 (CON-D15) | Module 7/18 |
| CON-QA-082 | CSCORE-F001 | Submission references another Contest Problem | Reject cross-context result | CON-D12 |
| CON-QA-083 | CSCORE-F002 | Aggregate multiple Problem scores | totalScore = sum of counted best problem scores (CON-D15; OWN-2.10 S1) | CON-D15 |
| CON-QA-084 | CSCORE-F002 | Multiple submissions per Problem | Best-scoring attempt counts; on equal scores the earliest; a later lower attempt never reduces the score (OWN-2.10 S1) | CON-D15 |
| CON-QA-085 | CSCORE-F002 | Unattempted Problem | Contributes 0; no penalty (CON-D15/D16) | CON-D15 |
| CON-QA-086 | CSCORE-F002 | Decimal precision/rounding | 2 decimal places (CON-D15; OWN-2.9), round half up (e.g. 12.345 → 12.35; 12.344 → 12.34); stored 2-decimal value is official; totals built from stored problem scores (OWN-12.11) | CON-D15; OWN-13.13 (amended by OWN-13.13, 2026-11-23) |
| CON-QA-087 | CSCORE-F002 | Score update triggers ranking | Rank refresh follows Module 11.5 | Cross-module |
| CON-QA-088 | CSCORE-F003 | Contest end with all evaluations complete | `resultsFinalisedAt` set automatically; standings final (CON-D17; OWN-10.1) | CON-D17 |
| CON-QA-089 | CSCORE-F003 | Contest end with Judge queue pending | Standings stay provisional; HOD may finalise 24 hours after close, excluding stuck runs, which are listed and audited (OWN-10.1) | CON-D17 |
| CON-QA-090 | CSCORE-F003 | Rejudge after final score | Rejudge recomputes the per-problem result, total and ranks; correction event emitted and audited (CON-D17/D22) | CON-D17 |
| CON-QA-091 | CSCORE-F003 | Staff attempts manual score change | HOD/Manager denied; SUPER_ADMIN only, with reason and audit (CON-D17; OWN-10.1) | RBAC |
| CON-QA-092 | CSCORE-F003 | Re-finalize score | No duplicate or conflicting finalisation; repeat is idempotent and audited once (OWN-10.1) | Module 18 |
| CON-QA-093 | CPEN-F001 | Accepted solution penalty computed | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Regression: accepted solution changes only the best score | CON-D16 |
| CON-QA-094 | CPEN-F001 | Wrong-answer penalty | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Regression: wrong answer does not reduce score or affect rank | CON-D16 |
| CON-QA-095 | CPEN-F001 | Compile/runtime error penalty | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Regression: compile/runtime error does not reduce score or affect rank | CON-D16 |
| CON-QA-096 | CPEN-F001 | Timestamp/timezone boundary | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Time boundaries are covered by CON-QA-028/029/066 | CON-D05/16 |
| CON-QA-097 | CPEN-F001 | Duplicate submission event | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Duplicate events covered by CON-QA-080 | Module 18 |
| CON-QA-098 | CPEN-F001 | Judge failure | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Judge failures covered by CON-QA-081 | Module 7/18 |
| CON-QA-099 | CPEN-F002 | Rejudge changes verdict | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Rejudge covered by CON-QA-090 | CON-D16/17 |
| CON-QA-100 | CPEN-F002 | Event arrives out of order | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Out-of-order results covered by CON-QA-080/107 | Module 18 |
| CON-QA-101 | CPEN-F002 | Contest reopens | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Contest reopen is not allowed (CON-D20) | CON-D20 |
| CON-QA-102 | CPEN-F002 | Penalty changes | Not applicable in v1 (CON-D16): no penalty is calculated and `penaltyTime` is not written. Rank refresh on score change covered by CON-QA-087/107 | Module 11.5 |
| CON-QA-103 | CRANK-F001 | Score rows rank normally | Ordered by totalScore DESC, then completedAt ASC (CON-D19) | CON-D18 |
| CON-QA-104 | CRANK-F001 | Equal scores | Earlier completedAt (submission time) ranks higher (CON-D19; OWN-2.10 S3) | CON-D19 |
| CON-QA-105 | CRANK-F001 | Equal score and penalty | Penalty not used (CON-D16); equal score and equal completedAt share a competition rank, next rank skipped (CON-D19) | CON-D19 |
| CON-QA-106 | CRANK-F001 | Participant has pending evaluation | Ranked on current counted scores; leaderboard labelled provisional (CON-D18) | CON-D18 |
| CON-QA-107 | CRANK-F001 | Score/penalty changes after rank | Recalculate ranks | CON-D17/18 |
| CON-QA-108 | CRANK-F001 | Duplicate score row | Rejected by unique Contest/Student result key (CON-D23) | CON-D23 |
| CON-QA-109 | CRANK-F002 | Student opens Leaderboard | Full leaderboard (name, rank, score) with provisional/final label for the authorised audience (OWN-10.3; CON-D18) | RBAC |
| CON-QA-110 | CRANK-F002 | Student tries another Student private rank/score | Only name, rank and score of others; no code, compiler output, per-problem detail or private data (OWN-10.3; CON-D24) | RBAC |
| CON-QA-111 | CRANK-F002 | Finance opens leaderboard | Denied; Finance has no Contest or leaderboard access (CON-D03) | CON-D03 |
| CON-QA-112 | CRANK-F002 | Results not released | Standings labelled provisional until `resultsFinalisedAt`; never shown as final earlier (CON-D18; OWN-10.1) | CON-D18/24 |
| CON-QA-113 | CRANK-F002 | Foreign Contest leaderboard requested | Denied | RBAC |
| CON-QA-114 | CRANK-F003 | All scoring/penalty finalized | `resultsFinalisedAt` set; standings final; finalisation event emitted (CON-D17/D22; OWN-10.1) | CON-D17/18 |
| CON-QA-115 | CRANK-F003 | Evaluation still pending | Not final; HOD may finalise only 24 hours after close, excluding stuck runs (OWN-10.1) | CON-D17 |
| CON-QA-116 | CRANK-F003 | Rejudge after leaderboard publication | Results and ranks recomputed; correction event emitted; audited (CON-D17/D22) | CON-D17/22 |
| CON-QA-117 | CRANK-F003 | Notification delivery fails | Result state consistent; Module 13/18 retry | Cross-module |
| CON-QA-118 | CTIE-F001 | Equal scores detected | Tie identified at 2-decimal score precision (CON-D15/D19) | CON-D19 |
| CON-QA-119 | CTIE-F001 | Equal score but different penalty | Penalty ignored (unused, CON-D16); order by completedAt (CON-D19) | CON-D19 |
| CON-QA-120 | CTIE-F001 | Equal score and penalty | Ordered by completedAt; if also equal, shared competition rank (CON-D19) | CON-D19 |
| CON-QA-121 | CTIE-F001 | Missing completedAt | completedAt is the submission time of the counted run (OWN-2.10 S3). With totalScore 0 it is empty and such participants share a rank; for a non-zero score a missing completedAt is a data error that blocks finalisation (CON-D19) | CON-D19 |
| CON-QA-122 | CTIE-F002 | Tie rule applies | Rank follows totalScore DESC, completedAt ASC (CON-D19) | CON-D19 |
| CON-QA-123 | CTIE-F002 | Tie rule does not resolve tie | Shared competition rank; next rank skipped (1, 1, 3); no manual policy (CON-D19) | CON-D19 |
| CON-QA-124 | CTIE-F002 | Staff manually resolves tie | Denied; no manual tie resolution in v1 (CON-D19; OWN-10.1) | RBAC/Module 15 |
| CON-QA-125 | CTIE-F002 | Rejudge after tie resolution | Re-run rank/tie process from run history (CON-D17/D19) | CON-D17/19 |
| CON-QA-126 | CTIE-F002 | Tie-break data missing or conflicting | Ranks recomputed from run history; never arbitrary order; finalisation waits (CON-D19; OWN-10.1) | CON-D19 |
| CON-QA-127 | CON-F003/F004 | Target Contest payload is evaluated against legacy Event-only fields (kind, visibility, maxParticipants, paid, registrationFeePaise) | Do not require or persist legacy-only fields unless a target decision and schema change approve them | LEGACY-SPEC-REPORTED / target schema |
| CON-QA-128 | CON-F006 | Legacy Event state sequence/30-second watcher is assumed for target Contest | Target transitions follow CON-D04/D05 and Module 17; historical Event states/cadence are not copied | LEGACY-SPEC-REPORTED / FSM-D04 |
| CON-QA-129 | CPART-F002/F003 | Registration guard only permits legacy literal `published` after Event watcher moves to `registration_open` | Do not reproduce reported lockout; registration from publish until endsAt (OWN-10.4) | LEGACY-SPEC-REPORTED / CON-D04/D05/D10 |
| CON-QA-130 | CPART-F003 | Legacy Registration.teamName is interpreted as proof of target team mode | Individual participation only (CON-D09); GroupContest does not imply team registration | LEGACY-SPEC-REPORTED / CON-D09 |
| CON-QA-131 | CON-F005/CSUB-F001 | Problem is linked only in client-side config/unpersisted EventConfig | Use target ContestProblem records; legacy Event storage gap is not copied | Target schema / legacy report |
| CON-QA-132 | CSUB-F002 | Client submits via legacy `/events/:id/submissions` stub or Assessment proxy with `metadata.eventId` | Use Module 6 `context=CONTEST`, `contextId=Contest.id`; no Assessment proxy | LEGACY-SPEC-REPORTED / Module 6 |
| CON-QA-133 | CSUB-F002 | Submission body Contest ID differs from persisted context | Module 6 context and Contest authorization must agree; mismatch denied and not scored | Module 6 / CON-D12 |
| CON-QA-134 | CSCORE-F001 | Legacy `partial` verdict/EventResult.score is copied as target evaluation contract | Consume Module 7 finalized score/verdict; target ContestScoreRank is not legacy EventResult | Module 7 / legacy report |
| CON-QA-135 | CSCORE-F001/F002 | pointsWeight assumed to be raw multiplier/percentage without an approved formula | Only the CON-D15 formula applies: pointsWeight × evaluationPercent / 100 | CON-D15 |
| CON-QA-136 | CON-F005/CSUB-F001 | Problem content changes without applying approved ProblemVersion snapshot rule | Pinned ProblemVersion used; no silent current-Problem substitution (CON-D11) | Module 5 / CON-D11 |
| CON-QA-137 | CPEN-F001 | Default 20-minute ICPC penalty applied from legacy/frontend configuration label | No penalty in v1 (CON-D16) | LEGACY-SPEC-REPORTED / CON-D16 |
| CON-QA-138 | CRANK-F001 | Rank computed with legacy ascending Redis `zrank` behavior | Do not reproduce inverse-rank defect; order per CON-D19 | LEGACY-SPEC-REPORTED / CON-D18 |
| CON-QA-139 | CTIE-F001/F002 | Equal-score participants receive arbitrary sequential ranks from database row order | Apply CON-D19: completedAt then shared rank; never row order | LEGACY-SPEC-REPORTED / CON-D19 |
| CON-QA-140 | CRANK-F001/CRANK-F003 | Event completion applies legacy ELO K=32, initial 1200, floor 100 | No ELO or platform rating in v1 (CON-D27; ANA-D13) | LEGACY-SPEC-REPORTED / CON-D27 / ANA-D13 |
| CON-QA-141 | CRANK-F003 | Top-three participants automatically become certificateEligible because legacy `rank < 3` | No automatic certificate; Module 12 manual bulk issue after finalisation, eligibility "all participants with a valid score" or "top N" (CON-D25; OWN-10.5) | LEGACY-SPEC-REPORTED / Module 12 |
| CON-QA-142 | CPART-F003 | Paid Contest order created automatically via legacy event-registration orders | No paid entry in v1 (CON-D26) | LEGACY-SPEC-REPORTED / CON-D26 |
| CON-QA-143 | CON-F006/CPART-F003 | Contest cancellation automatically issues Razorpay refunds from legacy EventCancelled behavior | No refunds: entry is free-only (CON-D26); cancellation requires a reason (CON-D20) | LEGACY-SPEC-REPORTED / CON-D20/D26 / Module 3 |
| CON-QA-144 | CON-F001/CPART-F002 | Target eligibility skips College/Department/Section/Group scope because legacy registration reportedly lacked audience enforcement | Enforce CON-D01 audience and CON-D08 eligibility; legacy omission is a reported defect | RBAC / CON-D01/D06/D08 |
| CON-QA-145 | CRANK-F002/CRANK-F003 | Live leaderboard assumes legacy Redis/WebSocket room without approved authorization contract | REST polling only (3 s → 10 s), no WebSocket; every read enforces target scope (CON-D28; OWN-1.8) | LEGACY-SPEC-REPORTED / CON-D28 |
| CON-QA-146 | CPART-F001/CPART-F003 | 24h/1h reminders emitted because legacy Event subsystem scheduled them | Legacy 24h/1h reminders not emitted; only the approved Module 13 catalogue applies (initial reminder: contest starts in 1 hour — OWN-10.9) | LEGACY-SPEC-REPORTED / Module 13 |
| CON-QA-147 | CON-F006/CRANK-F003 | Legacy watcher/final-grading delay used as target timing | Use CON-D04/D05/D17 and OWN-10.1 finalisation; recovery belongs to Module 18 | LEGACY-SPEC-REPORTED / Modules 17–18 |
| CON-QA-148 | CRANK-F002/CRANK-F003 | Target leaderboard reads legacy global query or assumes legacy EventResult/Person rating persistence | Use target ContestScoreRank and authorised projections; no global rating or leaderboard (CON-D18/D27) | LEGACY-SPEC-REPORTED / target schema |
| CON-QA-149 | CRANK-F003 | HOD attempts finalisation less than 24 hours after close while runs are unresolved | Rejected; standings stay provisional | OWN-10.1 |
| CON-QA-150 | CRANK-F003 | HOD finalises 24 or more hours after close with stuck runs | `resultsFinalisedAt` set; stuck runs excluded, listed and audited with actor and time; no score edited | OWN-10.1 |
| CON-QA-151 | CON-F005/CSUB-F001 | Problem used in a published Contest is requested in Practice, Course, Lab or Assessment before the contest ends | Not exposed (backend APIs reject access outside the authorised contest); after completion the HOD may publish the same immutable version for Practice; historical contest submissions keep their original ProblemVersion | OWN-10.2; OWN-12.7 |
| CON-QA-152 | CPART-F003 | Student registers 30 minutes before endsAt of a LIVE Contest | Registration accepted; endsAt unchanged (no extension) | OWN-10.4 |
| CON-QA-153 | CTIE-F001 | Two Students reach equal totals; Student X submitted earlier but was evaluated later because of Judge0 queueing | X ranks higher; completedAt uses submission time, not evaluation time | OWN-2.10 S3 |
| CON-QA-154 | CSCORE-F001 | Runs on one problem score 50%, then 100%, then 75%, then an operational failure | Counted run is the 100% run; attemptCount includes accepted attempts; operational failure leaves the per-problem result unchanged; Student sees only own row | OWN-2.10 S1/S4; CON-D24 |
| CON-QA-155 | CON-F006 | HOD cancels a LIVE Contest without a reason, then with a reason, then tries to reopen | Without reason rejected; with reason CANCELLED and history retained; reopen rejected | CON-D20 |
| CON-QA-156 | CPART-F003 | Student unregisters before start, and another Student tries after start | Before start allowed; after start rejected (participation immutable) | CON-D10 |
| CON-QA-157 | CRANK-F002 | Manager or Student outside the contest's authorised audience opens the leaderboard | Denied | OWN-10.3 |
| CON-QA-158 | CON-F006 | Manager-A (assigned Section A1) publishes, cancels and archives a Contest aimed at A1, then tries the same on a Contest aimed at Section B1 | A1 Contest: all allowed (OWN-16.40); B1 Contest: denied, nothing changed; no hard delete for any role | CON-D02 as amended by OWN-16.40; CON-D20 |
| CON-QA-159 | CRANK-F003 | A1 Contest ended with one stuck run: Manager-A finalises at 23 h, then at 24 h; Manager-B (not assigned to A1) tries at 24 h | 23 h: rejected; 24 h by Manager-A: `resultsFinalisedAt` set, stuck run excluded and listed, audited; Manager-B: denied | OWN-10.1 as amended by OWN-16.40 |

## Coverage
159 cases span Contest management, participation, submission, scoring, penalty (not applicable in v1), ranking, tie-breaking, RBAC, privacy, lifecycle, data integrity, cross-module failures and legacy-to-target regression boundaries. CON-QA-127–148 prevent Event-era fields, lifecycle timing, Assessment-proxy submission, score/rank defects, ELO, certificate, payment/refund and notification behavior from being silently imported. CON-QA-149–157 (added in version 0.3) cover adopted decisions OWN-10.1, OWN-10.2, OWN-10.4, OWN-2.10 S1/S3/S4, CON-D10, CON-D20 and OWN-10.3. CON-QA-093–102 are retained but not applicable in v1 (CON-D16). Expected results now follow the adopted decisions, including OWN-12.7 (CON-QA-151) and OWN-12.11 (CON-QA-086). Test cases are defined only; they have not been executed.
