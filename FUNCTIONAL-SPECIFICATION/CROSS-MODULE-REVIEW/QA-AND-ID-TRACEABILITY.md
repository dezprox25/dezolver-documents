# QA and Identifier Traceability Review

**Review ID:** DEZ-CMR-001 / QA workstream  
**Updated:** 16 November 2026 — identifier-migration status corrected (R-C03). QA counts in §1 were **not** recounted in this pass; Modules 15, 17 and 18 gained cases on 16 Nov 2026 (AUD-QA-128–131, FSM-QA-131–136, ERR-QA-133–137) and a separate step will recount all totals. 23 November 2026 — Modules 10–18 rows recounted after addendum Section 12: CERT-QA-099, AUD-QA-132, FSM-QA-137–144 and ERR-QA-138–140 added; Module 1–9 rows were not recounted in this pass. 23 November 2026 — Modules 10–18 rows recounted after addendum Section 13: NOTIF-QA-100–101, AUD-QA-133–140, FSM-QA-145–153 and ERR-QA-141–143 added; Module 1–9 rows were not recounted in this pass.

## 1. QA inventory

| Module | QA range | Cases |
|---|---|---:|
| 1 — Authentication | AUTH-QA-001–089 | 89 |
| 2 — Organization | ORG-QA-001–096 | 96 |
| 3 — Subscription & Seats | SUB-QA-001–149 | 149 |
| 4 — Course & Enrollment | COURSE-QA-001–181 | 181 |
| 5 — Problem Management | PROB-QA-001–231 | 231 |
| 6 — Code Submission | SUBMIT-QA-001–199 | 199 |
| 7 — Evaluation | EVAL-QA-001–206 | 206 |
| 8 — Labs | LAB-QA-001–191 | 191 |
| 9 — Assessments | ASMT-QA-001–193 | 193 |
| 10 — Groups | GRP-QA-001–149 | 149 |
| 11 — Contests | CON-QA-001–159 | 159 |
| 12 — Certificates | CERT-QA-001–099 | 99 |
| 13 — Notifications | NOTIF-QA-001–101 | 101 |
| 14 — Support Tickets | TICKET-QA-001–124 | 124 |
| 15 — Audit Logging | AUD-QA-001–140 | 140 |
| 16 — Student Analytics | ANA-QA-001–129 | 129 |
| 17 — State Machines | FSM-QA-001–153 | 153 |
| 18 — Edge Cases | ERR-QA-001–143 | 143 |
| **Total** |  | **2,732** |

The case count is the sum of distinct test identifiers in each module QA file. Each module's own sequence was checked for gaps.

## 2. P0 namespace collision: Modules 3 and 6

Module 3 uses:
- SUB-D01–SUB-D42
- SUB-QA-001–SUB-QA-132

Module 6 uses:
- SUBMIT-D01–SUBMIT-D28
- SUBMIT-QA-001–SUBMIT-QA-180

The original collision affected the first 28 decision IDs and first 132 QA IDs. The owner files now use distinct Module 3 SUB and Module 6 SUBMIT namespaces.

Before the migration there were 132 overlapping QA ID strings (2,391 unique strings for 2,523 cases). After the Module 6 rename there are no overlapping QA IDs.

**Repository documentation migration completed in two passes:** on 11 November 2026 Module 6 owner files moved to SUBMIT-D/SUBMIT-QA (Module 3 retains SUB-D/SUB-QA). The 11 November record overstated completeness: residual `SUB-D` references with Module 6 meaning remained in Module 17 (README §6.1, QA FSM-QA-104/126–128), Module 18 (README §6/§7/§12.2, FUNCTION-SPECIFICATIONS ERR-F003–F005, QA ERR-QA-097/100/125/129) and the cross-module reviews (RBAC-PAGE-DB-ALIGNMENT, TARGET-SCHEMA-BLUEPRINT, ENTITY-SCHEMA-ALIGNMENT, EVENT-STATE-RESILIENCE, IMPLEMENTATION-READINESS). These were corrected on 16 November 2026 (R-C03). External test-management systems were not connected or audited and remain a separate reconciliation step.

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

- Module 3's adopted decision table uses local D01–D42 labels; surrounding text references them as SUB-D01–SUB-D42.
- Modules 10 and 11 QA files contain the higher counts listed above; their central index figures were stale.
- Several modules explicitly mark tests as decision-gated, implementation-gated or unexecuted. No repository evidence shows that the QA cases across Modules 1–18 were executed in this review.
- For external historical references created before the migration, use the module path plus ID as the minimum trace key.

## 6. QA sign-off gate

1. Identifier migration done (11 and 16 Nov 2026); reconcile external test-management references.
2. Confirm every QA test maps to a function and owner decision or source rule.
3. Distinguish decision-blocked, implementation-blocked, not-run and executed states.
4. Add cross-module runs for membership/seat/enrollment; ProblemVersion/submission/evaluation; Lab/Assessment/Contest submissions; outbox/audit/notification; and certificate/analytics eligibility.
5. Preserve the old identifier mapping when cases are renamed or split.


## 7. Module 3 / Module 6 namespace migration map — verified proposal

**Status:** Owner-file migration on 11 November 2026; residual cross-reference correction on 16 November 2026 (see §2). Module 6 decision and QA IDs use SUBMIT-D/SUBMIT-QA. External test-management IDs and records were not available in this repository and still require a separate export/reconciliation.

### 7.1 Canonical namespace proposal

| Owner | Current decision namespace | Proposed decision namespace | Current QA namespace | Proposed QA namespace |
|---|---|---|---|---|
| Module 3 — Subscription & Seat Management | `SUB-D01–SUB-D42` | Retain `SUB-D01–SUB-D42` | `SUB-QA-001–SUB-QA-132` | Retain `SUB-QA-001–SUB-QA-132` |
| Module 6 — Code Submission & Judge0 | `SUBMIT-D01–SUBMIT-D28` | `SUBMIT-D01–SUBMIT-D28` | `SUBMIT-QA-001–SUBMIT-QA-180` | `SUBMIT-QA-001–SUBMIT-QA-180` |

**Namespace rationale:** Module 6 already owns the `SUBMIT-F001–SUBMIT-F025` function namespace. Using `SUBMIT-D` and `SUBMIT-QA` makes its decision and test identifiers consistent with its function identifiers, while preserving Module 3's existing Subscription `SUB` namespace.

### 7.2 Exact collision and count effect

- Original decision collisions: 28; repository documentation collisions remaining: 0.
- Original QA collisions: 132; repository documentation collisions remaining: 0.
- Current module QA inventory: 2,732 test cases (recounted 28 Nov 2026 after OWN-16.40; 2,729 on 24 Nov 2026 after the Session 15 decisions; 2,692 on 23 Nov; 2,634 on 18 Nov; 2,527 before 16 Nov); Module 1–9 rows not recounted; 2,692 after the Session 13–14 decisions; 2,634 on 18 Nov; 2,527 before 16 Nov); previously 2,527); current distinct QA identifiers in this repository: 2,523.
- The namespace change does not add, remove, pass or execute tests.
- External test-management systems were not available for verification and still require a separate mapping/export.

### 7.3 Cross-reference ownership map

Verified owner/cross-reference changes are listed below. The migration has been applied to the documentation repository; external test-management systems remain out of scope.

| File / location | Existing reference | Owner meaning | Proposed treatment |
|---|---|---|---|
| Module 6 `ADOPTED-DECISIONS.md` | `SUBMIT-D01–SUBMIT-D28` | Module 6 submission/Judge0 decisions | Updated and verified |
| Module 6 `QA-TEST-CASES.md` | `SUBMIT-QA-001–180` | Module 6 submission/Judge0 QA cases | Updated and verified; 180 cases retained |
| Module 6 `README.md` | `SUBMIT-D01–D28` | Module 6 target-decision trace and overview | Updated and verified |
| `17. Functional State Machines/FUNCTION-SPECIFICATIONS.md`, FSM-F004 | `SUBMIT-D05/D13/D14/D18/D20/D24/D28` | Module 6 submission lifecycle, processing, cancellation, rejudge, events and attempt atomicity | Updated and verified |
| `18. Edge Cases & Failure Handling/FUNCTION-SPECIFICATIONS.md`, ERR-F003 | `SUBMIT-D10/D28` | Module 6 submission idempotency and attempt replay | Updated to `SUBMIT-D10/D28`; Module 3 `SUB-D34` preserved |
| Same file, ERR-F004 | `SUBMIT-D22` | Module 6 submission rate/fairness limits | Updated to `SUBMIT-D22` |
| Same file, ERR-F005 | `SUBMIT-D22` | Module 6 weighted fair scheduling for code submissions | Updated and verified |
| Same file, ERR-F009 | `SUBMIT-D11/D12` | Module 6 Judge0 retry/deadline/polling contract | Updated to `SUBMIT-D11/D12`; Module 3 `SUB-D30/D31/D34` preserved |
| Same file, ERR-F012 | `SUBMIT-D19` and `SUB-D38` | Module 6 academic source/history retention and Module 3 financial/subscription retention, respectively | Updated Module 6 reference to `SUBMIT-D19`; Module 3 `SUB-D38` preserved |
| `15. Audit Logging/FUNCTION-SPECIFICATIONS.md` | `SUB-D31/SUB-D37` | Module 3 failed/timed-out payment coverage and financial audit catalogue | Keep as Module 3 `SUB-D`; do not rename |
| `15. Audit Logging/QA-TEST-CASES.md` | `SUB-D31/SUB-D37` | Module 3 payment-attempt audit coverage and metadata privacy | Keep as Module 3 `SUB-D`; do not rename |
| `15. Audit Logging/README.md` | `SUB-D31/SUB-D37` | Module 3 financial audit ownership | Keep as Module 3 `SUB-D`; do not rename |
| `17. Functional State Machines/FUNCTION-SPECIFICATIONS.md`, FSM-F001/F007/F015 | `SUB-D15`, `SUB-D11–D18`, `SUB-D02–D06/D11/D16/D27/D28/D30–D40` | Module 3 College/subscription, invoice/payment, Plan/quote/refund lifecycle | Keep as Module 3 `SUB-D`; do not rename |
| Functional Specification index | Module 3 and Module 6 each show their current `SUB-D` ranges | Module-level summaries | Module 6 index now uses `SUBMIT-D01–SUBMIT-D28`; Module 3 remains `SUB-D` |
| `17. Functional State Machines/README.md` §6.1 and `QA-TEST-CASES.md` FSM-QA-104/126–128 | `SUB-D05/D13/D14/D20` | Module 6 submission state/rejudge | Corrected to `SUBMIT-D` on 16 Nov 2026 |
| `18. Edge Cases & Failure Handling/` README §6/§7/§12.2, FUNCTION-SPECIFICATIONS ERR-F003–F005, QA ERR-QA-097/100/125/129 | `SUB-D10/D11/D12/D22/D28` | Module 6 idempotency/retry/deadline/rate | Corrected to `SUBMIT-D` on 16 Nov 2026; Module 3 `SUB-D30/D31/D34/D35/D38/D40` kept |
| Cross-module reviews (RBAC, Blueprint, Entity alignment, Event/State, Readiness) | `SUB-D17`, `SUB-D01–D28`, `SUB-D03/D05/D10/D24/D28` | Module 6 | Corrected to `SUBMIT-D` on 16 Nov 2026 |

### 7.4 Repository scan result

The repository scan covered the Module 3 and 6 decision/README/QA files, Modules 1–2 and 4–5, Modules 7–16, Module 11 submodule documents, Modules 17–18, the Functional Specification index, the cross-module QA/readiness review and system reference.

Verified findings:

- Direct Module 6 decision cross-references outside its owner module were found in Module 17 FSM-F004 and Module 18 ERR-F003/F004/F005/F009/F012.
- Module 15 contains `SUB-D31/SUB-D37` references owned by **Module 3**. These must remain unchanged.
- Module 17's FSM-F001, FSM-F007 and FSM-F015 `SUB-D` references are owned by **Module 3** and must remain unchanged.
- No external `SUB-QA-###` cross-references were found outside the Module 3 owner file and this migration record. Module 6 QA references now use `SUBMIT-QA-###`.
- Modules 7–9, 10–14 and 16 had no direct Module 6 SUB references in the scanned owner documents. Integration links remain through function/event/owner contracts.
- No external test-management system or exported reports were available in this repository scan. They remain a pre-cutover verification dependency.

### 7.5 Controlled migration procedure

1. Product Owner approval is recorded by this repository change.
2. The repository owner/cross-reference inventory is retained in §7.3.
3. All 28 Module 6 decisions and 180 Module 6 QA cases are renamed; Module 3 identifiers are preserved.
4. Module 17/18 cross-references and the Functional Specification index are updated.
5. Repository scan confirmed no legacy Module 6 `SUB-D`/`SUB-QA` owner IDs remain in owner files; residual cross-references were corrected on 16 Nov 2026.
6. All 2,523 QA case rows present at the time of the migration remain (2,732 rows on 28 Nov 2026); no test was executed or reclassified.
7. External test-management IDs, dashboards and defect links still require export and matching old-to-new mapping.

**Current policy:** Module 3 uses `SUB-D`/`SUB-QA`; Module 6 uses `SUBMIT-D`/`SUBMIT-QA`. Use module-qualified IDs for external historical references until test-management reconciliation is complete.
