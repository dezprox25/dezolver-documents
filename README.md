# DEZOLVER — repository guide

DEZOLVER is a multi-module platform specification repository. It separates source documents, the current target functional specifications, and historical implementation evidence so reviewers and engineers can trace requirements without treating old behavior as an approved target.

## Repository folders

| Folder | Purpose | Authority |
|---|---|---|
| [`docs/`](./docs/) | Original source-of-truth materials: system reference, RBAC, conceptual schema, page-to-database mapping, and business flows. | **Highest** — authoritative source evidence. Do not modify these source files during specification repair. |
| [`FUNCTIONAL-SPECIFICATION/`](./FUNCTIONAL-SPECIFICATION/README.md) | Current target functional specifications, function-level detail, QA cases, adopted decision registers, and cross-module review/readiness documents. | Target product decisions and derived requirements, provided they do not contradict `docs/`. |
| [`functional-spec-from-old code/`](./functional-spec-from-old%20code/) | Archived forensic reports and historical implementation evidence. | **Lowest** — context only. It is not a target requirement source and must not override source documents or adopted target decisions. |

## Authority order

When documents conflict, use this order:

1. **`docs/`** — source facts and source-level permission/schema/page/flow evidence.
2. **`FUNCTIONAL-SPECIFICATION/`** — target product decisions and functional interpretation, subject to source evidence and explicit Product Owner approval.
3. **`functional-spec-from-old code/`** — historical behavior/defect evidence only; never copy it into target requirements without an explicit decision and source/owner review.

An adopted decision is a product choice, not proof that its schema migration, API, UI, integration, or QA execution has been implemented. A recommendation is not adopted until the Product Owner explicitly selects it.

## Recommended reading order

1. Start with [the Functional Specification index](./FUNCTIONAL-SPECIFICATION/README.md) and [Functional Specification Standard](./FUNCTIONAL-SPECIFICATION/FUNCTIONAL-SPECIFICATION-STANDARD.md).
2. Read source documents in `docs/`: [system reference](./docs/DEZOLVER-SYSTEM-REFERENCE.md), [RBAC](./docs/source-text/RBAC.md), [conceptual schema](./docs/source-text/scheema.md), [Page–DB Mapping v2](./docs/source-text/Page%20-%20DB%20Mapping%20v2.md), and [Business Flow v2](./docs/source-text/Business%20Flow%20v2.md).
3. Open the relevant module README, then its `FUNCTION-SPECIFICATIONS.md`, `QA-TEST-CASES.md`, and `ADOPTED-DECISIONS.md` when present.
4. Use [Cross-Module Review](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/README.md) for shared entity/schema, RBAC/page, event/state/recovery, QA/identifier, and implementation-readiness dependencies.
5. Consult the historical folder only when a module explicitly cites it, and preserve its LEGACY evidence label.

## Current specification status

- The current target baseline spans Modules 1–18, with owner decisions recorded in each module's decision register where available.
- Modules 1–9 have adopted target baselines; this does not mean their implementation or migrations are complete.
- Modules 10–18 retain open or deferred owner decisions. Module 15 has six adopted decisions and sixteen open decisions (AUD-D07–D22).
- The cross-module implementation-readiness review remains **not implementation-ready**. Canonical identity/membership, RBAC, shared event/outbox/audit contracts, schema deltas, and owner decision dependencies still require resolution.
- QA cases are specification coverage only unless a test execution report explicitly records execution and results.

See the [module index](./FUNCTIONAL-SPECIFICATION/README.md) and [implementation-readiness report](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md) for current detail.

## Identifier conventions

Function, QA, decision, and validation IDs are namespaced by their owning module. The Module 3/Module 6 collision was repaired:

| Module | Identifier prefix examples | Decision/document boundary |
|---|---|---|
| 1 — Authentication & User Lifecycle | `AUTH-F`, `AUTH-QA`, `AUTH-D` | `AUTH-D01–D25` |
| 2 — College / Department / Section | `ORG-F`, `ORG-QA`, `ORG-D` | `ORG-D01–D42` |
| 3 — Subscription & Seat Management | `SUB-F`, `SUB-QA`, `SUB-D`, `SUB-V`, `SUB-R` | `DEZ-SUB-DEC-003` |
| 4 — Course & Enrollment | `COURSE-F`, `COURSE-QA`, `COURSE-D` | `COURSE-D01–D40` |
| 5 — Problem Management | `PROB-F`, `PROB-QA`, `PROB-D` | `PROB-D01–D25` |
| 6 — Code Submission & Judge0 | `SUBMIT-F`, `SUBMIT-QA`, `SUBMIT-D`, `SUBMIT-IV`, `SUBMIT-V`, `SUBMIT-R` | `DEZ-SUBMIT-DECISIONS-006` |
| 7 — Test Case Evaluation | `TEST-F`, `TEST-QA`, `EVAL-D` | Evaluation decision series uses `EVAL-D` |
| 8 — Labs & Lab Scoring | `LAB-F`, `LAB-QA`, `LAB-D` | `LAB-D01–D38` |
| 9 — Assessments | `ASMT-F`, `ASMT-QA`, `ASMT-D` | `ASMT-D01–D36` |
| 10 — Groups | `GRP-F`, `GRP-QA`, `GRP-D` | `GRP-D` |
| 11 — Contests and submodules | `CON-F`, `CON-QA`, `CPART-`, `CSUB-`, `CSCORE-`, `CPEN-`, `CRANK-`, `CTIE-`, `CON-D` | Contest submodules keep their own functional prefixes |
| 12 — Certificates | `CERT-F`, `CERT-QA`, `CERT-D` | `CERT-D01–D28` |
| 13 — Notifications | `NOTIF-F`, `NOTIF-QA`, `NOTIF-D` | `NOTIF-D` |
| 14 — Support Tickets | `TICKET-F`, `TICKET-QA`, `TICKET-D` | `TICKET-D` |
| 15 — Audit Logging | `AUD-F`, `AUD-QA`, `AUD-D` | `AUD-D01–D06` adopted; `AUD-D07–D22` open |
| 16 — Student Analytics | `ANA-F`, `ANA-QA`, `ANA-D` | `ANA-D` |
| 17 — Functional State Machines | `FSM-F`, `FSM-QA`, `FSM-D` | `FSM-D` |
| 18 — Edge Cases & Failure Handling | `ERR-F`, `ERR-QA`, `ERR-D` | `ERR-D` |

**Prefix rule:** `SUB-` belongs to Module 3. `SUBMIT-` belongs to Module 6. Never shorten or normalize either prefix in cross-module references. Use the complete prefixed identifier as the global trace key.
