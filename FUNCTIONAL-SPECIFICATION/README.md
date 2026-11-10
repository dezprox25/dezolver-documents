# DEZOLVER — Functional Specification

Module-by-module functional specifications, authored sequentially first; cross-module review and decision resolution will follow after all modules are completed.

## Authoring standard

All module upgrades must follow the [Functional Specification Standard](./FUNCTIONAL-SPECIFICATION-STANDARD.md). The standard defines the required module structure, function-level detail, evidence labels, acceptance criteria, QA coverage, decision log, and review gate.

## Upgrade and review plan

1. Establish and validate the common specification standard.
2. Upgrade Modules 1–9 from source-based drafts into detailed function-level specifications.
3. Keep source facts, legacy findings, approved target requirements, recommendations, and unresolved decisions separate.
4. Complete all remaining module specifications first. Then perform the cross-module review and resolve product decisions before treating target behavior as approved.
5. Module 10 (Groups) has been expanded with function-level specifications and QA coverage by explicit user direction. This is a documented sequence exception; unresolved Group decisions remain open.

**Important status distinction:** committed to GitHub / approved for repository inclusion does not mean the functional behavior is product-approved or implementation-ready.

## Module index

| # | Module | Current repository status |
|---|---|---|
| 1 | [Authentication & User Lifecycle](./1.%20Authentication%20%26%20User%20Lifecycle/README.md) | Target baseline approved (AUTH-D01–AUTH-D25); QA present; documentation cleanup and cross-module implementation pending |
| 2 | [College / Department / Section Management](./2.%20College%20-%20Department%20-%20Section%20Management/README.md) | Target baseline adopted (ORG-D01–ORG-D42); QA and decision record present; schema/RBAC implementation pending |
| 3 | [Subscription & Seat Management](./3.%20Subscription%20%26%20Seat%20Management/README.md) | Target baseline adopted (SUB-D01–SUB-D40); 24 function specs, QA companion and decision record; engineering implementation pending |
| 4 | [Course & Enrollment](./4.%20Course%20%26%20Enrollment/README.md) | Target baseline adopted (COURSE-D01–COURSE-D40); 25 function specs + 180 QA cases; schema/RBAC and engineering implementation pending |
| 5 | [Problem Management](./5.%20Problem%20Management/README.md) | Target baseline adopted (PROB-D01–PROB-D25); 25 function specs + 200 QA cases; Problem.status, ProblemSection and immutable version schema/integration pending |
| 6 | [Code Submission & Judge0](./6.%20Code%20Submission%20%26%20Judge0/README.md) | Target baseline adopted (SUBMIT-D01–SUBMIT-D28); Option B CodeSubmission + SubmissionRun + JudgeRun; 25 function specs + 180 QA cases; schema/integration pending |
| 7 | [Test Case Evaluation](./7.%20Test%20Case%20Evaluation/README.md) | Target baseline adopted (EVAL-D01–EVAL-D27); 25 function specs + 200 QA cases; aligned to Module 5 ProblemVersion and Module 6 Option B; implementation pending |
| 8 | [Labs & Lab Scoring](./8.%20Labs%20%26%20Lab%20Scoring/README.md) | Adopted target baseline (LAB-D01–LAB-D38); 20 function specs + 188 QA cases; aligned to Modules 4–7 and 10; implementation pending |
| 9 | [Assessments](./9.%20Assessments/README.md) | Adopted target baseline (ASMT-D01–ASMT-D36); 22 function specs + 188 QA cases; aligned to Modules 4–8 and 10; implementation pending |
| 10 | [Groups](./10.%20Groups/README.md) | Detailed draft — Standard v1.0 aligned; 11 function specs + 140 QA cases; GRP-D01–D17 remain open/deferred |
| 11 | [Contests](./11.%20Contests/README.md) | Detailed draft — 7 core function specs + six submodules + 148 QA cases; CON-D01–D28 remain open |
| 11.1 | [Contest Participation](./11.%20Contests/11.1%20Contest%20Participation/README.md) | Detailed draft; eligibility/registration decisions open |
| 11.2 | [Contest Submission](./11.%20Contests/11.2%20Contest%20Submission/README.md) | Detailed draft; contest-submission linkage decision open |
| 11.3 | [Contest Scoring](./11.%20Contests/11.3%20Contest%20Scoring/README.md) | Detailed draft; scoring formula decisions open |
| 11.4 | [Contest Penalty](./11.%20Contests/11.4%20Contest%20Penalty/README.md) | Detailed draft; penalty formula/unit decisions open |
| 11.5 | [Contest Ranking](./11.%20Contests/11.5%20Contest%20Ranking/README.md) | Detailed draft; rank ordering and visibility decisions open |
| 11.6 | [Contest Tie Breaking](./11.%20Contests/11.6%20Contest%20Tie%20Breaking/README.md) | Detailed draft; tie-break policy not source-defined |
| 12 | [Certificates](./12.%20Certificates/README.md) | Detailed source-first draft — 9 function specs + 88 QA cases; historical Credentials crosswalk added; eligibility, triggers, schema reconciliation, artifact/PDF, verification and lifecycle decisions remain open |
| 13 | [Notifications](./13.%20Notifications/README.md) | Detailed source-first draft — 9 function specs + 90 QA cases; legacy email/WebSocket/ephemeral-inbox crosswalk added; trigger, recipient, channel, delivery and recovery decisions remain open |
| 14 | [Support Tickets](./14.%20Support%20Tickets/README.md) | Detailed source-first draft — 13 function specs + 117 QA cases; legacy negative-evidence crosswalk added; lifecycle, assignment, comment visibility, escalation, SLA, verification and retention decisions remain open |
| 15 | [Audit Logging](./15.%20Audit%20Logging/README.md) | Detailed source-first draft — 13 function specs + 123 QA cases; AUD-D01–D06 adopt canonical fields, coverage governance, classified failures, actor/subject/target attribution, target-resource visibility scope and strict per-event metadata allowlist/default deny; 16 decisions remain open, including AUD-D21 outcome representation (RBAC Result/Status source gap), AUD-D22 targetType-to-organization scope resolution, owner event manifests, event-context encoding, durability, retention and UI/export details |
| 16 | [Student Analytics](./16.%20Student%20Analytics/README.md) | Detailed source-first draft — 14 function specs + 129 QA cases; archived progress/rating/frontend crosswalk added; Roadmap/progress schema, metrics, certificate semantics, ContestScoreRank vs platform rating, privacy and analytics architecture decisions remain open |
| 17 | [Functional State Machines](./17.%20Functional%20State%20Machines/README.md) | Source-first draft — 15 function specs + 130 QA cases; 12 legacy machines cross-checked and target AssessmentAttempt, SupportTicket and Plan/Quote/Refund machines added; state/schema mapping, authority, reversal, concurrency and side effects remain decision-gated |
| 18 | [Edge Cases & Failure Handling](./18.%20Edge%20Cases%20%26%20Failure%20Handling/README.md) | Source-first draft — 12 function specs + 132 QA cases; archived backend/frontend resilience paths rechecked; Modules 1/3/6/7/9/13/14/15/17 reconciled; error, idempotency, Redis, DB, fairness, outbox/DLQ and recovery decisions remain open |

## Cross-module review and implementation readiness

The Modules 1–18 consistency review is recorded in [CROSS-MODULE-REVIEW](./CROSS-MODULE-REVIEW/README.md). The review includes [entity/schema gaps](./CROSS-MODULE-REVIEW/ENTITY-SCHEMA-ALIGNMENT.md), [RBAC/page/scope alignment](./CROSS-MODULE-REVIEW/RBAC-PAGE-DB-ALIGNMENT.md), [event/state/recovery ownership](./CROSS-MODULE-REVIEW/EVENT-STATE-RESILIENCE.md), [QA and identifier traceability](./CROSS-MODULE-REVIEW/QA-AND-ID-TRACEABILITY.md), and the [implementation readiness/dependency report](./CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md).

**Current readiness:** Not implementation-ready. P0 identity/membership, canonical RBAC, shared durable event/outbox/audit contracts, adopted schema deltas and the Module 3/6 repository identifier collision has been repaired; external test-management references still need reconciliation. Owner-module decisions in Modules 10–18 remain open/deferred as recorded. Review recommendations do not approve product behavior; no QA execution is implied.
