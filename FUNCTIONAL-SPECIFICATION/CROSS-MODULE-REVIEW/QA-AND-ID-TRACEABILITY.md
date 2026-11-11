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

## 2. P0 namespace collision: Modules 3 and 6

Module 3 uses:
- SUB-D01–SUB-D40
- SUB-QA-001–SUB-QA-132

Module 6 uses:
- SUBMIT-D01–SUBMIT-D28
- SUBMIT-QA-001–SUBMIT-QA-180

The original collision affected the first 28 decision IDs and first 132 QA IDs. The owner files now use distinct Module 3 SUB and Module 6 SUBMIT namespaces.

There are 132 overlapping QA ID strings, so 2,523 module test cases reduce to 2,391 unique identifier strings across the repository until a migration is completed.

**Repository documentation migration completed:** Module 3 retains SUB-D/SUB-QA; Module 6 now uses SUBMIT-D/SUBMIT-QA, matching its SUBMIT-F function namespace. Module 6 owner files and the verified Module 17/18 references were updated atomically in the documentation repository. External test-management systems were not connected or audited and remain a separate reconciliation step.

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


## 7. Module 3 / Module 6 namespace migration map — verified proposal

**Status:** Repository documentation migration completed on 11 November 2026. Module 6 decision and QA IDs now use SUBMIT-D/SUBMIT-QA. External test-management IDs and records were not available in this repository and still require a separate export/reconciliation.

### 7.1 Canonical namespace proposal

| Owner | Current decision namespace | Proposed decision namespace | Current QA namespace | Proposed QA namespace |
|---|---|---|---|---|
| Module 3 — Subscription & Seat Management | `SUB-D01–SUB-D40` | Retain `SUB-D01–SUB-D40` | `SUB-QA-001–SUB-QA-132` | Retain `SUB-QA-001–SUB-QA-132` |
| Module 6 — Code Submission & Judge0 | `SUBMIT-D01–SUBMIT-D28` | `SUBMIT-D01–SUBMIT-D28` | `SUBMIT-QA-001–SUBMIT-QA-180` | `SUBMIT-QA-001–SUBMIT-QA-180` |

**Namespace rationale:** Module 6 already owns the `SUBMIT-F001–SUBMIT-F025` function namespace. Using `SUBMIT-D` and `SUBMIT-QA` makes its decision and test identifiers consistent with its function identifiers, while preserving Module 3's existing Subscription `SUB` namespace.

### 7.2 Exact collision and count effect

- Decision collisions: `SUB-D01–SUB-D28` — 28 overlapping identifier strings.
- QA collisions: `SUB-QA-001–SUB-QA-132` — 132 overlapping identifier strings.
- Current module QA inventory: 2,523 test cases.
- Current distinct bare QA ID strings in this repository: 2,523.
- After an approved and complete Module 6 rename: 2,523 distinct bare QA ID strings, assuming the full repository and any connected test-management system are updated and no other collisions are introduced.
- The inventory count remains 2,523; renaming does not add, remove, pass, or execute tests.

### 7.3 Cross-reference ownership map

Verified owner/cross-reference changes are listed below. The migration has been applied to the documentation repository; external test-management systems remain out of scope.

| File / location | Existing reference | Owner meaning | Proposed treatment |
|---|---|---|---|
| Module 6 `ADOPTED-DECISIONS.md` | `SUBMIT-D01–SUBMIT-D28` | Module 6 submission/Judge0 decisions | Updated and verified |
| Module 6 `QA-TEST-CASES.md` | `SUBMIT-QA-001–180` | Module 6 submission/Judge0 QA cases | Updated and verified; 180 cases retained |
| Module 6 `README.md` | `SUBMIT-D01–D28` | Module 6 target-decision trace and overview | Updated and verified |
| `17. Functional State Machines/FUNCTION-SPECIFICATIONS.md`, FSM-F004 | `SUB-D05/D13/D14/D18/D20/D24/D28` | Module 6 submission lifecycle, processing, cancellation, rejudge, events and attempt atomicity | Updated to corresponding `SUBMIT-D` references |
| `18. Edge Cases & Failure Handling/FUNCTION-SPECIFICATIONS.md`, ERR-F003 | `SUB-D10/D28` | Module 6 submission idempotency and attempt replay | Updated to `SUBMIT-D10/D28`; Module 3 `SUB-D34` preserved |
| Same file, ERR-F004 | `SUB-D22` | Module 6 submission rate/fairness limits | Updated to `SUBMIT-D22` |
| Same file, ERR-F005 | `SUB-D22` | Module 6 weighted fair scheduling for code submissions | Change to `SUBMIT-D22` |
| Same file, ERR-F009 | `SUB-D11/D12` | Module 6 Judge0 retry/deadline/polling contract | Updated to `SUBMIT-D11/D12`; Module 3 `SUB-D30/D31/D34` preserved |
| Same file, ERR-F012 | `SUB-D19` and `SUB-D38` | Module 6 academic source/history retention and Module 3 financial/subscription retention, respectively | Updated Module 6 reference to `SUBMIT-D19`; Module 3 `SUB-D38` preserved |
| `15. Audit Logging/FUNCTION-SPECIFICATIONS.md` | `SUB-D31/SUB-D37` | Module 3 failed/timed-out payment coverage and financial audit catalogue | Keep as Module 3 `SUB-D`; do not rename |
| `15. Audit Logging/QA-TEST-CASES.md` | `SUB-D31/SUB-D37` | Module 3 payment-attempt audit coverage and metadata privacy | Keep as Module 3 `SUB-D`; do not rename |
| `15. Audit Logging/README.md` | `SUB-D31/SUB-D37` | Module 3 financial audit ownership | Keep as Module 3 `SUB-D`; do not rename |
| `17. Functional State Machines/FUNCTION-SPECIFICATIONS.md`, FSM-F001/F007/F015 | `SUB-D15`, `SUB-D11–D18`, `SUB-D02–D06/D11/D16/D27/D28/D30–D40` | Module 3 College/subscription, invoice/payment, Plan/quote/refund lifecycle | Keep as Module 3 `SUB-D`; do not rename |
| Functional Specification index | Module 3 and Module 6 each show their current `SUB-D` ranges | Module-level summaries | Module 6 index now uses `SUBMIT-D01–SUBMIT-D28`; Module 3 remains `SUB-D` |

### 7.4 Repository scan result

The repository scan covered the Module 3 and 6 decision/README/QA files, Modules 1–2 and 4–5, Modules 7–16, Module 11 submodule documents, Modules 17–18, the Functional Specification index, the cross-module QA/readiness review and system reference.

Verified findings:

- Direct Module 6 decision cross-references outside its owner module were found in Module 17 FSM-F004 and Module 18 ERR-F003/F004/F005/F009/F012.
- Module 15 contains `SUB-D31/SUB-D37` references owned by **Module 3**. These must remain unchanged.
- Module 17's FSM-F001, FSM-F007 and FSM-F015 `SUB-D` references are owned by **Module 3** and must remain unchanged.
- No external `SUB-QA-###` cross-references were found outside the Module 3 owner file and this migration record. Module 6 QA references now use `SUBMIT-QA-###`.
- Modules 7–9, 10–14 and 16 did not contain direct `SUB-D` or `SUB-QA` references in the scanned files. Their integration links are primarily through function/event/owner contracts and must still be checked after the rename with a repository-wide search.
- No external test-management system or exported reports were available in this repository scan. They remain a pre-cutover verification dependency.

### 7.5 Controlled migration procedure

1. Product Owner approval is recorded by this repository change.
2. The repository owner/cross-reference inventory is retained in §7.3.
3. All 28 Module 6 decisions and 180 Module 6 QA cases are renamed; Module 3 identifiers are preserved.
4. Module 17/18 cross-references and the Functional Specification index are updated.
5. Repository scan confirmed no legacy Module 6 `SUB-D`/`SUB-QA` owner IDs remain.
6. All 2,523 QA case rows remain present; no test was executed or reclassified.
7. External test-management IDs, dashboards and defect links still require export and matching old-to-new mapping.

**Current policy:** Module 3 uses `SUB-D`/`SUB-QA`; Module 6 uses `SUBMIT-D`/`SUBMIT-QA`. Use module-qualified IDs for external historical references until test-management reconciliation is complete.
