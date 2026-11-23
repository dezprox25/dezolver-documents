# Module 7 — Test Case Evaluation QA Test Cases

**Version:** 1.0 — Adopted target baseline QA companion  
**Status:** 206 target cases (EVAL-QA-201–205 added for the 2026-11-16 Addendum; EVAL-QA-206 added 2026-11-23 for round half up, OWN-13.13); implementation execution not yet performed  
**Specification:** [Module 7 — Test Case Evaluation](./README.md)

## Test conventions
- Submission-S = Student-owned submission; Submission-F = foreign Student submission.
- Problem-A and Problem-B are scoped to different Colleges/Departments.
- Target visible/sample testcase = ProblemVersionTestCase.isHidden=false; hidden = isHidden=true.
- Target weighting is equal per testcase; no weight or isSample field exists in v1.
- EVAL-D01–EVAL-D27 are adopted; audit-verification rows remain historical evidence, not target acceptance.

| Test ID | Scenario | Preconditions/data | Steps | Expected result | Trace/status |
|---|---|---|---|---|---|
| EVAL-QA-001 | Resolve valid Problem testcase set | Problem-A with samples + hidden cases | Start evaluation job | All approved official cases identified | TEST-F001 |
| EVAL-QA-002 | Problem ID missing | Submission references no Problem | Start evaluation | Configuration error; not Accepted | TEST-F001 |
| EVAL-QA-003 | Empty published testcase set | ProblemVersion has zero testcases | Begin evaluation | Configuration failure; no score/verdict | TEST-F001; EVAL-D09 |
| EVAL-QA-004 | Testcase belongs to another Problem | mixed relation | Load set | Reject/ignore foreign testcase per schema relation | TEST-F001 |
| EVAL-QA-005 | Hidden cases included in worker | Pinned ProblemVersion includes hidden cases | Evaluate | All official cases execute; Student DTO remains masked | TEST-F001/F010; EVAL-D05/EVAL-D12 |
| EVAL-QA-006 | Problem edited while queued | Submission pinned V4; current Problem V5 | Evaluate | Use V4 snapshot only | TEST-F002; EVAL-D20 |
| EVAL-QA-007 | Testcase deleted before worker | queued submission | delete testcase then evaluate | Version policy; no silent missing case | TEST-F002/EVAL-D20 |
| EVAL-QA-008 | Testcase order changes before evaluation | queued submission | reorder then run | Approved snapshot/order policy | TEST-F002/F023 |
| EVAL-QA-009 | Problem version unavailable | submission references prior version | run | Fail/recover per version policy | TEST-F002 |
| EVAL-QA-010 | Run result stores testcase set/version | versioning enabled | inspect run | Version/set identity persisted | TEST-F002/EVAL-D20 |
| EVAL-QA-011 | Build Judge0 payload per testcase | N testcases | worker builds batch | Exactly one execution request per case, each mapped to one JudgeRun | TEST-F003; EVAL-D21 |
| EVAL-QA-012 | Source code encoding | Unicode code | build payload | Correct encoding/decoding | TEST-F003 |
| EVAL-QA-013 | Testcase stdin encoding | input with Unicode/newlines | build payload | Input preserved per Judge0 contract | TEST-F003 |
| EVAL-QA-014 | Expected output encoding | output with Unicode/newlines | build payload | Expected output preserved | TEST-F003 |
| EVAL-QA-015 | Missing testcase input | malformed testcase | build payload | Validation/config failure | TEST-F003 |
| EVAL-QA-016 | Empty expected output | expectedOutput is empty string | Build payload | Send empty expected_output string; do not treat as missing | TEST-F003/F008; EVAL-D15 |
| EVAL-QA-017 | Invalid language ID | unsupported language | build batch | Reject before Judge0 request | TEST-F003/Module 6 |
| EVAL-QA-018 | Resource limit invalid | negative/oversized limit | build batch | Reject config; do not use client override | TEST-F003 |
| EVAL-QA-019 | Empty batch | zero cases | batch submit | Explicit empty set handling | TEST-F003/EVAL-D09 |
| EVAL-QA-020 | Very large batch | many cases | build batch | Approved batch-size/capacity behavior | TEST-F003/EVAL-D19 |
| EVAL-QA-021 | Batch request accepted | valid N-case batch | POST Judge0 | Token set returned and validated | TEST-F004 |
| EVAL-QA-022 | Judge0 non-2xx response | 500/503 | submit batch | Infrastructure failure; not Wrong Answer | TEST-F004 |
| EVAL-QA-023 | Judge0 rate limit | 429 | submit batch | Up to 3 pre-handoff retries with backoff and jitter; then operational failure, never WA | TEST-F004/EVAL-D19 |
| EVAL-QA-024 | Malformed JSON response | invalid response | submit batch | Correlation failure | TEST-F004 |
| EVAL-QA-025 | Token array length too short | N expected, N-1 tokens | submit batch | Incomplete/operational error | TEST-F004 |
| EVAL-QA-026 | Token array length too long | N expected, N+1 tokens | submit batch | Detect mismatch | TEST-F004 |
| EVAL-QA-027 | Duplicate Judge0 token | token repeated | submit batch | Reject/flag invalid mapping | TEST-F004 |
| EVAL-QA-028 | Partial batch acceptance | Some rows tokenized; some error | Submit batch | Keep valid tokens; unresolved cases incomplete; no verdict | TEST-F004/F016; EVAL-D14/EVAL-D21 |
| EVAL-QA-029 | Request timeout after Judge0 accepted | timeout with token creation possible | retry | Dedup/reconcile external jobs per policy | TEST-F004/EVAL-D19 |
| EVAL-QA-030 | Token-to-case mapping | cases A/B/C, tokens x/y/z | inspect run map | Each token mapped to exact case | TEST-F005 |
| EVAL-QA-031 | Judge0 returns tokens reordered | response order differs | correlate | Match by stable mapping; no wrong association | TEST-F005 |
| EVAL-QA-032 | Result token unknown | unexpected token | poll result | Reject/flag | TEST-F005 |
| EVAL-QA-033 | Result missing token | response no token | poll result | Incomplete correlation | TEST-F005 |
| EVAL-QA-034 | Retry uses new tokens | failed first job | retry | Run generation keeps tokens distinct | TEST-F005 |
| EVAL-QA-035 | Duplicate token result | duplicate result item | aggregate | No double scoring | TEST-F005 |
| EVAL-QA-036 | All Judge0 tokens terminal | accepted/wrong outcomes | poll | Stop polling and process full result set | TEST-F006 |
| EVAL-QA-037 | Tokens remain queued | in_queue status | poll | Continue polling; queue wait never counts toward the 120 s processing deadline; 15-minute dispatch cap applies | TEST-F006; EVAL-D19 (OWN-8.2) |
| EVAL-QA-038 | Tokens remain processing | processing status | poll | Do not treat as terminal verdict | TEST-F006 |
| EVAL-QA-039 | Processing deadline | A test case still processing 120 s after Judge0 processing start | Wait to deadline | Operational failure; score/verdict null; recoverable (one automatic recovery run) | TEST-F006/F016; EVAL-D14/EVAL-D19 (OWN-8.2, OWN-8.3) |
| EVAL-QA-040 | Poll request network error | transient failure | poll | Retry/recover per policy | TEST-F006 |
| EVAL-QA-041 | Poll response partial | only some tokens returned | poll | Mark missing results incomplete | TEST-F006 |
| EVAL-QA-042 | Polling backoff | repeated pending | inspect intervals | Approved backoff/timeout applied | TEST-F006 |
| EVAL-QA-043 | Judge0 token expired | expired token | poll | Operational failure, not WA | TEST-F006 |
| EVAL-QA-044 | Judge0 status Accepted (3) | one testcase | map result | Testcase passes | TEST-F007; EVAL-D13 |
| EVAL-QA-045 | Wrong Answer status (4) | one testcase | map | Failure outcome | TEST-F007 |
| EVAL-QA-046 | TLE status (5) | one testcase | map | TLE mapping | TEST-F007 |
| EVAL-QA-047 | Compilation Error status (6) | compile failure | map | CE mapping | TEST-F007 |
| EVAL-QA-048 | Runtime status 7–12 | runtime failure | map | RUNTIME_ERROR per the CE v1.13.1 mapping | TEST-F007; EVAL-D13 |
| EVAL-QA-049 | Judge0 status 12 on CE v1.13.1 | Native status 12 | Map | Runtime Error (Other), not MLE | TEST-F007; EVAL-D13 |
| EVAL-QA-050 | Unknown Judge0 status ID | future status | map | Unknown/operational; never pass | TEST-F007/EVAL-D13 |
| EVAL-QA-051 | Judge0 status description conflicts with ID | mismatched response | map | Canonical ID mapping governs per policy | TEST-F007 |
| EVAL-QA-052 | Queued status passed to verdict mapper | nonterminal | map | Not final result | TEST-F007 |
| EVAL-QA-053 | Output exactly matches | expected=actual | evaluate | Accepted | TEST-F008 |
| EVAL-QA-054 | Output mismatch | different output | evaluate | Wrong Answer according to comparator | TEST-F008 |
| EVAL-QA-055 | Trailing whitespace | Actual and expected differ | Golden comparator test | Use pinned Judge0 behavior; no application trim | TEST-F008; EVAL-D15 |
| EVAL-QA-056 | Newline/CRLF difference | outputs line ending mismatch | evaluate | Explicit comparator rule | TEST-F008/EVAL-D15 |
| EVAL-QA-057 | Case-sensitive mismatch | upper/lowercase | evaluate | Comparator policy applies | TEST-F008/EVAL-D15 |
| EVAL-QA-058 | Floating point mismatch | 1.0 vs 1.00001 | Evaluate | No tolerance in v1; built-in Judge0 comparator | TEST-F008; EVAL-D15/EVAL-D16 |
| EVAL-QA-059 | Empty expected output | expected blank | evaluate | Explicit empty output rule | TEST-F008/EVAL-D15 |
| EVAL-QA-060 | Custom comparator request | unsupported comparator | configure Problem | Reject/disable until approved | TEST-F008/EVAL-D16 |
| EVAL-QA-061 | Visible testcase executed | isHidden=false | evaluate | Included in formal evaluation with equal weight | TEST-F009; EVAL-D05/EVAL-D10 |
| EVAL-QA-062 | Visible actual/expected shown | visible case fails | Student view | Input, expected, actual and error output for that visible case only, each capped at 16 KiB | TEST-F009; EVAL-D28 (OWN-8.1) |
| EVAL-QA-063 | isSample vs isHidden | Legacy and target models differ | Migrate | Target isHidden only; explicit legacy mapping | TEST-F009/F023; EVAL-D10/EVAL-D11 |
| EVAL-QA-064 | Missing visibility flag | testcase malformed | serialize | Restrictive visibility default | TEST-F009/F011 |
| EVAL-QA-065 | Hidden testcase contributes to score | Hidden case fails | Evaluate | Hidden counts equally; no hidden detail to Student | TEST-F010/F014; EVAL-D05/EVAL-D18 |
| EVAL-QA-066 | Hidden input returned by Problem API | hidden fixture | GET Problem | Must not be exposed | TEST-F010/F011 |
| EVAL-QA-067 | Hidden expected output returned in result | hidden case | GET result | Must not be exposed | TEST-F011 |
| EVAL-QA-068 | Hidden actual output returned | hidden case | GET result | Must not be exposed | TEST-F011 |
| EVAL-QA-069 | Hidden stderr leaks input | code prints input to stderr | Student result | Hidden-case stderr never returned | TEST-F011/EVAL-D12 |
| EVAL-QA-070 | Hidden compile output leaks details | hidden testcase CE | Student result | Compiler message shown once only if it reveals no hidden data; otherwise withheld | TEST-F011; EVAL-D12/EVAL-D28 (OWN-8.1) |
| EVAL-QA-071 | Hidden result via event or poll | grading completes | inspect outbox event and polling payload | Same masking as REST; no WebSocket channel exists in v1 | TEST-F011; EVAL-D12 (OWN-1.8) |
| EVAL-QA-072 | Hidden result via direct API | Student bypasses UI | request endpoint | Server masking/authorization | TEST-F011 |
| EVAL-QA-073 | Hidden values in application logs | execution failure | inspect logs | No unauthorized secret payload | TEST-F011/F024 |
| EVAL-QA-074 | Unknown visibility class | missing flag | serialize | Fail closed | TEST-F011 |
| EVAL-QA-075 | Persist JudgeRun row | valid testcase result | worker saves | Row linked to submission/run/case | TEST-F012 |
| EVAL-QA-076 | DB failure persisting JudgeRun | DB outage | save | Recover/retry; aggregate not falsely finalized | TEST-F012 |
| EVAL-QA-077 | Retry duplicate raw run | worker retry | persist | Run attempt identity prevents accidental overwrite | TEST-F012 |
| EVAL-QA-078 | Student raw JudgeRun access | Student requests raw route | GET | Deny raw; safe own result only | TEST-F012/F018; EVAL-D06/EVAL-D24 |
| EVAL-QA-079 | Raw Judge0 token in response | result serialization | inspect | Token not exposed to Student | TEST-F012/F024 |
| EVAL-QA-080 | Result DTO fields | completed testcase | build DTO | Approved fields/units only | TEST-F013 |
| EVAL-QA-081 | Runtime unit conversion | Judge0 time in seconds | DTO | Milliseconds conversion consistent | TEST-F013 |
| EVAL-QA-082 | Memory units | Judge0 memory KB | DTO | KB/MB display conversion correct | TEST-F013 |
| EVAL-QA-083 | Missing runtime value | null time | DTO | Missing/zero representation approved | TEST-F013 |
| EVAL-QA-084 | Case index one-based | N cases | render | Display index matches approved ordinal | TEST-F013/EVAL-D11 |
| EVAL-QA-085 | Testcase reorder | reorder cases after result | render history | Stable case identity preserved | TEST-F013/F023 |
| EVAL-QA-086 | Legacy weight default | Legacy weight exists | Target scoring | Ignore legacy weights; equal testcase weight | TEST-F014; EVAL-D10/EVAL-D18 |
| EVAL-QA-087 | All equal-weight cases pass | N accepted | score | 100.00% | TEST-F014; EVAL-D18 |
| EVAL-QA-088 | Partial score and failure | 2 of 4 pass | Aggregate | 50% score; WRONG_ANSWER; no PARTIAL | TEST-F014/F015; EVAL-D04/EVAL-D18 |
| EVAL-QA-089 | Testcase weights supplied | weight values present in data | score | Weights ignored; every case counts equally (no weight field in v1) | TEST-F014; EVAL-D10/EVAL-D18 |
| EVAL-QA-090 | Empty testcase set | zero official cases | score | Configuration failure; no score or verdict | TEST-F014; EVAL-D09 |
| EVAL-QA-091 | Negative/invalid weight | invalid schema data | score | Reject config | TEST-F014/EVAL-D10 |
| EVAL-QA-092 | Missing testcase result | N expected, N-1 results | score | Incomplete; no implicit pass | TEST-F014/F016 |
| EVAL-QA-093 | Duplicate testcase result | duplicate result | score | No duplicate credit | TEST-F014 |
| EVAL-QA-094 | Score rounding boundary | 1 of 8 pass (12.5) and 1 of 3 pass (33.333…) | calculate | 12.50 and 33.33; rounded once to 2 decimals | TEST-F014; EVAL-D18 (OWN-2.9, OWN-12.11) |
| EVAL-QA-095 | Score precision | 2 of 3 pass | calculate and store | 66.67 stored as the official value; no extra precision column | TEST-F014; EVAL-D18 (OWN-2.9, OWN-12.11) |
| EVAL-QA-096 | All accepted statuses | all cases pass | aggregate | ACCEPTED under policy | TEST-F015 |
| EVAL-QA-097 | Single WA | one WA, others pass | aggregate | WRONG_ANSWER with partial score | TEST-F015; EVAL-D03/EVAL-D04 |
| EVAL-QA-098 | Mixed TLE and WA | One TLE, one WA | Aggregate | TLE wins regardless of array order | TEST-F015; EVAL-D03 |
| EVAL-QA-099 | Memory overrun and CE | One case over memory (Judge0 Runtime Error), one CE | Aggregate | COMPILATION_ERROR wins over RUNTIME_ERROR; `MEMORY_LIMIT_EXCEEDED` is unused in v1 | TEST-F015; EVAL-D03/EVAL-D13 (OWN-2.10 S7) |
| EVAL-QA-100 | Mixed RE and WA | RE and WA | Aggregate | RE wins regardless of order | TEST-F015; EVAL-D03 |
| EVAL-QA-101 | Partial score and failed verdict | several pass/fail | aggregate | Highest-priority failure verdict; 2-decimal partial score; no PARTIAL verdict | TEST-F015; EVAL-D04/EVAL-D18 |
| EVAL-QA-102 | Legacy first-failure behavior | legacy code snapshot | audit test | Verify reported behavior; not target approval | TEST-F015/Audit |
| EVAL-QA-103 | Legacy PARTIAL branch | mixed pass/fail | audit test | Confirm branch reachability from report/source | TEST-F015/Audit |
| EVAL-QA-104 | Unknown status in result set | unknown status | aggregate | Never ACCEPTED | TEST-F015 |
| EVAL-QA-105 | Empty results array | no results | aggregate | Error/incomplete per policy | TEST-F015/EVAL-D09 |
| EVAL-QA-106 | Infrastructure error | Judge0 Internal Error | Aggregate | FAILED processing; no Student verdict/zero score | TEST-F016; EVAL-D14 |
| EVAL-QA-107 | Partial polling result | one token incomplete | aggregate | Incomplete state; no full normal grade | TEST-F016 |
| EVAL-QA-108 | Late result arrives after retry | previous run late | aggregate | Current generation/run policy prevents overwrite | TEST-F016 |
| EVAL-QA-109 | Missing Judge0 token | token missing | aggregate | Recoverable/operational error | TEST-F016 |
| EVAL-QA-110 | Result count greater than testcase count | malformed result list | aggregate | Reject correlation | TEST-F016 |
| EVAL-QA-111 | Update aggregate submission | complete valid result | persist | Aggregate fields match testcase outcomes | TEST-F017 |
| EVAL-QA-112 | Stale worker result | Old SubmissionRun finishes late | Update aggregate | Cannot overwrite current run; history retained | TEST-F017/F021; EVAL-D08 |
| EVAL-QA-113 | DB failure after judge complete | final write fails | worker | Retry/recovery without duplicate grading side effect | TEST-F017 |
| EVAL-QA-114 | Event before commit | Aggregate transaction uncommitted | Worker | SubmissionGraded cannot publish before commit | TEST-F017/F022; EVAL-D22 |
| EVAL-QA-115 | Student reads own result | Student-S owns record | GET | Safe DTO returned | TEST-F018 |
| EVAL-QA-116 | Student reads foreign result | Student-F owns record | GET | Deny/not-found safely | TEST-F018 |
| EVAL-QA-117 | Student result while pending | pending submission | GET | Pending distinct from completed | TEST-F018 |
| EVAL-QA-118 | Student result while rerun pending | rejudge underway | GET | Current generation/status shown | TEST-F018 |
| EVAL-QA-119 | HOD reads Department result | authorized | GET | Scope-filtered result | TEST-F019 |
| EVAL-QA-120 | HOD reads foreign Department result | foreign record | GET | Deny | TEST-F019 |
| EVAL-QA-121 | Manager reads assigned Section | permitted record | GET | Allowed fields only | TEST-F019 |
| EVAL-QA-122 | Manager reads foreign Section | foreign record | GET | Deny | TEST-F019 |
| EVAL-QA-123 | Finance views result | Finance role | GET | Deny absent grant | TEST-F019 |
| EVAL-QA-124 | Staff raw access | HOD/Manager summary permission | GET raw | Denied; summary only | TEST-F019; EVAL-D06 |
| EVAL-QA-125 | Student rejudge | Student owns submission | POST rejudge | Denied; SUPER_ADMIN only | TEST-F020; EVAL-D07 |
| EVAL-QA-126 | Unauthorized staff rerun | no permission | POST rerun | Deny | TEST-F020 |
| EVAL-QA-127 | Authorized legacy faculty rerun | legacy audit context | audit verify | Legacy permission mapping recorded, not target role equivalence | TEST-F020 |
| EVAL-QA-128 | Rerun active submission | existing run or its automatic recovery active | rerun | Rejected while the run or recovery is active | TEST-F020; EVAL-D07 (OWN-8.3) |
| EVAL-QA-129 | Rejudge history | Run1 complete; Run2 created | Read history | Run1 retained; Run2 appended | TEST-F020/F021; EVAL-D08 |
| EVAL-QA-130 | Rerun with changed testcase | Problem modified | rerun | Approved version policy | TEST-F020 |
| EVAL-QA-131 | Rejudge failure preserves old grade | Run1 complete; Run2 fails | Read result | Run1 remains; Run2 failed/incomplete | TEST-F021/F016; EVAL-D08/EVAL-D14 |
| EVAL-QA-132 | Rejudge not new attempt | Existing attemptNumber=1 | Rejudge | Same parent; attempt unchanged | TEST-F020; EVAL-D07 |
| EVAL-QA-133 | Previous JudgeRun rows retained | multiple runs | inspect history | All earlier runs retained append-only | TEST-F021; EVAL-D08 |
| EVAL-QA-134 | Run generations distinguish old/new | multiple reruns | retrieve | Correct current result and history labels | TEST-F021 |
| EVAL-QA-135 | Partial rejudge history | incomplete rerun | inspect | No misleading completed run | TEST-F021 |
| EVAL-QA-136 | Grading event published | committed result | inspect outbox | Canonical event generated once | TEST-F022 |
| EVAL-QA-137 | Duplicate SubmissionGraded event | same event replay | consumer | Idempotent side effects | TEST-F022 |
| EVAL-QA-138 | Course progress event mismatch | legacy report | integration test | Target event contract resolves mismatch | TEST-F022 |
| EVAL-QA-139 | Contest score consumer | Contest context | graded event | Module 11 rules apply; no assumption of latest score only | TEST-F022 |
| EVAL-QA-140 | Lab score consumer | Lab context | graded event | Module 8 contract applies | TEST-F022 |
| EVAL-QA-141 | Notification event | policy enabled | grading event | Module 13 trigger/recipient policy | TEST-F022 |
| EVAL-QA-142 | Audit event on rejudge | audit policy | rerun | Required actor/target/reason event | TEST-F022 |
| EVAL-QA-143 | Conceptual orderIndex | TestCase records | evaluate/display | Deterministic ordering | TEST-F023 |
| EVAL-QA-144 | Legacy no orderBy report | audit snapshot | inspect retrieval | Treat as audit observation; target must specify order | TEST-F023 |
| EVAL-QA-145 | Failed index compatibility | orderIndex zero-based | Build response | One-based visible ordinal; stable ID canonical | TEST-F023; EVAL-D11 |
| EVAL-QA-146 | Stable testcase ID | reorder | inspect result history | Result remains tied to original case identity | TEST-F023 |
| EVAL-QA-147 | Raw output retained | run completed | inspect access policy | SUPER_ADMIN-only audited access; retained under the OWN-11.2 defaults | TEST-F024; EVAL-D23/EVAL-D24 |
| EVAL-QA-148 | Large stdout/stderr | Output exceeds cap | Persist | Raw cap configured; Student cap 16 KiB; truncation marked | TEST-F024; EVAL-D25 |
| EVAL-QA-149 | Student code prints hidden input to stderr | hidden case | view Student result | Hidden details masked | TEST-F024 |
| EVAL-QA-150 | Compiler output includes hidden data | CE hidden case | view Student result | Safe compiler diagnostics only | TEST-F024 |
| EVAL-QA-151 | Raw Judge0 payload includes secret | response contains token | inspect Student API | Token/secret redacted | TEST-F024 |
| EVAL-QA-152 | Log contains source code | execution failure | inspect logs | Logging policy/redaction applied | TEST-F024 |
| EVAL-QA-153 | Stuck pending evaluation | job overdue | monitor | Alert/recovery policy invoked | TEST-F025 |
| EVAL-QA-154 | Stuck token | Judge0 never terminal | Monitor | Module 18 recovery; no Student verdict | TEST-F025; EVAL-D19/EVAL-D27 |
| EVAL-QA-155 | Queue backlog | many jobs | monitor | Threshold and fairness policy | TEST-F025 |
| EVAL-QA-156 | Retry exhaustion | worker repeatedly fails | monitor | Operational status/alert; not WA | TEST-F025 |
| EVAL-QA-157 | Judge0 outage | endpoint unavailable | monitor | Incident visibility/recovery | TEST-F025 |
| EVAL-QA-158 | Monitoring payload contains code | job metrics | inspect | No sensitive source/testcase data in metrics | TEST-F025 |
| EVAL-QA-159 | Runtime CPU limit from Problem | Problem timeLimitMs | execute | Correct units and source | TEST-F003/Module 5 |
| EVAL-QA-160 | Assessment duration mistakenly used as CPU limit | assessment timeLimitMinutes | audit regression test | Must not apply assessment wall duration as testcase CPU seconds | TEST-F003/Module 9 |
| EVAL-QA-161 | Memory limit unit conversion | Any Problem, any language | execute | Judge0 receives memory_limit = 256000 KB | TEST-F003; EVAL-D17 (OWN-2.7) |
| EVAL-QA-162 | Judge0 external sandbox assumption | execution config | inspect | Sandbox responsibility/config documented; not presumed by DEZOLVER alone | TEST-F003 |
| EVAL-QA-163 | Package/import support | Student code imports package | execute | Only supported Judge0 runtime packages; policy documented | TEST-F003 |
| EVAL-QA-164 | Network/filesystem access | Student program | execute | External Judge0 sandbox configuration verified | TEST-F003 |
| EVAL-QA-165 | Custom checker disabled | Custom comparator requested | Configure | Not supported in v1 | TEST-F008; EVAL-D16 |
| EVAL-QA-166 | Float tolerance absent in audit | floating outputs | audit verify | No feature claim unless target supports it | TEST-F008 |
| EVAL-QA-167 | Result delivery by polling | completion event committed | client polls | Safe DTO for the correct recipient; no WebSocket push in v1 | TEST-F018/F022; EVAL-D12 (OWN-1.8) |
| EVAL-QA-168 | Polling interrupted | client offline | client resumes polling | Eventually consistent result | TEST-F018 |
| EVAL-QA-169 | Result event after rejudge | new generation | poll | Current result identified; stale event ignored | TEST-F021/F022 |
| EVAL-QA-170 | Role revoked after grading | Staff permission revoked | GET | Recheck current scope; deny revoked access | TEST-F019; EVAL-D06 |

| EVAL-QA-171 | Version-pinned execution set | Submission V4; current Problem V5 | Evaluate | Use full ordered V4 testcase snapshot | TEST-F001/F002; EVAL-D09/EVAL-D20 |
| EVAL-QA-172 | No testcase weights | Legacy weight exists | Evaluate target | Ignore legacy weights; count each TestCase equally | TEST-F014; EVAL-D10/EVAL-D18 |
| EVAL-QA-173 | No hidden pass/fail feedback | Hidden testcase fails | Student opens result | No hidden outcome/count/status/order in API/events/UI | TEST-F010/F011; EVAL-D05/EVAL-D12 |
| EVAL-QA-174 | Hidden runtime/memory masked | Hidden testcase completes | Student requests result | Do not disclose hidden runtime/memory/exact count | TEST-F011/F013; EVAL-D05/EVAL-D12 |
| EVAL-QA-175 | No PARTIAL verdict | Two pass, two fail | Aggregate | Priority failure verdict with 50% score; no PARTIAL enum | TEST-F015; EVAL-D04/EVAL-D18 |
| EVAL-QA-176 | Verdict priority independent of order | WA then TLE / TLE then WA | Aggregate both | Both produce TLE | TEST-F015; EVAL-D03 |
| EVAL-QA-177 | Compilation-error precedence | TLE and CE outcomes | Aggregate | TLE > MLE > CE > RE > WA | TEST-F015; EVAL-D03 |
| EVAL-QA-178 | CE v1.13.1 status 12 | Native status 12 | Map | Runtime Error (Other), not MLE | TEST-F007; EVAL-D13 |
| EVAL-QA-179 | Internal Error operational | Judge0 returns Internal Error | Map | FAILED/recoverable; no Student verdict/score | TEST-F007/F016; EVAL-D14 |
| EVAL-QA-180 | Exec Format Error mapping | Judge0 returns Exec Format Error | Map | Use verified deployment contract; otherwise operational failure | TEST-F007; EVAL-D13/EVAL-D14 |
| EVAL-QA-181 | Empty stdin/output | Both values empty strings | Build payload | Preserve empty strings distinct from null/missing | TEST-F003/F008; EVAL-D15 |
| EVAL-QA-182 | Visible/hidden both score | One visible, one hidden | Evaluate | Both count equally; only visible detail returned | TEST-F009/F010/F014; EVAL-D05/EVAL-D18 |
| EVAL-QA-183 | Continue after individual failure | First testcase returns WA | Evaluate batch | Collect all official cases before aggregation | TEST-F004/F006/F015; EVAL-D02 |
| EVAL-QA-184 | Visible testcase response | Visible case fails | Student fetches result | Return approved safe visible diagnostics only | TEST-F009/F018; EVAL-D05/EVAL-D12 |
| EVAL-QA-185 | HOD summary-only result | HOD in Department | GET result | Summary only; no raw source/JudgeRun | TEST-F019; EVAL-D06 |
| EVAL-QA-186 | Manager summary-only result | Manager in Section | GET result | Scoped summary; raw denied | TEST-F019; EVAL-D06 |
| EVAL-QA-187 | Rejudge requires reason | SUPER_ADMIN request lacks reason | POST rejudge | Reject until reason/audit supplied | TEST-F020; EVAL-D07/EVAL-D26 |
| EVAL-QA-188 | Rejudge uses original version | Submission V3; current Problem V5 | Rejudge | Use original V3 snapshot | TEST-F020/F023; EVAL-D07/EVAL-D20 |
| EVAL-QA-189 | Old aggregate retained | Run1 complete; Run2 pending | Read history | Run1 remains; Run2 separate generation | TEST-F021; EVAL-D08 |
| EVAL-QA-190 | Failed rejudge preserves old grade | Run1 complete; Run2 fails | Read result | Run1 remains; Run2 failed/incomplete | TEST-F021/F016; EVAL-D08/EVAL-D14 |
| EVAL-QA-191 | Duplicate grading event | Same event delivered twice | Consume | Deduplicate eventId/runId | TEST-F022; EVAL-D22 |
| EVAL-QA-192 | Activity score ownership | Contest evaluation completes | Emit event | Module 11 owns points/penalty/rank; Module 7 emits base score | TEST-F022; EVAL-D01/EVAL-D02/EVAL-D22 |
| EVAL-QA-193 | Raw Judge0 body not stored | Batch response received | Inspect storage | Normalized fields/protected outputs only by default | TEST-F012/F024; EVAL-D24 |
| EVAL-QA-194 | Raw output field cap | JudgeRun output exceeds cap | Persist | 64 KiB default configurable raw cap; mark truncation | TEST-F024; EVAL-D25 |
| EVAL-QA-195 | Failed index not identity | First failing visible case orderIndex 4 | Build response | Display ordinal 5 if needed; stable testcase ID canonical | TEST-F023; EVAL-D11 |
| EVAL-QA-196 | No MLE inference | No MLE-specific status | Map Runtime Error | Return RUNTIME_ERROR; do not synthesize MLE | TEST-F007; EVAL-D13 |
| EVAL-QA-197 | Activity duration not CPU | Assessment 60min; Problem CPU 2s | Build payload | 2s CPU per testcase; Module 9 owns activity window | TEST-F003; EVAL-D17 |
| EVAL-QA-198 | Hidden output excluded from telemetry | Program prints hidden input | Worker fails | No source/hidden value/token/raw body in telemetry | TEST-F024/F025; EVAL-D12/EVAL-D23 |
| EVAL-QA-199 | Database failure after cases finish | All JudgeRuns terminal; aggregate write fails | Retry finalization | No SubmissionGraded before commit; idempotent retry finalizes once | TEST-F017/F022; EVAL-D14/EVAL-D22 |
| EVAL-QA-200 | Batch order mismatch | Judge0 returns token results reordered | Correlate | Map by token and testcase ID, never response-array position | TEST-F005; EVAL-D11/EVAL-D21 |
| EVAL-QA-201 | Two-decimal official percentage | 2 of 3 official cases pass | Finalize run | scorePercent 66.67 stored and returned; downstream modules consume the stored value | TEST-F014; EVAL-D18 (OWN-2.9, OWN-12.11) |
| EVAL-QA-202 | Student result screen contents | 2 visible (1 fails) and 3 hidden cases | Student opens result | Overall verdict, score %, visible-case passed count (1 of 2) and input/expected/actual/error for visible cases, each ≤ 16 KiB; no hidden-case count, contents, outputs or execution details | TEST-F018; EVAL-D28 (OWN-8.1) |
| EVAL-QA-203 | Compiler message shown once | Compilation error across all cases | Student opens result | One compiler message, not one per case; withheld if it would reveal hidden data | TEST-F018/F024; EVAL-D28 (OWN-8.1) |
| EVAL-QA-204 | Memory overrun mapping | Program exceeds 256000 KB | Evaluate | Mapped from Judge0's returned status (Runtime Error); `MEMORY_LIMIT_EXCEEDED` never produced | TEST-F007; EVAL-D03/EVAL-D13 (OWN-2.10 S7) |
| EVAL-QA-205 | Oversized program output | Output exceeds the application output cap | Evaluate | Output rejected safely; never silently truncated and treated as valid | TEST-F024; EVAL-D17/EVAL-D25 (OWN-12.10) |
| EVAL-QA-206 | Round half up at the exact midpoint | ProblemVersion with 32 official cases | Finalize runs with 1 of 32 and 5 of 32 passing | 3.13 and 15.63 stored and returned (round half up; not 3.12/15.62); computed from exact counts | TEST-F014; EVAL-D18 (OWN-13.13) |

## QA review notes
- EVAL-QA-001–206 trace to TEST-F001–TEST-F025 and EVAL-D01–EVAL-D28.
- Product decisions are adopted; cases define target expectations, not execution evidence.
- Legacy audit-verification rows document the old snapshot only; they do not approve legacy behavior.
- Do not mark a case passed until executed against implementation with evidence recorded.
