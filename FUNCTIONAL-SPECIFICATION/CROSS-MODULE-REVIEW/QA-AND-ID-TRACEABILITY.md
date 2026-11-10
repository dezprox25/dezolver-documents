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
| 6 — Code Submission | SUBMIT-QA-001–180 | 180 |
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

## 2. Completed P0 namespace repair: Modules 3 and 6

Module 3 retains its Subscription namespaces:
- Decision IDs: `SUB-D01–SUB-D40`
- QA IDs: `SUB-QA-001–SUB-QA-132`
- Validation rules: `SUB-V01–SUB-V10`
- Business rules: `SUB-R01–SUB-R10`
- Decision document ID: `DEZ-SUB-DEC-003`

Module 6 now uses its submission-specific namespaces:
- Decision IDs: `SUBMIT-D01–SUBMIT-D28`
- QA IDs: `SUBMIT-QA-001–SUBMIT-QA-180`
- Integration/validation requirements in README §8: `SUBMIT-IV01–SUBMIT-IV15`
- Validation rules in README §19: `SUBMIT-V01–SUBMIT-V28`
- Business rules in README §19: `SUBMIT-R01–SUBMIT-R20`
- Decision document ID: `DEZ-SUBMIT-DECISIONS-006`

The previous 28 decision-ID and 132 QA-ID collisions are resolved. The `SUBMIT-IV`, `SUBMIT-V`, and `SUBMIT-R` prefixes also separate the corresponding Module 6 rule sets from Module 3. Module 6 §8 and §19 validation series now have distinct identifiers. No QA case or product decision was added or removed.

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

- Module 3's adopted decision table now uses explicit SUB-D01–SUB-D40 identifiers in its first column.
- Modules 10 and 11 QA files contain the higher counts listed above; their central index figures were stale.
- Several modules explicitly mark tests as decision-gated, implementation-gated or unexecuted. No repository evidence shows that the QA cases across Modules 1–18 were executed in this review.
- Module 3 and Module 6 now have distinct repository-wide decision/QA/rule prefixes. External test-management systems and exported historical runs still require reconciliation because they were not accessible in this repository review.

## 6. QA sign-off gate

1. Verify this repository migration and separately reconcile external test-management exports and historical run references.
2. Confirm every QA test maps to a function and owner decision or source rule.
3. Distinguish decision-blocked, implementation-blocked, not-run and executed states.
4. Add cross-module runs for membership/seat/enrollment; ProblemVersion/submission/evaluation; Lab/Assessment/Contest submissions; outbox/audit/notification; and certificate/analytics eligibility.
5. Preserve the old identifier mapping when cases are renamed or split.


## 7. Module 3 / Module 6 namespace migration — completed

**Status:** Implemented on branch `spec-repair` as one repository change and verified against affected files. This is an identifier/documentation migration only; no product decision or QA outcome changed.

### 7.1 Canonical namespace after repair

| Owner | Decision IDs | QA IDs | Integration/validation requirements | Validation rules | Business rules | Decision document ID |
|---|---|---|---|---|---|---|
| Module 3 — Subscription & Seat Management | `SUB-D01–SUB-D40` | `SUB-QA-001–SUB-QA-132` | `SUB-V01–SUB-V10` | `SUB-V01–SUB-V10` | `SUB-R01–SUB-R10` | `DEZ-SUB-DEC-003` |
| Module 6 — Code Submission & Judge0 | `SUBMIT-D01–SUBMIT-D28` | `SUBMIT-QA-001–SUBMIT-QA-180` | `SUBMIT-IV01–SUBMIT-IV15` (README §8) | `SUBMIT-V01–SUBMIT-V28` (README §19) | `SUBMIT-R01–SUBMIT-R20` (README §19) | `DEZ-SUBMIT-DECISIONS-006` |

Module 6 §8 and §19 use distinct `SUBMIT-IV` and `SUBMIT-V` series. Module 3's existing Subscription identifiers remain unchanged.

### 7.2 Verified collision and inventory results

- 28 decision IDs formerly overlapped; Module 6 now uses `SUBMIT-D`.
- 132 QA IDs formerly overlapped; Module 6 now uses `SUBMIT-QA`.
- Validation-rule prefix overlap is resolved by Module 6's `SUBMIT-V` prefix.
- Business-rule prefix overlap is resolved by Module 6's `SUBMIT-R` prefix.
- Module 6 §8 integration/validation requirement rows use `SUBMIT-IV01–SUBMIT-IV15`.
- Module 6 §19 validation-rule and business-rule rows use `SUBMIT-V01–SUBMIT-V28` and `SUBMIT-R01–SUBMIT-R20`.
- Module 6 decision document ID is `DEZ-SUBMIT-DECISIONS-006`; Module 3 remains `DEZ-SUB-DEC-003`.
- QA inventory remains **2,523 rows**, now with **2,523 distinct bare QA row IDs**. No tests were added, removed, executed, or marked passed.

### 7.3 Selective cross-reference migration

| File / location | Module 6 references migrated | Module 3 references intentionally retained |
|---|---|---|
| Module 6 `README.md` | All `SUB-D`, `SUB-QA`, `SUB-V`, `SUB-R` tokens → `SUBMIT-`; §8 V01–V15 → `SUBMIT-IV` | None found in Module 6 owner files |
| Module 6 `ADOPTED-DECISIONS.md` | Decision IDs → `SUBMIT-D01–D28`; document ID renamed | None |
| Module 6 `QA-TEST-CASES.md` | All 180 QA IDs and internal decision references → `SUBMIT-` | None |
| Module 17 `FUNCTION-SPECIFICATIONS.md`, FSM-F004 | Submission lifecycle/rejudge references D05/D13/D14/D18/D20/D24/D28 → `SUBMIT-D` | FSM-F001/F007/F015 subscription references stay `SUB-D` |
| Module 17 `QA-TEST-CASES.md` | FSM-QA-104 and FSM-QA-126–128 submission/rejudge references → `SUBMIT-D` | FSM-F015 Plan/quote/payment references stay `SUB-D` |
| Module 17 `README.md` | Module 6 state reference D05 → `SUBMIT-D05` | College/Subscription D15 remains Module 3 `SUB-D15` |
| Module 18 `FUNCTION-SPECIFICATIONS.md` | ERR-F003 D10/D28; ERR-F004/F005 D22; ERR-F009 D11/D12; ERR-F012 D19 → `SUBMIT-D` | ERR-F003 D34; ERR-F009 D30/D31/D34; ERR-F012 D38 remain Module 3 |
| Module 18 README and QA | Module 6 idempotency, fairness and Judge0 retry/deadline references → `SUBMIT-D` | Payment/webhook/refund references D30/D31/D32/D34/D35 stay Module 3 |
| Functional Specification index | Module 6 decision range updated to `SUBMIT-D01–D28` | Module 3 remains `SUB-D01–D40` |
| Cross-module review | Module 6 references in Entity Schema, Event/State/Resilience, RBAC/Page/DB and Readiness updated | Module 3 financial references remain `SUB-D` |

### 7.4 Repository verification

- Module 6's three owner files contain no remaining `SUB-D##`, `SUB-QA-###`, `SUB-V##`, or `SUB-R##` identifiers.
- Module 6 has 180 `SUBMIT-QA-001–SUBMIT-QA-180` rows.
- Module 3's adopted-decision table has 40 prefixed `SUB-D01–SUB-D40` rows.
- All module QA files total 2,523 QA rows and 2,523 distinct bare row IDs.
- Module 15 `SUB-D31/SUB-D37` references remain Module 3 financial audit references.
- Module 17 FSM-F001/F007/F015 and Module 18 payment/subscription references remain Module 3 `SUB-D` where topics identify the commercial domain.
- External test-management systems and exported historical runs were not accessible; only repository references were verified.

### 7.5 Migration result and remaining external dependency

The earlier proposal is superseded by this completed repository-only namespace repair. Module 3 IDs and all product decisions remain unchanged. External test-management exports, defect links, dashboards, and historical run references require separate reconciliation before any external cutover.

**Current policy:** `SUB-` is reserved for Module 3 Subscription identifiers; `SUBMIT-` is reserved for Module 6 submission identifiers. Use the prefixed ID as the global trace key.
