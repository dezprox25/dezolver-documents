# DEZOLVER — 11.5 Contest Ranking

**Document ID:** CON-RANK-FS-001 | **Version:** 0.3 | **Status:** Detailed draft; CON-D03/17–19/22–25/27/28 adopted (Baseline 2026-11-11); OWN-1.8, OWN-2.10 and OWN-10.1/10.3 applied (2026-11-16)  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> Source facts, derived behavior, recommendations, and adopted decisions remain separate. Adopted decisions are cited by ID; see the [Module 11 decision log](../README.md#11-decision-log).

## Evidence
Page mapping includes Student Leaderboard using ContestScoreRank, Contest, User (v2 also GroupContest). Source RBAC Ranking: SUPER_ADMIN View/Manage (platform matrix), Finance View, HOD View/Manage, Manager View, Student View/own/permitted. Schema rank, totalScore, penaltyTime. The source specifies no rank algorithm or visibility.

## Adopted ranking rules (supersede the source RBAC where they differ)

| Rule | Decision |
|---|---|
| Order: totalScore descending, then earliest `completedAt` (Student submission time at which the final score was reached); exact ties on both share a competition rank, next rank skipped (1, 1, 3) | CON-D19; OWN-2.10 S3 |
| No penalty in the ordering; `penaltyTime` unused | CON-D16; OWN-2.10 S9 |
| Execution time and memory never affect rank (display only) | OWN-2.10 S4; BUILD-READINESS/03 Section 5 |
| LIVE leaderboard labelled **provisional**; final standings only after finalisation (`resultsFinalisedAt` set) | CON-D18; OWN-10.1 |
| **Full leaderboard** (name, rank, score) visible only to the contest's authorised audience, subject to result-release rules; never code, compiler output, private details or hidden data | OWN-10.3; CON-D24 |
| **Finance has no Contest or leaderboard access** (the source "Finance View" is withdrawn) | CON-D03 |
| HOD "Manage ranking" = only the finalisation action; never editing scores. SUPER_ADMIN keeps authorised corrections with reason and audit | OWN-10.1; CON-D17 |
| Per-Contest standings only; no global cross-Contest leaderboard; no platform ELO | CON-D18; CON-D27 |
| REST polling: 3-second initial refresh, backing off to 10 seconds; no WebSocket | CON-D28; OWN-1.8 |

**Worked example** (BUILD-READINESS/03 Section 4.1):

| Student | Total | Final score reached at | Rank |
|---|---|---|---|
| Meena | 250.00 | 10:50 | 1 |
| Ravi | 220.00 | 10:35 | 2 |
| Asha | 220.00 | 10:42:17 | 3 |
| Kiran | 220.00 | 10:42:17 | 3 (exact tie) |
| Dev | 180.00 | 10:20 | 5 (rank 4 skipped) |

### CRANK-F001 — Calculate ranks
- **Purpose:** Derive ranks from Contest score inputs.
- **Trigger:** score update (11.3), Contest finalisation, rejudge/correction recompute.
- **Inputs:** participants' totalScore and completedAt.
- **Preconditions:** scoring outputs valid.
- **Flow:** fetch Contest participant scores → sort by totalScore DESC, completedAt ASC → assign competition ranks with shared ranks for exact ties (11.6) → persist → mark provisional until `resultsFinalisedAt` is set.
- **Adopted rules:** CON-D19 with OWN-2.10 S3; penalty not used (CON-D16). Participants with pending runs are ranked on their current counted scores while provisional (CON-D18). Participants with no counted run have totalScore 0 and rank accordingly.
- **Data:** update ContestScoreRank.rank; unique per Contest/Student (CON-D23).
- **Failure:** stale/incomplete ranks never shown as final before finalisation.
- **Acceptance:** deterministic, reproducible, score changes trigger recompute, no cross-contest mixing.
- **QA:** CON-QA-103–108.

### CRANK-F002 — View leaderboard
- **Actors:** Student, HOD, Manager and SUPER_ADMIN within the contest's authorised audience/scope. **Finance: no access (CON-D03).**
- **Entry:** Contest leaderboard / Student Leaderboard.
- **Inputs:** contestId, page (OWN-7.14); identity auth-derived.
- **Flow:** authorize Contest/leaderboard (authorised audience) → label provisional or final by `resultsFinalisedAt` → query ranking → return name, rank, score (and the Student's own per-problem detail) → display.
- **Adopted rules:** full leaderboard for the authorised audience (OWN-10.3); provisional label while LIVE/unfinalised (CON-D18); fields limited to name, rank, score — never code, compiler output, private details or hidden data (OWN-10.3, CON-D24); refresh by REST polling 3 s → 10 s (CON-D28; OWN-1.8).
- **Validation:** foreign Contest, forged Student ID, user outside the authorised audience, Finance request.
- **Data:** read ContestScoreRank/Contest/User projection.
- **Acceptance:** scope and result release enforced; private data/code/testcases hidden; Finance denied.
- **QA:** CON-QA-109–113.

### CRANK-F003 — Publish/finalize standings
- **Trigger:** automatic once the contest has ended and every eligible in-window run has finished; or HOD finalise action 24 hours after close when runs are unresolved.
- **Flow:** reconcile pending results → (HOD path) list and exclude stuck runs → final score/rank computation → set `resultsFinalisedAt`, actor and excluded runs → expose final status → emit finalisation event (CON-D22) → notify via Module 13.
- **Adopted rules (CON-D17, CON-D18; OWN-10.1):** Contest ENDED does not by itself mean results are final; `resultsFinalisedAt` null = provisional. HOD finalisation is the only HOD ranking action and never edits scores. Rejudge after finalisation recomputes the affected results and ranks (CON-D17) and emits a correction event (CON-D22); SUPER_ADMIN manual correction requires reason and audit. No duplicate or conflicting finalisation. Certificates may be issued only after finalisation (CON-D25; OWN-10.5).
- **Acceptance:** finalise only after the adopted criteria; final status not shown prematurely; post-final changes audited.
- **QA:** CON-QA-114–117.

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** The old report describes Redis leaderboard:event updates and an inverse-rank defect from ascending zrank. Final grading reportedly sorted raw EventResult.score and assigned sequential ranks; equal scores could receive arbitrary order. A global leaderboard query reportedly referenced a nonexistent model. These are legacy findings, not target behavior. Target ContestScoreRank ordering, visibility and transport are adopted (CON-D18/D19/D28; OWN-10.3); no platform rating in v1 (CON-D27). Do not port zrank, old cron cadence, arbitrary ordering or the broken global query. Raw old source was not independently inspected.

**Decision IDs:** CON-D03, CON-D16–19, D22–25, D27–28; OWN-1.8, OWN-2.10, OWN-7.14, OWN-10.1, OWN-10.3, OWN-10.5.
