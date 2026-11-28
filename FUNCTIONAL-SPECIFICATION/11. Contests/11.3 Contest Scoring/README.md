# DEZOLVER — 11.3 Contest Scoring

**Document ID:** CON-SCORE-FS-001 | **Version:** 0.3 | **Status:** Detailed draft; CON-D15/17/23/24 adopted (Baseline 2026-11-11); OWN-2.9, OWN-2.10 (S1, S4, S7) and OWN-10.1 and OWN-12.11 applied (2026-11-16)  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> Source facts, derived behavior, recommendations, and adopted decisions remain separate. Adopted decisions are cited by ID; see the [Module 11 decision log](../README.md#11-decision-log).

## Evidence
ContestProblem.pointsWeight decimal(6,2) and ContestScoreRank.totalScore decimal(7,2) are source schema fields. Business Flow says evaluation→contest scoring→score/rank. The source specifies no scoring formula, per-problem score record, partial credit, score history, or group score; the adopted decisions below now define them.

## Adopted scoring model

| Rule | Decision |
|---|---|
| Problem score = pointsWeight × evaluationPercent / 100, rounded **half up** to 2 decimals. Partial credit follows from the Module 7 percentage (passed ÷ total test cases, all equal weight — EVAL-D10) | CON-D15; OWN-13.13 (amended by OWN-13.13, 2026-11-23) |
| Percentages use 2 decimal places | OWN-2.9; computed from exact counts and stored as the 2-decimal official value; contest totals built from the stored problem scores; no extra precision column (OWN-12.11) |
| The **best-scoring attempt** per Student per Contest problem counts; on equal scores the earliest counts | OWN-2.10 S1 |
| totalScore = sum of counted problem scores; a problem without a counted run contributes 0 (no penalty) | CON-D15; OWN-2.10 S1 |
| Incomplete operational runs (Judge0 internal/exec-format errors, timeouts) are not wrong answers and not zero; they leave the problem result unchanged | CON-D15; EVAL-D14 |
| No wrong-attempt penalty or negative marks | CON-D16; OWN-2.10 S9 |
| `MEMORY_LIMIT_EXCEEDED` verdict unused in v1 (Judge0 CE never returns it) | OWN-2.10 S7 |
| A **per-problem contest result** record is kept per participant per ContestProblem | OWN-2.10 S4 |
| Full submission history is preserved | OWN-2.10 |
| Finalisation per CSCORE-F003 and `resultsFinalisedAt` | CON-D17; OWN-10.1 |

**Calculation (from BUILD-READINESS/03 Section 4, with the adopted decisions applied):**

```text
1. For each completed run:
     percent = 100 × passed / total            -- total = test cases in the pinned ProblemVersion;
                                                -- stored 2-decimal official value (OWN-2.9; OWN-12.11)
2. For each Contest problem and participant:
     problemScore = pointsWeight × percent / 100   -- 2 decimals (CON-D15)
     counted = best problemScore; on equal scores the earliest submission (OWN-2.10 S1)
3. For each participant:
     totalScore  = Σ counted problemScore
     completedAt = latest bestAchievedAt among the problems that make up the total (OWN-2.10 S3)
4. Ranking: see 11.5 and 11.6
```

**Worked example** (BUILD-READINESS/03 Section 4.1): Problem A pointsWeight 100, 4 test cases; Problem B pointsWeight 200, 5 test cases. A Student whose best A run passed 2/4 (50.00) and best B run passed 5/5 (200.00) has totalScore 250.00. A later A run passing 1/4 does not lower the score (best attempt). A run that ends with Judge0 status 13 is ignored, not scored as 0.

### Per-problem contest result (OWN-2.10 S4)

Conceptual fields from BUILD-READINESS/03 Section 7 (entity name and physical schema pending the Target Schema Blueprint and Schema Migration Register; working name `ContestProblemResult`):

| Field | Purpose |
|---|---|
| contestId, contestProblemId, studentId | Unique together (CON-D23) |
| bestScore | Counted problem score (S1) |
| bestEvaluationPercent | Percent behind bestScore |
| bestSubmissionRunId | Run that produced the counted score |
| bestAchievedAt | Student submission time of that run (S3) |
| attemptCount | All accepted attempts on this problem |
| wrongAttemptCount | Completed attempts below full marks; display only, never ranked or penalised in v1 (S9) |
| bestMaxTimeMs, bestMaxMemoryKb | From the counted run; display only, never ranked |
| updatedAt | Last recalculation |

Rules: update only from completed SubmissionRuns; operational failures leave the row unchanged; a rejudge recalculates the row from run history and then ContestScoreRank; Students see only their own row, staff rows within scope (CON-D24).

### CSCORE-F001 — Calculate Problem score
- **Purpose:** Convert Module 7 evaluation into Contest Problem score.
- **Trigger:** completed evaluation result for a Contest-context submission.
- **Inputs:** Contest, ContestProblem (pointsWeight, pinned ProblemVersion), submission run, Module 7 percentage/verdict.
- **Preconditions:** submission has `context=CONTEST` for this Contest (CON-D12); run completed (not operational failure).
- **Flow:** validate submission context → consume Module 7 result → problemScore = pointsWeight × evaluationPercent / 100 (2 decimals) → compare with the current per-problem result → replace only if strictly higher (equal score keeps the earlier run) → aggregate (F002).
- **Adopted rules:** CON-D15; best attempt OWN-2.10 S1; partial credit via Module 7 percentage; wrong attempts carry no penalty (CON-D16); score capped at pointsWeight by construction (percent ≤ 100).
- **Validation:** mismatched Contest, duplicate evaluation (deduplicated by eventId/runId), incomplete evaluation, invalid weight.
- **Data:** per-problem contest result record (OWN-2.10 S4).
- **Failure:** operational judge error is never zero; row unchanged; recovery per OWN-8.3 / Module 18.
- **Acceptance:** deterministic formula; duplicates do not double count; evaluation error separate; lower later attempt never reduces the score.
- **QA:** CON-QA-077–082.

### CSCORE-F002 — Aggregate total score
- **Trigger:** per-problem result change/recompute.
- **Inputs:** participant, Contest Problems, per-problem results.
- **Flow:** load per-problem results → totalScore = Σ bestScore → completedAt = latest bestAchievedAt among the problems that make up the total → update ContestScoreRank → notify Ranking.
- **Adopted rules:** unattempted problem contributes 0; best attempt per problem (S1); submissions at/after endsAt are rejected and never scored (CON-D13); one ContestScoreRank row per Contest/Student (CON-D23); totals built from the stored 2-decimal problem scores (CON-D15; OWN-12.11).
- **Data:** update totalScore/completedAt; unique per Contest/Student (CON-D23).
- **Failure:** avoid duplicate/partial aggregation; retry/idempotency Module 18.
- **Acceptance:** reproducible score; client cannot set score; no cross-contest inputs.
- **QA:** CON-QA-083–087.

### CSCORE-F003 — Finalize/recompute score
- **Trigger:** all eligible in-window runs finished after contest end (automatic), HOD finalisation 24 hours after close, or rejudge/authorised correction.
- **Adopted rules (CON-D17; OWN-10.1):** results are finalised after the contest ends and every eligible in-window run is terminal; `resultsFinalisedAt` is set automatically at that point. If runs are unresolved, the HOD may finalise **24 hours after the contest closes**, excluding the stuck runs, which are listed and audited. HOD finalisation never edits scores. A rejudge recomputes the per-problem result, totalScore and ranks. Manual score correction is SUPER_ADMIN-only with reason and audit. Actor, time and excluded runs are recorded; no duplicate or conflicting finalisation.
- **Permissions:** system; HOD finalise action only (Department scope), or the Manager for Contests of own Sections (OWN-16.40); SUPER_ADMIN corrections.
- **Data:** ContestScoreRank totalScore/completedAt; Contest `resultsFinalisedAt`, finalising actor and excluded runs; per-problem result records; history via Module 15 audit and Module 17 state history.
- **Edge:** Judge backlog (wait; or HOD finalise after 24 h), rejudge after finalisation (recompute, audited), no submissions (totalScore 0), Contest cancelled (no finalisation; CON-D20), reopen not allowed (CON-D20).
- **Acceptance:** finalisation criteria explicit; unresolved evaluations handled by the 24-hour HOD rule; corrections traceable; finalisation idempotent.
- **QA:** CON-QA-088–092.

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** Legacy SubmissionGradedConsumer reportedly accepted accepted/partial, upserted EventResult.score and updated Redis. Legacy EventResult is not target ContestScoreRank. Module 7's adopted finalized score/verdict is authoritative. Target pointsWeight meaning, per-Problem score storage, multiple-submission selection and totalScore aggregation are now adopted (CON-D15/17/23; OWN-2.10 S1/S4). Do not import legacy partial verdict or raw EventResult/Redis semantics. Raw old source was not independently verified.

**Decision IDs:** CON-D12/13/15/16/17/23/24; EVAL-D10/D14; OWN-2.9, OWN-2.10 (S1, S3, S4, S7, S9), OWN-8.3, OWN-10.1, OWN-12.11.
