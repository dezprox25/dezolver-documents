# DEZOLVER — 11.4 Contest Penalty

**Document ID:** CON-PEN-FS-001 | **Version:** 0.3 | **Status:** **Not applicable in v1** — no wrong-attempt penalty (CON-D16, Baseline 2026-11-11; OWN-2.10 S9, 2026-11-16). Retained for traceability.  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> This submodule is kept so that its function and QA identifiers remain traceable. No penalty behaviour is built in v1.

## Adopted decision
- **CON-D16 (Baseline 2026-11-11):** no ICPC wrong-attempt penalty in v1; `penaltyTime` unused; wrong attempts do not reduce score.
- **OWN-2.10 S9 (2026-11-16):** no negative marks or wrong-attempt penalty in v1. Ranking uses total best scores, then the tie-break (11.5, 11.6).
- `ContestScoreRank.penaltyTime` is not written, displayed or used for ranking in v1. Whether to keep or drop the column is a schema item for the Schema Migration Register.
- The per-problem contest result keeps `wrongAttemptCount` for display only (OWN-2.10 S4); it never affects score or rank in v1.
- A wrong-attempt tie-breaker or ICPC-style penalty is a possible v2 item (BUILD-READINESS/03 S9) and needs a new Product Owner decision.

## Evidence
ContestScoreRank.penaltyTime integer is in schema. No penalty unit, formula, event history, or penalty configuration is source-confirmed.

### CPEN-F001 — Calculate penalty
- **Status:** **Not applicable in v1 (CON-D16).** No penalty is calculated. Wrong-answer, compile-error and runtime-error outcomes reduce nothing; they simply do not raise the best score.
- **QA:** CON-QA-093–098 (not applicable in v1; see QA file).

### CPEN-F002 — Recompute/reconcile penalty
- **Status:** **Not applicable in v1 (CON-D16).** Rejudge and corrections recompute only the per-problem result, totalScore and rank (11.3 CSCORE-F003; 11.5 CRANK-F001).
- **QA:** CON-QA-099–102 (not applicable in v1; see QA file).

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** The historical report says no ICPC penalty engine, wrong-attempt counter or cumulative solve-time tracker existed, despite a frontend wrongAttemptPenaltyMinutes type. Target ContestScoreRank.penaltyTime is unused in v1 (CON-D16). Do not assume 20-minute penalties or another contest convention. Raw old source was not independently fetched.

**Decision IDs:** CON-D16; OWN-2.10 S4/S9.
