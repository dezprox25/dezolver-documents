# DEZOLVER — 11.6 Contest Tie Breaking

**Document ID:** CON-TIE-FS-001 | **Version:** 0.3 | **Status:** Detailed draft; CON-D19 adopted (Baseline 2026-11-11); tie-break timestamp fixed by OWN-2.10 S3 (2026-11-16)  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> Source facts, derived behavior, recommendations, and adopted decisions remain separate. Adopted decisions are cited by ID; see the [Module 11 decision log](../README.md#11-decision-log).

## Evidence
Schema includes totalScore, penaltyTime, rank, completedAt. Business Flow says score/rank. The source has no tie-break algorithm, configuration, tie entity, manual adjudication, or shared-rank semantics; these are now set by the adopted decisions below.

## Adopted tie-break rule

| Order | Rule | Decision |
|---|---|---|
| 1 | totalScore, highest first (2 decimals) | CON-D19; CON-D15 |
| 2 | Earliest `completedAt` = the Student's **submission time** (`submittedAt`) of the run that made the final total; for several problems, the latest best-attempt time among the problems that make up the total. Judge0 queue or evaluation time is never used, so a slow queue cannot lower a rank | CON-D19; OWN-2.10 S3; BUILD-READINESS/03 Section 7 |
| 3 | Still equal on both → **shared competition rank**; the next rank is skipped (1, 1, 3) | CON-D19 |
| — | Not used: penalty (none in v1), wrong-attempt count, execution time, memory, language, manual adjudication | CON-D16; OWN-2.10 S9; BUILD-READINESS/03 Section 5 |

Example (BUILD-READINESS/03 Section 4.1): Ravi and Asha both have 220.00; Ravi reached it at 10:35 and ranks 2, Asha at 10:42:17 ranks 3. Kiran also has 220.00 at 10:42:17 and shares rank 3; the next Student (Dev, 180.00) ranks 5.

### CTIE-F001 — Detect tied participants
- **Purpose:** Identify participants equal on the adopted rank criteria.
- **Trigger:** ranking calculation (CRANK-F001).
- **Inputs:** Contest participants' totalScore and completedAt.
- **Preconditions:** scores computed under 11.3.
- **Flow:** load same-Contest rows → compare totalScore at 2-decimal precision → within equal scores compare completedAt → rows equal on both form a shared-rank group.
- **Adopted rules:** CON-D19; OWN-2.10 S3; penalty is not a criterion (CON-D16). A participant with totalScore 0 has no problem that makes up the total, so completedAt is empty; all such participants are equal on both criteria and share a rank (derived from CON-D19 and BUILD-READINESS/03 Section 7). Different treatment would need a new Product Owner decision.
- **Validation:** same Contest only; no duplicate participant score rows (CON-D23).
- **Data:** detection transient; no tie-group schema.
- **Acceptance:** reproducible; only adopted criteria; no arbitrary sorting to break a tie.
- **QA:** CON-QA-118–121.

### CTIE-F002 — Resolve ties and assign ranks
- **Purpose:** Apply the adopted rule and assign shared competition ranks to exact ties.
- **Actors:** system only. No staff manual tie resolution in v1 (CON-D19 defines a deterministic rule; HOD ranking authority is limited to finalisation — OWN-10.1). SUPER_ADMIN corrections act on scores with reason and audit (CON-D17), never on rank order directly.
- **Inputs:** ordered participant list from CTIE-F001.
- **Flow:** order by totalScore DESC, completedAt ASC → assign rank = 1 + number of participants strictly ahead → persist rank.
- **Data:** update ContestScoreRank.rank.
- **Edge:** exact score and time tie (shared rank); missing completedAt on a non-zero score (data error: do not finalise; investigate per Module 18); concurrent rank job (idempotent recompute); rejudge after resolution (recompute from run history, CON-D17).
- **Acceptance:** deterministic, repeatable; exact ties share rank 1, 1, 3; no manual override.
- **QA:** CON-QA-122–126.

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** The historical report says equal scores could receive arbitrary sequential ranks from database row order and reports no deterministic secondary tie-breaker/shared-rank policy. Do not reproduce arbitrary tie ordering. Target score precision, tie-break and shared ranks are adopted (CON-D19; OWN-2.10 S3). Legacy ELO (K=32, initial 1200, floor 100) is platform rating, not a tie-breaker; no ELO in v1 (CON-D27). Legacy top-three certificate selection belongs to Module 12, not target tie policy.

**Decision IDs:** CON-D15–19, D22–25, D27; OWN-2.10 S3/S9; OWN-10.1.
