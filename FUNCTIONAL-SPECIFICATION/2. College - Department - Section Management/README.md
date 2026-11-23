# 2. College / Department / Section Management

**Document ID:** DEZ-ORG-FS-002  
**Document type:** Functional Specification  
**Version:** 0.6 — Addendum Section 12 applied (OWN-13.6, 2026-11-23); earlier: addendum 2026-11-16 (OWN-2.4, OWN-7.5, OWN-7.7, OWN-7.11, OWN-7.12, OWN-7.14)  
**Status:** Detailed draft — ORG-D01–ORG-D43 adopted (ORG-D21/D29/D33/D34/D35/D40 amended 2026-11-16; ORG-D11/D43 amended 2026-11-23 by OWN-13.6); schema and cross-module implementation pending  
**Repository target:** `FUNCTIONAL-SPECIFICATION/2. College - Department - Section Management/README.md`  
**Review basis:** Functional Specification Standard v1.0; Business Flow (original and v2); Page-to-DB Mapping (original and v2); RBAC; schema  
**QA companion:** [ORG QA Test Cases](./QA-TEST-CASES.md)

> **Evidence boundary:** This is a source-grounded target functional draft. Schema and page mappings confirm represented data/pages, not implemented workflows. ORG-D01–ORG-D43 were resolved using the recommended baseline authorized by the product owner and the [Product Decision Baseline addendum of 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md); the adopted decision record supersedes conflicting TBD wording. Legacy findings are document-reported historical evidence only.

---

## 1. Purpose and module outcome

Define the organizational structure used by DEZOLVER:

`College → Department → Section`

The module provides the organization records and parent-child relationships needed to scope Finance Team, HOD, Manager, and Student activity. At completion, the organization hierarchy must be represented consistently, and protected organization operations must be restricted to the actor's authorized role and scope.

The module does **not** define user credential/invitation behavior, subscription billing/seat arithmetic, academic enrollment, or the platform-wide audit/state-machine implementations owned by other modules.

## 2. Scope

### 2.1 In scope
- College records and College Management / College Details context.
- College onboarding record context and the business-flow transition to College Created.
- Department records under a College.
- Section records under a Department.
- Department HOD reference and HOD-to-department consistency.
- Organizational references used by User: `collegeId`, `departmentId`, `sectionId`.
- Parent-child integrity, tenant isolation, hierarchy lookups, and scope filtering.
- Organization status field and status-related decisions.
- College/Department seat fields as data references only; seat accounting belongs to Module 3.
- Organization-related audit and cross-module dependencies.

### 2.2 Out of scope / delegated ownership

| Concern | Owner / boundary |
|---|---|
| User create/edit/delete, role changes, credentials, invitations, account activation | Module 1. This module defines organization-reference validity only. |
| Subscription, billing, purchased seats, seat accounting, allocation, quota enforcement | Module 3. This module does not define seat calculations. |
| Course assignment to Section, enrollment eligibility | Module 4. (No academicBatch in v1 — ORG-D35, OWN-7.5.) |
| Group and Group-to-Section/Manager scope details | Module 10. |
| Notifications | Module 13. |
| Audit event catalog, retention, audit UI | Module 15. |
| Canonical lifecycle state machines | Module 17. |
| Common failure/retry/consistency patterns | Module 18. |

## 3. Source documents and evidence

### 3.1 Source set
- `docs/source-text/Business Flow.md`
- `docs/source-text/Business Flow v2.md`
- `docs/source-text/Page - DB Mapping.md`
- `docs/source-text/Page - DB Mapping v2.md`
- `docs/source-text/RBAC.md`
- `docs/source-text/scheema.md`
- `FUNCTIONAL-SPECIFICATION/FUNCTIONAL-SPECIFICATION-STANDARD.md`

### 3.2 Source interpretation

| Source | Source-supported content | Limit |
|---|---|---|
| Business Flow original and v2 | SUPER_ADMIN starts college onboarding; flow depicts College Onboarding → College Created → Setup → Finance Team → Subscription. HOD handles department-level academic structure; Manager operates within assigned Section. | Diagrams are high-level; they do not define exact UI, approvals, lifecycle transitions, invitations, or validation messages. |
| RBAC | SUPER_ADMIN global; Finance Team college-scoped; HOD college+department-scoped; Manager college+department+section/permitted group; Student self+permitted academic data. College Management: SUPER_ADMIN Full CRUD, Finance Team View, HOD View in matrix. Department Management: SUPER_ADMIN Full CRUD, Finance Team View, HOD View/Update. | Dedicated Section Management row and detailed field-level permissions are not explicitly specified. |
| Page-to-DB Mapping original and v2 | SUPER_ADMIN College Management and College Details pages map to College/User/Department/Section and related entities; HOD Department Management maps to College/Department/Section. | Page/entity mapping is not a workflow or UI field specification. |
| Schema | College, Department, Section, User, CollegeOnboarding entities and fields; Department has `collegeId` and `hodId`; Section has `departmentId`; User has `collegeId`, `departmentId`, `sectionId`. | Schema does not establish requiredness, uniqueness, cascade behavior, field editability, workflow states, or implementation. |

### 3.3 Evidence labels used
- **Source-confirmed:** explicit source fact.
- **Legacy-verified:** verified directly in implementation/forensic evidence. No legacy implementation verification is included in this document.
- **Target requirement:** approved target behavior. None of the newly authored recommendations in this draft are product-approved.
- **Derived:** logical safeguard or relationship conclusion based on source facts.
- **Recommendation:** suggested behavior requiring approval.
- **TBD / Decision Required:** absent, ambiguous, or conflicting source information.

### 3.4 Legacy-code forensic comparison (historical evidence only)

**Historical sources:** legacy Module 02 README (archived at commit `3b73b7c`: `functional-spec-from-old code/module-02-org/README.md`) and legacy Module 02 specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-02-org/SPECIFICATION.md`). The folder was deleted from the working tree; the links were replaced with plain-text archive references (OWN-6.1).

**Evidence qualification:** These files are forensic reports about an older Dezolver v2.0.0 implementation. This review examined the reports as documents; it did not independently re-open or re-test the legacy application source. Findings below are legacy-document-reported, not verified facts about the current target implementation, and are not target requirements.

The legacy reports describe a NestJS tenancy domain, PostgreSQL tenancy schema, React/Vite platform and tenant UI, Prisma multi-schema persistence, Redis tenant-status caching, transactional outbox, BullMQ background jobs and AWS S3 roster uploads. The legacy model used Tenant (including college/direct kinds), unique subdomain and JSON configuration, with Cohort as the academic grouping entity. The reports found no independent Department or Section models/endpoints/views; department/section-like names were represented in Cohort.name. A legacy Invitation entity held tenant, email, role, optional cohort, token, status and expiry/acceptance metadata.

This differs materially from the target schema, which explicitly defines College, Department and Section as separate entities. **Do not replace the target College → Department → Section hierarchy with the historical Tenant → Cohort model.**

The old-code reports describe onboarding with a 14-day trial subscription, tenant listing/detail/configuration, Cohort list/create, invitation issue/list/revoke/accept, CSV roster import and scheduled overdue-subscription suspension plus personal-data anonymization/purge. These are historical behaviors only. Subscription provisioning belongs to Module 3; invitation/credential behavior belongs to Module 1; purge is not carried forward. In particular, the legacy reports identify (1) an invitation acceptance backend/frontend mismatch where the UI expected an access token but the reported backend path did not create a User or issue a token, and (2) a CSV queue payload defect where the producer omitted worker-required s3Key and type fields.

Legacy Tenant states/timers, including pending/trial/active/suspended/expired/cancelled/purged, 14-day trial, 03:00 IST suspension job and 04:00 IST purge job, are not adopted. (A 7-day single-use invitation link **is** adopted for the target, by Product Owner decision rather than from legacy: AUTH-D26 / OWN-2.1, consistent with FSM-D08. The earlier statement that 7-day invitation expiry is not adopted is withdrawn.) Current College uses EntityStatus. Module 17 owns status transitions; Module 3 owns subscription effects. Legacy role names and Tenant/Cohort/Invitation IDs do not map one-to-one to target roles or entities.

### 3.5 Adopted product decision baseline

The product owner authorized using the recommended answers for the remaining minimal Module 2 decisions on 2026-11-06. ORG-D01–ORG-D42 are therefore adopted as the Module 2 target baseline; ORG-D43 and amendments to ORG-D21/D29/D33/D34/D35/D40 were added from the Product Decision Baseline addendum of 2026-11-16. The detailed decisions, required schema deltas, RBAC alignment and cross-module contracts are recorded in [ADOPTED-DECISIONS.md](./ADOPTED-DECISIONS.md). That decision record supersedes any conflicting TBD or “recommendation not approved” text in this specification and its QA companion. It does not assert that the required schema, API, UI or dependent-module changes are already implemented.

## 4. Terminology

| Term | Meaning in this specification | Evidence |
|---|---|---|
| College | Tenant-level organization record | Source-confirmed schema/RBAC |
| Department | Academic organizational unit belonging to one College | Source-confirmed schema |
| Section | Academic/operational unit belonging to one Department | Source-confirmed schema |
| HOD | Role responsible for assigned College+Department scope | Source-confirmed RBAC |
| Manager | Role operating within assigned College+Department+Section / permitted Group scope | Source-confirmed RBAC |
| Parent chain | College → Department → Section relationship | Source-confirmed / derived |
| Organization assignment | User references to College, Department, and Section | Source-confirmed schema; workflow delegated to Module 1 |

## 5. Actors, roles, permissions, and scope

### 5.1 Source-based permission matrix

| Organization action | SUPER_ADMIN | FINANCE_TEAM | HOD | MANAGER | STUDENT | Status |
|---|---|---|---|---|---|---|
| View College | Allow globally | Allow assigned College | Limited parent College identity context only; no College Management/admin API (ORG-D12) | No management permission shown | No management permission shown | Adopted — ORG-D12/D13 |
| Create / update / delete College | Full CRUD | Deny for write | Deny for write | Deny | Deny | Source-confirmed RBAC |
| View Department | Allow globally | Allow within assigned College | Allow assigned Department | No management permission shown | No management permission shown | Source-confirmed RBAC |
| Create Department | Allow globally | Deny | Not explicitly allowed | Deny | Deny | Source-confirmed RBAC |
| Update Department | Allow globally (non-system fields except seats) | Deny | Name and code only, within assigned Department (ORG-D20) | Deny | Deny | Adopted — ORG-D20 |
| Delete Department | Reversible archive/restore only; no physical delete (ORG-D23/D42) | Deny | Deny | Deny | Deny | Adopted — ORG-D23/D42 |
| View Section | Allow globally | Department-level aggregate Section counts only (ORG-D13/D26) | Sections of assigned Department | Assigned Section context only, not configuration access | No organization-admin access | Adopted — ORG-D24/D26 |
| Create / update / archive / restore Section | Allow | Deny | Allow within assigned Department (ORG-D24) | Deny | Deny | Adopted — ORG-D24/D28/D42 |
| Assign/change Department HOD | Allow | Allow within assigned College (ORG-D29, amended by OWN-2.4) | Deny | Deny | Deny | Adopted — ORG-D29–D31 |
| Assign Manager to Section(s) | Allow | Deny — no Section-level permission (OWN-7.11) | Allow within assigned Department (ORG-D34, amended by OWN-7.11) | Deny | Deny | Adopted — ORG-D34 |
| Create HOD / Manager accounts | Allow | Allow within assigned College (ORG-D29/D43, OWN-2.4) | Manager only (AUTH-D04) | Deny | Deny | Adopted — AUTH-D04/D21; ORG-D43 |
| View organization hierarchy | Global | Assigned College only | Assigned College+Department | Assigned College+Department+Section | Own permitted context only; no admin browsing | Derived from scope |

**Important:** “Full CRUD” for College and Department is the explicit RBAC matrix wording. Physical deletion and cascade are not permitted; delete means reversible archive/restore (ORG-D23/D28/D42).

### 5.2 Role scope
- **SUPER_ADMIN:** global/platform-wide.
- **FINANCE_TEAM:** assigned College only.
- **HOD:** assigned College + Department.
- **MANAGER:** assigned College + Department + assigned Section / permitted Group.
- **STUDENT:** own records + permitted academic resources; no organization administration.

### 5.3 Mandatory server-side authorization

For every protected organization request, server-side checks must establish:
1. Authenticated actor and active authorization context (Module 1).
2. Permission for the requested action.
3. College scope.
4. Department scope where relevant.
5. Section scope where relevant.
6. Parent-child consistency and ownership/membership where applicable.

**Source-confirmed RBAC principle:** frontend visibility is not security. A client-supplied College/Department/Section ID must not override server-derived scope. Unauthorized requests must not expose protected records or perform writes.

## 6. Navigation and entry points

| Page / entry point | Role | Source mapping | What can be specified now |
|---|---|---|---|
| College Management | SUPER_ADMIN | Page-to-DB Mapping | Page exists and is associated with College/User/Department/Section/Subscription. Required in the demo with create, view, update and controlled archive/deactivate (ORG-D43, OWN-2.4); create only through onboarding → review → approval → explicit creation, never directly (ORG-D11, amended by OWN-13.6). Pagination: default 20, choices 20/50/100, maximum 100, newest first, with total records/page/page size/total pages (ORG-D21, amended by OWN-7.14). Layout is UI design. |
| College Details | SUPER_ADMIN | Page-to-DB Mapping | Page exists and maps College/Department/Section/User. Detail tabs/fields/actions TBD. |
| Department Management | HOD | Page-to-DB Mapping | Page exists and maps College/Department/Section. Exact field-level controls TBD. |
| College onboarding flow | SUPER_ADMIN in Business Flow | Business Flow original/v2 | High-level flow exists; intake channel and approval UI TBD. |
| Direct URL/API / system events | All applicable roles | RBAC security principle | Must enforce server authorization and scope; route/API names are not supplied. |

## 7. Functional inventory

Function IDs are stable and module-specific. The status column cites the adopted decisions in [ADOPTED-DECISIONS.md](./ADOPTED-DECISIONS.md); function narratives below may still carry older TBD wording that those decisions supersede.

| Function ID | Function | Primary actor | Type | Specification status |
|---|---|---|---|---|
| ORG-F001 | Create / capture College onboarding record | SUPER_ADMIN (ORG-D01) | Workflow/Create | Adopted — ORG-D01/D02/D05 |
| ORG-F002 | View onboarding records and details | SUPER_ADMIN | Read | Adopted — ORG-D03/D04; pagination OWN-7.14 |
| ORG-F003 | Review onboarding record | SUPER_ADMIN (ORG-D03) | Workflow/Update | Adopted — ORG-D03/D04 |
| ORG-F004 | Create College from an APPROVED onboarding record (no direct create) | SUPER_ADMIN | Create/workflow | Adopted — ORG-D06–D11 (D11 amended by OWN-13.6); demo scope ORG-D43 |
| ORG-F005 | List and view Colleges | SUPER_ADMIN; scoped Finance/HOD view where allowed | Read | Draft |
| ORG-F006 | Update College details | SUPER_ADMIN | Update | Adopted — ORG-D14/D15 |
| ORG-F007 | Change College status | SUPER_ADMIN | Lifecycle | Adopted — ORG-D16–D18 |
| ORG-F008 | Create Department under College | SUPER_ADMIN | Create | Draft |
| ORG-F009 | View/list Department and hierarchy | SUPER_ADMIN/Finance/HOD by scope | Read | Draft |
| ORG-F010 | Update Department details | SUPER_ADMIN; HOD name/code only (ORG-D20) | Update | Adopted — ORG-D20/D22 |
| ORG-F011 | Delete Department (reversible archive) | SUPER_ADMIN | Archive/restore | Adopted — ORG-D23/D42 |
| ORG-F012 | Create Section under Department | SUPER_ADMIN; assigned HOD (ORG-D24) | Create | Adopted — ORG-D24/D25 |
| ORG-F013 | View/list Sections | SUPER_ADMIN/HOD/Finance/Manager by scope | Read | Draft |
| ORG-F014 | Update Section details | SUPER_ADMIN; assigned HOD (ORG-D24) | Update | Adopted — ORG-D24/D25/D27 |
| ORG-F015 | Delete Section (reversible archive) | SUPER_ADMIN; assigned HOD (ORG-D24) | Archive/restore | Adopted — ORG-D28/D42 |
| ORG-F016 | Assign/change Department HOD | SUPER_ADMIN; FINANCE_TEAM within its College (ORG-D29) | Assignment | Adopted — ORG-D29–D31, D40 (OWN-2.4, OWN-7.12) |
| ORG-F017 | Validate user organization placement | Module 1 user provisioning/update with Module 2 constraints | Validation | Adopted — ORG-D32–D35 (OWN-7.5, OWN-7.7, OWN-7.11) |
| ORG-F018 | Resolve/filter organization hierarchy by actor scope | System / authorized actor | Read/security | Derived |
| ORG-F019 | Validate parent-child relationships and prevent cross-scope writes | System | Validation/security | Derived |
| ORG-F020 | Handle organization status and hierarchy impact | SUPER_ADMIN / system | Lifecycle/cross-module | Adopted — ORG-D16–D18/D39 |

## 8. Detailed function specifications

### ORG-F001 — Create / capture College onboarding record

**Requirement status:** Source-confirmed business-flow concept; intake workflow TBD  
**Specification status:** Decision required  
**Priority:** TBD  
**Primary actor:** SUPER_ADMIN is shown initiating onboarding; whether an external College contact can submit is TBD.  
**Supporting actor:** System; reviewer identity is represented by schema field `reviewedById`.

#### 8.1 Purpose and outcome
Capture prospective College details in a `CollegeOnboarding` record before the high-level flow reaches College Created. The source Business Flow depicts onboarding but does not define the intake actor, exact form, or workflow.

#### 8.2 Permissions and scope
- SUPER_ADMIN: source shows onboarding initiation; create permission for the onboarding record is derived from this flow.
- External submitter: TBD.
- Finance Team/HOD/Manager/Student: no source-confirmed onboarding-create permission.

#### 8.3 Preconditions
- Actor is authenticated/authorized per Module 1 if submission is restricted to platform users.
- Required onboarding fields and duplicate handling must be approved before implementation (ORG-D01/D02).

#### 8.4 Entry point and UI behavior
- Entry point: College Onboarding step in the Business Flow.
- Page/form layout, whether onboarding is public or internal, save-draft behavior, and confirmation text are TBD.
- The source does not specify a status queue, wizard, or step count; do not assume one.

#### 8.5 Inputs

| Field | Schema type | Required? | Source/validation |
|---|---|---|---|
| `collegeName` | varchar(255) | TBD | Field exists; non-empty rule and normalization TBD |
| `contactPerson` | varchar(255) | TBD | Field exists; requiredness TBD |
| `contactEmail` | varchar(255) | TBD | Field exists; format/uniqueness TBD |
| `phone` | varchar(30) | TBD | Field exists; format/country code TBD |
| `address` | text | TBD | Field exists; requiredness/format TBD |
| `studentCount` | int | TBD | Field exists; non-negative and allowed range TBD |
| `departmentDetails` | JSON | TBD | Field exists; structure/validation TBD |
| `paymentStatus` | varchar(30) | System/flow TBD | Allowed values and whether it is set during intake TBD |

System fields: `id`, `createdAt`, `updatedAt`. Exact generation and update rules are schema-level assumptions/TBD.

#### 8.6 Main flow (source-supported outline)
1. The initiating actor opens the College Onboarding flow.
2. Actor supplies the onboarding data required by the approved form (exact field requirements TBD).
3. System validates the approved fields and persists a `CollegeOnboarding` record.
4. System returns a success result and onboarding reference (UI/result format TBD).
5. Record becomes available for review if a review process is approved (ORG-F002/F003).

#### 8.7 Business rules and validation
- ONB-R01: `CollegeOnboarding` is a separate schema entity from `College` (source-confirmed).
- ONB-R02: The Business Flow links onboarding conceptually to College Created; conversion/linking mechanism is TBD.
- ONB-R03: Duplicate college-name/domain/contact detection is not defined; do not enforce a uniqueness rule until approved.
- ONB-R04: `departmentDetails` JSON shape is unspecified; do not invent nested field contracts.

#### 8.8 System/data behavior
- Create a `CollegeOnboarding` record with submitted fields and timestamps (entity fields source-confirmed; write behavior derived from onboarding flow).
- Schema has no explicit `collegeId` field on CollegeOnboarding in the supplied diagram. Linking to a College requires decision/schema review.
- No automatic College creation, subscription activation, or Finance Team provisioning is confirmed by this function.

#### 8.9 Success, alternate, and failure paths
- Success: onboarding record is saved; actor receives confirmation/reference (confirmation UX TBD).
- Invalid field: reject the invalid submission; exact client/server validation and message TBD.
- Duplicate candidate: handling TBD; do not silently merge or reject without a decision.
- Save failure: preserve user input where possible is a recommendation, not approved; retry/idempotency TBD.
- Unauthorized actor: deny; no onboarding data should be disclosed/created.

#### 8.10 Audit, notification, privacy
- Onboarding may contain contact information and address; access, retention, privacy notice, and audit requirements need approval.
- Audit event/notification details belong to Modules 13/15 and are not defined here.

#### 8.11 Acceptance criteria
- AC-ORG-F001-1: Authorized onboarding submission creates one onboarding record containing the supplied accepted fields.
- AC-ORG-F001-2: Unauthorized submission does not create a record.
- AC-ORG-F001-3: System does not create a College or activate subscription unless an approved conversion/activation rule is defined.
- AC-ORG-F001-4: Required fields and duplicate behavior remain configurable/decision-bound until ORG-D01/D02 are approved.

#### 8.12 QA
See ORG-QA-001–006 in the QA companion. Required form validation and final actor policy are blocked by decisions.

#### 8.13 Unresolved items
ORG-D01, ORG-D02, ORG-D03, ORG-D04, ORG-D05.

---

### ORG-F002 — View onboarding records and details

**Requirement status:** Derived from onboarding/review business flow and schema  
**Specification status:** Decision required  
**Primary actor:** SUPER_ADMIN/reviewer (reviewer identity field exists; list page is not mapped explicitly).

- Permission: SUPER_ADMIN-only is a recommendation; confirm reviewer roles and whether Finance Team can view.
- Entry point: onboarding review context; page/route not shown in Page-to-DB Mapping.
- Data displayed: CollegeOnboarding fields; whether contact details, paymentStatus, or departmentDetails are visible to each role is TBD.
- Scope: onboarding records are platform-wide if SUPER_ADMIN-only. Any delegated reviewer must have a defined scope.
- Flow: actor requests list/detail → server checks reviewer permission → retrieves only permitted onboarding records → UI displays data. Search/filter/sort layout is UI design. Pagination: default 20, choices 20/50/100, maximum 100, newest first, with total records/page/page size/total pages (ORG-D21, amended by OWN-7.14).
- Data changes: none.
- Failure: unauthorized access denied; nonexistent ID returns not-found without revealing unrelated records; loading/error UX TBD.
- Acceptance: only approved reviewers can retrieve onboarding; returned record is limited to permitted data; no record mutation occurs from read.
- QA: ORG-QA-007–009.
- Decisions: ORG-D03/D04/D05/D06.

### ORG-F003 — Review onboarding record

**Requirement status:** Schema-confirmed reviewer fields; workflow decision required  
**Primary actor:** reviewer role TBD (SUPER_ADMIN shown in business flow is a possible actor, not a confirmed review permission).

- Schema: `reviewedById`, `reviewedAt` exist on CollegeOnboarding.
- Review outcomes (approve/reject/request changes), status field, comments, and transition rules are not defined.
- Entry point, actions, confirmation dialog, required review notes, and notification behavior are TBD.
- Approved future flow must validate that record exists and is eligible for review; update reviewer reference/time only when a review action is approved.
- Do not infer `paymentStatus` to mean onboarding approval status; field semantics are not documented.
- Acceptance: review actor and timestamp are recorded only for an approved review event; unauthorized actor cannot review; review does not create a College unless conversion is explicitly part of the approved action.
- QA: ORG-QA-010–013.
- Decisions: ORG-D03–D07.

### ORG-F004 — Create College from an approved onboarding record

**Requirement status:** College creation source-confirmed; conversion is onboarding-led (ORG-D06/D07/D11, ORG-D11 amended by OWN-13.6)  
**Primary actor:** SUPER_ADMIN  
**Permissions:** SUPER_ADMIN Full CRUD in College Management.

#### Inputs and schema fields
College:
- `name` varchar(255)
- `domain` varchar(255)
- `status` EntityStatus
- `totalSeats` int
- `usedSeats` int
- `id`, `createdAt`, `updatedAt`

Requiredness, default status and uniqueness are adopted (ORG-D08/D09); seat counters are Module 3-owned (ORG-D10). Field mapping from the onboarding record is UI/engineering design.

> **No direct create (ORG-D11, amended by OWN-13.6, 2026-11-23):** a College is created only by the explicit Create College action on an APPROVED CollegeOnboarding record. A streamlined single administrative interface may lead SUPER_ADMIN through onboarding capture, review, approval and creation on one screen, but each step is still recorded and the create call is rejected unless the onboarding record is APPROVED. There is no College-create API or UI that bypasses approval.

#### Main flow
1. SUPER_ADMIN opens the Create College action on an APPROVED onboarding record (from College Management or the onboarding review screen).
2. System displays College creation fields approved by product.
3. Actor submits.
4. Server validates SUPER_ADMIN global scope, that the onboarding record is APPROVED and not yet linked, and the approved College constraints.
5. Server creates a College record and sets CollegeOnboarding.collegeId in the same transaction (ORG-D06).
6. Server returns the new College record and navigates/updates the management UI (exact UX TBD).

#### Rules / data
- College is the parent of Department.
- Creation always originates from an APPROVED onboarding record (ORG-D11, amended by OWN-13.6); the CollegeOnboarding.collegeId link prevents duplicate conversion (ORG-D06/D07).
- Seat counters must not be initialized/updated using assumptions from this module; Module 3 owns seat policy.
- Physical/soft deletion is not defined by creation behavior.

#### Failure/alternate
- Invalid values → no College created.
- Onboarding record missing or not APPROVED (SUBMITTED, UNDER_REVIEW, NEEDS_INFORMATION, REJECTED), or create attempted without an onboarding record → rejected; no College created (ORG-D11, OWN-13.6).
- Duplicate candidate → uniqueness behavior TBD.
- Unauthorized role → deny.
- Conversion retried → return the already linked College (ORG-D07).
- Concurrent creation with same candidate → conflict behavior TBD.

#### Acceptance
- SUPER_ADMIN can create a College only from an APPROVED onboarding record; no path, including a streamlined single interface, bypasses approval (ORG-D11, OWN-13.6).
- Non-authorized roles cannot create.
- Parentless College is allowed by schema (top-level entity).
- If onboarding conversion is implemented, a conversion must have an approved link/duplicate guard.

QA: ORG-QA-014–018, ORG-QA-095–096. Decisions: ORG-D06–D11.

### ORG-F005 — List and view Colleges

**Requirement status:** Page mapping and RBAC source-confirmed  
**Primary actor:** SUPER_ADMIN; Finance Team; HOD (HOD View appears in RBAC College Management matrix, but mapped page is not explicit).

#### Permission/scope
- SUPER_ADMIN: global view.
- Finance Team: assigned College only.
- HOD: College View is shown in one RBAC matrix; actual page entry and exact fields require confirmation.
- Manager/Student: no College Management view permission. Any contextual college name in a permitted academic UI is outside this admin function.

#### Entry/UI
- College Management / College Details pages are mapped for SUPER_ADMIN.
- Table columns, filters, search, sorting and empty state are UI design. Pagination: default 20, choices 20/50/100, maximum 100, newest first, with total records/page/page size/total pages (ORG-D21, amended by OWN-7.14).
- Finance Team/HOD view pages and fields are TBD.

#### Main flow
1. Actor opens approved College view.
2. Server resolves actor role and scope.
3. Server applies College scope before retrieving records.
4. UI renders returned authorized records/details.
5. User opens a record only if permitted.

#### Rules
- Finance Team queries must be constrained to assigned `collegeId`.
- HOD visibility is limited to assigned College+Department context; whether HOD sees a full College detail record is TBD.
- Do not rely on frontend filtering for tenant isolation.

#### Acceptance
- SUPER_ADMIN sees global records.
- Finance Team cannot retrieve another College by list, direct ID, search, or modified request.
- HOD visibility follows approved matrix; pending HOD College-view policy remains decision-bound.
- Manager/Student cannot access admin College data.

QA: ORG-QA-019–022. Decisions: ORG-D12/D13.

### ORG-F006 — Update College details

**Requirement status:** SUPER_ADMIN Full CRUD source-confirmed  
**Primary actor:** SUPER_ADMIN

- Editable fields: `name`, `domain`, `status`, and seat fields are schema candidates; exact editability must be approved. Seat counters should be treated as Module 3-managed values.
- Entry: College Details page/action (page mapped; edit form not mapped).
- Main flow: select College → open edit action → edit approved fields → submit → server validates global permission and field rules → persist approved changes → show success.
- Derived safeguards: preserve ID/createdAt; update updatedAt; validate parent/unique domain/name only if such constraints are approved.
- Finance Team/HOD are View only for College management; no College write access.
- Failure: not found, permission denied, invalid field, stale update, concurrent update behavior TBD.
- Acceptance: SUPER_ADMIN may update approved editable fields; Finance/HOD cannot write; fields outside edit allowlist cannot be changed through API.
- QA: ORG-QA-023–026. Decisions: ORG-D14/D15.

### ORG-F007 — Change College status

**Requirement status:** College `status` field source-confirmed; lifecycle semantics TBD  
**Primary actor:** SUPER_ADMIN

Schema status enum: `ACTIVE`, `SUSPENDED`, `DEACTIVATED`, `ARCHIVED`.

- Status meaning, transition matrix, confirmation requirements, reversibility, and effect on users/subscription/activity are not specified.
- UI must not offer transitions until allowed transition rules and impact are approved.
- Proposed status change flow: actor selects a permitted transition → system validates current and next state per Module 17 → confirms if required → updates status → records audit according to Module 15.
- No implication is made that College status changes subscription status or automatically disables all users.
- Acceptance: only approved transitions are accepted; invalid transition leaves state unchanged; downstream effects follow approved cross-module rules.
- QA: ORG-QA-027–030. Decisions: ORG-D16–D18.

### ORG-F008 — Create Department under College

**Requirement status:** Source-confirmed  
**Primary actor:** SUPER_ADMIN  
**Permissions:** SUPER_ADMIN Full CRUD; Finance Team View; HOD View/Update, not Create per RBAC matrix.

#### Inputs

| Field | Type | Required? | Validation / notes |
|---|---|---|---|
| `collegeId` | varchar | Yes, derived from parent relationship | Must reference existing College |
| `name` | varchar(255) | Yes | Normalized, case-insensitive unique within the College (ORG-D19) |
| `code` | varchar(50) | Yes | Normalized, case-insensitive unique within the College (ORG-D19) |
| `allocatedSeats` | int | No — not set here | Module 3-managed optional cap set by FINANCE_TEAM (SUB-D21, amended by OWN-7.1); read-only in Module 2 (ORG-D10/D41) |
| `usedSeats` | int | System-managed | Module 3 counting (ORG-D10/D41) |
| `hodId` | varchar | Optional (may be null) | Must reference an ACTIVE HOD membership in the same College and Department (ORG-D19/D31) |

System: id, createdAt, updatedAt.

#### Main flow
1. SUPER_ADMIN selects a College.
2. Actor opens Department creation.
3. System supplies/derives parent College context.
4. Actor enters approved Department data.
5. Server validates College exists and actor is allowed to create under it.
6. Server validates approved field constraints and HOD consistency if a HOD is supplied.
7. Server creates Department under that College.
8. UI shows new Department under the correct College.

#### Business rules
- Department belongs to exactly one College via `collegeId`.
- Department cannot be created under a nonexistent College.
- Finance Team and HOD cannot create Department unless permissions are changed/approved.
- Seat fields are not recalculated here.

#### Failure
Invalid parent, insufficient permission, validation error, concurrent duplicate (if uniqueness approved), or storage failure must not create a partial/parentless Department.

#### Acceptance
- Created Department always has a valid College parent.
- Department is visible only within authorized scope.
- Non-SUPER_ADMIN create requests are denied under current source matrix.
- Seat values follow Module 3 policy; no assumed arithmetic.

QA: ORG-QA-031–035. Decisions: ORG-D19/D20.

### ORG-F009 — View/list Department and organization hierarchy

**Requirement status:** Page mapping and RBAC source-confirmed  
**Actors:** SUPER_ADMIN, Finance Team, HOD

- SUPER_ADMIN can view global Department data.
- Finance Team can view Departments within assigned College.
- HOD can view assigned Department within assigned College+Department scope.
- Manager may view permitted contextual Section/Department information for operational pages, but not administer/browse Department Management. Exact display context is TBD.
- Entry: College Details / HOD Department Management pages.
- Main flow: actor opens view → scope derived server-side → retrieve parent-linked Department/Section data → render permitted records.
- Hierarchy output must not leak records from unrelated Colleges/Departments.
- Search by name/code and HOD filter (ORG-D21). Pagination: default 20, choices 20/50/100, maximum 100, newest first, with total records/page/page size/total pages (ORG-D21, amended by OWN-7.14).
- Acceptance: query results respect assigned scope; direct object ID and altered filter do not bypass scope.
- QA: ORG-QA-036–039. Decisions: ORG-D12/D21.

### ORG-F010 — Update Department details

**Requirement status:** SUPER_ADMIN Full CRUD; HOD View/Update source-confirmed  
**Primary actor:** SUPER_ADMIN or HOD in assigned scope

#### Field-level permission
- SUPER_ADMIN: update approved Department fields globally.
- HOD: Update permission is source-confirmed, but editable fields are not specified. HOD update must remain restricted to an approved field allowlist.
- Finance Team: View only.
- Manager/Student: no Department management write.

#### Main flow
1. Actor opens Department detail in authorized scope.
2. UI exposes only approved editable fields for actor.
3. Actor submits changes.
4. Server checks permission, College/Department scope, field allowlist, parent consistency, and validation.
5. Server saves permitted fields and returns updated record.

#### Constraints
- Changing `collegeId` is a high-impact move and is not assumed to be permitted by normal Department update.
- HOD cannot change department ownership/scope or HOD assignment unless separately approved.
- Seat fields follow Module 3 ownership.
- Name/code uniqueness and update conflict rules are TBD.

#### Acceptance
- Finance Team cannot update.
- HOD updates only fields explicitly approved for HOD.
- A request cannot move a Department to another College without a separately approved migration flow.
- Invalid updates leave record unchanged.

QA: ORG-QA-040–044. Decisions: ORG-D20/D22.

### ORG-F011 — Delete Department

**Requirement status:** RBAC Full CRUD for SUPER_ADMIN; delete semantics TBD  
**Primary actor:** SUPER_ADMIN

- Source matrix says SUPER_ADMIN Full CRUD, but does not state physical deletion, soft deletion, archive, or child dependency behavior.
- Department may have Sections, HOD reference, users, Courses/Assessments/Groups and other related resources.
- No cascade delete behavior is inferred.
- UI confirmation, deletion blockers, dependency summary, archive alternative, and audit behavior TBD.
- Safe interim requirement: do not implement destructive deletion until ORG-D23 is approved.
- Acceptance: deletion behavior is not treated as approved until dependencies, cascade/restrict/soft-delete policy and recovery rules are decided; unauthorized roles denied.
- QA: ORG-QA-045–047. Decision: ORG-D23.

### ORG-F012 — Create Section under Department

**Requirement status:** Section hierarchy source-confirmed; role permission TBD  
**Primary actor:** SUPER_ADMIN; HOD actor is possible but not confirmed

#### Inputs
- `departmentId` (varchar): parent Department; required by relationship.
- `name` (varchar(255)): required; normalized, case-insensitive unique within the Department (ORG-D25).
- `code` (varchar(50)): required; normalized, case-insensitive unique within the Department (ORG-D25).
- `id`, `createdAt`, `updatedAt`: system fields.

#### Permissions
- SUPER_ADMIN: College/Department Full CRUD suggests administration through hierarchy, but dedicated Section permission row is absent. Section-specific create permission needs explicit confirmation.
- HOD: department management view/update and source flow mentions Sections; Section create permission is not explicit.
- Finance Team: view-only if Section is included in College-level view; not explicit.
- Manager/Student: no Section configuration write.

#### Main flow
1. Authorized actor selects a Department.
2. Opens Section creation (availability depends on ORG-D24).
3. Enters approved name/code.
4. Server verifies Department exists and actor's College/Department scope.
5. Server validates constraints and creates Section under the Department.
6. Section appears within the parent Department.

#### Rules
- Section belongs to one Department.
- College scope is inherited from the parent Department.
- Do not accept a conflicting independent College ID for Section creation.
- Duplicate normalized name/code within the Department is rejected (ORG-D25).

#### Acceptance
- Section references valid Department.
- Unauthorized Section creation denied.
- No cross-College/Department Section creation.
- SUPER_ADMIN and the HOD assigned to the parent Department may create Sections (ORG-D24).

QA: ORG-QA-048–052. Decision: ORG-D24/D25.

### ORG-F013 — View/list Sections

**Requirement status:** Page mapping source-confirmed; exact Section access matrix TBD  
**Actors:** SUPER_ADMIN, HOD; Finance Team/Manager contextual visibility TBD

- SUPER_ADMIN: global Section view via College Management/College Details mapping.
- HOD: Section list under assigned Department appears in Department Management mapping; visibility is derived from scope.
- Finance Team: Section detail visibility is not explicit; do not assume more than approved College-level views.
- Manager: only own assigned Section context should be visible; Manager is not granted organization-admin browsing.
- Student: no Section Management page; display of own Section label is academic context and not admin access.

Main flow: open approved view → scope filter server-side → return Section(s) whose Department is authorized → render. Direct ID lookups must apply parent Department and College scope.

Acceptance: no unrelated Section records returned; manager cannot enumerate Sections; HOD cannot query another Department's Sections.
QA: ORG-QA-053–056. Decisions: ORG-D24/D26.

### ORG-F014 — Update Section details

**Requirement status:** Section entity source-confirmed; permissions/field rules TBD  
**Actor:** SUPER_ADMIN; HOD may be considered subject to ORG-D24.

- Editable fields `name`, `code` are schema-supported; editability, validation and uniqueness TBD.
- `departmentId` change is a parent move, not an ordinary name/code edit; migration behavior must be decided.
- Manager/Finance Team/Student cannot update Section configuration under currently documented source permissions.
- Flow: authorized actor opens Section → edits approved fields → server checks scope, field allowlist, parent integrity and constraints → save → show updated data.
- Invalid or unauthorized changes do not mutate data.
- QA: ORG-QA-057–060. Decisions: ORG-D24/D27.

### ORG-F015 — Delete Section

**Requirement status:** Section management action is not explicitly specified  
**Actor:** SUPER_ADMIN / HOD TBD

- No dedicated Section CRUD row exists in RBAC. Do not assume Section delete permission from hierarchy alone.
- Section may be referenced by Users, CourseSection, Groups or academic records (schema relationships; exact deletion blockers not specified).
- Physical deletion/cascade/soft-delete/archive/reassignment behavior is TBD.
- No deletion should proceed until ORG-D28 is approved.
- Acceptance: no destructive Section delete without approved permission, dependent-record handling, audit, and recovery policy.
- QA: ORG-QA-061–063. Decision: ORG-D28.

### ORG-F016 — Assign or change Department HOD

**Requirement status:** Department `hodId` source-confirmed; assignment workflow adopted (ORG-D29–D31, D40)  
**Actor:** SUPER_ADMIN; FINANCE_TEAM within its assigned College (ORG-D29, amended by OWN-2.4).

#### Input
- Department ID
- HOD User ID (nullable; unassign sets hodId to null — ORG-D19/D31)

#### Validation
- Department must exist.
- HOD candidate must be a valid User.
- Candidate must be ACTIVE and hold the HOD role in a membership for the same College and target Department (ORG-D31).
- One `hodId` per Department (ORG-D30).
- The same HOD may head multiple Departments through separate memberships (ORG-D30).

#### Flow
1. Authorized actor opens Department.
2. Selects candidate HOD.
3. Server validates candidate, role and organization relationship according to approved policy.
4. Server updates Department.`hodId`.
5. Module 1 organization/role assignment remains consistent if user organization fields also change.
6. Updated assignment is displayed.

#### Alternate/failure
- Candidate not found/wrong role/scope → reject, no assignment.
- Department already has HOD → replacement updates hodId; the global User is never deactivated (ORG-D31).
- HOD removal/reassignment revokes the affected membership sessions (ORG-D31/D37) and sends an in-app notification only; notification failure does not roll back the assignment (ORG-D40, amended by OWN-7.12; AUTH-D33).

Acceptance: HOD reference cannot point to a nonexistent User; role/scope checks follow approved policy; unauthorized actor denied.
QA: ORG-QA-064–067. Decisions: ORG-D29–D31.

### ORG-F017 — Validate user organization placement (Module 1 interface)

**Requirement status:** Schema-confirmed organization fields; derived relationship validation  
**Primary actor:** Module 1 user create/update/role assignment workflows; this module owns organization constraints, not user CRUD.

User fields:
- `collegeId`
- `departmentId`
- `sectionId`
- `role`

#### Relationship checks
- If Department is supplied, it must belong to the supplied College.
- If Section is supplied, its Department must match the supplied Department.
- A Manager's Section must be in the assigned College/Department; the HOD assigns Manager Sections (ORG-D34, amended by OWN-7.11).
- A Student's Section must be in the assigned College/Department.
- Finance Team is scoped to College; HOD to College+Department (ORG-D32; Module 1 AUTH-D11).
- A Student may have no Section at provisioning; once assigned, exactly one active Department + Section per College; transfer ends the old assignment and starts the new one (ORG-D33, amended by OWN-7.7). Managers may hold multiple Section assignments (ORG-D34). No academicBatch is derived or stored (ORG-D35, amended by OWN-7.5).

#### Flow
1. Module 1 receives create/update user organization values.
2. This module's organization validation checks referenced records and parent chain.
3. If invalid, reject user assignment before persistence.
4. If valid, Module 1 performs the user operation and records role/scope change per its own rules.

Acceptance: mismatched parent references are rejected; no orphan/mismatched user assignment is stored; role lifecycle/session effects remain Module 1-owned.
QA: ORG-QA-068–072. Decisions: ORG-D32–D35.

### ORG-F018 — Resolve and filter organization hierarchy by actor scope

**Requirement status:** RBAC source-confirmed; derived system behavior  
**Actor:** System for each scoped request

- SUPER_ADMIN queries may be global.
- Finance Team queries constrained to assigned College.
- HOD queries constrained to assigned College+Department.
- Manager queries constrained to assigned College+Department+Section/permitted Group.
- Student organization context must not expose admin records or other users' private organization assignments.

#### Main flow
1. Request enters backend.
2. Authentication/role/scope context is obtained from trusted server-side identity/session.
3. Requested resource's parent chain is resolved.
4. Permission and scope constraints are applied before data is returned.
5. Only authorized records are returned.

#### Security rules
- Never trust client-provided scope IDs as authorization.
- Scope must apply to list, search, direct record access, exports and mutations.
- Return 404 for a resource outside the actor's data scope and 403 for an in-scope action that is not permitted (ORG-D36).
- Access denial must not change organization state.

Acceptance: changing IDs/query filters cannot expand actor scope; HOD and Manager cannot cross Department/Section boundary.
QA: ORG-QA-073–078. Decisions: ORG-D36/D37.

### ORG-F019 — Validate parent-child relationships and prevent cross-scope writes

**Requirement status:** Derived from schema relationships and RBAC scope  
**Actor:** System

#### Required integrity checks
- Department.`collegeId` references an existing College.
- Section.`departmentId` references an existing Department.
- Department parent College is authoritative for child Section College scope.
- Department.`hodId`, if set, references an ACTIVE HOD membership in the same College and Department (ORG-D29–D31).
- User Department/Section chain matches College/Department chain.
- Parent moves are distinct workflows and must not be permitted through arbitrary ID edits.

#### Main flow
1. Receive create/update request.
2. Validate actor authorization.
3. Load parent/related records.
4. Check relationship integrity and scope.
5. If all checks pass, perform the write.
6. If any check fails, reject before mutation.

Acceptance: no mismatched hierarchy or cross-tenant relationship is persisted; request tampering cannot bypass parent validation.
QA: ORG-QA-079–083. Decision: ORG-D38.

### ORG-F020 — Handle College status and hierarchy impact

**Requirement status:** College status enum source-confirmed; effects TBD  
**Actor:** SUPER_ADMIN / dependent system modules

- Status values: ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED.
- College status effects on login, User status, Departments/Sections, Courses, submissions, Groups, Subscription, and billing are not described.
- This function is a cross-module decision and must reference Module 1 (user/session), Module 3 (subscription), Module 17 (state transitions), and Module 18 (failure/edge handling).
- Do not automatically cascade a College status change to child records/users until approved.

Acceptance: approved College status transition changes only the defined record/state; downstream effects match approved decision; invalid transition is rejected.
QA: ORG-QA-084–087. Decisions: ORG-D16–D18/D39.

## 9. Business rules and validations

| Rule ID | Rule | Evidence / status |
|---|---|---|
| ORG-R01 | Department must belong to one College through `collegeId`. | Source-confirmed schema |
| ORG-R02 | Section must belong to one Department through `departmentId`. | Source-confirmed schema |
| ORG-R03 | Section College scope is inherited from Department → College. | Derived |
| ORG-R04 | Finance Team data queries are scoped to assigned College. | Source-confirmed RBAC |
| ORG-R05 | HOD data queries are scoped to assigned College+Department. | Source-confirmed RBAC |
| ORG-R06 | Manager operations are scoped to assigned College+Department+Section/permitted Group. | Source-confirmed RBAC |
| ORG-R07 | Student admin access is not granted by organization hierarchy; student access is self/permitted academic data. | Source-confirmed RBAC |
| ORG-R08 | Frontend visibility must not replace backend authorization. | Source-confirmed RBAC |
| ORG-R09 | Parent relationship must be checked on create/update; child must not be attached to an unrelated parent. | Derived |
| ORG-R10 | HOD assignment must not create a dangling `hodId`; candidate must hold an ACTIVE HOD membership for the College and Department. | Adopted — ORG-D31 |
| ORG-R11 | Seat counters and allocation arithmetic are owned by Module 3. | Cross-module boundary |
| ORG-R12 | No physical delete or cascade; College/Department/Section use reversible archive/restore. | Adopted — ORG-D23/D28/D42 |
| ORG-R13 | College status effects: non-ACTIVE College blocks logins/requests for its memberships; College and Subscription status independent; transitions via Module 17. | Adopted — ORG-D16–D18/D39 |
| ORG-R14 | Onboarding links to College through a nullable unique CollegeOnboarding.collegeId set atomically on conversion. | Adopted — ORG-D06/D07 (schema change required) |
| ORG-R15 | A Student has at most one active Department + Section per College; the Department must match the Section's parent. | Adopted — ORG-D33 (amended by OWN-7.7) |
| ORG-R16 | List endpoints paginate with default 20, maximum 100 (backend-enforced). | Adopted — ORG-D21 (amended by OWN-7.14) |

## 10. Validation matrix

| Validation ID | Condition | Applies to | Expected behavior | Status |
|---|---|---|---|---|
| ORG-V01 | College parent does not exist | Department create/update | Reject before write | Derived |
| ORG-V02 | Department parent does not exist | Section create/update | Reject before write | Derived |
| ORG-V03 | User Department belongs to another College | User org assignment | Reject before user persistence | Derived |
| ORG-V04 | User Section belongs to another Department | User org assignment | Reject before user persistence | Derived |
| ORG-V05 | Actor is outside College scope | Any organization read/write | Deny and do not disclose data | RBAC |
| ORG-V06 | HOD outside Department scope | Department/Section operation | Deny | RBAC |
| ORG-V07 | Manager outside assigned Section | Section-scoped operation | Deny | RBAC |
| ORG-V08 | Attempt to modify protected parent IDs | Department/Section update | Reject unless approved move workflow | Derived |
| ORG-V09 | HOD candidate role/scope invalid | HOD assignment | Reject; candidate must be ACTIVE with HOD membership for the College and Department | Adopted — ORG-D31 |
| ORG-V10 | College status transition invalid | Status change | Reject, no state change | Adopted — ORG-D16; graph in Module 17 |
| ORG-V11 | Name/code duplicate | Department (within College) / Section (within Department) | Reject normalized duplicate; College names may repeat globally; a populated College domain must be globally unique | Adopted — ORG-D09/D19/D25 |
| ORG-V13 | Second active Section assignment for a Student in the same College, or Department not matching the Section's parent | Student Section assignment | Reject; use a transfer | Adopted — ORG-D33 (amended by OWN-7.7) |
| ORG-V14 | Page size above 100 | Any list | Reject or cap at 100 server-side | Adopted — ORG-D21 (amended by OWN-7.14) |
| ORG-V12 | Seat values inconsistent/over quota | College/Department | Validate through Module 3 policy; do not calculate here | Module 3 |

## 11. Data and state reference

### 11.1 College

| Field | Type | Meaning | Required/editability/constraint |
|---|---|---|---|
| `id` | varchar | Identifier | Primary identifier; generation is engineering design |
| `name` | varchar(255) | College name | Required; may repeat globally (ORG-D08/D09) |
| `domain` | varchar(255) | Primary official institutional email domain | Optional; normalized, verified before enforcement, globally unique when populated; not a website URL or login subdomain (ORG-D09/D15) |
| `status` | EntityStatus | College lifecycle/status | ACTIVE default on creation; SUPER_ADMIN changes via Module 17; independent of Subscription status (ORG-D16–D18) |
| `totalSeats` | int | Capacity-related field | Module 3 owns semantics/calculation |
| `usedSeats` | int | Usage-related field | Module 3 owns semantics/calculation |
| `createdAt` | timestamp | Creation time | Schema field |
| `updatedAt` | timestamp | Last update time | Schema field |

### 11.2 Department

| Field | Type | Meaning | Required/editability/constraint |
|---|---|---|---|
| `id` | varchar | Identifier | Generation is engineering design |
| `collegeId` | varchar | Parent College | Required; immutable in normal edits; SUPER_ADMIN-only controlled migration (ORG-D22) |
| `name` | varchar(255) | Department name | Required; normalized case-insensitive unique within College (ORG-D19) |
| `code` | varchar(50) | Department code | Required; normalized case-insensitive unique within College (ORG-D19) |
| `allocatedSeats` | int | Optional seat allocation cap | Module 3 (SUB-D21, amended by OWN-7.1); read-only here |
| `usedSeats` | int | Seat usage | Module 3; always tracked (OWN-7.1); read-only here |
| `hodId` | varchar | HOD reference | Nullable; ACTIVE HOD membership for this College/Department (ORG-D29–D31) |
| `status` (required addition) | EntityStatus | Department lifecycle | NOT NULL DEFAULT ACTIVE; reversible archive (ORG-D23/D39) |
| `createdAt`, `updatedAt` | timestamp | Record timestamps | Schema fields |

### 11.3 Section

| Field | Type | Meaning | Required/editability/constraint |
|---|---|---|---|
| `id` | varchar | Identifier | Generation is engineering design |
| `departmentId` | varchar | Parent Department | Required; immutable in normal edits; SUPER_ADMIN-only controlled migration (ORG-D25/D27) |
| `name` | varchar(255) | Section name | Required; normalized case-insensitive unique within Department (ORG-D25) |
| `code` | varchar(50) | Section code | Required; normalized case-insensitive unique within Department (ORG-D25) |
| `status` (required addition) | EntityStatus | Section lifecycle | NOT NULL DEFAULT ACTIVE; reversible archive (ORG-D28/D39) |
| `createdAt`, `updatedAt` | timestamp | Record timestamps | Schema fields |

### 11.4 CollegeOnboarding

| Field | Type | Meaning | Constraint/status |
|---|---|---|---|
| `id` | varchar | Identifier | Schema field |
| `collegeName` | varchar(255) | Proposed College name | Required; normalized; likely duplicates flagged for review, never auto-merged (ORG-D02) |
| `contactPerson` | varchar(255) | Contact | Required (ORG-D02) |
| `contactEmail` | varchar(255) | Contact email | Required; valid email format; normalized for duplicate flagging (ORG-D02) |
| `phone` | varchar(30) | Contact phone | Optional (ORG-D02); format validation not decided |
| `address` | text | Address | Optional (ORG-D02) |
| `studentCount` | int | Expected student count | Optional; non-negative (ORG-D02) |
| `departmentDetails` | json | Proposed department information | Optional (ORG-D02); JSON structure not decided |
| `paymentStatus` | varchar(30) | Payment-related status | Deprecated/removed from the onboarding workflow; Module 3 owns payment (ORG-D05) |
| `reviewedById` | varchar | Reviewer reference | Latest SUPER_ADMIN reviewer; every review action in Module 15 audit (ORG-D03/D04) |
| `reviewedAt` | timestamp | Review time | Latest review time (ORG-D04) |
| `status` (required addition) | enum | Onboarding state | SUBMITTED → UNDER_REVIEW → NEEDS_INFORMATION / APPROVED / REJECTED (ORG-D03) |
| `collegeId` (required addition) | varchar | Linked College | Nullable unique FK set atomically on conversion (ORG-D06) |
| `createdAt`, `updatedAt` | timestamp | Timestamps | Schema fields |

**Schema gap:** the supplied schema does not show `CollegeOnboarding.collegeId` or `status`; both are required additions (ORG-D03/D06).

### 11.5 User organization references (Module 1 interface)

| Field | Type | Module 2 responsibility |
|---|---|---|
| `collegeId` | varchar | Verify referenced College exists and role scope aligns |
| `departmentId` | varchar | Verify Department belongs to selected College |
| `sectionId` | varchar | Verify Section belongs to selected Department; Student: optional at provisioning, then one active Section per College (ORG-D33, amended by OWN-7.7) |

These references live on Module 1 membership records, not on User (ORG-D32; AUTH-D11).
| `role` | Role | Role-specific organization constraints are coordinated with Module 1 |

User create/update, role assignment, credential and account lifecycle remain Module 1-owned.

### 11.6 State-transition table

| Current state | Trigger | Next state | Side effects | Status |
|---|---|---|---|---|
| College status | SUPER_ADMIN requests an approved Module 17 transition | ACTIVE / SUSPENDED / DEACTIVATED / ARCHIVED | Non-ACTIVE blocks new logins/protected requests for that College's memberships and revokes College-scoped sessions; global identities, other memberships, child statuses and Subscription status are not rewritten | Adopted — ORG-D16–D18/D39 |
| CollegeOnboarding | SUPER_ADMIN review action | SUBMITTED → UNDER_REVIEW → NEEDS_INFORMATION / APPROVED / REJECTED | Latest reviewedById/reviewedAt stored; every action audited; approval does not create the College | Adopted — ORG-D03/D04/D07 |
| Department / Section | Archive / restore (SUPER_ADMIN; assigned HOD for Section) | ARCHIVED / ACTIVE (own EntityStatus) | No cascade delete; history preserved; archived ancestor makes descendant access ineffective | Adopted — ORG-D23/D28/D39/D42 |
| Student Section assignment | Transfer (HOD within Department; SUPER_ADMIN across Departments/Colleges) | Old assignment ended; new assignment active | History kept; audited; sessions revoked | Adopted — ORG-D33 (amended by OWN-7.7); AUTH-D31 |

## 12. Notifications, audit, and privacy

### 12.1 Audit
RBAC source calls out College creation/update/deletion and Department/Section changes as sensitive actions to consider for AuditLog. Audit schema fields include actor, target, action, metadata, IP, user agent, and timestamp.

**Derived requirement:** organization changes should be traceable through Module 15's approved audit events. Exact event names, retention, and visibility remain Module 15 decisions. Any metadata emitted for an ORG event must follow AUD-D06's strict per-event allowlist/default-deny rule; Module 2 owns the exact safe keys/value shapes for its events. Do not persist raw College/Department/Section snapshots or unrelated contact details by default.

### 12.2 Notifications
HOD assignment/replacement/removal for a Department and Manager assignment for a Section produce an in-app notification only (no email) to the affected HOD/Manager; delivery failure does not roll back the assignment and audit is independent (ORG-D40, amended by OWN-7.12; AUTH-D33). College status change notices go to relevant College administrators (ORG-D40). Module 13 owns delivery and templates.

### 12.3 Privacy
Onboarding contains contact details, phone and address. Access roles, data minimization, retention, and external-submit privacy notice are TBD. Do not expose onboarding contact details to broad College/Department users without approved access rules.

## 13. Cross-module dependencies

| Module | Dependency |
|---|---|
| 1 — Authentication & User Lifecycle | Role identity, user CRUD, role assignment, user organization fields, access/session changes after org assignment changes |
| 3 — Subscription & Seat Management | College/Department seat fields, seat capacity/allocation/usage, College vs Subscription state |
| 4 — Course & Enrollment | Course-to-Section assignments and enrollment references |
| 10 — Groups | Group and section scope; Manager permitted Group behavior |
| 13 — Notifications | Onboarding, HOD assignment, status and organization change notifications |
| 15 — Audit Logging | Organization event names, actor/target metadata, retention |
| 17 — Functional State Machines | College, onboarding, Department/Section lifecycle |
| 18 — Edge Cases & Failure Handling | Concurrent edits, stale parent links, partial failures, status propagation, delete dependencies |

## 14. Edge cases and failure handling

| ID | Condition | Expected behavior | Decision/status |
|---|---|---|---|
| ORG-E01 | Department creation references nonexistent College | Reject; no orphan Department | Derived |
| ORG-E02 | Section creation references nonexistent Department | Reject; no orphan Section | Derived |
| ORG-E03 | Department is moved to another College | Blocked in ordinary update; SUPER_ADMIN-only controlled migration with validation, transaction and audit | Adopted — ORG-D22 |
| ORG-E04 | Section is moved to another Department | Blocked in ordinary update; SUPER_ADMIN-only controlled migration with validation, transaction and audit | Adopted — ORG-D27 |
| ORG-E05 | HOD assigned to Department in another College/Department | Reject | Adopted — ORG-D31 |
| ORG-E06 | College has Departments and user/academic references when deletion requested | Reversible archive only; no cascade | Adopted — ORG-D42 |
| ORG-E07 | Department has Sections and dependent records when deletion requested | Reversible archive; Sections and history preserved; no cascade | Adopted — ORG-D23 |
| ORG-E08 | Section has assigned Users/CourseSection/group/academic references when deletion requested | Reversible archive; blocks new assignments/enrollments/Section-scoped work; history preserved | Adopted — ORG-D28 |
| ORG-E09 | Actor changes request College/Department/Section IDs | Recompute scope server-side; deny mismatch | RBAC |
| ORG-E10 | HOD or Manager assignment changes during active session | Affected membership sessions revoked; re-authentication/workspace selection required; in-app notice only | Adopted — ORG-D37/D40 (amended by OWN-7.12) |
| ORG-E11 | Duplicate College/Department/Section name or code | Department/Section normalized duplicates rejected within parent; College names may repeat | Adopted — ORG-D09/D19/D25 |
| ORG-E12 | College status changes while subscription status differs | Each status gates independently; neither rewrites the other | Adopted — ORG-D18 |
| ORG-E13 | Seat count exceeds plan/capacity | Module 3 determines response; this module must not silently adjust counters | Module 3 |
| ORG-E14 | Concurrent users update same Department/Section | Optimistic concurrency; retryable conflict; no orphan links | Adopted — ORG-D38 |
| ORG-E15 | Onboarding conversion is retried | Return the already linked College; never create a duplicate | Adopted — ORG-D06/D07 |
| ORG-E17 | Student assigned a second active Section in the same College | Reject; use a transfer that ends the old assignment | Adopted — ORG-D33 (amended by OWN-7.7) |
| ORG-E16 | External/onboarding contact data is requested by unauthorized role | Deny/minimize response | Derived privacy safeguard |

## 15. Adopted decision baseline and remaining implementation gates

The product owner authorized using recommended answers for the remaining minimal questions. **ORG-D01–ORG-D42 are adopted** as the target product baseline dated 2026-11-06, and **ORG-D43 plus amendments to ORG-D21/D29/D33/D34/D35/D40** were adopted from the Product Decision Baseline addendum of 2026-11-16. The complete decision matrix is maintained in [ADOPTED-DECISIONS.md](./ADOPTED-DECISIONS.md).

The adopted baseline supersedes inconsistent decision-gated language earlier in this draft. Key outcomes include:
- SUPER_ADMIN-only onboarding with review states and explicit, idempotent College creation; creation never bypasses approval, even in a streamlined single administrative interface (ORG-D11, amended by OWN-13.6).
- College domain means an optional verified primary institutional email domain; seat and payment/subscription ownership stays in Module 3.
- HOD has limited College identity context and may update assigned Department name/code only.
- SUPER_ADMIN and assigned HOD manage Sections within scope; Finance Team receives only Department-level summary/aggregate Section counts.
- HOD assignment is constrained to an active HOD membership in the target College/Department; the Module 1 global User + membership model is authoritative.
- College, Department and Section use reversible lifecycle/archive behavior; no physical deletion or cascade delete.
- Parent status gates effective descendant access without rewriting child statuses; College and Subscription statuses remain independent.
- Parent-child mutations use FK/transaction safeguards and optimistic concurrency; out-of-scope resources return 404 and in-scope unauthorized actions return 403.
- The demo includes organisation management: SUPER_ADMIN creates Colleges through the onboarding → review → approval → explicit creation workflow and manages them and Finance Team accounts; FINANCE_TEAM creates HOD and Manager accounts and assigns HODs (ORG-D29/D43, OWN-2.4).
- The HOD assigns Manager Sections; FINANCE_TEAM has no Section-level permission (ORG-D34, OWN-7.11).
- A Student may start without a Section; once assigned, one active Department + Section per College (ORG-D33, OWN-7.7). No academic batch in v1 (ORG-D35, OWN-7.5).
- HOD/Manager assignment notices are in-app only (ORG-D40, OWN-7.12). Lists paginate at 20 by default, 100 maximum (ORG-D21, OWN-7.14).

The adopted decisions are product baseline, not implementation evidence. Remaining gates are engineering and cross-module contracts: schema migration; canonical RBAC alignment; final Module 1 membership schema; Module 3 billing/seats; Module 4 enrollment; Modules 13/15 notifications and audit; Module 17 transition graphs; and Module 18 conflict/error handling. These dependencies must be completed before the affected features and tests are considered implementation-ready.

## 16. Acceptance criteria (module-level)

- AC-ORG-01: College/Department/Section hierarchy is represented using the schema parent references.
- AC-ORG-02: A Department cannot be created under a nonexistent College.
- AC-ORG-03: A Section cannot be created under a nonexistent Department.
- AC-ORG-04: Section College scope is resolved through Department → College.
- AC-ORG-05: SUPER_ADMIN organization management operations are global within the documented CRUD matrix.
- AC-ORG-06: Finance Team organization reads are restricted to its assigned College.
- AC-ORG-07: HOD organization reads/updates are restricted to assigned College+Department and approved fields.
- AC-ORG-08: Manager cannot enumerate or administer unrelated Sections.
- AC-ORG-09: Student cannot access organization administration.
- AC-ORG-10: Client-supplied IDs cannot bypass backend permission/scope/parent checks.
- AC-ORG-11: User organization references must match the College → Department → Section chain.
- AC-ORG-12: Delete is reversible archive with no cascade; status changes do not cascade to child or Subscription statuses; seat calculation stays in Module 3; onboarding conversion is idempotent; HOD assignment follows ORG-D29–D31 (all adopted).
- AC-ORG-15: A Student has at most one active Department + Section per College (ORG-D33, OWN-7.7).
- AC-ORG-16: Only the HOD (or SUPER_ADMIN) assigns Manager Sections; FINANCE_TEAM cannot (ORG-D34, OWN-7.11).
- AC-ORG-17: All Module 2 lists paginate with default 20 and maximum 100 (ORG-D21, OWN-7.14).
- AC-ORG-13: College status effects follow approved Module 1/3/17 rules.
- AC-ORG-14: Organization audit/notification behavior references approved Modules 13/15.

## 17. QA coverage

Detailed test cases are in [QA-TEST-CASES.md](./QA-TEST-CASES.md). The QA companion covers:
- onboarding creation/view/review/conversion;
- College create/read/update/status;
- Department create/read/update/delete;
- Section create/read/update/delete;
- HOD assignment;
- user organization placement;
- role/scope enforcement;
- hierarchy integrity and cross-parent tampering;
- status and delete decision gates.

QA expected results for ORG-D01–ORG-D43 are aligned to the adopted baseline; ORG-QA-091–094 were added on 2026-11-16 for OWN-7.7, OWN-7.11, OWN-7.12 and OWN-7.14. Cases dependent on schema migrations or unfinished cross-module contracts remain blocked until those prerequisites are delivered.

## 18. Review and approval checklist

- [ ] Every in-scope function is inventoried.
- [ ] Source-confirmed facts are separated from derived requirements, recommendations, and TBDs.
- [ ] Role permissions and organizational scope are explicit.
- [ ] Onboarding, College, Department, Section, HOD assignment, and hierarchy validation functions are specified.
- [ ] Input fields, source types, validation and field-level uncertainty are documented.
- [ ] Main flows, data/state changes, success, failure, alternate flows, and edge cases are covered.
- [x] ORG-D01–ORG-D43 have an adopted product baseline (amended 2026-11-16).
- [ ] Required schema migrations and canonical RBAC/Module 1–18 contracts are implemented and verified.
- [ ] Acceptance criteria are observable.
- [ ] QA tests include preconditions, steps, expected results and traceability.
- [ ] Dependencies to Modules 1, 3, 4, 10, 13, 15, 17, 18 are documented.
- [ ] Product/Security/Architecture decisions are recorded and assigned.
- [x] Adopted recommendations are explicitly identified in ADOPTED-DECISIONS.md; implementation dependencies are not represented as completed.

## 19. Source references

- [Business Flow (original)](../../docs/source-text/Business%20Flow.md)
- [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md)
- [Page-to-DB Mapping (original)](../../docs/source-text/Page%20-%20DB%20Mapping.md)
- [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md)
- [RBAC](../../docs/source-text/RBAC.md)
- [Schema](../../docs/source-text/scheema.md)
- [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)
- [Adopted Module 2 decisions](./ADOPTED-DECISIONS.md)
- [Product Decision Baseline addendum 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)
- Legacy Module 02 forensic README — archived at commit `3b73b7c`: `functional-spec-from-old code/module-02-org/README.md`
- Legacy Module 02 forensic specification — archived at commit `3b73b7c`: `functional-spec-from-old code/module-02-org/SPECIFICATION.md`

**Review gate:** Module 2 product baseline ORG-D01–ORG-D43 is adopted. This document commit does not mean schema migrations, RBAC updates, APIs, UI, or dependent-module contracts have been implemented or tested.
