# Module 7 — Test Case Evaluation: Adopted Decisions

**Document ID:** DEZ-EVAL-DECISIONS-007  
**Version:** 1.0  
**Status:** Adopted target product baseline  
**Decision range:** EVAL-D01–EVAL-D28 (EVAL-D28 added 2026-11-16)  
**Cross-module basis:** Module 5 ProblemVersion/TestCase policy; Module 6 Option B architecture.

Adopted by explicit user direction to proceed using the established recommended-default approach. Earlier source/legacy audit descriptions remain historical evidence unless repeated as adopted target rules. README Sections 30–33 are normative.

**2026-11-16 amendments:** rows changed by the [Product Decision Baseline Addendum 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), including its Section 11 resolutions (OWN-12.x), end with "(amended by OWN-x.y, 2026-11-16)"; the new row says "(added by …)". The Addendum takes precedence (OWN-1.12).

**2026-11-23 amendment:** Addendum Section 12 confirms round half up for all 2-decimal values (OWN-13.13); EVAL-D18 is marked accordingly.

| ID | Topic | Adopted decision |
|---|---|---|
| EVAL-D01 | Evaluation contexts | One engine for PRACTICE, COURSE, LAB, ASSESSMENT and CONTEST; owner modules validate association, membership, windows and attempts. |
| EVAL-D02 | Partial credit by context | Problem-level percentage is consistent; activity owners map it to max score, pass threshold, penalty or rank. |
| EVAL-D03 | Verdict precedence | Completed outcomes use source-intended TLE > MLE > CE > RE > WA regardless of array order. `MEMORY_LIMIT_EXCEEDED` is unused in v1 (OWN-2.10 S7), so the effective v1 order is TLE > CE > RE > WA (amended by OWN-2.10, 2026-11-16). |
| EVAL-D04 | PARTIAL verdict | No PARTIAL enum in v1; numeric score carries partial credit. |
| EVAL-D05 | Hidden feedback | Hidden cases count toward grading but no per-case outcome/status/count/order/ordinal/runtime/memory/data is Student-visible. Student result screen contents are fixed by EVAL-D28 (OWN-8.1, OWN-12.8) (amended by OWN-8.1, 2026-11-16). |
| EVAL-D06 | Staff raw access | HOD/Manager summary-only; SUPER_ADMIN raw access audited; Student own safe view; Finance denied. |
| EVAL-D07 | Rejudge authority | SUPER_ADMIN only; reason/audit required; new SubmissionRun under same parent; no new Student attempt. |
| EVAL-D08 | Historical grading history | Append-only SubmissionRun/JudgeRun history; no overwrite; failed rerun does not erase last completed grade. |
| EVAL-D09 | Testcase set and empty set | Use complete ordered snapshot from pinned ProblemVersion; missing/empty set is configuration failure. |
| EVAL-D10 | Schema, visibility and weight | Module 5 TestCase stable ID, ProblemVersion, input, expectedOutput, isHidden and orderIndex. No weight/isSample in v1; equal weighting. |
| EVAL-D11 | Identity/order/index | Stable testcase ID canonical; orderIndex zero-based unique contiguous; visible ordinal one-based; failedTestCaseIndex derived only. |
| EVAL-D12 | Hidden masking | Mask hidden fields/status/count/order/pass/fail/timing/diagnostics across REST, events, exports, logs and errors (no WebSocket channel in v1 — OWN-1.8). Unknown visibility hidden (amended by OWN-1.8, 2026-11-16). |
| EVAL-D13 | Judge0 status mapping | Use deployed /statuses and pinned CE version/config. CE v1.13.1 IDs 7–12 Runtime Error variants, 13 Internal Error, 14 Exec Format Error; no dedicated MLE, and `MEMORY_LIMIT_EXCEEDED` is never produced in v1 (OWN-2.10 S7) (amended by OWN-2.10, 2026-11-16). |
| EVAL-D14 | Infrastructure failures | Internal/unknown status, partial/missing/duplicate token, timeout, worker error or incomplete set is FAILED/recoverable with null verdict/score; never WA/RE/TLE. One automatic recovery run once Judge0 is healthy; if it also fails the Student may resubmit without consuming an attempt (OWN-8.3). A run unresolved > 5 minutes is shown as stale — a display indicator calculated from timestamps, not a stored status (OWN-9.6, OWN-12.12) (amended by OWN-8.3, OWN-12.12, 2026-11-16). |
| EVAL-D15 | Comparator | Judge0 built-in expected_output comparator only. No app normalization, float tolerance or custom checker. Golden-test whitespace; empty strings valid. |
| EVAL-D16 | Custom checker | No custom comparator/checker/interactive checker in v1. |
| EVAL-D17 | Resource limits | Per-testcase limits from ProblemVersion and the Module 6 language configuration: CPU = MIN(base × language multiplier, 15 s), base ≤ 5 s, sent in seconds (OWN-8.6, OWN-12.9); memory 256000 KB for every language (OWN-2.7). Judge0 output-file limit ≥ 1024 KB for 1 MiB expected outputs; oversized output rejected safely, never truncated and treated as valid (OWN-12.10). Assessment duration is not CPU time (amended by OWN-2.7, OWN-8.6, OWN-12.9, OWN-12.10, 2026-11-16). |
| EVAL-D18 | Score | Complete runs: scorePercent = 100 × passed / total computed from exact counts, rounded once to **2 decimal places** (half-up, the convention of LAB-D08/ASMT-D21; e.g. 2 of 3 → 66.67), all cases equal. The stored 2-decimal value is the official value; no extra precision column; contest totals are built from the stored problem scores (OWN-2.9, OWN-12.11). Integer rounding is withdrawn. Incomplete/operational failure has null score (amended by OWN-2.9, OWN-12.11, 2026-11-16). **Round half up** applies to every 2-decimal value (e.g. 1 of 32 → 3.125 → 3.13, not 3.12); compute from the exact integer counts so that binary floating-point error cannot change the rounding (amended by OWN-13.13, 2026-11-23). |
| EVAL-D19 | Recovery/cancellation | Modules 6/17/18: durable async PostgreSQL-backed queue (OWN-1.4); 3 pre-handoff retries; evaluation deadline 120 s from Judge0 processing start per test case plus a 15-minute hard cap from dispatch, queue wait never counted (OWN-8.2); jittered 1/2/4/5s polling; poll existing tokens; one automatic recovery run (OWN-8.3); privileged pre-handoff cancellation only (amended by OWN-1.4, OWN-8.2, OWN-8.3, 2026-11-16). |
| EVAL-D20 | Version snapshot | Submission and every run bind immutable ProblemVersion at acceptance; rejudge uses original; current edits do not affect old runs. |
| EVAL-D21 | Persistence | Module 6 Option B CodeSubmission → SubmissionRun → JudgeRun; one JudgeRun/token per testcase; no legacy Assessment-only tables. |
| EVAL-D22 | Grading event | Emit SubmissionGraded after aggregate commit; safe IDs/context/version/run/summary; dedupe eventId/runId. |
| EVAL-D23 | Retention | Retention defaults per OWN-11.2 (source code and raw execution output 3 years after graduation or final academic exit; scores/results as institutional academic records per law and policy; archived-account identifiers anonymised after 3 years unless prevented by legal/institutional requirement; Colleges may lengthen; legal holds first). Source/raw separately retained/encrypted (amended by OWN-11.2, 2026-11-16). |
| EVAL-D24 | Raw payload | Do not persist full Judge0 HTTP body by default; normalized allowlisted fields/protected outputs only; raw access SUPER_ADMIN-only/audited. |
| EVAL-D25 | Output limits | Student diagnostics 16 KiB/field (OWN-8.1); protected raw output 64 KiB default configurable; mark display truncation; mask hidden diagnostics first. Display caps never change grading: program output over the application output cap is rejected safely and never silently truncated and treated as valid (OWN-12.10) (amended by OWN-8.1, OWN-12.10, 2026-11-16). |
| EVAL-D26 | Audit | Module 15 audits raw reads/rejudge/corrections; Module 5 audits testcase/version edits; no hidden data in metadata. |
| EVAL-D27 | Monitoring | Monitor queue/run age, pending tokens, partial batch, retry exhaustion, Judge0 errors/latency, worker heartbeat and unknown statuses; telemetry excludes source/token/hidden data. |
| EVAL-D28 | Student result screen | Overall verdict and score % (2 decimals); compiler message shown once, only if it reveals no hidden data; for **visible cases only**: input, expected output, actual output and error output (each capped at 16 KiB) and the visible-case passed count. Never the hidden-case count, contents, outputs or execution details (OWN-8.1). **During an Assessment** before result release: neutral statuses only (submission received, queued, processing, evaluation completed) plus compiler errors where the Assessment configuration permits; no verdict, no visible- or hidden-case pass/fail, no score or percentage; after release the authorised verdict, score and visible-case feedback (OWN-12.8, owned by Module 9) (added by OWN-8.1, OWN-12.8, 2026-11-16). |

## Source reconciliation
- Business Flow v2 establishes Backend → Judge0 → Evaluation → Result → Score and shows Course, Lab and Contest flows; Page–DB Mapping also identifies Practice and Assessment surfaces.
- Module 5 owns immutable ProblemVersion TestCase snapshots, isHidden/orderIndex and no weight field.
- Legacy audit reported isSample/weight, Assessment-only persistence, intended TLE > MLE > CE > RE > WA priority, first-failure defect, hidden diagnostic gaps and overwrite-style rejudge. These are historical findings, not target design.
- Module 6 Option B owns CodeSubmission/SubmissionRun/JudgeRun, async tokens, processing statuses, SUPER_ADMIN-only rejudge and post-commit SubmissionGraded.
- Official Judge0 CE v1.13.1 published statuses include 7–12 Runtime Error variants and 13 Internal Error; no dedicated MLE. Deployed /statuses and /config_info remain runtime authority.

## Engineering gates
1. Implement normalized testcase results, deterministic score/verdict aggregation and transaction using Module 6 persistence.
2. Verify ProblemVersion snapshots and testcase identity/order against Module 5 migration.
3. Pin deployed Judge0 CE version/config and contract-test statuses and comparator behavior.
4. Implement hidden-result masking and role DTO allowlists across REST/logs/events/exports (no WebSocket in v1 — OWN-1.8).
5. Implement append-only run history and privileged rejudge.
6. Integrate activity consumers/events with Modules 4/8/9/11/13/15.
7. Integrate Module 17 lifecycle and Module 18 recovery/monitoring.
8. Configure retention/output caps and execute 206 QA cases plus security/load/fault-injection.

**Approval boundary:** all 28 product decisions adopted (several amended 2026-11-16). Schema/runtime implementation, deployed Judge0 verification, module integration and QA execution remain incomplete.