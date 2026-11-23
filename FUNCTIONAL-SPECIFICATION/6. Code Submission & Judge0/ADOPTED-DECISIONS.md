# Module 6 — Code Submission & Judge0: Adopted Decisions

**Document ID:** DEZ-SUBMIT-DECISIONS-006  
**Version:** 1.0  
**Status:** Adopted target product baseline  
**Architecture:** Option B — CodeSubmission + SubmissionRun + JudgeRun  
**Decision range:** SUBMIT-D01–SUBMIT-D33 (SUBMIT-D29–D31 added 2026-11-16; SUBMIT-D32–D33 added 2026-11-23)

Adopted by explicit user direction on 2026-11-07. Option B selected and recommended defaults applied to all remaining decisions. README Sections 25–29 are normative.

**2026-11-16 amendments:** rows changed by the [Product Decision Baseline Addendum 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), including its Section 11 follow-up resolutions (OWN-12.x), end with "(amended by OWN-x.y, 2026-11-16)"; new rows say "(added by …)". The Addendum takes precedence (OWN-1.12). Module 6 requirement and rule IDs formerly written `SUB-001`–`SUB-015`, `SUB-R01`–`SUB-R20` and `SUB-V01`–`SUB-V28` are now `SUBMIT-001`–`SUBMIT-015`, `SUBMIT-R01`–`SUBMIT-R20` and `SUBMIT-V01`–`SUBMIT-V31`, because the `SUB-` prefix belongs to Module 3 (R-C03).

**2026-11-23 amendments:** Addendum Section 12 adds SUBMIT-D32 (OWN-13.8) and SUBMIT-D33 (OWN-13.10). OWN-13.14 renumbers the duplicated validation IDs: README Section 8 keeps `SUBMIT-V01`–`SUBMIT-V15`; the Section 19 set formerly `SUBMIT-V01`–`SUBMIT-V15` is now `SUBMIT-V32`–`SUBMIT-V46`; new validation rows start at `SUBMIT-V47`.

| ID | Topic | Adopted decision |
|---|---|---|
| SUBMIT-D01 | Judge0 deployment | Deployment-neutral adapter with a configurable endpoint. **Official upstream Judge0 CE** (not Extra CE), pinned tested release. Public Judge0 CE only for early development with dummy, non-sensitive data; official Judge0 CE via Docker Compose on AWS EC2 is the production target, deployed, security-configured, load-tested and validated before any real College or Student data; no separate VPS path (OWN-1.5, OWN-2.8, OWN-12.2). Separate environments and secret-managed credentials (amended by OWN-1.5, OWN-2.8, OWN-12.2, 2026-11-16). |
| SUBMIT-D02 | API/auth/version | Official CE async submit/batch/token retrieval; base64 text; pin deployed version/config; server-side auth; individual POST fallback. |
| SUBMIT-D03 | Delivery | Durable async processing through a **PostgreSQL-backed submission queue** (`FOR UPDATE SKIP LOCKED`, renewable lease) and transactional PostgreSQL outbox; no SQS and no BullMQ (OWN-1.4, OWN-2.6). Server-side Judge0 polling by the worker; clients use **REST polling only** — no WebSocket or Socket.IO in v1 (OWN-1.8); no formal sync wait (amended by OWN-1.4, OWN-1.8, OWN-2.6, 2026-11-16). |
| SUBMIT-D04 | Language IDs | Module 6 owns the v1 language list: **C++, Java, JavaScript, Python** (keys `cpp`, `java`, `javascript`, `python` as used in the Demo Implementation Pack) (OWN-2.3). Stable DEZOLVER keys map to Judge0 language IDs and compiler versions read from `GET /languages` on the connected instance and stored in backend configuration, never hard-coded (OWN-2.8); pin per run. The language configuration also holds the time multiplier (OWN-8.6, OWN-12.9) and default starter-code template (OWN-8.8) (amended by OWN-2.3, OWN-2.8, 2026-11-16). |
| SUBMIT-D05 | Creation/state | Atomic parent + run 1 + attempt + outbox; HTTP 202 after commit; QUEUED initially, verdict null. |
| SUBMIT-D06 | Persistence | Option B: CodeSubmission parent, SubmissionRun per generation, JudgeRun per testcase/token. |
| SUBMIT-D07 | Activity | Exactly one PRACTICE/COURSE/LAB/ASSESSMENT/CONTEST; Practice contextId null; owner modules validate. Field names are `context` and `contextId`, as in the Target Schema Blueprint (R-C08; earlier drafts said `contextType`). |
| SUBMIT-D08 | Code validation | UTF-8 non-empty code; 100 KiB default configurable maximum; no custom stdin/compiler args v1. |
| SUBMIT-D09 | Attempts | Practice/Course no product cap; Lab/Assessment/Contest owner modules enforce limits; rate guard remains. Operational failures never consume an attempt and never count toward Lab or Assessment attempt limits (OWN-8.3) (amended by OWN-8.3, 2026-11-16). |
| SUBMIT-D10 | Idempotency | Required 16–128 printable ASCII key, valid **24 hours**, scoped to the Student and submission context. Same key + same payload within 24 h → original outcome, no new attempt; same key + different payload within 24 h → HTTP 409; after 24 h → treated as a new submission; expiry and concurrency handled safely (amended by OWN-3.7, 2026-11-16). |
| SUBMIT-D11 | Retries | Up to 3 pre-handoff retries with exponential backoff+jitter; after tokens persist, poll/reconcile only. |
| SUBMIT-D12 | Timeout/poll | Evaluation deadline **120 seconds counted from when a test case starts processing in Judge0**, plus a **15-minute hard cap from dispatch** for the whole run, then operational timeout. Queue waiting never counts as a Student time-limit failure. Dispatch, processing start, completion and timeout reason are recorded (OWN-8.2). These are operational deadlines, not CPU time (OWN-12.9). 1/2/4/5-second jittered polls (amended by OWN-8.2, OWN-12.9, 2026-11-16). |
| SUBMIT-D13 | State mapping | ProcessingStatus distinct from JudgeVerdict; deployed /statuses mapping; IDs 1/2 nonterminal. `MEMORY_LIMIT_EXCEEDED` is unused in v1 (OWN-2.10 S7) (amended by OWN-2.10, 2026-11-16). |
| SUBMIT-D14 | Infrastructure | Internal/unknown status, missing/duplicate tokens, partial batch, timeouts and worker failure are operational, never Wrong Answer/Runtime Error/TLE. Operational failures are classified separately; **one automatic recovery run** once Judge0 is healthy; if that also fails the Student may resubmit without consuming an attempt; no duplicate recovery (OWN-8.3). A run unresolved for more than 5 minutes is shown as **stale** — an operational indicator only (not failed, not cancelled, still recoverable), calculated from timestamps for display and not a stored status (OWN-9.6, OWN-12.12) (amended by OWN-8.3, OWN-9.6, OWN-12.12, 2026-11-16). |
| SUBMIT-D15 | Metrics | UTC. CPU limit = MIN(ProblemVersion base timeLimitMs × language multiplier, 15 s), base ≤ 5 s, sent to Judge0 in seconds; wall-time limit ≥ effective CPU limit and within Judge0 `MAX_WALL_TIME_LIMIT` (OWN-8.6, OWN-12.9). `memory_limit` = **256000 KB** for every submission and language (OWN-2.7; replaces the MiB × 1024 conversion). Judge0 output-file limit (`max_file_size`) ≥ 1024 KB aligned to the 1 MiB expected-output limit; oversized output rejected safely, never truncated (OWN-12.10). Max per-case metrics; failed index one-based display (amended by OWN-2.7, OWN-8.6, OWN-12.9, OWN-12.10, 2026-11-16). |
| SUBMIT-D16 | Output privacy | Visible feedback only; hidden details/count/order/outputs masked; 16 KiB default Student diagnostic cap. Student result screen contents follow Module 7 (OWN-8.1); during an Assessment only neutral statuses and permitted compiler errors are shown until result release (OWN-12.8) (amended by OWN-8.1, OWN-12.8, 2026-11-16). |
| SUBMIT-D17 | Permissions | Student own; HOD Department summary; Manager Section summary; SUPER_ADMIN raw audited; Finance denied; staff source hidden v1. |
| SUBMIT-D18 | Cancellation | Student cancel disabled; SUPER_ADMIN/Ops can cancel pre-handoff only. |
| SUBMIT-D19 | Retention | Retention defaults (OWN-11.2): source code and raw execution output — 3 years after graduation or final academic exit; scores and academic results — institutional academic records per law and policy; archived accounts — personal identifiers anonymised after 3 years unless a legal or institutional requirement prevents it. Colleges may lengthen with a documented reason; legal holds and statutory retention apply first; category-specific, enforceable and auditable; lawful erasure/anonymisation per OWN-11.1. Source/raw stored separately and encrypted; Student deactivation never cascade-deletes history (amended by OWN-11.2, 2026-11-16). |
| SUBMIT-D20 | Rejudge | SUPER_ADMIN+reason; rejudge request records requesting admin, mandatory reason and run history (OWN-2.6); new run on same ProblemVersion; preserve old runs; no new attempt; manual rejudge rejected while the run or its automatic recovery is active (OWN-8.3); score reconciliation explicit (amended by OWN-2.6, OWN-8.3, 2026-11-16). |
| SUBMIT-D21 | Scratchpad | Run Code/custom stdin/scratchpad deferred from v1. |
| SUBMIT-D22 | Rate/fairness | 10 accepted/minute and 2 in-flight/Student defaults; tenant quotas configurable. **Bounded execution concurrency; round-robin per College** when claiming submissions, **FIFO within a College**, skip Colleges with nothing pending, no weights in the pilot; extensible to weighted fair queuing later (OWN-3.4, OWN-12.15). Queue wait, Judge0 execution time and end-to-end latency measured separately; the p95 ≤ 15 s target is proven by load test (OWN-12.15) (amended by OWN-3.4, OWN-12.15, 2026-11-16). |
| SUBMIT-D23 | Security | TLS, encryption at rest, ID-only queue, no code/token/hidden data in logs/events; Judge0 credentials server-only. |
| SUBMIT-D24 | Events | Durable accepted/started/graded/failed/rejudge events; dedupe eventId/runId; payload excludes code/token/hidden data. |
| SUBMIT-D25 | Push/poll | DB authoritative; clients use **REST polling only**: 3-second polling backed off to 10 seconds; no WebSocket hint in v1 (OWN-1.8); Module 13 owns notices (amended by OWN-1.8, 2026-11-16). |
| SUBMIT-D26 | API | POST /api/v1/submissions + Idempotency-Key; body carries the ProblemVersion the client loaded, validated server-side (SUBMIT-D29); 202 after commit; safe GET detail/history (polled by clients); SUPER_ADMIN rejudge (amended by OWN-8.4, 2026-11-16). |
| SUBMIT-D27 | Activity owners | Course Module 4; Lab Module 8 (+Group Module 10); Assessment Module 9; Contest Module 11; Practice Module 5. |
| SUBMIT-D28 | Attempt atomicity | Atomic per Student+Problem+context; owner caps; replay no extra attempt; rejudge is not an attempt. |
| SUBMIT-D29 | Loaded ProblemVersion validation | The client sends the ProblemVersion it loaded; the backend validates it. Practice/Course: if the Problem was republished since loading → HTTP 409 "Problem updated, please reload." Lab/Assessment/Contest: the activity's pinned version is authoritative. Never grade against a version the Student was not assigned; never trust an arbitrary client version (added by OWN-8.4, 2026-11-16). |
| SUBMIT-D30 | Starter-code templates | Default starter-code template per language on the language configuration (Java uses `public class Main`); loaded when the Student picks a language; Student edits never change the template; no per-Problem starter code in v1 (added by OWN-8.8, 2026-11-16). |
| SUBMIT-D31 | Plagiarism / similarity | Plagiarism and similarity detection are out of scope for v1: no detection, flags or penalties. A future feature needs its own Product Owner decision (added by OWN-8.10, 2026-11-16). |
| SUBMIT-D32 | Judge0 cleanup | Temporary execution data on the Judge0 server is deleted **only after the results are safely persisted** in DEZOLVER (the JudgeRun result is committed), through an authorised delete call (requires `ENABLE_SUBMISSION_DELETE` on the instance; delete authorisation held server-side). **Fallback cleanup** removes Judge0 data of failed or interrupted executions once the run is terminal in DEZOLVER; tokens of a run still being polled, reconciled or recovered are never deleted. Cleanup failures are retried and never change a result. DEZOLVER's own retention (SUBMIT-D19) is unaffected (added by OWN-13.8, 2026-11-23). |
| SUBMIT-D33 | Idempotency and optimistic concurrency | **Mandatory idempotency for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations.** In Module 6: submissions (SUBMIT-D10, unchanged), SUPER_ADMIN rejudge requests and privileged pre-handoff cancellation (same key + same payload → original outcome; same key + different payload → HTTP 409). **Optimistic concurrency** (version check, HTTP 409 on stale) for ordinary updates such as the language configuration. Consistent with ERR-D02/D05/D06; extends OWN-3.7 (added by OWN-13.10, 2026-11-23). |

## Source reconciliation
- Business Flow original/v2 shows Course/Problem, Lab/Problem and Contest/Problem Submit flows through DEZOLVER/Judge0.
- Page–DB Mapping associates CodeSubmission with HOD/Manager pages and Student Assignments, My Labs, Practice Problems, Contests and My Courses; it is not a full API permission matrix.
- RBAC grants SUPER_ADMIN View/Manage, HOD View, Manager View*, Student Create/View-own; Finance has no Code Submission grant.
- Conceptual schema has one parent judge0Token and no context/per-testcase token model.
- Legacy audit reports Assessment-bound submissions and per-testcase judge runs; it is not canonical target persistence.
- Module 5 owns immutable ProblemVersion/language/runtime; Module 7 owns testcase evaluation.
- Official Judge0 CE docs describe async tokenized submit, batch create/retrieve and language/status/config endpoints; documented v1.13.1. Deployed version/config must be verified.

## Architecture
One CodeSubmission represents one Student formal submission with one immutable ProblemVersion and one context. Each execution is a SubmissionRun; each testcase execution is a JudgeRun with its own token. Rejudge creates a new run and preserves prior history without incrementing Student attempt.

## Engineering gates
1. Add parent context/version/attempt/processing/idempotency fields and SubmissionRun/JudgeRun/outbox/idempotency structures on the PostgreSQL-backed queue (OWN-1.4).
2. Backfill old single-token rows only when testcase correlation is proven.
3. Implement atomic attempts, outbox and idempotency.
4. Pin Judge0 adapter/version/status/language/config.
5. Integrate Module 7 immutable testcase snapshots and result aggregation.
6. Integrate activity authorization Modules 4/8/9/10/11.
7. Integrate Modules 17/18/13/15.
8. Implement Judge0 cleanup after persistence plus fallback cleanup (SUBMIT-D32) and the OWN-13.10 idempotency/optimistic-concurrency rules (SUBMIT-D33).
9. Execute 199 QA cases plus load (OWN-12.15)/security/fault-injection testing.

**Approval boundary:** all 33 product decisions are adopted (several amended 2026-11-16; SUBMIT-D32/D33 added 2026-11-23). Schema, runtime, deployed Judge0 verification, integrations and QA execution remain incomplete pending evidence.