# DEZOLVER — Functional Specification

Module-by-module functional specifications. The cross-module review is complete and product decisions for all 18 modules are recorded (Modules 1–9 in their `ADOPTED-DECISIONS.md` files; Modules 10–18 and platform-wide choices in the Product Decision Baselines). Status: **not implementation-ready** — see [BUILD-READINESS](../BUILD-READINESS/README.md).

## Authoring standard

All module upgrades must follow the [Functional Specification Standard](./FUNCTIONAL-SPECIFICATION-STANDARD.md). The standard defines the required module structure, function-level detail, evidence labels, acceptance criteria, QA coverage, decision log, and review gate.

## Upgrade and review plan

1. Establish and validate the common specification standard.
2. Upgrade Modules 1–9 from source-based drafts into detailed function-level specifications.
3. Keep source facts, legacy findings, approved target requirements, recommendations, and unresolved decisions separate.
4. Complete all remaining module specifications first. Then perform the cross-module review and resolve product decisions before treating target behavior as approved.
5. Module 10 (Groups) was expanded with function-level specifications and QA coverage by explicit user direction (a documented sequence exception). Its decisions GRP-D01–D17 are now adopted in the Product Decision Baseline 2026-11-11.

**Important status distinction:** committed to GitHub / approved for repository inclusion does not mean the functional behavior is product-approved or implementation-ready.

## Document precedence (OWN-1.12)

When documents disagree, the higher one wins:

1. Product Decision Baselines, newest first: the [addendum of 16 November 2026](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-1.1 … OWN-12.16, plus its [Section 12](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md#12-decisions-of-23-november-2026-sessions-13-and-14) of 23 November 2026 with OWN-13.1 … OWN-13.21 and OWN-14.1 … OWN-14.3, and its [Section 13](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md#13-decisions-of-23-november-2026-second-batch-session-15) of 23 November 2026 with OWN-15.1 … OWN-15.10; Section 13 wins over Section 12, and Section 12 over earlier sections), then the [baseline of 11 November 2026](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) (Modules 10–18)
2. Module `ADOPTED-DECISIONS.md`
3. [`CROSS-MODULE-REVIEW/TARGET-SCHEMA-BLUEPRINT.md`](./CROSS-MODULE-REVIEW/TARGET-SCHEMA-BLUEPRINT.md)
4. Module `README.md` / `FUNCTION-SPECIFICATIONS.md` / `QA-TEST-CASES.md`
5. `IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md` and demo SQL
6. `ARCHITECTURE/`
7. `STARTER-INFRASTRUCTURE/`
8. `docs/source-text/` (source evidence; read-only, never rewritten)

Approved decisions and schema definitions are not changed silently; unresolved conflicts are recorded for Product Owner clarification before implementation.

## Module index

| # | Module | Current repository status |
|---|---|---|
| 1 | [Authentication & User Lifecycle](./1.%20Authentication%20%26%20User%20Lifecycle/README.md) | Target baseline approved (AUTH-D01–AUTH-D35); 16 function specs + 89 QA cases; QA present; documentation cleanup and cross-module implementation pending |
| 2 | [College / Department / Section Management](./2.%20College%20-%20Department%20-%20Section%20Management/README.md) | Target baseline adopted (ORG-D01–ORG-D43); QA and decision record present; schema/RBAC implementation pending |
| 3 | [Subscription & Seat Management](./3.%20Subscription%20%26%20Seat%20Management/README.md) | Target baseline adopted (SUB-D01–SUB-D43); 24 function specs, QA companion and decision record; engineering implementation pending |
| 4 | [Course & Enrollment](./4.%20Course%20%26%20Enrollment/README.md) | Target baseline adopted (COURSE-D01–COURSE-D41); 25 function specs + 181 QA cases; schema/RBAC and engineering implementation pending |
| 5 | [Problem Management](./5.%20Problem%20Management/README.md) | Target baseline adopted (PROB-D01–PROB-D26); 26 function specs + 231 QA cases; Problem.status, ProblemSection and immutable version schema/integration pending |
| 6 | [Code Submission & Judge0](./6.%20Code%20Submission%20%26%20Judge0/README.md) | Target baseline adopted (SUBMIT-D01–SUBMIT-D33); Option B CodeSubmission + SubmissionRun + JudgeRun; 25 function specs + 199 SUBMIT-QA cases; schema/integration pending |
| 7 | [Test Case Evaluation](./7.%20Test%20Case%20Evaluation/README.md) | Target baseline adopted (EVAL-D01–EVAL-D28); 25 function specs + 206 QA cases; aligned to Module 5 ProblemVersion and Module 6 Option B; implementation pending |
| 8 | [Labs & Lab Scoring](./8.%20Labs%20%26%20Lab%20Scoring/README.md) | Adopted target baseline (LAB-D01–LAB-D39); 20 function specs + 191 QA cases; aligned to Modules 5–7 and 10; Labs are not part of any Course (OWN-16.25); implementation pending |
| 9 | [Assessments](./9.%20Assessments/README.md) | Adopted target baseline (ASMT-D01–ASMT-D37); 22 function specs + 193 QA cases; aligned to Modules 5–8 and 10; any number of Groups (OWN-16.30); implementation pending |
| 10 | [Groups](./10.%20Groups/README.md) | Detailed draft — Standard v1.0 aligned; 11 function specs + 149 QA cases; GRP-D01–D17 decisions adopted in the [Product Decision Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and its 2026-11-16 addendum; module-document synchronization in progress |
| 11 | [Contests](./11.%20Contests/README.md) | Detailed draft — 7 core function specs + six submodules (24 functions in total) + 159 QA cases; CON-D01–D28 decisions adopted in the [Product Decision Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and its 2026-11-16 addendum (OWN-2.10, OWN-10.1–10.4); module-document synchronization in progress |
| 11.1 | [Contest Participation](./11.%20Contests/11.1%20Contest%20Participation/README.md) | Detailed draft; eligibility/registration decided (CON-D07/D08/D10, OWN-10.4); synchronization in progress |
| 11.2 | [Contest Submission](./11.%20Contests/11.2%20Contest%20Submission/README.md) | Detailed draft; submission linkage decided (CON-D12); synchronization in progress |
| 11.3 | [Contest Scoring](./11.%20Contests/11.3%20Contest%20Scoring/README.md) | Detailed draft; scoring decided (CON-D15, OWN-2.10 best attempt); synchronization in progress |
| 11.4 | [Contest Penalty](./11.%20Contests/11.4%20Contest%20Penalty/README.md) | Detailed draft; no penalty in v1 (CON-D16, OWN-2.10); synchronization in progress |
| 11.5 | [Contest Ranking](./11.%20Contests/11.5%20Contest%20Ranking/README.md) | Detailed draft; ranking and visibility decided (CON-D18/D19, OWN-10.1/10.3); synchronization in progress |
| 11.6 | [Contest Tie Breaking](./11.%20Contests/11.6%20Contest%20Tie%20Breaking/README.md) | Detailed draft; tie-break decided (CON-D19, OWN-2.10 S3); synchronization in progress |
| 12 | [Certificates](./12.%20Certificates/README.md) | Detailed source-first draft — 9 function specs + 99 QA cases; historical Credentials crosswalk added; CERT-D01–D28 decisions adopted in the [Product Decision Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and its 2026-11-16 addendum (OWN-3.2/3.3/10.5–10.7); module-document synchronization in progress |
| 13 | [Notifications](./13.%20Notifications/README.md) | Detailed source-first draft — 9 function specs + 101 QA cases; legacy email/WebSocket/ephemeral-inbox crosswalk added; NOTIF-D01–D28 decisions adopted in the [Product Decision Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and its 2026-11-16 addendum (OWN-10.8–10.10); module-document synchronization in progress |
| 14 | [Support Tickets](./14.%20Support%20Tickets/README.md) | Detailed source-first draft — 13 function specs + 124 QA cases; legacy negative-evidence crosswalk added; TICKET-D01–D23 decisions adopted in the [Product Decision Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and its 2026-11-16 addendum (OWN-10.11/10.12); module-document synchronization in progress |
| 15 | [Audit Logging](./15.%20Audit%20Logging/README.md) | Detailed source-first draft — 13 function specs + 140 QA cases; AUD-D01–D21 adopted; OWN-3.1 selective fail-closed, OWN-3.5/12.13 production gate and OWN-11.3 metadata limits applied (synchronized 16 Nov 2026); demo audit event list drafted for approval (OWN-16.17); full v1 manifest later |
| 16 | [Student Analytics](./16.%20Student%20Analytics/README.md) | Detailed source-first draft — 14 function specs + 129 QA cases; ANA-D01–D23 adopted (synchronized 16 Nov 2026); analytics definitions decided simply by OWN-16.15 (replaces the OWN-11.5 candidates) |
| 17 | [Functional State Machines](./17.%20Functional%20State%20Machines/README.md) | Source-first draft — 17 function specs + 153 QA cases; 12 legacy machines cross-checked and target AssessmentAttempt, SupportTicket and Plan/Quote/Refund machines added; FSM-D01–D27 adopted with OWN lifecycle decisions (synchronized 16 Nov 2026); central state-transition catalogue (OWN-11.4) drafted 28 Nov 2026, awaiting owner approval |
| 18 | [Edge Cases & Failure Handling](./18.%20Edge%20Cases%20%26%20Failure%20Handling/README.md) | Source-first draft — 12 function specs + 143 QA cases; archived backend/frontend resilience paths rechecked; Modules 1/3/6/7/9/13/14/15/17 reconciled; ERR-D01–D33 adopted with OWN-1.9/3.4/8.2/8.3/11.6/12.15 (synchronized 16 Nov 2026) |

## Cross-module review and implementation readiness

The Modules 1–18 consistency review is recorded in [CROSS-MODULE-REVIEW](./CROSS-MODULE-REVIEW/README.md). Product decisions: [Baseline 2026-11-11](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md) and [addendum 2026-11-16](./CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), including its Section 12 (Sessions 13–14, decided 23 November 2026) and Section 13 (Session 15, decided 23 November 2026; does not authorise implementation or SQL execution). The review includes [entity/schema gaps](./CROSS-MODULE-REVIEW/ENTITY-SCHEMA-ALIGNMENT.md), [RBAC/page/scope alignment](./CROSS-MODULE-REVIEW/RBAC-PAGE-DB-ALIGNMENT.md), [event/state/recovery ownership](./CROSS-MODULE-REVIEW/EVENT-STATE-RESILIENCE.md), [QA and identifier traceability](./CROSS-MODULE-REVIEW/QA-AND-ID-TRACEABILITY.md), and the [implementation readiness/dependency report](./CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md).

**Current readiness:** Not implementation-ready. P0 identity/membership, canonical RBAC, the physical event/outbox/audit model and adopted schema deltas remain open engineering work. The Module 3/6 identifier collision is resolved in repository documentation. Cross-module decisions are recorded in the 11 November 2026 Product Decision Baseline and the 16 November 2026 addendum; owner-spec reconciliation is applied across Modules 1–18 (16–18 Nov 2026); schema/code implementation and QA execution remain pending. QA case counts in this index are recounted in a separate step.
