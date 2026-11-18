# Suggestions: Contest Ranking and Judge0 Results

**Status:** PROPOSAL — not adopted. Part of [Build Readiness](README.md); referenced from the [Document Readiness Review](02-DOCUMENT-READINESS-REVIEW.md) Section 7. Nothing in this file changes an adopted decision. Each suggestion needs Product Owner approval before the affected module documents, demo pack or schema are updated.
**Date:** 16 November 2026
**Sources:** [Product Decision Baseline (11 Nov 2026)](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md), [Module 7 Adopted Decisions](../FUNCTIONAL-SPECIFICATION/7.%20Test%20Case%20Evaluation/ADOPTED-DECISIONS.md), [Module 11 Contests](../FUNCTIONAL-SPECIFICATION/11.%20Contests/README.md), [Demo Implementation Pack](../IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md), [Judge0 CE v1.13.1 API documentation](https://ce.judge0.com/).

---

## 1. Summary

The adopted contest ranking is **score first, then the time the final score was reached**. This is the same model used by ICPC, Codeforces, LeetCode contests and HackerRank.

- Time and memory from Judge0 decide whether each test case passes. They are **not** ranking criteria.
- All Judge0 details should still be **stored** for feedback, audit and recalculation.
- Eight gaps or contradictions need a decision or a fix before development (Section 6).

---

## 2. What Judge0 returns

Judge0 has no concept of a "test case". One Judge0 submission is one program run with one input. DEZOLVER sends one Judge0 submission per test case, or all of them in a single batch call, and combines the results itself.

### 2.1 Fields sent per test case

| Field | Purpose in DEZOLVER |
|---|---|
| `source_code` | Student code |
| `language_id` | From the `supported_language` table; verify against `GET /languages` |
| `stdin` | Test case input |
| `expected_output` | Test case answer; Judge0 compares it with the output and returns Accepted or Wrong Answer |
| `cpu_time_limit` | From ProblemVersion; ms converted to seconds |
| `memory_limit` | From ProblemVersion; MiB converted to KB, capped by the server maximum |
| `wall_time_limit`, `stack_limit`, `max_file_size`, `max_processes_and_or_threads` | Sandbox limits; use server defaults unless a decision says otherwise |

### 2.2 Fields returned per test case

| Field | Meaning | Stored in `judge_run` | Shown to Student |
|---|---|---|---|
| `status` (`id`, `description`) | Verdict | ✅ | Visible cases only |
| `stdout` | Program output | ✅ | Visible cases only |
| `stderr` | Error output | ✅ | Visible cases only |
| `compile_output` | Compiler errors | ✅ (or on `submission_run`) | ✅ (compilation is not case-specific) |
| `message` | Sandbox or Judge0 message | ✅ | ❌ |
| `time` | CPU time in seconds | ✅ (`execution_time_ms`) | Visible cases, or as a total |
| `wall_time` | Elapsed real time in seconds | Optional | ❌ |
| `memory` | Memory used in KB | ✅ (`memory_usage_kb`) | Visible cases, or as a total |
| `exit_code`, `exit_signal` | Process exit information | ✅ | ❌ |
| `token` | Judge0 submission ID | ✅ | ❌ never |
| `created_at`, `finished_at` | Judge0 timestamps | Optional | ❌ |

By default `GET /submissions/{token}` returns only `stdout, time, memory, stderr, token, compile_output, message, status`. Request more fields with `?fields=...`.

### 2.3 Judge0 status IDs and their DEZOLVER meaning

| ID | Judge0 status | DEZOLVER treatment |
|---|---|---|
| 1, 2 | In Queue, Processing | Not finished; keep polling |
| 3 | Accepted | Test case **passed** |
| 4 | Wrong Answer | Test case failed |
| 5 | Time Limit Exceeded | Test case failed |
| 6 | Compilation Error | Test case failed |
| 7–12 | Runtime Error (SIGSEGV, SIGXFSZ, SIGFPE, SIGABRT, NZEC, Other) | Test case failed |
| 13 | Internal Error | **Operational failure.** The run is FAILED with a null score; never Wrong Answer or 0 (EVAL-D14) |
| 14 | Exec Format Error | **Operational failure** (same as 13) |

There is **no Memory Limit Exceeded status** in Judge0 CE v1.13.1 (EVAL-D13). A program over the memory limit normally returns a Runtime Error (7 or 11).

---

## 3. What the documents already say about scoring and ranking

| Topic | Adopted rule | Decision |
|---|---|---|
| Where ranking exists | Per Contest only. No global leaderboard, no ELO rating in v1. Labs and Assessments have scores, not ranks. | CON-D18, CON-D27, ANA-D12, LAB-D18 |
| Test case pass/fail | Status 3 = pass; 4, 5, 6 and 7–12 = fail | EVAL-D13 |
| Operational failures | Status 13/14, timeout or missing token → run FAILED, null score, excluded | EVAL-D14 |
| Test case weight | All equal, hidden and visible alike; no weights in v1 | EVAL-D10 |
| Output comparison | Judge0 built-in comparator only; no app-side normalisation or custom checker | EVAL-D15, EVAL-D16 |
| Submission percent | `Math.round(100 × passed / total)`, a whole number | EVAL-D18 |
| Problem score | `pointsWeight × evaluationPercent / 100`, rounded to 2 decimals | CON-D15 |
| Attempts | Unlimited; 10 accepted submissions per minute and 2 in flight per Student | CON-D13 |
| Wrong attempts | No penalty in v1; `penaltyTime` unused | CON-D16 |
| Rank order | Total score descending → earliest time the final score was reached → exact ties share a competition rank (1, 1, 3) | CON-D19 |
| Live vs final | Live leaderboard is labelled provisional. Standings are final only after the contest ends and every in-window run has finished. Rejudge recalculates. | CON-D17, CON-D18 |
| Leaderboard refresh | REST polling, 3 seconds backing off to 10 seconds; no WebSocket | CON-D28 |
| Student visibility | Score, rank and visible-case feedback only; hidden test cases are never exposed | CON-D24, EVAL-D05, EVAL-D12 |

### 3.1 Which details affect the rank

| Detail | Affects rank? | Reason |
|---|---|---|
| Pass/fail per test case | ✅ Yes | Gives passed ÷ total → percent → problem score |
| Total number of test cases | ✅ Yes | Denominator of the percent |
| Time the final score was reached | ✅ Yes | Tie-breaker (CON-D19) |
| Number of attempts | ❌ No | No penalty in v1 (CON-D16) |
| Execution time and memory | ❌ No | They only decide Time Limit or Runtime Error, which fail the case |
| `stdout`, `stderr`, compile output | ❌ No | Feedback only |
| Operational failures (13/14, timeouts) | ❌ No | Ignored; not counted as 0 |

---

## 4. Ranking calculation, step by step

```text
1. For each completed run:
     passed  = number of test cases with Judge0 status 3
     total   = number of test cases in the pinned ProblemVersion
     percent = round(100 × passed / total)              -- see Suggestion S2 for rounding

2. For each Contest problem:
     problemScore = pointsWeight × percent / 100        -- 2 decimals (CON-D15)
     use the counted attempt per Student                -- see Suggestion S1 (best attempt)

3. For each participant:
     totalScore = Σ problemScore over all Contest problems
     reachedAt  = time totalScore first reached its current value   -- see Suggestion S3

4. Rank:
     ORDER BY totalScore DESC, reachedAt ASC
     exact ties on both values share a rank; the next rank is skipped (1, 1, 3)
```

### 4.1 Worked example

Problem A is worth 100 points and has 4 test cases. Problem B is worth 200 points and has 5 test cases.

| Student | A passed | A score | B passed | B score | Total | Final score reached at | Rank |
|---|---|---|---|---|---|---|---|
| Meena | 2/4 = 50% | 50.00 | 5/5 = 100% | 200.00 | **250.00** | 10:50 | **1** |
| Ravi | 4/4 = 100% | 100.00 | 3/5 = 60% | 120.00 | **220.00** | 10:35 | **2** |
| Asha | 4/4 | 100.00 | 3/5 | 120.00 | **220.00** | 10:42:17 | **3** |
| Kiran | 4/4 | 100.00 | 3/5 | 120.00 | **220.00** | 10:42:17 | **3** (exact tie) |
| Dev | 4/4 | 100.00 | 2/5 = 40% | 80.00 | **180.00** | 10:20 | **5** (rank 4 skipped) |

- Ravi ranks above Asha on the same score because he reached it earlier.
- A Dev run that failed with Judge0 status 13 would be ignored, not scored as 0.

---

## 5. Recommendation: store everything, rank by score and time only

### 5.1 Why time and memory should not be ranking criteria

1. **Language bias.** The same correct solution may take about 0.01 s and 1 MB in C++ and about 0.05 s and 10 MB in Python. Java needs 30+ MB for the JVM alone. Ranking by them rewards the language choice, not the solution.
2. **Measurements are noisy.** The same code can report different times on each run, depending on server load and which worker ran it. Identical solutions could get different ranks.
3. **Rejudge instability.** A rejudge produces new timings and could reshuffle the leaderboard even when every verdict is unchanged.
4. **It rewards the wrong thing.** Students would spend contest time on micro-optimisation instead of solving problems.
5. **Industry practice.** ICPC, Codeforces, LeetCode contests and HackerRank rank by score and solve time, not by runtime or memory.

Time and memory still matter, because exceeding a limit fails the test case.

### 5.2 Proposed ranking model

| Order | Rule | Status |
|---|---|---|
| 1 | Total score, highest first | Adopted (CON-D19) |
| 2 | Earliest time the final score was reached | Adopted (CON-D19) |
| 3 | Fewer wrong attempts | **Optional v2**; requires CON-D16 to change |
| 4 | Still tied → shared rank (1, 1, 3) | Adopted (CON-D19) |
| — | Execution time and memory | **Displayed only**, e.g. a "fastest solution" badge per problem; never ranked |

If time or memory must count, the only defensible place is as a final tie-breaker after rows 1–3, comparing only Students who used the same language. This is not recommended: it adds complexity for little benefit.

---

## 6. Suggestions requiring a decision or fix

| ID | Suggestion | Current state | Recommended option | Affected documents |
|---|---|---|---|---|
| **S1** | Decide which attempt counts per contest problem | Undecided: best/latest/first still "TBD" in 11.3 and CON-QA-084; CON-D15 is silent | **Best attempt** (highest score; on equal scores the earliest). Matches LAB-D18 and fits the CON-D19 tie-break. | [11.3 Contest Scoring](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.3%20Contest%20Scoring/README.md), Module 11 QA, Baseline CON-D15 |
| **S2** | Settle the percent rounding conflict | EVAL-D18 uses a whole number; demo pack line 74 and schema `numeric(5,2)` use 2 decimals. With 2 of 3 passed: 67 vs 66.67. | **2 decimals** everywhere; update EVAL-D18 to match. | [Module 7 Adopted Decisions](../FUNCTIONAL-SPECIFICATION/7.%20Test%20Case%20Evaluation/ADOPTED-DECISIONS.md), [Demo pack](../IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md) |
| **S3** | Define the tie-break timestamp | CON-D19 says "time final score first achieved" but does not say whose clock | **Student's submission time** (`code_submission.submitted_at`), so a slow Judge0 queue does not lower a rank. Store it in `ContestScoreRank.completedAt`. | Baseline CON-D19, [11.6 Contest Tie Breaking](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.6%20Contest%20Tie%20Breaking/README.md) |
| **S4** | Add a per-problem contest result record | `ContestScoreRank` holds only the total; 11.3 notes "no per-problem score record" | New entity, one row per participant per contest problem (Section 7) | Module 11, Target Schema Blueprint, Schema Migration Register |
| **S5** | Remove stale "TBD" text in contest sub-documents | 11.4 keeps the penalty "TBD"; 11.6 calls tie-breaking "entirely unresolved"; CON-QA-093–102 and CON-QA-121 still expect TBD behaviour | Rewrite to match CON-D16 and CON-D19 | [11.4 Contest Penalty](../FUNCTIONAL-SPECIFICATION/11.%20Contests/11.4%20Contest%20Penalty/README.md), 11.6, Module 11 QA |
| **S6** | Fix the demo memory limit | Demo pack converts 256 MiB to `memory_limit = 262144` KB. **Correction (17 Nov 2026):** the API documentation's example `/config_info` shows `max_memory_limit` 256000 KB, but the shipped Judge0 CE v1.13.1 `judge0.conf` defaults to 512000 KB. So 262144 KB is rejected only if the server maximum is 256000; the real value must be read from the deployed `GET /config_info` and set explicitly. | Use **256000 KB**, or raise `MAX_MEMORY_LIMIT` in `judge0.conf`, and confirm with `GET /config_info` | Demo pack, `supported_language` defaults |
| **S7** | Handle the missing Memory Limit Exceeded status | Demo schema enum `judge_verdict` includes `MEMORY_LIMIT_EXCEEDED`; Judge0 never returns it | Keep the value unused in v1, or derive it only under a documented rule (e.g. runtime error with memory at the limit) that the deployment verifies (EVAL-D03) | `001_demo_schema.sql`, Module 7 |
| **S8** | Add a Judge0 server configuration section | Infrastructure docs do not cover these settings (Section 8) | Add the settings in Section 8 to the provisioning checklist | [STARTER-INFRASTRUCTURE/06](../STARTER-INFRASTRUCTURE/06-CACHE-QUEUES-AND-JUDGE0.md), [08 Provisioning Checklist](../STARTER-INFRASTRUCTURE/08-PROVISIONING-CHECKLIST.md) |
| **S9** *(optional, v2)* | Wrong-attempt tie-breaker or penalty | CON-D16: no penalty in v1 | Later: fewer wrong attempts as a tie-breaker after time, or an ICPC-style penalty (e.g. +5 minutes per wrong attempt on solved problems) | Baseline CON-D16, 11.4 |

---

## 7. Proposed per-problem contest result entity (S4)

Conceptual only; names follow the target schema style.

| Field | Type | Purpose |
|---|---|---|
| `id` | uuid | Primary key |
| `contestId`, `contestProblemId`, `studentId` | uuid | Unique together |
| `bestScore` | decimal(7,2) | Counted problem score (S1) |
| `bestEvaluationPercent` | decimal(5,2) | Percent behind `bestScore` |
| `bestSubmissionRunId` | uuid | Run that produced the counted score |
| `bestAchievedAt` | timestamptz | Submission time of that run (S3) |
| `attemptCount` | integer | All accepted attempts on this problem |
| `wrongAttemptCount` | integer | Completed attempts below full marks; for display and a future S9 |
| `bestMaxTimeMs`, `bestMaxMemoryKb` | integer | From the counted run; display only, never ranked |
| `updatedAt` | timestamptz | Last recalculation |

Rules:
- Update only from completed SubmissionRuns. Operational failures leave the row unchanged.
- A rejudge recalculates the row from run history and then recalculates `ContestScoreRank`.
- `ContestScoreRank.totalScore` = sum of `bestScore`; `completedAt` = latest `bestAchievedAt` among the problems that make up the total.
- Students see only their own row; staff see rows within their scope (CON-D24).

---

## 8. Judge0 server configuration to document (S8)

From the Judge0 CE v1.13.1 configuration reference (`judge0.conf` and `GET /config_info`).

| Setting | Judge0 default | Recommended for DEZOLVER | Reason |
|---|---|---|---|
| `ENABLE_NETWORK` / `ALLOW_ENABLE_NETWORK` | API docs table: `true` / `true`; shipped v1.13.1 `judge0.conf`: `ENABLE_NETWORK=false`. **Set explicitly; confirm with `GET /config_info`** | **`false` / `false`** | Student code must not reach the internet |
| `MAX_MEMORY_LIMIT` | API docs table: 256000 KB; shipped v1.13.1 `judge0.conf`: 512000 KB. **Set explicitly; confirm with `GET /config_info`** | ≥ 256000 (OWN-2.7 per-submission limit is 256000 KB) | See S6 (corrected 17 Nov 2026) |
| `MEMORY_LIMIT` | 128000 KB | Sent per submission from ProblemVersion | The limit applies to address space; test Java separately because the JVM reserves extra memory |
| `MAX_QUEUE_SIZE` | 100 | Size for peak load; the DEZOLVER worker must throttle and retry on HTTP **503** | One test case = one Judge0 submission; 25 Students × 5 cases = 125 > 100 |
| `ENABLE_WAIT_RESULT` | `true` | `false` | DEZOLVER polls tokens asynchronously; synchronous waiting does not scale |
| `ENABLE_COMPILER_OPTIONS`, `ENABLE_COMMAND_LINE_ARGUMENTS` | `true` | `false` unless a decision needs them | Reduces attack surface |
| `ENABLE_SUBMISSION_DELETE` | `false` | Consider `true`, and delete after DEZOLVER stores the result | Judge0 otherwise keeps hidden test input and expected output; anyone with a token can read them with `?fields=*` |
| Authentication (`X-Auth-Token`, `X-Auth-User`) | Off | **On**; tokens held only by the DEZOLVER backend in the secrets store | Prevents direct access to submissions and test data |
| Network exposure | — | Private network only; no public endpoint | Same reason as above |
| Public `ce.judge0.com` | — | Dummy data only, never real hidden test cases | Tokens and stored data are outside DEZOLVER control |

Health and verification endpoints for monitoring and provisioning:

| Endpoint | Use |
|---|---|
| `GET /workers` | Queue size and idle, busy and failed workers; monitoring and throttling |
| `GET /version`, `GET /isolate` | Confirm Judge0 1.13.1 and the sandbox version |
| `GET /languages` | Confirm language IDs before go-live (already required by the demo pack) |
| `GET /config_info` | Confirm network, memory and queue settings took effect |
| `GET /statuses` | Confirm the status ID table in Section 2.3 |

---

## 9. Decisions requested from the Product Owner

1. **S1:** Best attempt counts per contest problem? *(Recommended: yes)*
2. **S2:** Percent stored with 2 decimals everywhere, with EVAL-D18 updated? *(Recommended: yes)*
3. **S3:** Tie-break uses the Student's submission time? *(Recommended: yes)*
4. **S4:** Add the per-problem contest result entity? *(Recommended: yes)*
5. **S9:** Keep "no wrong-attempt penalty" for v1, and revisit in v2? *(Recommended: yes)*

Once approved, apply the changes to the Product Decision Baseline, then to Modules 7 and 11, the demo pack, the demo schema and the starter infrastructure, and record schema changes in the Schema Migration Register.
