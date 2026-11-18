# DEZOLVER — 11.2 Contest Submission

**Document ID:** CON-SUB-FS-001 | **Version:** 0.3 | **Status:** Detailed draft; CON-D05/06/11–14/24 adopted (Baseline 2026-11-11); OWN-1.8, OWN-8.4, OWN-8.9, OWN-10.2 and OWN-12.7 applied (2026-11-16)  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> Source facts, derived behavior, recommendations, and adopted decisions remain separate. Adopted decisions are cited by ID; see the [Module 11 decision log](../README.md#11-decision-log).

## Evidence and boundaries
Business Flow shows Contest Problem → Student participation → Code Submission → Judge0 → evaluation. Page mapping includes Contest, ContestProblem, ContestParticipant, Problem, CodeSubmission. CodeSubmission conceptual fields: problemId, studentId, language, code, judge0Token, verdict, executionTimeMs, memoryUsageKb, failedTestCaseIndex, stdout, stderr, submittedAt, startedAt, completedAt. Source schema lacks contestId/contestProblemId/participantId; the adopted target uses CodeSubmission `context=CONTEST`, `contextId=Contest.id` (CON-D12; SUBMIT-D07). Module 6 owns submission/Judge0; Module 7 owns evaluation.

## Permissions
Student submits as self and only when a registered participant of a LIVE Contest. Staff access follows RBAC and SUBMIT-D17 (Finance denied). Group membership does not authorize another Student’s code. Hidden testcase policy Modules 5–7.

### CSUB-F001 — View Contest Problem
- **Entry:** Contest detail/problem selector.
- **Inputs:** contestId, contestProblemId/problemId; Student auth context.
- **Flow:** validate Contest/Problem association, participation/eligibility, time and Problem visibility → retrieve the pinned ProblemVersion statement → display.
- **Rules:** Problem statements appear at contest start, not before (CON-D06). The pinned ProblemVersion is shown; later Problem edits are never silently adopted (CON-D11; OWN-8.9). Before the contest is complete, the pinned ProblemVersion is reachable only through the authorised contest, never through Practice, Course or Lab, enforced by backend APIs; after completion the HOD may publish the problem for Practice using the same immutable version, and historical contest submissions keep their original ProblemVersion (OWN-10.2; OWN-12.7). Hidden testcases are never exposed, during or after the contest (CON-D24).
- **Validation:** foreign Contest/Problem, missing association, nonparticipant, hidden/archived Problem, before startsAt.
- **Data:** read only.
- **Success:** permitted statement; no hidden testcase.
- **Acceptance:** linked Problem and authorization required; viewing does not permit submission.
- **QA:** CON-QA-059–063.

### CSUB-F002 — Submit code in Contest context
- **Status:** Adopted: CodeSubmission `context=CONTEST`, `contextId=Contest.id` (CON-D12).
- **Entry:** Contest Problem workspace → Submit.
- **Inputs:** contestId, contestProblemId/problemId, language (C++, Java, JavaScript, Python — OWN-2.3), code, loaded ProblemVersion (validated by backend; the Contest's pinned version is authoritative — OWN-8.4), Idempotency-Key; Student ID auth-derived. Module 6 owns submission contract.
- **Preconditions:** registered participant of a LIVE Contest; linked Problem; time before endsAt.
- **Flow:** submit → authorize Contest/participant/problem → check window (start inclusive, end exclusive) and Module 6 limits → validate using Module 6 → persist CodeSubmission with Contest context against the pinned ProblemVersion → dispatch evaluation → return submission status (HTTP 202).
- **Rules:** linkage CON-D12; Module 6 limits only: 10 accepted submissions/minute and 2 in-flight per Student, no extra attempt cap, reject at/after end (CON-D13; SUBMIT-D22); CPU/memory from pinned ProblemVersion/deployment ceiling, separate from the Contest wall-clock window (CON-D14); every submission is kept in history (OWN-2.10).
- **Validation:** nonparticipant, foreign problem, at/after endsAt, unsupported language, rate limit (HTTP 429), duplicate request (idempotent replay, OWN-3.7), Judge0 outage.
- **Data:** CodeSubmission → SubmissionRun → JudgeRun via Module 6 (SUBMIT-D06).
- **Success:** accepted/queued; evaluation remains pending. Result status is obtained by REST polling only (OWN-1.8).
- **Failure:** judge operational failure is never a wrong answer or zero (CON-D15; EVAL-D14); one automatic recovery run, then the Student may resubmit (OWN-8.3). Module 18.
- **Acceptance:** server validates contest context; no cross-contest contamination; pending and judge error distinct; submissions accepted before endsAt are evaluated even if evaluation finishes after end (CON-D17).
- **QA:** CON-QA-064–071.

### CSUB-F003 — View submission history/result
- **Entry:** Contest Problem → submission history.
- **Inputs:** contestId/submissionId; identity auth-derived.
- **Flow:** authorize Contest, submission, ownership → retrieve Module 6 record and Module 7 verdict → return allowed details.
- **Rules:** Student own-only; staff scope (SUBMIT-D17); Module 7 hidden-case masking: visible-case input/expected/actual/error output only, never hidden-case count, content or outputs (CON-D24; OWN-8.1).
- **Validation:** foreign submission/Student/Contest, pending evaluation.
- **Data:** read.
- **Failure/edge:** Judge pending/error, contest ended, rejudge/score update (rejudge creates a new run and recomputes the contest result — CON-D17).
- **Acceptance:** own record restriction; verdict visibility follows Modules 6/7; pending is not final.
- **QA:** CON-QA-072–076.

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** The old-code report says POST /events/:id/submissions was a stub and actual event submissions used POST /assessments/:id/submissions with metadata.eventId. This is historical Event behavior, not the target contract. Module 6 adopted one activity context per CodeSubmission: context=CONTEST, contextId=Contest.id, persisted as CodeSubmission → SubmissionRun → JudgeRun. Module 11 validates ContestParticipant, ContestProblem and schedule eligibility; Module 6 owns intake/Judge0; Module 7 owns evaluation. Do not retain the Assessment proxy. Raw old source was not independently inspected.

**Decision IDs:** CON-D05/06/11–14/17/24; SUBMIT-D06/D07/D17/D22; OWN-1.8, OWN-2.3, OWN-3.7, OWN-8.1, OWN-8.3, OWN-8.4, OWN-8.9, OWN-10.2, OWN-12.7.
