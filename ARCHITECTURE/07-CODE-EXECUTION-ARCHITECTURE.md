# 07 — Code Submission and Judge0 Execution Architecture

**Status:** Target design aligned to the documented business flow. Exact M6/M7 states and schemas remain owner-controlled.

## 1. Responsibility split

- **Frontend:** captures code, language and context; displays submission lifecycle/result.
- **M6 Submission:** authorizes and owns submission parent, run/attempt lifecycle and execution request.
- **Worker:** orchestrates asynchronous execution and integrates with Judge0.
- **Judge0:** compiles/runs untrusted code under configured resource constraints.
- **M7 Evaluation:** owns testcase execution aggregation, deterministic verdict/result and SubmissionGraded after aggregate commit.
- **M8/M9/M11:** own lab, assessment and contest-specific outcomes using the evaluation result.
- **M13/M15/M16:** handle notification, audit and analytics according to their own contracts.

The browser must not call Judge0 directly or choose privileged execution limits.

## 2. End-to-end execution flow

```mermaid
sequenceDiagram
 participant S as Student browser
 participant API as Core API
 participant M6 as M6 Submission
 participant DB as Database
 participant Q as Queue
 participant W as Submission worker
 participant J as Judge0
 participant M7 as M7 Evaluation
 participant A as Lab/Assessment/Contest owner
 S->>API: Submit source, language and context
 API->>M6: Authenticated command
 M6->>M6: Validate membership, scope, eligibility and limits
 M6->>DB: Persist submission/run state
 M6->>Q: Dispatch approved processing intent
 API-->>S: Accepted + submission reference
 Q-->>W: Deliver job
 W->>DB: Reload canonical submission and pinned problem version
 W->>J: Execute using server-defined constraints
 J-->>W: Token/status/result
 W->>M7: Record testcase execution
 M7->>M7: Aggregate deterministically
 M7->>DB: Commit aggregate/verdict
 M7->>A: Approved result projection/contract
 A->>DB: Persist activity score/result
 S->>API: Read current submission/result
 API-->>S: Authoritative state
```

This sequence is conceptual. Exact transactions and integration calls must follow the adopted M6/M7 decisions and approved event contract.

## 3. Why workers are required

Code compilation/execution has variable latency and consumes CPU/memory. Keeping it in the HTTP request process can exhaust API concurrency and degrade login, courses, administration and other requests during submission bursts. A worker pool allows independent concurrency limits, scaling, retries and failure isolation.

## 4. Detailed pipeline

1. Authenticate and resolve active membership/context.
2. Check action permission, college/department/section/group scope and ownership.
3. Verify problem availability and pin the correct immutable problem version.
4. Validate language, source size, rate, attempt and activity-context rules.
5. Persist submission/run state under M6's approved transaction contract.
6. Persist/dispatch processing intent through the approved mechanism.
7. Worker reloads authoritative records; it never trusts client-supplied tenant IDs or limits.
8. Worker sends source and test input to Judge0 using server-selected language and resource limits.
9. Collect execution output safely; do not return hidden testcase input/expected output.
10. M7 aggregates testcase outcomes and separates processing failures from code verdicts.
11. M8/M9/M11 persist activity-specific results under their own rules.
12. Notification/audit/analytics process approved outputs.
13. Client reads persisted state; realtime events are hints, not source of truth.

## 5. Trust boundary

```mermaid
flowchart LR
 B[Untrusted browser] -->|validated request| API[Trusted API]
 API -->|authorized job reference| Q[Queue]
 Q --> W[Trusted worker]
 W -->|bounded execution request| J[Judge0 sandbox]
 J -->|untrusted output| W
 W -->|validated minimal outcome| M7[M7 evaluation]
 M7 --> DB[(Authoritative database)]
```

Controls:
- Treat source, stdin, stdout, stderr and compiler output as untrusted.
- Apply CPU, wall time, memory, process/thread, file-size and output limits.
- Disable arbitrary network access from executed code unless an explicit policy allows it.
- Keep Judge0 credentials server-side.
- Validate Judge0 callbacks/polling results and map them to the expected run.
- Do not indiscriminately log source code or hidden testcase information.
- Restrict worker-to-Judge0 network access.
- Enforce rate limits and per-tenant fairness.
- Never expose hidden testcase input/expected output to students.
- Treat Judge0 as execution infrastructure, not the authority for permissions, attempts, contest rules or scores.

## 6. Problem versioning

The cross-module review says M5 owns immutable ProblemVersion and M6 pins a version; M7 evaluates that exact snapshot. Before implementation, close the version identity/content, testcase version binding, hidden data access, published/archive behavior, limits snapshot and rejudge provenance. The source schema extract by itself is not a sufficient target specification.

## 7. Processing status is not verdict

Do not collapse queue/Judge0 infrastructure state into user-code verdicts. Worker timeout, Judge0 outage, incomplete testcase set or callback loss must not become Wrong Answer.

M6/M7 need distinct concepts for:
- submission/run processing lifecycle;
- Judge0 execution lifecycle;
- per-testcase outcome;
- aggregate verdict;
- recovery/rejudge status.

Exact enum names and transition graphs remain M6/M7 and M17/M18 decisions.

## 8. Retry and rejudge

Retry only under the adopted M6 policy. Preserve every run/attempt; do not overwrite historic execution evidence. Rejudge must be authorized, audited and tied to a known problem version and evaluator policy. Use stable run/event identities and idempotent result application.

## 9. Operational measurements

Monitor submission acceptance rate, queue depth/age, worker concurrency/restarts, Judge0 latency/error rate, execution duration, testcase aggregation latency, retry/dead-letter volume, result persistence failures and per-tenant fairness. Alert on queue backlog, Judge0 outage, worker crash loops and evaluation lag.

## 10. Required QA

- Unauthorized or cross-tenant users cannot submit/read another student's work.
- Client cannot raise time/memory/network limits.
- Hidden tests and expected outputs never leak.
- Judge0 timeout/outage is not a wrong-answer verdict.
- Duplicate job delivery cannot duplicate scoring.
- Partial testcase execution cannot publish final aggregate early.
- Rejudge preserves previous runs and requires permission.
- Queue backlog does not exhaust API resources.
- Worker restart recovers or safely marks work for recovery.
