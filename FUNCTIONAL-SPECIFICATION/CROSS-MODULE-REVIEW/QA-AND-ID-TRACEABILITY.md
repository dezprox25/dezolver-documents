# QA and Identifier Traceability Review

**Review ID:** DEZ-CMR-001 / QA workstream

## 1. QA inventory

| Module | QA range | Cases |
|---|---|---:|
| 1 — Authentication | AUTH-QA-001–068 | 68 |
| 2 — Organization | ORG-QA-001–090 | 90 |
| 3 — Subscription & Seats | SUB-QA-001–132 | 132 |
| 4 — Course & Enrollment | COURSE-QA-001–180 | 180 |
| 5 — Problem Management | PROB-QA-001–200 | 200 |
| 6 — Code Submission | SUB-QA-001–180 | 180 |
| 7 — Evaluation | EVAL-QA-001–200 | 200 |
| 8 — Labs | LAB-QA-001–188 | 188 |
| 9 — Assessments | ASMT-QA-001–188 | 188 |
| 10 — Groups | GRP-QA-001–140 | 140 |
| 11 — Contests | CON-QA-001–148 | 148 |
| 12 — Certificates | CERT-QA-001–088 | 88 |
| 13 — Notifications | NOTIF-QA-001–090 | 90 |
| 14 — Support Tickets | TICKET-QA-001–117 | 117 |
| 15 — Audit Logging | AUD-QA-001–123 | 123 |
| 16 — Student Analytics | ANA-QA-001–129 | 129 |
| 17 — State Machines | FSM-QA-001–130 | 130 |
| 18 — Edge Cases | ERR-QA-001–132 | 132 |
| **Total** |  | **2,523** |

The case count is the sum of distinct test identifiers in each module QA file. Each module's own sequence was checked for gaps.

## 2. P0 namespace collision: Modules 3 and 6

Module 3 uses:
- SUB-D01–SUB-D40
- SUB-QA-001–SUB-QA-132

Module 6 uses:
- SUB-D01–SUB-D28
- SUB-QA-001–SUB-QA-180

The first 28 decision IDs and first 132 QA IDs overlap. A trace using only the bare identifier cannot determine whether it refers to billing/subscription or code submission.

There are 132 overlapping QA ID strings, so 2,523 module test cases reduce to 2,391 unique identifier strings across the repository until a migration is completed.

**Suggested migration, not approved:** retain SUB identifiers for Module 3 and migrate Module 6 to SUBMIT-D and SUBMIT-QA, matching its existing function prefix SUBMIT-F001–SUBMIT-F025. This migration must update Modules 6, 7, 8, 9, 11, 17, 18 and any external test-management links atomically. Do not partially rename references.

## 3. Stale QA references corrected

| Location | Before | QA file reality | Update |
|---|---|---:|---|
| Module 10 README companion link | GRP-QA-001–132 | 140 cases | Update to 140 |
| Functional Specification index, Module 10 | 132 cases | 140 cases | Update to 140 |
| Functional Specification index, Module 11 | 126 cases | 148 cases | Update to 148 |

Module 10 GRP-QA-133–140 add historical Cohort-to-Group regression boundaries. Module 11 CON-QA-127–148 add Event-era and cross-module regression cases.

## 4. Main module function inventory

| Module | Function prefix/range | Count |
|---|---|---:|
| 1 | AUTH-F001–AUTH-F016 | 16 |
| 2 | ORG-F001–ORG-F020 | 20 |
| 3 | SUB-F001–SUB-F024 | 24 |
| 4 | COURSE-F001–COURSE-F025 | 25 |
| 5 | PROB-F001–PROB-F025 | 25 |
| 6 | SUBMIT-F001–SUBMIT-F025 | 25 |
| 7 | TEST-F001–TEST-F025 | 25 |
| 8 | LAB-F001–LAB-F020 | 20 |
| 9 | ASMT-F001–ASMT-F022 | 22 |
| 10 | GRP-F001–GRP-F011 | 11 |
| 11 | CON-F001–CON-F007 | 7 core functions, plus six submodule documents |
| 12 | CERT-F001–CERT-F009 | 9 |
| 13 | NOTIF-F001–NOTIF-F009 | 9 |
| 14 | TICKET-F001–TICKET-F013 | 13 |
| 15 | AUD-F001–AUD-F013 | 13 |
| 16 | ANA-F001–ANA-F014 | 14 |
| 17 | FSM-F001–FSM-F015 | 15 |
| 18 | ERR-F001–ERR-F012 | 12 |
| **Total main function IDs** |  | **305** |

The Module 11 count is only the core CON-F identifiers in the main function specification; the six participation/submission/scoring/penalty/ranking/tie submodule docs are not included in the 305 total.

## 5. Additional traceability observations

- Module 3's adopted decision table uses local D01–D40 labels; surrounding text references them as SUB-D01–SUB-D40. Normalize this during the shared SUB namespace migration.
- Modules 10 and 11 QA files contain the higher counts listed above; their central index figures were stale.
- Several modules explicitly mark tests as decision-gated, implementation-gated or unexecuted. No repository evidence shows that the QA cases across Modules 1–18 were executed in this review.
- Until the Module 3/6 namespace is migrated, use the module path plus ID as the minimum trace key. Do not use bare SUB-QA-001 in global dashboards, defect reports or test-run records.

## 6. QA sign-off gate

1. Approve the identifier migration and update all cross-references in one change.
2. Confirm every QA test maps to a function and owner decision or source rule.
3. Distinguish decision-blocked, implementation-blocked, not-run and executed states.
4. Add cross-module runs for membership/seat/enrollment; ProblemVersion/submission/evaluation; Lab/Assessment/Contest submissions; outbox/audit/notification; and certificate/analytics eligibility.
5. Preserve the old identifier mapping when cases are renamed or split.
