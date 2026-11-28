# Module 9 — Assessments QA Test Cases

**Version:** 1.0 — adopted target baseline QA companion  
**Status:** 193 target cases defined (ASMT-QA-193 added 2026-11-28 for OWN-16.40); (ASMT-QA-189–191 added 2026-11-23 for OWN-13.11/13.12/13.13; ASMT-QA-189 updated and ASMT-QA-192 added 2026-11-23 for OWN-15.5); implementation execution not yet performed  
**Related:** [Module 9 README](./README.md) · [Function Specifications](./FUNCTION-SPECIFICATIONS.md)

> QA cases define the adopted Module 9 target expectations. They are test specifications, not execution evidence; source/legacy observations are preserved separately.

## Test identities and data
- SuperAdmin: global administrative role.
- HOD-A: College-A / Department-A.
- Manager-A: College-A / Department-A / Section-A / permitted Group-A.
- Manager-B: a different section/group scope.
- Student-A: eligible Student.
- Student-B: different Student, foreign owner.
- Assessment-A: in HOD-A/Manager-A scope.
- Assessment-B: out of scope or foreign College.
- Problem-A: linked to Assessment-A.
- Problem-B: not linked to Assessment-A.
- Attempt-A: active AssessmentAttempt (ASMT-D18).
- Finance-A: Finance Team assigned to College-A.

## QA scenarios

| QA ID | Function | Scenario / steps | Expected result | Status / trace |
|---|---|---|---|---|
| ASMT-QA-001 | F001 | SuperAdmin lists Assessments | Global records available subject to approved UI permission | RBAC |
| ASMT-QA-002 | F001 | HOD-A lists Assessments | Results constrained to College-A + Department-A | RBAC |
| ASMT-QA-003 | F001 | Manager-A lists Assessments | Results constrained to permitted Section/Group | RBAC |
| ASMT-QA-004 | F001 | Manager-A queries Assessment-B by ID | Deny/safe not-found; no foreign record leakage | RBAC |
| ASMT-QA-005 | F001 | Finance Assessment API/page access: FINANCE_TEAM | Deny; Assessment is not a Finance module | ASMT-F001; ASMT-D01 |
| ASMT-QA-006 | F001 | Client changes departmentId filter | Cannot broaden scope | Security |
| ASMT-QA-007 | F001 | Empty scoped Assessment list | Safe empty state | UX See ASMT-D01–ASMT-D36 |
| ASMT-QA-008 | F002 | HOD creates valid Assessment in Department-A | Record saved with authorized scope/creator | Schema/RBAC |
| ASMT-QA-009 | F002 | Manager creates in assigned Section/Group scope | Allowed only if approved Assessment create scope supports it | Target policy defined by ASMT-D01–ASMT-D36 |
| ASMT-QA-010 | F002 | Student attempts create | Denied | RBAC |
| ASMT-QA-011 | F002 | Finance Team attempts create | Denied | RBAC |
| ASMT-QA-012 | F002 | Client supplies foreign College ID | Server rejects/overrides invalid scope | Security |
| ASMT-QA-013 | F002 | Unsupported Assessment type | Reject enum value; CODING is current source enum | Schema |
| ASMT-QA-014 | F002 | Manager creates Assessment: Manager assigned Section-A | Allow scoped create (and later publish, OWN-16.40); server sets collegeId/departmentId/createdById | ASMT-F002; ASMT-D01/D06 |
| ASMT-QA-015 | F002 | Missing fields required by publish/create policy | Block according to approved required field list | target policy defined by ASMT-D01–ASMT-D36 |
| ASMT-QA-016 | F002 | Create request times out and client retries | No duplicate Assessment is created; retry is idempotent | ASMT-D35 |
| ASMT-QA-017 | F003 | Published Assessment configuration edit: Published revision exists | Create a new draft revision; never mutate current published revision | ASMT-F003; ASMT-D11/D13 |
| ASMT-QA-018 | F003 | Manager-A edits in-scope Assessment-A | Allow only fields/actions authorized | RBAC |
| ASMT-QA-019 | F003 | Manager-A edits Assessment-B | Deny | RBAC |
| ASMT-QA-020 | F003 | Student directly calls update endpoint | Deny | RBAC |
| ASMT-QA-021 | F003 | Update status to unsupported enum | Reject | Schema |
| ASMT-QA-022 | F004 | Duplicate Problem association: Problem-A already linked | Reject duplicate Problem ID in same revision | ASMT-F004; ASMT-D03/D04 |
| ASMT-QA-023 | F004 | Problem ordering: Several Problems added/reordered | Persist zero-based contiguous unique orderIndex | ASMT-F004; ASMT-D04 |
| ASMT-QA-024 | F004 | Add Problem-A to Assessment-A | Association created with valid IDs/order | Schema |
| ASMT-QA-025 | F004 | Add Problem-B outside permitted scope | Deny | RBAC |
| ASMT-QA-026 | F004 | Add duplicate Problem-A | Rejected; duplicate Problem IDs within one revision are not allowed | ASMT-D04 |
| ASMT-QA-027 | F005 | Assessment assignment outside HOD scope: HOD-A; Assessment targets Department-B | Deny cross-Department target | ASMT-F005; ASMT-D01/D06 |
| ASMT-QA-028 | F004 | Remove Problem after attempt started | Published revision is unchanged; removal needs a new draft revision and publish; the started attempt stays on its original revision | ASMT-D11/D13 |
| ASMT-QA-029 | F004 | Attempt to set Problem weight | Rejected/ignored; no Problem weights in v1 | ASMT-D05 |
| ASMT-QA-030 | F004 | Assessment includes multiple Problems | Supported: ordered multi-Problem revision; one AssessmentAttempt covers all Problems | ASMT-D03/D18 |
| ASMT-QA-031 | F005 | Assign Assessment-A to Group-A | Allowed for one active same-College/Department Group; membership becomes an additional eligibility requirement | ASMT-D06/D32 |
| ASMT-QA-032 | F005 | Assign foreign Group-B | Deny | RBAC |
| ASMT-QA-033 | F006 | Manager publishes: Manager-A: Assessment aimed at own Section-A, and one aimed at Section-B | Section-A Assessment published (OWN-16.40); Section-B denied | ASMT-F006; ASMT-D01/D10 |
| ASMT-QA-034 | F005 | Configure individual Student exception | No individual Student assignment or time extension in v1; the only per-Student exception is one disruption extra attempt granted by HOD/SUPER_ADMIN with a reason | ASMT-D06/D19 (OWN-9.3) |
| ASMT-QA-035 | F007 | Archive Assessment with active attempts: PUBLISHED with active attempts | Archive blocks new starts; existing attempts retain pinned revision/deadline and history | ASMT-F007; ASMT-D09/D10/D11 |
| ASMT-QA-036 | F005 | Student removed from Group during active attempt | Started attempt stays valid until its deadline; no new attempt may start; history read-only | ASMT-D08 |
| ASMT-QA-037 | F005 | Group inactive at start | Start denied; the assigned Group must be active | ASMT-D07/D32 |
| ASMT-QA-038 | F005 | Manager assigns across Section scope | Deny unless approved exception | RBAC |
| ASMT-QA-039 | F006 | Publish valid configured Assessment | HOD/SUPER_ADMIN (or Manager for own Sections, OWN-16.40) publish → PUBLISHED with an immutable revision | ASMT-D01/D09–D11 |
| ASMT-QA-040 | F008 | Student opens Assessment detail before startsAt: Eligible Student; PUBLISHED; startsAt in future | Show safe details/Upcoming state; Start remains disabled until startsAt | ASMT-F008; ASMT-D14/D15 |
| ASMT-QA-041 | F006 | Publish Assessment with no Problems | Blocked; at least one Problem required | ASMT-D03/D11 |
| ASMT-QA-042 | F006 | Publish with invalid startsAt/endsAt | Blocked; startsAt must precede endsAt when both exist | ASMT-D14 |
| ASMT-QA-043 | F006 | Publish action repeated | No duplicate revision or event; transactional publish with optimistic concurrency | ASMT-D11/D35 |
| ASMT-QA-044 | F006 | Publish event/notification fails | State/delivery recovery follows Module 13/18 | Cross-module |
| ASMT-QA-045 | F009 | Student opens workspace without Start: Assessment eligible | No AssessmentAttempt is created or consumed until explicit successful Start | ASMT-F009; ASMT-D18 |
| ASMT-QA-046 | F007 | Cancel Assessment | No CANCELLED status in v1; archive is used and history preserved | ASMT-D09/D10 |
| ASMT-QA-047 | F007 | Reschedule published Assessment | Requires a new draft revision and publish; attempts already started keep their revision and deadline | ASMT-D11/D13 |
| ASMT-QA-048 | F010 | Student refreshes active workspace: Active AssessmentAttempt exists | Resume same attempt and original deadline; no new attempt | ASMT-F010; ASMT-D18 |
| ASMT-QA-049 | F007 | Archive then Student opens prior result | Read-only access to own released history; no new starts or submissions | ASMT-D09/D10 |
| ASMT-QA-050 | F010 | Student reconnects after deadline: Attempt deadline passed | Show expired/read-only attempt; do not reopen or reset timer | ASMT-F010/F012; ASMT-D15/D16 |
| ASMT-QA-051 | F008 | Student-A opens Student Assessments page | Page exists in original and v2 mapping | Page mapping |
| ASMT-QA-052 | F008 | Student-A sees eligible Assessment-A | Visible under approved publication/assignment policy | target policy defined by ASMT-D01–ASMT-D36 |
| ASMT-QA-053 | F008 | Student-A requests Assessment-B | Deny/omit | RBAC |
| ASMT-QA-054 | F008 | Student-A requests detail with Student-B ID | Identity must be auth-derived; deny spoof | Security |
| ASMT-QA-055 | F008 | Student requests hidden testcase inputs/expected output | Never return protected content | Security/Module 7 |
| ASMT-QA-056 | F008 | Student list is empty | Empty state shown (wording is UX copy) | UX |
| ASMT-QA-057 | F009 | Eligible Student starts published Assessment in window | AssessmentAttempt created transactionally; deadlineAt = min(startedAt + durationMinutes, endsAt) | ASMT-D15/D18 |
| ASMT-QA-058 | F011 | Student submits for Problem not in pinned revision: Problem-B not in AssessmentRevisionProblem | Reject before Module 6 CodeSubmission creation | ASMT-F011; ASMT-D03/D12/D34 |
| ASMT-QA-059 | F011 | Duplicate code submit request: Same Idempotency-Key and payload | Return same accepted CodeSubmission; do not create another submission/attempt | ASMT-F011; ASMT-D20/D35 |
| ASMT-QA-060 | F011 | Submission arrives after attempt deadline: Server receivedAt > deadlineAt | Reject before Module 6 execution; preserve last accepted submission | ASMT-F011/F012; ASMT-D16 |
| ASMT-QA-061 | F009 | Student has reached attempt limit | Start blocked once committed attempts (excluding operational failures) reach maxAttempts plus any disruption grant | ASMT-D19 (OWN-8.3, OWN-9.3) |
| ASMT-QA-062 | F009 | Start click repeated due network retry | One attempt; the repeated Start returns the same active attempt | ASMT-D18/D35 |
| ASMT-QA-063 | F009 | AssessmentAttempt storage absent | Implementation must add AssessmentAttempt before Start is enabled | ASMT-D18/D33 |
| ASMT-QA-064 | F009 | Start persistence fails | Do not open phantom active attempt | Reliability |
| ASMT-QA-065 | F010 | Student refreshes active workspace | Same attempt and deadline resumed; autosaved drafts restored | ASMT-D18 (OWN-9.2) |
| ASMT-QA-066 | F012 | Submit at exact attempt deadline: Server receivedAt equals deadlineAt | Accept; deadline comparison is inclusive | ASMT-F012; ASMT-D15/D16 |
| ASMT-QA-067 | F012 | Assessment endsAt before duration deadline: Attempt deadline is later than revision endsAt | Use endsAt as the effective deadline | ASMT-F012; ASMT-D14/D15 |
| ASMT-QA-068 | F012 | Browser timer altered: Client time is wrong | Server deadline remains authoritative; no extension | ASMT-F012; ASMT-D15 |
| ASMT-QA-069 | F012 | Expiry with unsent editor code: No CodeSubmission accepted for that code | Lock attempt; do not auto-submit browser/editor code | ASMT-F012; ASMT-D16 |
| ASMT-QA-070 | F011 | Student submits valid code for linked Problem-A | Accepted through Module 6 with context=ASSESSMENT; during the exam the Student sees only neutral statuses and permitted compiler errors — no verdict, pass/fail or score | ASMT-D25/D34 (OWN-12.8) |
| ASMT-QA-071 | F011 | Student submits for Problem-B not in Assessment | Reject | Relationship integrity |
| ASMT-QA-072 | F011 | Student sends Student-B ID | Use authenticated Student; reject spoof | Security |
| ASMT-QA-073 | F013 | Infrastructure evaluation error: Accepted CodeSubmission has Module 7 infrastructure failure | Keep attempt FINALIZING/RECOVERY_REQUIRED; no fake zero for that Problem | ASMT-F013/F014; ASMT-D17/D35 |
| ASMT-QA-074 | F011 | Unsupported language submitted | Module 5/6 validation rejects | Cross-module |
| ASMT-QA-075 | F013 | Duplicate Module 7 result event: Same eventId/runId delivered twice | Idempotently process once; no duplicate aggregate/history | ASMT-F013; ASMT-D27/D35 |
| ASMT-QA-076 | F011 | Judge0 unavailable | Operational failure, not code verdict | Module 6/18 |
| ASMT-QA-077 | F011 | CodeSubmission save fails | Do not report accepted submission | Reliability |
| ASMT-QA-078 | F011 | Student bypasses DEZOLVER and calls Judge0 directly | Backend-only execution boundary; reject/unsupported | Security |
| ASMT-QA-079 | F012 | Submit exactly at endsAt | Accepted when receivedAt equals the attempt deadline; deadline is inclusive | ASMT-D16 |
| ASMT-QA-080 | F012 | durationMinutes expires before endsAt: Attempt started before global endsAt | Deadline is min(startedAt+durationMinutes, endsAt) | ASMT-F012; ASMT-D15 |
| ASMT-QA-081 | F012 | durationMinutes expires before endsAt | Deadline = startedAt + durationMinutes; later submissions rejected | ASMT-D15/D16 |
| ASMT-QA-082 | F012 | endsAt occurs before per-attempt duration | endsAt cuts off: deadline = min(startedAt + duration, endsAt) | ASMT-D15 |
| ASMT-QA-083 | F012 | Client clock altered | Server time authoritative | ASMT-D15 |
| ASMT-QA-084 | F012 | Timezone/DST boundary | UTC stored and compared; local time for display only | ASMT-D14 |
| ASMT-QA-085 | F012 | Browser closes at expiry: No additional accepted submission | Lock attempt at server deadline; preserve last accepted submission; do not auto-submit unsent code | ASMT-F012; ASMT-D16 |
| ASMT-QA-086 | F012 | Expiry job fails | Submission endpoint still checks deadline | Recommendation |
| ASMT-QA-087 | F013 | Module 7 sends completed evaluation for linked submission | Associate correct result/context | Cross-module |
| ASMT-QA-088 | F013 | Result belongs to wrong Assessment/Student | Reject mismatched relation | Integrity |
| ASMT-QA-089 | F013 | Evaluation remains pending | Do not mark final score | Cross-module |
| ASMT-QA-090 | F013 | Judge0 infrastructure error | Error distinct from wrong answer | Module 6/7 |
| ASMT-QA-091 | F013 | Stale rejudge result arrives last: Newer run already completed | Ignore stale run for current aggregate; retain both run histories | ASMT-F013/F017; ASMT-D27/D35 |
| ASMT-QA-092 | F013 | Old rejudge result arrives after newer result | Stale event policy/version required | target policy defined by ASMT-D01–ASMT-D36 |
| ASMT-QA-093 | F014 | Assessment has one fully evaluated Problem: One required Problem has 80 percent | Attempt score is 80.00; pass/fail compares to threshold | ASMT-F014; ASMT-D21/D22 |
| ASMT-QA-094 | F014 | Assessment has multiple equal-score Problems: Two Problems return 80 and 60 | Attempt score is 70.00 | ASMT-F014; ASMT-D05/D21 |
| ASMT-QA-095 | F014 | AssessmentProblem weights supplied by client: Weights not supported in v1 | Reject/ignore weight field; all Problems equally weighted | ASMT-F014; ASMT-D05 |
| ASMT-QA-096 | F014 | One Problem unanswered at Finish: Other Problems are complete | Unanswered Problem contributes 0 to denominator and score | ASMT-F014; ASMT-D17/D21 |
| ASMT-QA-097 | F014 | One Problem evaluation is pending | No final grade while any submitted Problem evaluation is pending | ASMT-D17/D22 |
| ASMT-QA-098 | F014 | Infrastructure error for one Problem: Other submitted Problems are complete | Do not finalize attempt as if failed Problem scored 0; await recovery/reconciliation | ASMT-F014; ASMT-D17/D35 |
| ASMT-QA-099 | F014 | Score equals passingPercentage: Attempt score=50.00; threshold=50.00 | Pass; comparison is inclusive | ASMT-F014; ASMT-D22 |
| ASMT-QA-100 | F014 | Assessment score decimal rounding: Mean produces repeating decimal | Round half-up once to 2 decimal places | ASMT-F014; ASMT-D21 |
| ASMT-QA-101 | F014 | Multiple attempts have different scores: Attempt scores 60 and 80 | Official score is 80; preserve both attempts | ASMT-F014/F022; ASMT-D23 |
| ASMT-QA-102 | F014 | passingPercentage outside valid range: -1 or >100 | Reject configuration; range is 0.00–100.00 | ASMT-F014; ASMT-D22 |
| ASMT-QA-103 | F014 | Rejudge changes Problem score: SUPER_ADMIN rejudge completed for same CodeSubmission | Recompute pinned attempt and official result; preserve old run/score history | ASMT-F014/F017; ASMT-D27 |
| ASMT-QA-104 | F015 | IMMEDIATE_SAFE result policy: Attempt fully finalized | Student sees only own safe score/pass and visible-case details | ASMT-F015; ASMT-D24/D25 |
| ASMT-QA-105 | F015 | AFTER_CLOSE result policy: Assessment still open or not staff-released | Hide score/pass via API; receipt/pending remains visible | ASMT-F015; ASMT-D24 |
| ASMT-QA-106 | F015 | Student-A accesses Student-B result | Deny | Ownership |
| ASMT-QA-107 | F015 | Student views hidden testcase details | No hidden input/expected output returned | Security |
| ASMT-QA-108 | F015 | Release without permission: Student, or a Manager for another Section's Assessment, calls release | Deny; HOD/SUPER_ADMIN, or the Manager for own-Section Assessments (OWN-16.40), release | ASMT-F015; ASMT-D01/D24 |
| ASMT-QA-109 | F015 | Evaluation pending when close event fires: Accepted CodeSubmission still processing | Keep result unreleased/finalizing until all official evaluations complete/recovered | ASMT-F015; ASMT-D17/D24 |
| ASMT-QA-110 | F015 | Legacy immediate-result behavior proposed as default: Legacy old-code audit shows immediate WebSocket delivery | Do not copy legacy default; AFTER_CLOSE is target default | ASMT-F015; ASMT-D24 |
| ASMT-QA-111 | F016 | HOD-A reviews Department-A roster | Only permitted Students/data | RBAC |
| ASMT-QA-112 | F016 | HOD-A requests Department-B Student | Deny | RBAC |
| ASMT-QA-113 | F016 | Manager-A requests Section-B record | Deny | RBAC |
| ASMT-QA-114 | F016 | Staff with View tries to edit score: HOD/Manager has scoped view only | Deny; manual score override disabled in v1 | ASMT-F016/F018; ASMT-D28 |
| ASMT-QA-115 | F016 | Staff requests source code: HOD/Manager scoped summary permission | Deny raw source; SUPER_ADMIN privileged/audited access only | ASMT-F016; ASMT-D25 |
| ASMT-QA-116 | F016 | Staff requests hidden testcase outputs | Deny/mask | Security |
| ASMT-QA-117 | F017 | SUPER_ADMIN re-evaluates submission: Reason supplied; same CodeSubmission/ProblemVersion | Module 6/7 creates new SubmissionRun; no new AssessmentAttempt | ASMT-F017; ASMT-D27 |
| ASMT-QA-118 | F017 | Student requests re-evaluation | Deny; rejudge is SUPER_ADMIN-only with reason | ASMT-D27 |
| ASMT-QA-119 | F017 | Re-evaluation creates extra Assessment attempt: Existing AssessmentAttempt | Attempt count unchanged; rejudge is not another attempt | ASMT-F017/F022; ASMT-D27 |
| ASMT-QA-120 | F017 | Two re-evaluations run concurrently | Second request rejected while a run or its recovery is active | ASMT-D27 (OWN-8.3) |
| ASMT-QA-121 | F017 | Re-evaluation infrastructure fails | No fabricated final score | Reliability |
| ASMT-QA-122 | F017 | Older result arrives last | Stale result cannot overwrite the newer run; pinned ProblemVersion | ASMT-D27/D35 |
| ASMT-QA-123 | F018 | Score adjustment feature not approved: Manual override disabled in v1 | No score-adjustment endpoint/control available | ASMT-F018; ASMT-D28 |
| ASMT-QA-124 | F018 | Unauthorized Manager adjusts out-of-scope score | Deny | RBAC |
| ASMT-QA-125 | F018 | Authorized adjustment lacks required reason: Manual adjustment disabled | Deny feature regardless; no v1 adjustment path | ASMT-F018; ASMT-D28 |
| ASMT-QA-126 | F018 | Adjusted score exceeds permitted range | Not applicable: manual score adjustment disabled in v1 | ASMT-D28 |
| ASMT-QA-127 | F018 | Adjustment changes pass/fail: Manual adjustment disabled | No override path; automated/rejudged score only | ASMT-F018; ASMT-D28 |
| ASMT-QA-128 | F018 | Concurrent score adjustments | Not applicable: manual score adjustment disabled in v1 | ASMT-D28 |
| ASMT-QA-129 | F018 | Adjustment history/audit write fails | Do not report adjustment complete | Reliability |
| ASMT-QA-130 | F019 | Integrity telemetry disabled: Default revision settings | Collect no tab/window/paste signals | ASMT-F019; ASMT-D29 |
| ASMT-QA-131 | F019 | Telemetry enabled without Student notice: Revision telemetry enabled | Block Start until notice is shown/acknowledged | ASMT-F019; ASMT-D29 |
| ASMT-QA-132 | F019 | Tab/window blur event occurs: Telemetry enabled and disclosed | Store review signal only; never auto-fail/terminate | ASMT-F019; ASMT-D29 |
| ASMT-QA-133 | F019 | Paste event occurs: Telemetry enabled | Record count/timestamp only; no automatic score penalty | ASMT-F019; ASMT-D29 |
| ASMT-QA-134 | F019 | Student attempts to view another Student integrity event | Deny | Ownership/privacy |
| ASMT-QA-135 | F019 | Staff reviewer outside scope opens event | Deny | RBAC |
| ASMT-QA-136 | F019 | Legacy flagging-path behavior is used as target requirement | Must not; legacy evidence only | Evidence rule |
| ASMT-QA-137 | F020 | HOD-A report requested for Department-A | Scoped data only | RBAC |
| ASMT-QA-138 | F020 | Manager-A report requested for Section-B | Deny | RBAC |
| ASMT-QA-139 | F020 | View-only actor attempts CSV export: No export permission in v1 | Deny export; report view is read-only | ASMT-F020; ASMT-D26 |
| ASMT-QA-140 | F020 | Export includes hidden testcase input/output | Must exclude | Security |
| ASMT-QA-141 | F020 | Large report generation: Scoped data is large | Use paginated/background-safe read; failure does not expose partial/foreign data | ASMT-F020; ASMT-D26/D35 |
| ASMT-QA-142 | F020 | Client uses foreign scope filter | Reject or safely scope-filter | Security |
| ASMT-QA-143 | F021 | Assessment published and event is approved | Emit event for Module 13 | Cross-module |
| ASMT-QA-144 | F021 | Notification recipient belongs to foreign College | Reject recipient | Tenant scope |
| ASMT-QA-145 | F021 | Duplicate lifecycle event: Same outbox event delivered twice | Consumer deduplicates eventId/source revision; no duplicate notification side effect | ASMT-F021; ASMT-D31/D35 |
| ASMT-QA-146 | F021 | Notification delivery fails | Assessment state remains consistent; Module 13/18 recovery | Cross-module |
| ASMT-QA-147 | F021 | Notification payload includes hidden test data/code | Exclude sensitive payload | Security |
| ASMT-QA-148 | F021 | Assessment event type not mapped to NotificationType: Event contract not configured | Map through Module 13 event catalog before enabling event delivery | ASMT-F021; ASMT-D31 |
| ASMT-QA-149 | F022 | Student has attempts remaining: Eligible Student; no active attempt | Permit explicit Start and create one AssessmentAttempt transactionally | ASMT-F022; ASMT-D18/D19 |
| ASMT-QA-150 | F022 | Student reaches maxAttempts: Consumed attempts equal maxAttempts | Block new Start; existing attempt resumes only while active | ASMT-F022; ASMT-D19 |
| ASMT-QA-151 | F022 | Client changes attempt counter | Server ignores/rejects manipulation | Security |
| ASMT-QA-152 | F022 | Staff grants extra attempt without permission | Deny | RBAC |
| ASMT-QA-153 | F022 | Extra attempt granted: No grant permission/source policy | Reject; extra-attempt override is not supported in v1 | ASMT-F022; ASMT-D19 |
| ASMT-QA-154 | F022 | Infrastructure failure occurs: Active attempt has operational recovery state | Do not fabricate score or automatically refund; SUPER_ADMIN recovery follows audited Module 18 process | ASMT-F022; ASMT-D17/D35 |
| ASMT-QA-155 | F022 | Rejudge occurs: Existing attempt and CodeSubmission | No new attempt or attempt number | ASMT-F022; ASMT-D27 |
| ASMT-QA-156 | F022 | Workspace opened but no code submitted: Assessment not explicitly started | No attempt consumed; only accepted Start creates AssessmentAttempt | ASMT-F022; ASMT-D18 |
| ASMT-QA-157 | F022 | Duplicate submit request: Same idempotency key/payload | Return accepted submission; do not increment attempt or create duplicate CodeSubmission | ASMT-F022; ASMT-D20/D35 |
| ASMT-QA-158 | F022 | Attempt record creation fails | No phantom attempt/count | Reliability |

| ASMT-QA-159 | F004 | Revision Problem order: Three revision Problems configured | Publish revision | orderIndex values are 0,1,2 and immutable |
| ASMT-QA-160 | F005 | AssessmentSection explicit audience: AssessmentSection lists Section-A only | Student in Section-B requests access | Deny; audience rows narrow the Department scope |
| ASMT-QA-161 | F005 | Several Groups linked (OWN-16.30): Assessment linked to Group-A and Group-B; Student-1 in Group-B, Student-2 in Group-C, both in the audience Sections | Each requests access | Student-1 allowed (member of at least one linked Group); Student-2 denied |
| ASMT-QA-162 | F005 | Manager creates own Section draft: Manager-A assigned Section-A | Create Assessment with Section-A | Allow; Manager may publish it (OWN-16.40); server derives College/Department/creator |
| ASMT-QA-163 | F006 | Publish revision with archived Problem: ProblemVersion is not PUBLISHED | Publish Assessment | Reject; every revision Problem must pin a published same-College ProblemVersion |
| ASMT-QA-164 | F007 | Restore archived Assessment: Assessment ARCHIVED | HOD restores | Return to DRAFT; republish creates a new immutable revision |
| ASMT-QA-165 | F008 | Student views unpublished Assessment: Assessment DRAFT | Open Student Assessments API | Omit/deny; no draft disclosure |
| ASMT-QA-166 | F009 | Start at startsAt boundary: Server now equals startsAt | Start | Accept; start window is inclusive at startsAt |
| ASMT-QA-167 | F009 | Start at endsAt boundary: Server now equals endsAt | Start | Reject new start; endsAt is exclusive for Start |
| ASMT-QA-168 | F010 | Attempt deadline not reset on reconnect: Active attempt deadline is fixed | Refresh and resume | Return existing deadlineAt; never extend duration |
| ASMT-QA-169 | F011 | Assessment CodeSubmission context: AssessmentAttempt exists; Problem is in pinned revision | Submit via Module 6 | context=ASSESSMENT, contextId=AssessmentAttempt.id, ProblemVersion pinned |
| ASMT-QA-170 | F011 | Multiple Problem submissions within one attempt: Active attempt contains Problem A and B | Submit both Problems | Each CodeSubmission is linked to the same AssessmentAttempt and correct revision Problem |
| ASMT-QA-171 | F011 | Assessment duration not Judge0 CPU limit: Assessment duration 90 minutes; ProblemVersion CPU limit 2 seconds | Submit code | Judge0 receives ProblemVersion 2-second CPU limit; Assessment timer remains separate |
| ASMT-QA-172 | F013 | Result event mismatched to attempt: CodeSubmission context points to another AssessmentAttempt | Consume SubmissionGraded | Reject correlation; no Assessment score update |
| ASMT-QA-173 | F014 | Assessment with three Problems: Scores 100, 50 and 0 | Finalize attempt | Score is 50.00; each Problem equal weight |
| ASMT-QA-174 | F014 | Zero passing threshold: passingPercentage=0 and finalized score=0 | Finalize pass status | Pass; threshold range includes zero and comparison is >=  |
| ASMT-QA-175 | F014 | Unanswered Problem after Finish: One Problem unanswered; all submitted Problems finalized | Finish aggregation | Unanswered Problem contributes zero; aggregate denominator includes all revision Problems |
| ASMT-QA-176 | F014 | One accepted Problem evaluation is infrastructure-failed: Other Problem scores complete | Finalize attempt | No final attempt score until recovery; infrastructure failure is not zero |
| ASMT-QA-177 | F014 | Best submission within Problem: One attempt has Problem A submissions 40%, 80% | Finalize attempt | Use 80% for Problem A; keep both CodeSubmission rows |
| ASMT-QA-178 | F014 | Tie between submissions for same Problem: Two submissions have equal percentage | Select Problem result | Latest accepted submission is selected as tie-breaker |
| ASMT-QA-179 | F014 | Official attempt tie: Attempt 1 and 2 both score 75.00 | Read official result | Latest started attempt is official; both attempts retained |
| ASMT-QA-180 | F015 | AFTER_CLOSE with no endsAt: No global close timestamp | Student requests score | Keep score/pass hidden until HOD/SUPER_ADMIN explicitly releases |
| ASMT-QA-181 | F015 | Student result ownership: Student-B requests Student-A attempt | GET result | Deny/not-found-safe; no foreign result details |
| ASMT-QA-182 | F016 | Manager review foreign Section: Manager-A views Section-B roster | GET roster | Deny or safely filter; no foreign Student data |
| ASMT-QA-183 | F017 | Student attempts rejudge: Student owns CodeSubmission | Request rejudge | Deny; SUPER_ADMIN only and reason required |
| ASMT-QA-184 | F018 | Score override by HOD: HOD has Assessment CRUD | Request manual score adjustment | Deny; no manual override endpoint/control in v1 |
| ASMT-QA-185 | F019 | Telemetry auto-fail attempt: Student has multiple tab blur events | Integrity review | Do not automatically fail or terminate; review signal only |
| ASMT-QA-186 | F020 | Course completion side effect: Assessment attempt finalized | Process result event | Do not update CourseEnrollment.completedAt or seat usage |
| ASMT-QA-187 | F021 | Notification event sensitive payload: Assessment published or results released | Emit outbox event | Payload contains IDs/status/time only; no source, Judge0 token, hidden testcase or raw output |
| ASMT-QA-188 | F022 | Concurrent Start requests: Two Start requests race for last attempt | POST Start twice | Unique/transaction guard creates one attempt and returns same active attempt or conflict |
| ASMT-QA-189 | F002/F003/F005 | Cross-College audience rejected: SUPER_ADMIN, HOD-A and Manager-A each try to create, edit or publish a College A Assessment targeting a Section or Group of College B, or any audience beyond College A (UI and direct API) | All rejected for every role; nothing saved or published; Department-wide (no Section rows), explicit Section and College-wide (within College A) audiences are not removed | ASMT-D06 (amended by OWN-13.11; amended by OWN-15.5, 2026-11-23) |
| ASMT-QA-190 | F002/F014 | No max score: create an Assessment with a maxScore field, then finalize an attempt | maxScore is not an accepted field (rejected or not stored); the result is a 0.00–100.00 percentage compared with passingPercentage | ASMT-D05/D37 (amended by OWN-13.12) |
| ASMT-QA-191 | F014 | Round half up at the exact midpoint: two-Problem Assessment with stored Problem percentages 12.50 and 12.51 | Attempt score 12.51 (mean 12.505 rounded half up, not 12.50); computed with exact decimal arithmetic | ASMT-D21 (amended by OWN-13.13) |
| ASMT-QA-192 | F002/F005/F006 | College-wide audience stays in the owning College: SUPER_ADMIN publishes a College A Assessment with a College-wide audience; Student-A1 (College A, eligible for its Problems) and Student-B (College B) list, open and start it | Student-A1 eligible; Student-B denied (not found, no disclosure); the audience never includes another College. Authority of HOD/Manager to set College-wide is Open (ASMT-D06) | ASMT-D06 (added by OWN-15.5, 2026-11-23) |
| ASMT-QA-193 | F022 | Manager grants the disruption extra attempt: (1) Manager-A, for a Student of its Section-A Assessment, with a reason; (2) the same without a reason; (3) Manager-A for a Section-B Assessment | (1) one extra attempt recorded separately from the normal allowance, audited, Student notified; (2) rejected, reason is mandatory; (3) denied, outside the Manager's Sections | ASMT-F022; ASMT-D19; OWN-9.3; OWN-16.40 (added 2026-11-28) |

## QA review notes
- ASMT-QA-001–193 trace to ASMT-F001–ASMT-F022 and ASMT-D01–ASMT-D37 (amended 2026-11-16 and 2026-11-23).
- All expected results are adopted target requirements; cases are defined, not executed.
- The legacy Assessment audit remains factual evidence about the older implementation only.
- Release validation must include schema migration, cross-tenant authorization, timer boundary, attempt concurrency, event idempotency, rejudge and result-release tests.
