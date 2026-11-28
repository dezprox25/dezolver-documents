# DEZOLVER — Module 10: Groups & Membership

**Document ID:** DEZ-GRP-FS-001  
**Version:** 0.4 — Product Decision Baselines applied (Baseline 2026-11-11 GRP-D01–D17; addendum 2026-11-16 OWN-10.13, OWN-10.14, OWN-11.6, OWN-12.6)  
**Document status:** Detailed draft — aligned to Functional Specification Standard v1.0; GRP-D01–D17 adopted (Section 14); no Problem → Group targeting in v1 (OWN-12.6)  
**Approval status:** Not approved for implementation (decision adoption is not implementation readiness; physical schema, API contracts and QA execution remain gated)  
**Prepared:** 2026-11-07

> Committing this document versions the specification. Source-confirmed facts, derived requirements, recommendations and **adopted** Product Owner decisions ([PRODUCT-DECISION-BASELINE-2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md); [PRODUCT-DECISION-BASELINE-2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)) are distinguished throughout. Where a recommendation below differs from an adopted decision in Section 14, the adopted decision wins (OWN-1.12).

## 1. Purpose and outcome

Groups organize students and associate collaborative academic activities. Business Flow v2 describes Groups as a mediator for collaborative Labs and Contests. The schema supports Group membership, Group-linked Labs, Contests, Course Problems, and an Assessment reference.

The module covers Group lifecycle, membership, invite-code join, activity associations, visibility, authorization, and failure handling. It does **not** own Lab/Contest/Assessment creation, individual submissions, Judge0 execution, scoring, ranking, or enrollment.

## 2. Scope

### In scope
- List/view Groups by role and scope.
- Create and edit Group metadata.
- Activate/deactivate Group.
- View/regenerate invite code.
- Student join via invite code; staff direct and bulk assignment (OWN-10.14).
- Staff member management and Student self-leave (GRP-D07).
- Group Manager assignment by the HOD and optional Group Section (OWN-10.13; GRP-D03).
- Group-Lab, Group-Contest, Group-CourseProblem associations.
- Visibility of Group-linked activities and Assessments (AssessmentGroup links (any number of Groups, OWN-16.30)).
- Backend scope enforcement, validation, audit/privacy, and failure handling.

### Out of scope
- Creating/editing Labs, Contests, Courses, Problems, Assessments.
- Individual submission, scoring, ranking, or assessment attempt behavior.
- College/department/section lifecycle.
- Subscription/seat rules.
- Implementation of schema changes without separate approval.

## 3. Source documents and evidence

| Source | Relevant content |
|---|---|
| [RBAC.md](../../docs/source-text/RBAC.md), original PDF pages 3, 5–6, 8 | Group permission matrices, role scope, backend authorization, tenant isolation, audit guidance, testing checklist. |
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md), original pages 3–5 | HOD/Manager/Student Group workflows; Groups mediate Labs and Contests. |
| [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md), original pages 2–3 | HOD Groups, Manager Groups/Classes, Student My Groups page mappings. |
| [Schema](../../docs/source-text/scheema.md) | Group, GroupMember, GroupLab, GroupContest, GroupCourseProblem, Assessment.groupId. |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Evidence labels, function-level requirements, decision log, review and approval process. |
| Historical Module 10 Cohort specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-10-groups/SPECIFICATION.md`) and legacy summary (archived at commit `3b73b7c`: `functional-spec-from-old code/module-10-groups/README.md`) | Historical Cohort model, list/create, invitations, roster import, syllabus overlays, WebSocket behavior, reported defects, and explicit absence of target Group implementation. |

**Evidence limitations**
- Business Flow v2 does not define detailed Group CRUD, membership lifecycle, invite-code lifecycle, or deletion behavior.
- Page-to-DB Mapping identifies data entities; it does not establish exact UI behavior.
- Conceptual schema is not proof of deployed implementation or database constraints.
- RBAC Group permission rows conflict for MANAGER and differ in Student wording.
- The old-code folder contains a Module 10 forensic specification marked `COMPLETED & FORENSICALLY VERIFIED`. It describes the historical implementation as `Cohort` under `Tenant`, not the target `Group` model. This review inspected that historical specification artifact and its reported findings; it did **not** independently retrieve the underlying legacy application source files. Legacy details below are therefore labeled **LEGACY-SPEC-REPORTED**, not newly code-verified.
- The historical specification reports only Cohort list/create endpoints; invitation creation can store `cohortId`, but acceptance does not update `User.cohortId`; CSV ingestion supports `cohortId` in its worker but the controller does not pass it; and JWT serialization omits `cohort_id`, affecting cohort-specific syllabus and WebSocket behavior.
- The historical specification reports no `Group`, `GroupMember`, `GroupLab`, `GroupContest`, or `GroupCourseProblem` implementation, no many-to-many membership, no direct member-management API, no Group invite-code join, and no Cohort update/delete endpoint. Do not treat legacy Cohort operations as already-implemented Group functions.

Evidence labels:
- **Source-confirmed:** directly stated in supplied sources.
- **Derived:** logically follows from multiple source facts.
- **Recommendation:** proposed target behavior; not approved.
- **TBD / Decision Required:** requires product/security/technical decision.
- **LEGACY-SPEC-REPORTED:** a finding stated in the historical forensic specification; attributed to that artifact and not independently reverified against raw legacy source files in this update.

### 3.1 Legacy implementation evidence — Cohort is not Group

The historical Module 10 specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-10-groups/SPECIFICATION.md`) describes a legacy `Cohort` subsystem. Its own status says forensic verification was completed; the current review uses it as historical evidence only and does not claim fresh inspection of the application source files it cites.

| Target function | Legacy function / reported implementation | Boundary for target Group module |
|---|---|---|
| GRP-F001 — List/filter Groups | `GET /tenants/:id/cohorts`, guarded by `read:cohort`; `id=self` resolves to the principal tenant; repository listing is tenant-filtered. The old frontend's optional `memberCount` was not populated. | Analogue for scoped list behavior only. It is not a Group endpoint or Group dataset. |
| GRP-F002 — View Group details | No Cohort detail/drill-down route was reported; the Cohort card had no detail action. | No legacy equivalent. Group detail is a target recommendation derived from current page/entity mapping. |
| GRP-F003 — Create Group | `POST /tenants/:id/cohorts`, guarded by `manage:cohort`; old `CreateCohortDto` uses name (2–80 characters), optional description, optional `academicYear` (≤20), and returns 201. | Analogue for create workflow only. Do not copy the DTO or its validation into Group: target Group schema has different fields and name `varchar(255)`. |
| GRP-F004 / F005 — Update and lifecycle | No Cohort PATCH/PUT/DELETE endpoint; legacy Cohort has no status/`isActive` column or lifecycle action. | No legacy equivalent. Target Group lifecycle is archive/deactivation (GRP-D02). |
| GRP-F006 / F007 — Invite code and join | Legacy `POST /tenants/:id/invitations` stores email, role and optional `cohortId`; this is an email invitation/token flow, not a Group invite-code flow. On acceptance, the old service reportedly updates `acceptedAt` but does not assign `User.cohortId`. | No legacy Group invite-code/join equivalent. Target join must be specified against `Group.inviteCode` and `GroupMember`; the invitation defect must not be repeated. |
| GRP-F008 — Membership | Legacy membership is a nullable scalar `User.cohortId` (maximum one Cohort per user); no GroupMember join table or direct member add/remove API was reported. CSV worker supports `cohortId`, but the old controller reportedly fails to pass it. | Not a target membership design. `GroupMember` is the target conceptual relation; multiple Groups, leave/removal and history are adopted (GRP-D06/D07/D17; OWN-10.14). |
| GRP-F009 — Lab/Contest links | Historical specification reports no Group, GroupLab, or GroupContest model/operation. | No legacy equivalent. Use target GroupLab/GroupContest source relations and Module 8/11 ownership boundaries. |
| GRP-F010 — Course Problem link | Historical Cohort syllabus overlay is keyed by `(syllabusId, cohortId, nodeId)` and changes syllabus nodes; no GroupCourseProblem model was reported. | Not equivalent. GroupCourseProblem is the target association; keep CourseProblem and CourseEnrollment policy owned by Module 4. |
| GRP-F011 — Linked activity / Assessment view | Legacy Cohort behavior included syllabus overlays and cohort WebSocket rooms. The old specification reports missing `cohort_id` JWT claims and a legacy Assessment model without a Group/Cohort association. | These are not Group authorization or activity APIs. Target Group activity visibility must use current Group relationships and owning-module checks; target Assessment.groupId is current conceptual-schema evidence, not legacy behavior. |

**Legacy-to-target rule:** reuse only general lessons that remain valid (tenant/scope filtering, server-side authorization, identity-derived ownership, privacy, idempotency, and explicit failure behavior). Do not port Cohort schema, scalar membership, invitation defects, JWT claim assumptions, or Cohort curriculum/WebSocket semantics into the target Group model.
## 4. Terminology

| Term | Definition |
|---|---|
| Group | Academic grouping represented by the Group schema entity. |
| Group member | Student linked through GroupMember. |
| Invite code | Random 20-character code, 30-day expiry, stored as a hash only, revocable; rotation invalidates the prior code (GRP-D08; OWN-10.14). Source field Group.inviteCode varchar(20). |
| Group activity | Lab, Contest, Course Problem association, or Assessment reference. |
| Permitted Group | Group actor may access after role, college, department, section/group, and ownership checks. |
| Active Group | A Group that is not archived/deactivated (GRP-D02). Source field Group.isActive; the canonical Group state representation is to be fixed in the central state-transition catalogue (OWN-11.4). |
| Group Section | Optional Section a Group belongs to (OWN-10.13). Manager-created Groups must have one of the Manager's Sections and contain only that Section's Students. |
| GroupManager assignment | Explicit assignment of a Manager to a Group, linked to the Manager's membership and Section, with status and effective dates; made by the HOD within the Department (GRP-D03; OWN-10.13). |

## 5. Actors, permissions, and scope

### 5.1 Source-confirmed role scope

| Role | Scope |
|---|---|
| SUPER_ADMIN | Global |
| FINANCE_TEAM | Assigned College |
| HOD | Assigned College + Department |
| MANAGER | Assigned College + Department + Section / permitted Group |
| STUDENT | Own records + permitted academic resources |

### 5.2 Source permission matrix comparison

| Role | Platform matrix | Page matrix | API matrix | Treatment |
|---|---|---|---|---|
| SUPER_ADMIN | Full CRUD | V/C/U/D | Full CRUD | Global CRUD. |
| FINANCE_TEAM | View | V | V* | View only, assigned college. |
| HOD | Full CRUD | V/C/U/D | Full CRUD* | CRUD within assigned college + department. |
| MANAGER | Full CRUD* | V/C/U* | V/C/U* | Conflict: Delete appears only in platform matrix. |
| STUDENT | Join/View | V OWN | V OWN/JOIN | Own active Groups only; join by invite code; leave (GRP-D04/D07). |

**Source-confirmed RBAC rule:** Page access does not grant access to all records on the page. Backend/API authorization and tenant/scope checks are mandatory. Frontend visibility is not security.

**Adopted (GRP-D01/D16, Baseline 2026-11-11; OWN-10.13):** MANAGER acts only in an explicitly assigned Section/Group; Manager Group creation requires an active GroupManager/Section assignment and is limited to that Section. There is no hard delete for any role (GRP-D02).

### 5.3 Permission matrix for this draft

| Action | SUPER_ADMIN | FINANCE_TEAM | HOD | MANAGER | STUDENT |
|---|---|---|---|---|---|
| List/view Group | Global | Metadata and counts only, assigned College (GRP-D12) | College + Department | Explicitly assigned Section/Group (GRP-D01) | Own active Groups only (GRP-D04) |
| Create Group | Allow | Deny | Allow (Department; optional Section) | Only in an assigned Section, with active assignment (GRP-D16; OWN-10.13) | Deny |
| Update Group | Allow | Deny | Allow | Assigned Group (GRP-D01) | Deny |
| Delete | Archive/deactivate only (GRP-D02) | Deny | Archive/deactivate only (GRP-D02) | Deny (GRP-D01) | Deny |
| Activate/deactivate (archive) | Allow | Deny | Allow | Assigned Group (GRP-D01) | Deny |
| Assign Group Managers | Allow | Deny | Allow within Department (OWN-10.13) | Deny | Deny |
| Generate/rotate/revoke invite code | Allow | Deny (no invite code, GRP-D12) | Allow | Assigned Group | Deny |
| Join Group | N/A | Deny | N/A | N/A | Invite code; rate-limited 10/hour (GRP-D08; OWN-11.6) |
| Add/remove member (direct or bulk from an authorised Section) | Allow | Deny | Within Department (OWN-10.14; GRP-D07) | Within assigned Group; only the Group Section's Students for Section Groups (OWN-10.13/10.14) | Deny |
| Leave own Group | N/A | Deny | N/A | N/A | Allow (GRP-D07) |
| Assign Lab/Contest/Course Problem | Allow | Deny (GRP-D12: no writes) | Allow | Assigned Group (GRP-D01) | Deny |

### 5.4 Scope rules
- SUPER_ADMIN: global.
- FINANCE_TEAM: assigned college only; Group metadata and counts only — no member list, invite code, academic detail or writes (GRP-D12).
- HOD: collegeId + departmentId must match assigned scope; HOD assigns Group Managers within the Department (OWN-10.13).
- MANAGER: explicit GroupManager/Section assignment only; never inferred from creator or member records (GRP-D03). Manager-created Groups belong to one of the Manager's Sections and contain only that Section's Students (OWN-10.13).
- Groups never bypass College/Department/Section restrictions (OWN-10.13); no cross-College membership (GRP-D06).
- STUDENT: own membership and permitted academic scope; student-owned records require authenticated ownership checks.
- Every read/write must enforce scope server-side.
- A Group outside scope must be denied even if the actor knows its ID or invite code.
- Client-supplied tenant, department, section, role, or student IDs must not bypass scope.

## 6. Navigation and entry points

### Source-confirmed page mappings
- HOD: Groups page — Group, GroupMember, User, Department, GroupLab, GroupContest.
- MANAGER: Groups / Classes — Group, GroupMember, User, Department, GroupLab, GroupContest.
- STUDENT: My Groups — Group, GroupMember, GroupLab, GroupContest, User, Department.
- GroupCourseProblem is mapped in Courses & Labs.
- The source schema has a single Assessment.groupId; the target uses AssessmentGroup links (any number of Groups, OWN-16.30). Dedicated Group Assessment UI is not mapped.

Recommended entry points: HOD Groups; permitted Manager Groups/Classes; Student My Groups; SUPER_ADMIN Group administration. Finance sees Group metadata/counts only (GRP-D12); the screen follows the Figma reference (OWN-5.1). Exact routes, labels, filters, empty states and UI layout follow the OpenAPI contract and Figma reference (OWN-5.1/5.2); pagination per OWN-7.14.

## 7. Functional inventory

| ID | Function | Actors | Type | Evidence/status |
|---|---|---|---|---|
| GRP-F001 | List/filter Groups | Admin/staff/student | Read | Page mapping + recommended filters |
| GRP-F002 | View Group detail | Authorized actors | Read | Derived from mapping |
| GRP-F003 | Create Group | SUPER_ADMIN/HOD/conditional Manager | Create | CRUD source-confirmed; fields recommended |
| GRP-F004 | Update Group metadata | SUPER_ADMIN/HOD/conditional Manager | Update | CRUD source-confirmed; fields recommended |
| GRP-F005 | Activate/deactivate | SUPER_ADMIN/HOD/conditional Manager | Lifecycle | isActive source-confirmed; lifecycle recommended |
| GRP-F006 | View/regenerate invite code | SUPER_ADMIN/HOD/conditional Manager | Workflow | inviteCode source-confirmed; lifecycle recommended |
| GRP-F007 | Join via invite code | Student | Workflow | Student Join source-confirmed; workflow recommended |
| GRP-F008 | Manage members / leave | Staff/student self | Workflow | GroupMember source-confirmed; action rules recommended |
| GRP-F009 | Link Labs/Contests | SUPER_ADMIN/HOD/conditional Manager | Association | Schema-confirmed links; operations recommended |
| GRP-F010 | Link Course Problems | SUPER_ADMIN/HOD/conditional Manager | Association | Schema-confirmed; operations recommended |
| GRP-F011 | View linked activities/Assessment | Staff/member student | Read | Schema/mapping-supported; semantics adopted (GRP-D09–D11) |

## 8. Function-level specifications

> Main flows below were written as recommendations. The adopted decisions in Section 14 (GRP-D01–D17; OWN-10.13, OWN-10.14, OWN-11.6) now govern; each function's **Adopted** line states the decisions that apply. Where a recommendation conflicts with an adopted decision, the adopted decision wins.

### GRP-F001 — List and filter Groups

**Status:** Source-supported page mapping; scope is source-confirmed; filters are recommended.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT.

**Purpose:** Show only Groups the actor is authorized to discover.

**Preconditions:** Authenticated actor; role has Group view permission; scope resolved.

**Entry:** HOD Groups, Manager Groups/Classes, Student My Groups, SUPER_ADMIN admin view.

**UI (recommendation):** list permitted Groups. Staff may see name, department, status, member count, creator, created date; student view shows own memberships. Recommended filters: name, status, department where permitted. Pagination/sort TBD. Do not expose inviteCode.

**Inputs:** optional search text; optional ACTIVE/INACTIVE filter; optional department filter (staff only). All filters must be scope constrained.

**Main flow**
1. Actor opens Group page.
2. Backend resolves role and scope.
3. Backend queries Groups with college/department/section/group/ownership filters.
4. Backend returns authorized fields only.
5. UI renders rows and permission-based actions.

**Rules**
- Source-confirmed: role and record scope both apply.
- Recommendation: Student My Groups lists own memberships, not an unrestricted Group directory.
- Recommendation: inactive Groups are excluded from Student join/default list; staff may see inactive Groups.
- Finance sees Group metadata and counts only; no member list, invite code or academic detail (GRP-D12).

**Validation/backend:** Ignore/reject forged scope filters; never trust client role or tenant fields; return no unauthorized rows.

**Data changes:** None.

**Success/failure:** Show permitted records; unauthorized page denied; query errors use shared failure policy; empty list must not leak inaccessible record counts.

**Edge cases:** no Groups; only inactive Groups; membership changed after list loaded.

**Audit/privacy:** Read audit policy belongs to Module 15; do not expose codes.

**Acceptance criteria**
- HOD sees only assigned college + department Groups.
- Manager sees only explicitly permitted Groups.
- Student sees own membership data only.
- Forged college/department filters do not widen scope.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-001 | HOD lists Groups | Only department scope. |
| GRP-QA-002 | HOD uses foreign department filter | No foreign data. |
| GRP-QA-003 | Manager has no Group assignment | Group not listed. |
| GRP-QA-004 | Student opens My Groups | Own membership only. |
| GRP-QA-005 | Client submits foreign collegeId | Backend scope remains enforced. |

**Adopted:** GRP-D01/D03 (explicit Manager assignment), GRP-D04 (Student sees only own active Groups; no directory), GRP-D12 (Finance metadata/counts only); pagination per OWN-7.14.

### GRP-F002 — View Group details

**Status:** Derived from page mapping; display rules recommended.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, member/permitted Student.

**Purpose:** Display Group metadata, permitted membership, and associated activities.

**Preconditions:** Group exists; actor is authorized for that Group.

**Entry:** Select Group from a permitted list/link.

**UI (recommendation):** Group identity, description, department/status, permitted members, linked Labs/Contests/Course Problems; Assessment linkage only if owning module supports it. Hide inviteCode from Student/general views.

**Input:** groupId; must be an in-scope Group.

**Flow:** authorize Group → load Group and independently authorized relations → render permitted detail/action controls.

**Rules:** Mapping source confirms Group, GroupMember, User, Department, GroupLab, GroupContest. Group access does not automatically grant access to every linked activity. Student-safe fields/member contact visibility is TBD.

**Backend/data:** Read Group and allowed relations; independently scope each associated resource. No changes.

**Failures/edge cases:** missing/foreign Group ID must not disclose existence; related activity out of scope omitted/denied; archived/deactivated Group: Students see only active Groups (GRP-D04); no members/activity.

**Privacy:** inviteCode must not be in generic detail payload.

**Acceptance:** HOD views own Group; foreign Group denied; Student cannot inspect another student's private records; activities checked individually.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-006 | HOD views own Group | Permitted detail. |
| GRP-QA-007 | Manager views unassigned Group | Denied/no disclosure. |
| GRP-QA-008 | Student views own Group | Student-safe detail. |
| GRP-QA-009 | Student detail response includes code | Must not include inviteCode. |

**Adopted:** GRP-D03, GRP-D04, GRP-D12. Member contact fields beyond name are not set by the Baselines (recommendation: minimum necessary).

### GRP-F003 — Create Group

**Status:** CRUD permissions source-confirmed; form/defaults recommended.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Create Group in authorized scope.

**Preconditions:** Authenticated/authorized actor; target department in scope.

**Entry:** Create Group action.

**UI recommendation:** Name required, Description optional; college/department derived from authorization or selected from permitted values; invite code generated by system. Initial active status recommended.

**Inputs**
| Field | Schema | Proposed validation |
|---|---|---|
| name | varchar(255) | Required, trim, nonblank, max 255 |
| description | text | Optional; max length not set by the Baselines |
| collegeId | varchar | System-derived; never trust arbitrary client value |
| departmentId | varchar | Scoped selection/system-derived |
| createdById | varchar | Authenticated actor |
| inviteCode | varchar(20) | System-generated |
| isActive | boolean | Default true recommended |
| id/timestamps | schema | System-generated |

**Flow:** open form → enter fields → client checks → backend rechecks role/scope → validates → generates ID/code → creates Group → displays result.

**Rules:** Group schema confirms fields. Active name unique within department (GRP-D05); create transaction must not leave partial data; no GroupMember is created automatically unless approved. Manager creation only in an assigned Section with active GroupManager/Section assignment (GRP-D16; OWN-10.13).

**Validation:** missing/blank name; >255 chars; foreign department; duplicate active name if approved; invite-code collision retry.

**Backend/data:** create Group only; no implicit membership/activity links.

**Failure:** no record on authorization/validation error; duplicate active name in Department rejected (GRP-D05); retry follows ERR-D05/D07 idempotency.

**Edge:** concurrent duplicate names; department deactivated; missing HOD department assignment.

**Audit/privacy:** recommended GROUP_CREATED with actor/group/scope; never log code.

**Acceptance:** HOD creates in assigned dept; Student/Finance denied; client cannot override collegeId/creator; invalid name creates no record.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-010 | HOD creates valid Group | Scoped Group created. |
| GRP-QA-011 | Student creates Group | Denied. |
| GRP-QA-012 | HOD submits foreign department | Denied. |
| GRP-QA-013 | Blank/oversized name | Validation error/no record. |
| GRP-QA-014 | Duplicate name | Follows approved uniqueness rule. |

**Adopted:** GRP-D05 (active name unique case-insensitively in Department after trim/normalisation; archived name reusable), GRP-D16/OWN-10.13 (Manager creates only in an assigned Section; optional Group Section), GRP-D13 (no capacity), ERR-D05 idempotency. New Group is active.

### GRP-F004 — Update Group metadata

**Status:** CRUD source-confirmed; mutable fields recommended.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Update metadata without accidentally changing tenant ownership or relationships.

**Preconditions/entry:** Group exists and is in scope; Edit action.

**UI recommendation:** Name and Description editable; college/department read-only; invite-code and active state separate actions.

**Inputs:** groupId; name required/nonblank/max 255; description optional.

**Flow:** open edit → authorize → load current values → edit → backend reauthorize/revalidate → update permitted fields and updatedAt → display updated record.

**Rules:** Recommend only name/description editable in general form. Keep collegeId, departmentId, createdById, inviteCode, isActive outside generic edit. Department transfer requires separate workflow/approval.

**Backend/data:** update only approved fields; stale write returns HTTP 409 (FSM-D16).

**Failure/edge:** foreign Group, duplicate name, concurrent update, inactive Group edit, no-op save.

**Audit:** recommended GROUP_UPDATED with changed field names; avoid full description in logs.

**Acceptance:** HOD updates metadata in scope; no tenant transfer through edit; invalid changes do not persist.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-015 | HOD edits name/description | Changes persist. |
| GRP-QA-016 | Manager edits foreign Group | Denied. |
| GRP-QA-017 | Client changes collegeId | Rejected/ignored; scope unchanged. |
| GRP-QA-018 | Concurrent edit | Shared conflict policy applied. |

**Adopted:** GRP-D01/D03, GRP-D05; stale write HTTP 409 (FSM-D16). Moving a Group to another Department is not decided (recommendation: not allowed).

### GRP-F005 — Activate/deactivate Group

**Status:** Group.isActive source-confirmed; lifecycle is recommendation.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Stop/restore operational use without destroying relationships.

**Preconditions/entry:** Group exists; actor can update lifecycle; status action.

**UI recommendation:** Show current status; confirmation on deactivation.

**Flow:** request status change → backend authorizes/checks current state → update isActive and updatedAt → show new status.

**Rules (recommendations):** deactivation is logical removal; preserve GroupMember, GroupLab, GroupContest, GroupCourseProblem, and historical references; no new joins or associations for inactive Group; reactivation does not rejoin removed students.

**Validation/backend:** only boolean; repeated operation idempotent; race with join/assignment must respect final inactive state.

**Data:** update Group.isActive; preserve relations.

**Failures/edge:** unauthorized, already in state, deactivation during active activity, concurrent join/assignment.

**Audit:** GROUP_ACTIVATED / GROUP_DEACTIVATED recommended.

**Acceptance:** deactivation preserves records; inactive Group cannot be joined; repeated deactivate has no duplicate side effects.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-019 | HOD deactivates | isActive=false; links remain. |
| GRP-QA-020 | Student joins inactive Group | Rejected. |
| GRP-QA-021 | Repeat deactivate | Idempotent. |
| GRP-QA-022 | Deactivate during contest | Approved active-activity policy applies. |

**Adopted:** GRP-D02 (deletion is archive/deactivation; history preserved; new joins/assignments blocked), GRP-D07, GRP-D15 (audit). Canonical Group state representation: central state-transition catalogue (OWN-11.4).

### GRP-F006 — View/regenerate invite code

**Status:** inviteCode field source-confirmed; lifecycle recommendation.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Manage code used by students to request membership.

**Preconditions:** Group active; actor has Group-management permission.

**UI recommendation:** Code shown only in dedicated staff management UI; regenerate confirmation; code hidden from list and Student/general detail.

**Input:** groupId; code system-generated.

**Flow:** authorize → retrieve current code in narrow response → regenerate request/confirmation → backend creates new code → atomically invalidates old code → display new code.

**Rules:** source confirms varchar(20). Recommend opaque unpredictable code ≤20 characters, one current code per Group, immediate invalidation on regeneration, active Group only. Expiry, use limits, rate limit, and revoke policy TBD.

**Backend/data:** update inviteCode and updatedAt; avoid race; retry collisions.

**Failure/edge:** unauthorized view, inactive Group, concurrent regenerate, stale code, compromised code.

**Audit/privacy:** GROUP_INVITE_CODE_REGENERATED recommended; never log code or raw join code.

**Acceptance:** Student/general API cannot read code; authorized staff can regenerate; old code invalid; code ≤20 chars.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-023 | HOD regenerates code | New code; old invalid. |
| GRP-QA-024 | Student requests code | Denied/no disclosure. |
| GRP-QA-025 | Code length | ≤20 chars. |
| GRP-QA-026 | Code collision | Retry; unique usable code. |

**Adopted:** GRP-D08 (random 20-character code, 30-day expiry, hash-only storage, rotation invalidates prior code, join rate-limited and idempotent); OWN-10.14 (unique, revocable, with expiry); Group join limit 10/hour per Student (OWN-11.6). Because only a hash is stored, the code is shown once at generation/rotation and cannot be viewed later. Manager rights only for assigned Groups (GRP-D01).

### GRP-F007 — Join Group by invite code

**Status:** Student Join source-confirmed; code workflow recommended.  
**Actor:** STUDENT.

**Purpose:** Join eligible Group by code and create GroupMember.

**Preconditions:** authenticated eligible student; active Group; valid code; scope eligibility.

**Entry/UI recommendation:** My Groups → Join Group; code input. Do not disclose Group identity/details before code validation.

**Inputs:** inviteCode (required, ≤20 chars); studentId supplied only by authenticated identity.

**Flow:** student submits code → backend validates actor/code/Group status/scope → checks existing membership → creates GroupMember(groupId, studentId, joinedAt) → confirms and displays Group.

**Rules:** source confirms Student Join and GroupMember fields. Recommend one membership per student/Group; allow multiple Groups per student; require same college/department by default unless cross-department membership approved. Group must be active. Academic batch/section/enrollment/subscription eligibility TBD.

**Validation:** invalid/stale code; inactive Group; foreign college/department; duplicate membership; inactive student account. Do not leak protected Group details.

**Backend/data:** transaction/concurrency-safe membership create; never accept studentId from client.

**Failures/edge:** duplicate join idempotent; code regenerated between check and join; Group deactivated during join; concurrent join requests.

**Audit/privacy:** GROUP_MEMBER_JOINED recommended; never log raw code.

**Acceptance:** valid code creates one membership; foreign scope rejected; duplicate does not duplicate; invalid code reveals no Group; no impersonation.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-027 | Valid code | Membership created; Group visible. |
| GRP-QA-028 | Invalid code | No membership. |
| GRP-QA-029 | Client submits another studentId | Authenticated student identity used. |
| GRP-QA-030 | Join same Group twice | One membership only. |
| GRP-QA-031 | Old code after regeneration | Rejected. |

**Adopted:** GRP-D06 (multiple Groups within the same College/Department; one active membership per Student/Group; no cross-College), GRP-D08, OWN-10.13 (Section Groups accept only that Section's Students), OWN-10.14 (source, actor and time recorded), OWN-11.6 (10 joins/hour per Student; HTTP 429 with Retry-After).

### GRP-F008 — Manage membership / leave Group

**Status:** GroupMember schema/page mapping source-confirmed; operation rules recommended.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager; Student self-leave recommended.

**Purpose:** Staff manage membership; Student can leave own Group if approved.

**Preconditions:** Group in actor scope; target student eligible; permission for membership operation.

**Entry/UI recommendation:** Group detail → Members; Student My Groups → Leave. Staff add uses eligible scoped student selector; removal/leave confirmation.

**Inputs:** groupId; studentId for staff add/remove only; action Add/Remove/Leave.

**Flow:** staff opens members → backend scopes → selects eligible student → validates → creates membership; or actor confirms remove/leave → backend authorizes → applies approved membership model → refreshes UI.

**Rules:** schema has GroupMember(id, groupId, studentId, joinedAt). Recommend duplicate membership prevention, student may belong to multiple Groups, and membership end must not delete individual submissions/scores/participation. Current schema has no status/leftAt/removedAt; removal lifecycle must be decided. Ongoing activity access/attempt handling is TBD.

**Validation:** duplicate add; non-member removal; foreign student; Manager outside permitted Group; Student attempts another student's membership.

**Backend/data:** GroupMember create/delete or approved status update. If hard delete, preserve required audit/history. Membership status/history needs schema extension if retained.

**Failures/edge:** member removed/re-added; multiple memberships; active contest/lab/assessment; Group deactivation.

**Audit/privacy:** GROUP_MEMBER_ADDED/REMOVED/LEFT recommended; minimize personal data.

**Acceptance:** staff add/remove in scope; Student cannot manage others; self-leave uses authenticated identity; history preserved; server scope enforced.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-032 | HOD adds eligible student | Membership created. |
| GRP-QA-033 | Manager removes member from unassigned Group | Denied. |
| GRP-QA-034 | Student removes another member | Denied. |
| GRP-QA-035 | Student leaves own Group | Applies approved leave model. |
| GRP-QA-036 | Member with historical submissions removed | History remains. |
| GRP-QA-037 | Duplicate add | No duplicate membership. |

**Adopted:** GRP-D07 (Student may leave; scoped HOD/Manager may remove; submissions, scores and started attempts preserved), GRP-D17 (historical ACTIVE/LEFT/REMOVED rows with joinedAt/endedAt, actor and reason; rejoin creates a new row; only one active row), OWN-10.14 (direct and bulk assignment from an authorised Section; source, actor, time recorded; removal preserves history).

### GRP-F009 — Associate Group with Labs and Contests

**Status:** GroupLab/GroupContest relationships and collaborative flow source-confirmed; association workflow recommended.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Link existing Lab Assignment/Contest to Group.

**Preconditions:** Group and activity exist; actor may manage both; Group active (recommended).

**Entry/UI recommendation:** Group detail → Activities → Assign Lab/Contest; scoped selector; remove/unassign control subject to lifecycle restrictions.

**Inputs:** groupId + labAssignmentId or contestId.

**Flow:** open association view → load eligible activities → select → backend validates scope/ownership/lifecycle → create GroupLab/GroupContest relation → display link.

**Rules:** schema confirms GroupLab(groupId, labAssignmentId, createdAt) and GroupContest(groupId, contestId, createdAt); Business Flow v2 shows Groups mediating Labs/Contests. Recommend same college/department compatibility, duplicate prevention, and no new associations for inactive Groups. Whether assignment/unassignment allowed after activity start/end is TBD.

**Backend/data:** create/remove relation only. Do not implicitly create LabSubmission, ContestParticipant, CodeSubmission, scores, or ranks.

**Failure/edge:** duplicate association, foreign activity, activity started/ended, Group deactivated after assignment, archived activity, member removed.

**Audit:** GROUP_LAB_ASSIGNED/UNASSIGNED and GROUP_CONTEST_ASSIGNED/UNASSIGNED recommended.

**Acceptance:** permitted association succeeds; cross-scope denied; duplicate prevented; no implicit participation/submission/score.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-038 | HOD links Lab | GroupLab created. |
| GRP-QA-039 | Manager links foreign Contest | Denied. |
| GRP-QA-040 | Duplicate Lab link | No duplicate relation. |
| GRP-QA-041 | Group association triggers score creation | No score created. |

**Adopted:** GRP-D09 (links unique; no unlink after the activity starts except an audited SUPER_ADMIN correction preserving history); CON-D09 (GroupContest is targeting only).

### GRP-F010 — Associate Course Problems with Group

**Status:** GroupCourseProblem schema source-confirmed; workflow recommended.  
**Actors:** SUPER_ADMIN, HOD, conditional Manager.

**Purpose:** Link a Problem to a Group in a Course context.

**Preconditions:** Group, Course, Problem exist; actor can manage them.

**Entry/UI recommendation:** Group detail → Course Problems or mapped Courses & Labs page.

**Inputs:** groupId, courseId, problemId.

**Flow:** load permitted Course/Problem options → select → backend checks role/scope and relationship → create GroupCourseProblem → show link.

**Rules:** schema confirms groupId/courseId/problemId/createdAt. Recommend Problem must be permitted by Course rules; compatible college/department; duplicate prevention. GroupCourseProblem must not override CourseProblem or enrollment rules. Exact grant/narrowing semantics TBD.

**Backend/data:** create/remove association only; do not mutate CourseProblem or create submissions.

**Failures/edge:** out-of-scope Problem, missing Course, duplicate, Problem removed from Course, Group deactivated.

**Audit:** Group Course Problem association events recommended.

**Acceptance:** valid association succeeds; out-of-scope association rejected; duplicates prevented; CourseProblem is not silently changed.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-042 | HOD associates permitted Problem | Relation created. |
| GRP-QA-043 | Manager uses foreign Problem | Denied. |
| GRP-QA-044 | Problem not available to Course | Rejected under recommended rule. |
| GRP-QA-045 | Duplicate relation | No duplicate. |

**Adopted:** GRP-D10 (association only; creates no CourseEnrollment and grants no extra Problem visibility); GRP-D09 (unique links). No Problem → Group targeting in v1: a Problem is Department-wide or for selected Sections of its College; Groups are used for Labs, Assessments and Contests (OWN-12.6).

### GRP-F011 — View Group-linked activities and Assessments

**Status:** schema/mapping source-confirmed; activity behavior adopted (GRP-D09–D11).  
**Actors:** Staff, member Student, SUPER_ADMIN.

**Purpose:** Show associated Labs, Contests, Course Problems, and Assessment references in Group context.

**Preconditions:** actor may view Group and linked activity.

**Entry/UI recommendation:** Group detail → Activities; sections shown only where owning modules expose them.

**Inputs:** groupId; optional activity-type filter; pagination per OWN-7.14.

**Flow:** authorize Group → retrieve associations → independently authorize each activity → display permitted metadata and links.

**Rules:** An Assessment may link any number of Groups (OWN-16.30); this is targeting only (GRP-D11): a Student must be in at least one linked Group, in addition to the Section/Department audience. Preserve individual student submissions/attempts/scores; do not infer group score or shared submission. Group membership alone does not override owning module access.

**Backend/data:** read associations; do not create Assessment/submission records.

**Failure/edge:** archived activity, revoked access, membership changed, Group inactive, Student joins after assessment starts.

**Acceptance:** only permitted activities shown; Group link does not override activity access; no group-level attempt/score inferred; Student cannot see other student's private attempt.

**QA**
| Test | Scenario | Expected |
|---|---|---|
| GRP-QA-046 | Member views linked Lab | Lab shown only if permitted. |
| GRP-QA-047 | Member requests hidden contest/problem | Owning module denies. |
| GRP-QA-048 | Assessment linked to the Group | Display follows Assessment rules (any number of Groups, OWN-16.30). |
| GRP-QA-049 | Student views another student's attempt | Denied. |

**Adopted:** GRP-D11 (Assessment Group links target eligible Students — any number of Groups since OWN-16.30; attempts/scores individual; no team attempt), GRP-D09, CON-D21 (Contest eligibility snapshot at registration).

## 9. Business rules summary

| Rule | Rule | Status |
|---|---|---|
| GRP-BR-001 | Role and record scope both apply; page access alone is not authorization. | Source-confirmed RBAC |
| GRP-BR-002 | Backend enforces college/department/section/group/ownership scope. | Source-confirmed RBAC |
| GRP-BR-003 | Student private records are ownership-scoped. | Source-confirmed RBAC |
| GRP-BR-004 | Groups mediate collaborative Labs and Contests. | Source-confirmed Business Flow |
| GRP-BR-005 | Student list shows only own active Groups; no public/College-wide directory. | Adopted (GRP-D04) |
| GRP-BR-006 | Archived/deactivated Group cannot accept joins or new activity links. | Adopted (GRP-D02) |
| GRP-BR-007 | One active membership per Student/Group; multiple Groups per Student within the same College/Department. | Adopted (GRP-D06) |
| GRP-BR-008 | Archive/deactivation preserves linked history. | Adopted (GRP-D02) |
| GRP-BR-009 | Group association does not create shared submission/score/rank. | Derived + recommendation |
| GRP-BR-010 | Invite code is stored as a hash only and never exposed through general APIs/logs. | Adopted (GRP-D08) |
| GRP-BR-011 | Each linked activity independently enforces access rules. | Derived from RBAC |
| GRP-BR-012 | Historical Cohort behavior is not target Group behavior; Group functions must use the target Group relations. | LEGACY-SPEC-REPORTED + target schema |
| GRP-BR-013 | Legacy invitation acceptance/CSV cohort assignment does not prove GroupMember creation; target membership must be persisted through GroupMember. | LEGACY-SPEC-REPORTED + recommendation |
| GRP-BR-014 | Cohort syllabus overlays and cohort WebSocket rooms are not substitutes for GroupCourseProblem, GroupLab, GroupContest, or Group membership authorization. | LEGACY-SPEC-REPORTED + target schema |

## 10. Data and state reference

### 10.1 Group entity (source-confirmed schema)

| Field | Type | Notes |
|---|---|---|
| id | varchar | Group identifier |
| collegeId | varchar | College association |
| departmentId | varchar | Department association |
| createdById | varchar | Creator |
| name | varchar(255) | Group name |
| description | text | Description |
| inviteCode | varchar(20) | Invite code |
| isActive | boolean | Active flag |
| createdAt | timestamp | Creation timestamp |
| updatedAt | timestamp | Update timestamp |

Recommended editability: name/description editable; tenant/department/creator system-controlled; invite code and lifecycle are separate actions.

**Adopted target additions (conceptual; physical schema pending the Schema Migration Register):** optional Group `sectionId` (OWN-10.13); GroupManager assignment (Group, Manager membership, Section, status, effective dates — GRP-D03); invite code hash with expiry, revocation and rotation (GRP-D08; OWN-10.14) in place of the plain `inviteCode`; GroupMember status ACTIVE/LEFT/REMOVED with joinedAt/endedAt, actor, reason and membership source (direct, bulk, invite code) (GRP-D17; OWN-10.14); unique active normalised name per Department (GRP-D05); unique activity links (GRP-D09).

### 10.2 Related source entities
- **GroupMember:** id, groupId, studentId, joinedAt.
- **GroupLab:** groupId, labAssignmentId, createdAt.
- **GroupContest:** groupId, contestId, createdAt.
- **GroupCourseProblem:** groupId, courseId, problemId, createdAt.
- **Assessment:** includes groupId.

### 10.3 Schema gaps (source) and adopted resolution
- Group has departmentId but no sectionId → optional Group Section adopted (OWN-10.13).
- No Group-to-Manager assignment relation → GroupManager assignment adopted (GRP-D03; HOD assigns, OWN-10.13).
- GroupMember has no status/leftAt/removedAt/role → historical ACTIVE/LEFT/REMOVED rows adopted (GRP-D17).
- No invite-code expiry/revocation/use-limit fields → 30-day expiry, hash-only storage, rotation and revocation adopted (GRP-D08; OWN-10.14); no use limit decided.
- No Group capacity field → no capacity in v1 (GRP-D13).
- No group-specific submission/score/ranking entity → none needed: activities are individual (GRP-D11; CON-D09).
- No source-defined uniqueness constraints → unique active name per Department (GRP-D05), one active membership per Student/Group (GRP-D17), unique activity links (GRP-D09).
- These are schema observations, not proof of deployed constraints. Physical changes belong to the Schema Migration Register.

### 10.4 Proposed state behavior

| State | Current representation | Proposed behavior | Status |
|---|---|---|---|
| Active | isActive=true | Operational and joinable | Adopted (GRP-D02) |
| Inactive / archived | isActive=false | No new joins/assignments; preserve history; archived name reusable | Adopted (GRP-D02, GRP-D05) |
| Deleted | No explicit deleted state | No hard delete; archive/deactivate instead | Adopted (GRP-D02) |
| Member joined | GroupMember row | ACTIVE membership; one active row per Student/Group | Adopted (GRP-D17) |
| Member left/removed | No explicit status | LEFT or REMOVED with endedAt, actor and reason; rejoin creates a new row | Adopted (GRP-D17) |

The canonical Group, GroupManager and membership transition definitions are to be drafted in the central state-transition catalogue for Product Owner approval (OWN-11.4).

## 11. Audit, notifications, privacy

### 11.1 Source facts
RBAC identifies Group membership/access changes as sensitive actions to consider for audit. Schema includes AuditLog fields: action, actorId, targetId, targetType, metadata, ipAddress, userAgent, createdAt.

### 11.2 Recommended audit candidates
GROUP_CREATED, GROUP_UPDATED, GROUP_ACTIVATED, GROUP_DEACTIVATED, GROUP_INVITE_CODE_REGENERATED, GROUP_MEMBER_ADDED, GROUP_MEMBER_REMOVED, GROUP_MEMBER_LEFT, GROUP_LAB_ASSIGNED/UNASSIGNED, GROUP_CONTEST_ASSIGNED/UNASSIGNED, GROUP_COURSE_PROBLEM_ASSIGNED/UNASSIGNED, GROUP_MANAGER_ASSIGNED/REMOVED.

**Adopted (GRP-D15):** audit Group changes, Manager assignments, invite lifecycle, membership join/leave/remove and activity-link changes. Final event naming/metadata/retention belongs to Module 15 and the central audit event manifest (OWN-11.3).

### 11.3 Privacy
- Log actor/target/action/scope IDs as approved.
- Never log invite code or submitted join code.
- Avoid unnecessary student personal data, descriptions, or source code in audit/telemetry.

### 11.4 Notifications
**Adopted (GRP-D14):** Group emits domain events; Module 13 owns recipients/channels/templates; no direct email or College-wide broadcast from Group APIs. Scoped in-app announcements to Groups are sent through Module 13 by HOD/Manager (OWN-10.10). The notification catalogue is drafted for Product Owner approval (OWN-10.9).

## 12. Cross-module dependencies

| Module | Dependency |
|---|---|
| 1 Authentication & User Lifecycle | Authenticated actor, role, account status |
| 2 College / Department / Section | Module 2 delegates Group-to-Section/Manager scope to Module 10. Adopted: optional Group Section and HOD-assigned GroupManager (OWN-10.13; GRP-D03); Manager Section assignment by the HOD (OWN-7.11). |
| 3 Subscription & Seat Management | Potential student/college eligibility; not defined by Group sources |
| 4 Course & Enrollment | GroupCourseProblem must not bypass CourseProblem, CourseSection, or CourseEnrollment eligibility; Module 4 owns Course and enrollment semantics. |
| 6 Code Submission & Judge0 | Student-owned CodeSubmission |
| 8 Labs & Lab Scoring | Module 8 establishes GroupLab as the Group-to-Lab assignment relation and assigns GroupLab association writes to Module 10; submission and score ownership remain Student-level/Module 8. |
| 9 Assessments | AssessmentGroup links (any number of Groups, OWN-16.30) target eligible Students; attempts/scores remain individual (GRP-D11). Module 9 owns eligibility, attempts, timing and results. |
| 11 Contests | GroupContest is targeting only (CON-D09); eligibility snapshot at registration (CON-D21); Module 11 owns participation/scoring/ranking |
| 13 Notifications | Notification triggers/recipients |
| 15 Audit Logging | Canonical event catalog and retention |
| 17 Functional State Machines | Group/member lifecycle |
| 18 Edge Cases & Failure Handling | Shared error, retry, conflict, concurrency policy |

## 13. Edge cases / expected handling

| Case | Treatment | Status |
|---|---|---|
| Foreign college/department Group ID | Deny without data disclosure | Source-confirmed security principle |
| Manager lacks explicit Group scope | Deny (GRP-D03) | Adopted |
| Inactive Group | No new join/association | Adopted (GRP-D02) |
| Duplicate membership | Prevent; one active row per Student/Group | Adopted (GRP-D17) |
| Stale/regenerated/expired/revoked invite code | Reject | Adopted (GRP-D08; OWN-10.14) |
| Excess join attempts | HTTP 429 with Retry-After after 10/hour per Student | Adopted (OWN-11.6) |
| Group deactivated during activity | Preserve history; started attempts and submissions preserved; each activity owner decides ongoing access (LAB-D15, ASMT-D08, CON-D21) | Adopted (GRP-D02, GRP-D07) |
| Member removed after submissions | Preserve student-owned history | Adopted (GRP-D07) |
| Cross-scope activity association | Deny | Derived from RBAC |
| Duplicate activity link | Prevent | Adopted (GRP-D09) |
| Archived linked activity | Follow owning module | Derived |
| Concurrent join/deactivate/assign | Final state must be authorization-consistent; transactions, unique keys and optimistic version, stale write HTTP 409 (FSM-D16) | Adopted (FSM-D16) |
| Physical Group deletion | Not allowed; archive/deactivate | Adopted (GRP-D02) |

## 14. Decision log

**Decision owner:** Product Owner; Security/Engineering/Academic owners as indicated. All GRP-D01–D17 decisions were adopted by the Product Decision Baseline of 11 November 2026; OWN-10.13, OWN-10.14 and OWN-11.6 (16 November 2026) refine them and win where they differ. The "Best recommendation" column is the pre-Baseline proposal kept for traceability.

| ID | Question / conflict | Best recommendation (pre-Baseline) | Impact | Owner | Status / adopted v1 decision |
|---|---|---|---|---|---|
| GRP-D01 | MANAGER permission conflict: platform Full CRUD*, Page/API V/C/U*. | V/C/U only; deny Delete until explicit approval. | Permission implementation/tests. | Product + Security | **Adopted** — SUPER_ADMIN global; HOD manages Groups in assigned Department; Manager only in explicit assigned Section/Group; Student own membership (Baseline 2026-11-11). |
| GRP-D02 | Meaning of Group Delete. | Map delete to logical deactivate; no hard delete with history. | Retention, references, lifecycle. | Product + Engineering | **Adopted** — Group deletion is archive/deactivation; preserve history and block new joins/assignments (Baseline 2026-11-11). **(amended by OWN-16.35(a), 2026-11-28):** when a Section is deactivated, its Groups become inactive (no new joins or activities; history kept). |
| GRP-D03 | Manager-to-Group/Section scope; Group has no sectionId/manager relation. | Add explicit GroupManager authorization relation or equivalent; never infer from creator/member list. Confirm whether section mapping is required. | **Blocking** safe Manager access. | Product + Security + Engineering | **Adopted** — Add GroupManager assignment linked to Group, Manager membership and Section with status/effective dates; never infer from creator/member records (Baseline 2026-11-11). Groups may optionally belong to a Section; HOD assigns Group Managers within the Department (OWN-10.13 2026-11-16). **(amended by OWN-16.35(b), 2026-11-28):** when a Manager is removed from a Section, their GroupManager roles for that Section's Groups end automatically; the HOD can assign someone else. |
| GRP-D04 | Student Group discovery/list. | My Groups defaults to own memberships; joining uses valid code or explicit approved mechanism. | Privacy/discovery. | Product + Security | **Adopted** — Student sees only active Groups they belong to; no public/College-wide directory (Baseline 2026-11-11). Membership by staff direct assignment (including bulk from an authorised Section) or Student invite code; the Baseline's "joining requires invite code" is widened by OWN-10.14 (2026-11-16). |
| GRP-D05 | Group name uniqueness. | Unique among active Groups within a department; trim/normalize comparison. | Duplicate names and constraint design. | Product + Engineering | **Adopted** — Active Group name unique case-insensitively within Department after trim/normalization; archived name reusable (Baseline 2026-11-11). **(amended by OWN-17.15, 2026-11-28):** restoring a Group whose name an active Group now has requires a new name. |
| GRP-D06 | Multiple Groups and student eligibility. | Allow multiple Groups; prevent duplicate membership per Group; same college/department by default. | Membership/authorization. | Product + Academic | **Adopted** — Student may join multiple Groups within same College/Department; one active membership per Student/Group; no cross-College membership (Baseline 2026-11-11). Section Groups contain only that Section's Students (OWN-10.13). |
| GRP-D07 | Leave/removal and active activity effects. | Future Group access changes; preserve submissions/results; define ongoing attempt policy. | Contest/Assessment integrity/history. | Product + Academic | **Adopted** — Student may leave; scoped HOD/Manager may remove; preserve submissions, scores and started attempts (Baseline 2026-11-11). Removal preserves history (OWN-10.14). |
| GRP-D08 | Invite-code lifecycle. | Opaque ≤20-char code; one current code; regeneration invalidates old; active Group only; no expiry unless schema supports it. | Join security/schema. | Product + Security | **Adopted** — Random 20-character invitation code, 30-day expiry, hash-only storage, rotation invalidates prior code; join is rate-limited/idempotent (Baseline 2026-11-11). Code unique and revocable (OWN-10.14); Group join limit 10/hour per Student, HTTP 429 with Retry-After (OWN-11.6 2026-11-16). |
| GRP-D09 | Lab/Contest assignment lifecycle. | Scope-compatible association; no duplicates; restrict unassignment after activity begins/records exist pending owning-module rules. | Activity access. | Product + Academic | **Adopted** — Group-to-Lab/Contest/CourseProblem links unique; do not unlink after activity starts except audited SUPER_ADMIN correction preserving history (Baseline 2026-11-11). |
| GRP-D10 | GroupCourseProblem semantics. | Treat as Group association; preserve CourseProblem/enrollment rules. | Student problem visibility. | Product + Academic | **Adopted** — GroupCourseProblem is association only; creates no CourseEnrollment and grants no extra Problem visibility (Baseline 2026-11-11). No Problem → Group targeting in v1 (OWN-12.6). |
| GRP-D11 | Assessment.groupId semantics. | Group targeting only; attempts/scores remain student-level unless Assessment module approves group attempts/scoring. | Assessment eligibility/scoring. | Product + Academic | **Adopted** — Assessment Group links target eligible Students; Assessment attempts/scores remain individual; no team attempt in v1 (Baseline 2026-11-11). Any number of Groups per Assessment (amended by OWN-16.30, 2026-11-24). |
| GRP-D12 | Finance Team visibility. | Read-only Group metadata in assigned college; no code/member private data. | Privacy and UI. | Product + Security | **Adopted** — Finance gets College-scoped Group metadata/counts only; no member list, invite code, academic detail or writes (Baseline 2026-11-11). **(OWN-16.34(b), 2026-11-28):** Students see only other members' names; staff in scope also see register number and email. |
| GRP-D13 | Group capacity. | No capacity limit unless business requirement exists; add field only if needed. | Enrollment behavior. | Product | **Adopted** — No Group capacity limit in v1 (Baseline 2026-11-11). |
| GRP-D14 | Group notifications. | Defer triggers/recipients to Module 13. | Notification behavior. | Product | **Adopted** — Group emits domain events; Module 13 owns recipients/channels/templates; no direct email/College-wide broadcast from Group APIs (Baseline 2026-11-11). Scoped Group announcements via Module 13 (OWN-10.10). |
| GRP-D15 | Audit event catalog. | Use candidate events in Section 11, finalize Module 15. | Audit completeness/privacy. | Security + Product | **Adopted** — Audit Group changes, Manager assignments, invite lifecycle, membership join/leave/remove and activity-link changes (Baseline 2026-11-11). Event manifest drafted for approval (OWN-11.3). |
| GRP-D16 | Manager Group creation. | Default deny until explicit scope is established; then only assigned scope. | Create permission. | Product + Security | **Adopted** — Manager Group creation requires active explicit GroupManager/Section assignment and is limited to that Section (Baseline 2026-11-11; OWN-10.13). **(amended by OWN-16.41(c), 2026-11-28):** a Manager may create Groups in their own Sections without the HOD first making them Group Manager. |
| GRP-D17 | Membership history model. | Prefer membership status/leftAt if history needed; otherwise explicitly approve hard-delete semantics and audit. | Rejoin/history/active activities. | Product + Engineering | **Adopted** — GroupMember is historical ACTIVE/LEFT/REMOVED with joinedAt/endedAt and actor/reason; rejoin creates a new row; only one active row (Baseline 2026-11-11). Membership source (direct, bulk, invite code), actor and time recorded (OWN-10.14). |

## 15. Module-level acceptance criteria

1. All Group reads/writes enforce role and scope server-side.
2. SUPER_ADMIN is global; HOD is college+department; Manager is explicitly scoped; Student access is membership/ownership scoped.
3. Finance sees College-scoped Group metadata and counts only; no member list, invite code, academic detail or writes (GRP-D12).
4. Client-supplied tenant/creator IDs cannot bypass authorization.
5. Archive/deactivation preserves membership and activity history (GRP-D02).
6. Invite codes are stored as hashes, expire after 30 days and are excluded from general APIs and logs (GRP-D08).
7. Valid join creates one membership; invalid/stale/inactive/out-of-scope join creates none.
8. Membership changes do not erase student-owned submissions, participation, or scores.
9. GroupLab/GroupContest/GroupCourseProblem links are independently authorized and create no implicit submissions/participation/scores.
10. Group membership does not override Lab/Contest/Course/Problem/Assessment access.
11. No role hard-deletes a Group; MANAGER cannot delete or archive outside assigned Groups (GRP-D01/D02).
12. Manager-scoped Group operations require an active GroupManager/Section assignment made by the HOD (GRP-D03/D16; OWN-10.13).
13. Membership by direct assignment, bulk assignment from an authorised Section and invite code records source, actor and time; joins are limited to 10/hour per Student (OWN-10.14; OWN-11.6).

## 16. QA coverage summary

Function QA cases GRP-QA-001–149 cover:
- role matrix and scope;
- tenant/department/section/group/ownership checks;
- Manager permission discrepancy;
- CRUD validation and spoofed tenant IDs;
- active/inactive lifecycle and preservation;
- invite-code privacy, regeneration, stale-code rejection, length;
- join eligibility, duplicate membership, impersonation;
- member add/remove/leave and historical records;
- Group-Lab/Contest/CourseProblem association and duplicate prevention;
- Assessment visibility and individual ownership;
- concurrency and logging privacy.

## 17. Review and approval checklist

- [x] Product Owner reviewed MANAGER permission conflict (GRP-D01, Baseline 2026-11-11).
- [x] Product Owner approved/revised recommendations in GRP-D01–D17 (Baseline 2026-11-11; OWN-10.13/10.14/11.6, 2026-11-16).
- [x] Problem → Group targeting settled: not in v1 (OWN-12.6).
- [ ] Security reviewed Manager scope, invite codes, and membership checks.
- [ ] Engineering confirmed schema gaps and any proposed migration (e.g. GroupManager/membership history).
- [ ] Academic owner reviewed Group-Lab, Contest, Course Problem, and Assessment behavior.
- [ ] Owners of Modules 4, 8, 9, 11, 13, 15, 17, 18 reviewed dependencies.
- [ ] Acceptance criteria and QA cases reviewed.
- [ ] Target behavior explicitly approved before implementation.

**Readiness:** GRP-D01–D17 adopted and applied in version 0.4. Not implementation-ready until the physical schema (GroupManager, Group Section, membership history, invite-code hash) is approved in the Schema Migration Register and QA is executed.

## 18. Function-level specifications and QA companion

- [Function-Level Specifications](./FUNCTION-SPECIFICATIONS.md) — GRP-F001–GRP-F011, detailed function templates, permissions, inputs, validations, flows, backend/data behavior, failure handling, acceptance criteria, and dependencies.
- [QA Test Cases](./QA-TEST-CASES.md) — GRP-QA-001–GRP-QA-149.

## 19. Source references

1. [RBAC source](../../docs/source-text/RBAC.md) — permission matrices, role scopes, tenant/section/group enforcement, audit/security rules.
2. [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) — Groups mediate Labs/Contests and HOD/Manager/Student flows.
3. [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) — HOD Groups, Manager Groups/Classes, Student My Groups.
4. [Schema](../../docs/source-text/scheema.md) — Group and related entities.
5. [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) — evidence labels and approval workflow.
6. Historical Module 10 Cohort specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-10-groups/SPECIFICATION.md`) — legacy Cohort functions and reported defects; not target Group implementation.

---


## 16. Cross-module reconciliation after Modules 1–9 adoption

**Purpose:** This section separates Group behavior already constrained by an adopted owner-module contract from Group decisions that were open before the Baselines. **Update (version 0.4):** GRP-D01–D17 are now adopted (Section 14); the "remaining" columns below record the pre-Baseline position, and the adopted resolution is noted where it changed.

### 16.1 Owner-authoritative contracts — do not reopen as independent Group choices

| Group decision area | Existing owner contract | What Module 10 must follow | Remaining boundary |
|---|---|---|---|
| Group membership and user scope | AUTH-D11; ORG-D32/D34 | Global User identity and role/scope resolve through organizational membership. Manager may have multiple explicitly provisioned Section memberships. Group access must use the same server-side membership/scope authority; creator identity or membership in a Group is not by itself Manager authorization. | Whether Group Manager scope is represented in UserMembership or a separate authorization relation is physical design, not yet approved. |
| GroupCourseProblem — GRP-D10 | COURSE-D39 | Module 10 owns GroupCourseProblem writes and Group permission; Module 4 reads after authorization. A GroupCourseProblem link does not enroll a Student, create a CourseEnrollment, override CourseProblem, or bypass Course/Problem scope. | No separate product choice is needed for enrollment or completion semantics. Exact association add/remove permission remains under Module 10. |
| Assessment Groups — GRP-D11, OWN-16.30 | ASMT-D06/D07/D08/D18/D32/D34 | An Assessment may target any number of Groups (OWN-16.30). A Student must be an active member of at least one linked Group when Groups are linked. Eligibility is rechecked at list/detail/start. Removal blocks new starts but does not invalidate an already-started attempt. AssessmentAttempt, submissions and scores remain Student-level; there is no Group-shared attempt/score in v1. | Module 10 owns the Group relationship and membership truth; Module 9 owns Assessment eligibility, attempt and result behavior. |
| Group-Lab eligibility | LAB-D05/D14/D15/D16/D19/D23/D25 | GroupLab is an eligibility association. If GroupLab links exist, a Student must belong to an assigned active Group as well as satisfy CourseEnrollment, Course/Problem/Lab scope and other owner checks. Membership only gates eligibility; every Student submits and receives an individual result. Removal blocks new attempts while preserving the Student's own history. | Module 10 owns GroupLab writes; Module 8 owns Lab eligibility, submission and scoring. |
| Group-Contest association | CON-D09/D21 (adopted, Baseline 2026-11-11); Module 11 cross-module boundary | A GroupContest link is not automatically a ContestParticipant, team registration, shared submission, shared score or team rank. Module 11 must define whether participation is individual or team-based before any such behavior is added. | Adopted: individual participation, GroupContest targeting only (CON-D09); snapshot at registration (CON-D21). |
| Notifications and audit | NOTIF-D01–D28; AUD-D01–D06 | Module 13 owns recipient resolution, templates, channels and delivery. Module 15 owns audit schema, event governance and retention. Any Group event payload must follow AUD-D06 allowlist/default-deny and must not contain invite secrets or unnecessary Student data. | Adopted: GRP-D14/D15; notification catalogue and audit manifest drafted for approval (OWN-10.9; OWN-11.3). |

### 16.2 What the current Group schema and source actually settle

- The conceptual schema has Group, GroupMember, GroupLab, GroupContest and GroupCourseProblem, plus optional Assessment.groupId. It does not show a GroupManager or explicit Group-to-Section assignment entity.
- GroupMember is the target many-to-many relationship between User and Group. The relationship shape supports multiple memberships per User; it does not, by itself, settle whether cross-College/Department membership is allowed, whether an active-only uniqueness constraint exists, or how leave/removal history is retained.
- Group.inviteCode is a varchar(20) field. This establishes a maximum storage width, not entropy, expiry, rotation, rate limits, revocation semantics or who may view/regenerate it.
- Group.isActive exists in the conceptual schema. The source does not define its transition graph or all side effects. Do not infer that deactivation automatically terminates in-flight Contest or Assessment attempts.
- Business Flow v2 describes Groups as mediators for Labs and Contests. It does not define collaborative submissions or shared scoring. The adopted Lab decision explicitly chooses individual submissions and individual scores.

### 16.3 Module 10 decisions that required owner review (now adopted — see Section 14)

| Decision | What can be reused now | Pre-Baseline choice (adopted resolution in Section 14) |
|---|---|---|
| GRP-D01 Manager permission | Source matrices conflict: Platform says Full CRUD*; Page/API say V/C/U*. Manager organizational data remains scope-limited. | Exact Manager actions over Group metadata, membership, links and invite codes. |
| GRP-D02 Delete semantics | Preserve academic/activity history; Group has an isActive field. | Confirm whether Delete is a logical deactivation action; define restore and link/member behavior. |
| GRP-D03 Manager-to-Group scope | AUTH-D11/ORG-D32/D34 require trusted membership scope; no GroupManager entity appears in source schema. | Decide whether assigned Group scope lives in UserMembership, a GroupManager relation, or another explicit policy representation; define Section-to-Group compatibility. |
| GRP-D04 Student discovery | Student page is “My Groups”; RBAC says Join/View. | Confirm own-membership-only listing and whether there is any Group directory or discovery surface. |
| GRP-D05 name uniqueness | Schema has Group.name; no unique constraint is shown. | Choose uniqueness scope and normalization behavior. |
| GRP-D06 multi-Group eligibility | GroupMember relation supports multiple Group links. | Confirm cross-College/Department rules, active membership uniqueness and whether any maximum is required. |
| GRP-D07 leave/removal | LAB-D15 and ASMT-D08 define Lab/Assessment effects; each owner retains Student history. | Define Group-level leave/removal authority and Contest effects with Module 11; do not invent one global in-flight policy. |
| GRP-D08 invite-code lifecycle | inviteCode is at most 20 characters; Student Join is present in RBAC. | Code generation, visibility, rotation, expiry, rate limit, revocation and rejoin behavior. |
| GRP-D09 Lab/Contest association lifecycle | Modules 8/11 own activity behavior; association alone is not participation. | Duplicate prevention, unassignment rules after publish/start/submission, and history behavior. |
| GRP-D12 Finance visibility | Finance is College-scoped; Module 2 limits its academic hierarchy view. | Whether Finance gets any Group metadata-only view, and exact allowed fields. |
| GRP-D13 capacity | No capacity field or limit is shown in the source schema. | Confirm no Group capacity for v1 or approve a concrete business limit/model. |
| GRP-D16 Manager Group creation | Manager is section/group-scoped, but creation scope is not represented in schema. | Confirm deny-by-default or explicitly assigned-scope creation. |
| GRP-D17 membership history | Owner modules require preservation of academic history; GroupMember currently has joinedAt only. | Choose active/left status and end timestamp/history, or approve a documented deletion-and-audit model. |

GRP-D10 and GRP-D11 should be treated as **cross-module behavior already specified by Modules 4 and 9**, not as opportunities to invent a different Group-specific enrollment or Assessment scoring rule. GRP-D14 and GRP-D15 are adopted with delivery and audit mechanics delegated to Modules 13 and 15, respectively.

### 16.4 Readiness boundary

The source-supported cross-module behavior is reconciled and GRP-D01–D17 are adopted (Baseline 2026-11-11; OWN-10.13/10.14/11.6). Problem → Group targeting is not in v1 (OWN-12.6). Module 10 remains **not implementation-ready** until the physical schema is approved and QA is executed.
