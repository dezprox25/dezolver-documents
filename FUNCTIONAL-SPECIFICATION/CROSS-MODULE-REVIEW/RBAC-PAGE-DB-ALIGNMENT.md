# RBAC, Page and Data-Scope Alignment Review

**Review ID:** DEZ-CMR-001 / Authorization workstream  
**Sources:** RBAC, Page–DB Mapping v2, conceptual schema, Modules 1, 2, 4–6, 8–15 and the Product Decision Baselines ([2026-11-11](./PRODUCT-DECISION-BASELINE-2026-11-11.md), [2026-11-16](./PRODUCT-DECISION-BASELINE-2026-11-16.md)).  
**Updated:** 16 November 2026 — Module 10–15 decisions adopted; OWN-3.3, OWN-7.10, OWN-7.11, OWN-10.1, OWN-12.5 applied; SUBMIT-D17 reference corrected (R-C03). 23 November 2026 — addendum Section 12 applied: OWN-13.4, OWN-13.5, OWN-13.17, OWN-13.20, OWN-14.1; addendum Section 13 applied: OWN-15.1, OWN-15.4, OWN-15.6, OWN-15.8, OWN-15.10.

## 1. Governing principle

The supplied RBAC defines two authorization layers: page/API action permissions and database data scope. It requires backend enforcement, scope filtering and ownership validation. Modules 1 and 2 adopt a global User plus scoped organizational memberships; role and scope should therefore be resolved from the active membership, not trusted from client-supplied fields or legacy direct User organization fields.

Page–DB Mapping is evidence of page/entity association. It does not grant access and does not override RBAC or the owning module's adopted decision.

## 2. Cross-source permission and scope findings

| Priority | Resource / role | Source difference or gap | Adopted owner-module position | Required alignment |
|---|---|---|---|---|
| P0 | All roles / identity model | FINANCE_TEAM is in RBAC but absent from schema Role; UserMembership absent | M1 makes Finance first-class and adopts global User + multiple memberships; ORG-D32 makes membership the authority | Add membership-based identity/scope contract and align API authorization |
| P0 | HOD / College Management | RBAC platform matrix shows HOD College View; API matrix shows no HOD College API | ORG-D12 adopts limited parent College identity context only, no College admin/API access | Normalize matrices and define exact safe parent fields |
| P0 | Section Management | No clear Section Management action row in canonical RBAC | ORG-D24–D28/D42 allow SUPER_ADMIN and assigned HOD to manage; Finance aggregate counts only; Manager reads assigned context | Add explicit Section page/API permission and scope row |
| P1 | User Management / MANAGER | Platform/page/API matrices differ in Manager create/update scope | M1 approves scoped Student create/edit/suspend/deactivate, but denies role/College transfer, permanent delete and restricted security actions. **No bulk Student import in v1** (OWN-2.1); the earlier statement that Managers can bulk-import Students is removed (OWN-15.10) | Rewrite User Management matrix around AUTH field/action policy; distinguish Student administration from other User records; no bulk Student import action for any role (amended by OWN-15.10, 2026-11-23) |
| P1 | Department / FINANCE_TEAM and HOD | General RBAC View/Update lacks field-level boundary | ORG-D13/D20/D29 restrict Finance to basic Department information and HOD to name/code; Finance may provision/assign HOD in its College | Define narrow action-specific API permission; separate HOD assignment from generic Department update |
| P0 | Manager Section assignment / FINANCE_TEAM vs HOD | Source RBAC does not say who assigns a Manager's Sections | **OWN-7.11:** FINANCE_TEAM (or SUPER_ADMIN) creates the Manager at College + Department level; **the HOD assigns Sections**. **OWN-12.5:** FINANCE_TEAM has no Section-level permission and no Student-level membership management or unrestricted Student detail | Encode Manager creation (Finance) separately from Section assignment (HOD); deny Finance all Section and Student actions |
| P1 | Department/Section visibility / FINANCE_TEAM | College scope could be misread as full academic hierarchy access | ORG-D13/D26 limits Finance to basic Department details and aggregate Section counts, not academic detail or Section administration | Enforce field projections and aggregate counts, not unrestricted College-scoped listing |
| P1 | Courses / FINANCE_TEAM | RBAC grants Course View; Page–DB Mapping has no Finance Courses & Labs page | COURSE-D04 approves metadata-only College-scoped view, no academic detail or mapped page requirement | Decide API-only projection; ensure detail route cannot expand fields |
| P0 | Problems, Labs, Assessments, Contests / MANAGER | Earlier rows say Managers draft only and never publish | **OWN-16.40 (28 Nov 2026, replaces OWN-16.29):** Managers create, edit, publish, close, archive and restore these for audiences made of their own assigned Sections only | Give Manager the HOD's lifecycle actions, restricted to SECTION_ONLY audiences of assigned Sections; last details OWN-16.41: Manager may create Groups in own Sections and release finalised Contest Problems of own Sections; Certificates stay with the HOD |
| P1 | Labs / all staff | Page–DB Mapping (source, read-only) shows one "Courses & Labs" page and `LabAssignment.courseId` | **OWN-16.25:** Labs are never part of a Course. The source page is split: a **Labs** page (Module 8) and, after the demo, a **Courses** page (Module 4) | Build a separate Labs page; ignore the source Course link for Labs |
| P1 | Public certificate verification `/verify/{code}` | Not in RBAC or Page–DB Mapping (no login) | **OWN-10.7, CERT-D17, CERT-D25:** narrow public page, no login; shows only validity status, title/achievement, partly masked name, issuing institution, source title and issue date (CERT-D17, OWN-10.7); never email, phone, IDs, register number or storage paths; rate limit 20 per minute per IP; no directory or search | Public route outside role RBAC; reads Certificate and its source/College names only |
| P1 | Courses / STUDENT | RBAC has View/Enroll in some matrices | COURSE-D35 resolves to View-only; self-enrollment disabled; enrollment is assignment-driven | Remove self-enroll wording from canonical Student matrix and UI/API rules |
| P1 | Groups / MANAGER | Platform matrix gives Manager Full CRUD; page/API matrices V/C/U; Group has no manager-scope relation | GRP-D01/D03/D16 adopted: Manager acts only in explicitly assigned Section/Group; Manager Group creation requires an active GroupManager/Section assignment and is limited to that Section; HOD assigns Group Managers within the Department (OWN-10.13); deletion is archive (GRP-D02) | Encode the GroupManager/Section relation and these actions in the central matrix |
| P1 | Contests / HOD and MANAGER | RBAC grants scoped Contest administration; Contest schema lacks Department/Section scope | CON-D01/D02/D03 adopted: Contest targets College, Department or explicit Sections; Manager manages Contests of own Sections like the HOD (OWN-16.40, replaces the CON-D02 draft-only rule); HOD manages within Department; Finance has no Contest access. HOD (and the Manager for own-Section Contests) "Manage ranking" means only finalising results 24 hours after close when runs are unresolved, never editing scores; SUPER_ADMIN keeps authorised corrections (OWN-10.1) | Encode audience relations and named actions |
| P1 | Support Tickets / staff and Student | Generic staff V/C/U* and Student C/V own do not define ticket actions or internal-comment visibility | TICKET-D03–D07/D20–D23 adopted: requester own tickets; SUPER_ADMIN global; Finance billing tickets in College; HOD Department; Manager Section and cannot assign; PUBLIC/INTERNAL comments; escalation flag (OWN-10.12) | Translate into create, own queue, reply, internal note, assign, transition, resolve, escalate and reopen actions |
| P1 | Notifications / staff and Student | Staff CRUD and Student own view, but Notification has no sender/audience model | NOTIF-D04–D07/D19/D24–D28 adopted; OWN-10.10 scoped in-app announcements: HOD to individuals, Groups, Sections or the Department; Manager to individuals, assigned Sections and permitted Groups; sender/audience stored; no unrestricted broadcast (NOTIF-D20). **FINANCE_TEAM cannot send announcements** (OWN-13.17) despite its source Notification C/U | Model Announcement sender/audience and enforce scope; deny FINANCE_TEAM every announcement create/send action (amended by OWN-13.17, 2026-11-23) |
| P1 | Audit Logs / staff and Student | RBAC grants scoped staff View and no Student Audit Logs permission; Page–DB Mapping lists AuditLog in Profile & Settings for Finance/HOD/Manager/Student, which is not itself a permission grant | AUD-D05 adopts target-resource scope bounded by active viewer membership; AUD-D12/D14/D16 (adopted) govern filters, dashboard activity and field/detail projection | Preserve Student denial; apply the adopted target-resource predicate to any permitted staff surface; do not infer Student audit permission from Page–DB Mapping |
| P1 | Certificates / HOD and MANAGER | Page map shows staff template/certificate surfaces, but not the exact distinction | CERT-D03–D06/D24/D25 adopted; **OWN-3.3 supersedes CERT-D23's creator wording**: templates are Department-scoped, an HOD manages all templates of the assigned Department and a new HOD inherits them (resolves R-C06) | Separate template administration, issuance and Student certificate view permissions; no creator-based authority |
| P1 | Code Submission / staff | Generic staff View could imply full details | SUBMIT-D17 (Module 6) restricts HOD/Manager to summaries, SUPER_ADMIN raw audited, Finance denied | Enforce response projections; generic View must not return source, raw JudgeRun or hidden tests |
| P1 | Labs / FINANCE_TEAM | RBAC grants Finance Lab View | LAB-D36 approves metadata-only view; excludes submissions, Student identity/performance, scores, feedback, source and Group member details | Align API fields and prevent detail endpoint bypass |
| P1 | Assessments / MANAGER | Generic V/C/U* can imply lifecycle transitions | ~~ASMT-D01/D10/D26 limit Manager to draft authoring/update~~ OWN-16.40: Manager has the HOD's Assessment actions for own Sections; no hard delete | Scope every lifecycle action to the Manager's assigned Sections |
| P1 | Problems / MANAGER | Generic V/C/U* does not encode Section-only scope | PROB-D01/D02/D19 limit Manager to Section-only Problems; since OWN-16.40 the Manager also publishes, archives and restores them; no hard delete. **OWN-15.8:** Manager manual Problem authoring is in the demo, exactly per PROB-D01 — create and update only `SECTION_ONLY` Problems and TestCases within the assigned Section(s); no broader-scope Problems. Its former "no publish, archive, restore" is replaced by OWN-16.40: the Manager publishes, archives and restores its own Section-only Problems | Enforce scope and transition permissions explicitly; the same Section-only rule governs manual and bulk authoring (amended by OWN-15.8, 2026-11-23) (amended by OWN-16.40, 2026-11-28) |
| P1 | Bulk Problem import / all roles | Source RBAC has no import action | **OWN-14.1:** SUPER_ADMIN across Colleges and Departments (platform authorisation); HOD within the assigned College and Department; MANAGER only `SECTION_ONLY` Problems for their explicitly assigned Section(s), with no Department-wide or College-wide Problems; the import never publishes, and the Manager may publish, archive and restore its own Section-only Problems afterwards (amended by OWN-16.40, 2026-11-28); FINANCE_TEAM and STUDENT have no access. The backend derives identity, College, Department and Section scope from the authenticated membership and never trusts scope or creator values in the ZIP or spreadsheet. Imported Problems are DRAFT only; the import never publishes, archives or restores. Consistent with PROB-D01; no new privilege. **OWN-15.6:** one College + Department target per job; the job and its error report are visible only to the uploader, the HOD of that College and Department, and SUPER_ADMIN | Add an explicit bulk Problem import action per role with these scopes; scope resolved from the membership only; add view-job and download-error-report actions limited to uploader, that HOD and SUPER_ADMIN (added by OWN-14.1, 2026-11-23) (amended by OWN-15.6, 2026-11-23) |
| P0 | Impersonation / SUPER_ADMIN | AUTH-D14 approves the impersonation concept; RefreshSession carries impersonation context | **No login-as-another-user (impersonation) in v1** (OWN-13.20, narrowing AUTH-D14); the concept stays approved for a later version | No impersonation action, page or API in the v1 matrix (added by OWN-13.20, 2026-11-23) |
| P0 | MFA reset / SUPER_ADMIN | Source RBAC has no MFA recovery action | **OWN-15.4:** another active SUPER_ADMIN may reset an administrator's authenticator access through an audited recovery process; the user re-enrols; no one resets their own MFA this way; a reset never changes role or privilege | Add an MFA-reset action for SUPER_ADMIN only, excluding self-targets; audited (added by OWN-15.4, 2026-11-23) |
| P1 | Subscription end-date extension / SUPER_ADMIN | Source RBAC does not name a DEMO/TRIAL extension action | **OWN-15.1:** extending a DEMO/TRIAL means moving the Subscription end date; SUPER_ADMIN only, audited, with reason; College status is unchanged | Add a SUPER_ADMIN-only extend-Subscription-end-date action; no FINANCE_TEAM or College-status action implied (added by OWN-15.1, 2026-11-23) |
| P0 | Self-administration and User reactivation / all staff | Generic Update/Delete on User Management can reach the actor's own account | **OWN-13.5:** nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated. **OWN-13.4:** only SUPER_ADMIN reactivates a DEACTIVATED User; restoring an ARCHIVED User returns it to DEACTIVATED | Add self-target and last-SUPER_ADMIN guards to every status/role action; restrict User reactivation to SUPER_ADMIN (added by OWN-13.4/13.5, 2026-11-23) |

## 3. Page mapping is not a permission grant

The following page/entity associations need owner-defined authorization behavior before implementation: Finance Dashboard/HOD Accounts/Support Tickets/Notifications; HOD Ticket Verification/Certificate Templates/Help & Support/Notifications; Manager Student Performance/Help & Support/My Tickets; Student Roadmaps/My Certificates/Help & Support/My Tickets/Notifications; and Profile & Settings mappings that list AuditLog.

The Roadmap/Progress pages also lack matching target entity definitions in the supplied schema; see Entity Schema Alignment.

## 4. Required authorization evaluation

For every protected operation, the implementation needs to resolve:

1. Authenticated global User and valid session.
2. Active organizational membership/workspace context.
3. Role and action permission for this resource and operation.
4. College, Department, Section and Group scope from trusted relationships. For Module 15 audit-event visibility, AUD-D05 requires resolving scope from the affected target resource, then bounding it by the viewer's active membership; actor/subject scope is not a visibility shortcut.
5. Resource-specific relationship and ownership checks.
6. Field-level projection for protected records such as code, hidden tests, billing, internal ticket comments and audit metadata.

Authority must not be inferred from creator identity, a client-supplied organizational ID, invite code, legacy Cohort claim, page mapping or generic CRUD flag.

## 5. Module 15 audit-scope adoption

AUD-D05 resolves audit-event visibility as target-resource scope: a scoped staff viewer may see an event only when the affected target resource belongs to the viewer's active organizational scope and the viewer has Audit Logs View permission. Actor/subject membership does not independently grant or restrict visibility. Events without an authoritative target scope or with unsafe multi-scope representation are hidden from scoped roles by default; SUPER_ADMIN retains global view. This is an owner-module policy decision; the original RBAC source remains unchanged and no AuditLog scope columns are implied. Exact page availability and field projections remain AUD-D12/D16; temporal/multi-target scope persistence remains AUD-D17/technical design.

## 6. Canonicalization gate

The RBAC source is not yet fully canonicalized. The Group, Contest, Ticket, Notification, Certificate and Audit decisions are now adopted (Baseline 2026-11-11 and addendum 2026-11-16); update the central platform/page/API matrices to match them and add missing Section actions before deriving implementation policies.


## 7. Canonical authorization contract

**Status:** The common identity and data-scope direction is adopted by Modules 1 and 2. The complete resource/action/page/API matrix is not yet canonicalized across all modules. This section establishes the shared resolution rules and reconciles only decisions already adopted by their owners.

### 7.1 Authority and precedence

Apply authorization in this order:

1. The source RBAC document provides the original role, page/API, action, and data-scope baseline.
2. Approved owner-module decisions refine or supersede that baseline for their owned resources. Generic CRUD labels never override an explicit owner decision.
3. Page–DB Mapping documents page/entity association only; it is not a permission grant.
4. Where the owner decision is open, conflicting, or lacks a safe scope/field projection, do not infer permission from a page listing, creator identity, a client-supplied organization ID, invite code, legacy Cohort claim, or broad CRUD flag. Keep the operation blocked until the owner decision is adopted.

### 7.2 Identity and request-resolution sequence

For every protected request, the application must resolve:

1. **Global identity:** authenticate the global User; require `User.status = ACTIVE`.
2. **Session:** validate expiry, revocation, and security state, including completed authenticator-app (TOTP) MFA for SUPER_ADMIN and FINANCE_TEAM, which is mandatory and backend-enforced before go-live (OWN-13.20, 2026-11-23). A stale session must not continue using a changed or revoked membership.
3. **Active workspace:** for tenant-scoped access, resolve a membership belonging to that User. Role and organizational scope come from this membership, not from direct `User.role`, `User.collegeId`, `User.departmentId`, or `User.sectionId` values.
4. **Membership and organization lifecycle:** require the membership to be eligible and all relevant College/Department/Section ancestors to be ACTIVE. College availability and Subscription entitlements are separate checks; billing status does not silently rewrite College status.
5. **Action permission:** evaluate the exact resource operation against the owner's adopted role/action rule. Separate ordinary CRUD from privileged lifecycle, assignment, financial, impersonation, publication, and destructive actions.
6. **Data scope:** constrain the query to trusted relationships for the active membership and the resource's owner module. Never accept a client-supplied tenant/scope identifier as authority.
7. **Relationship and field projection:** check ownership, assignment, audience, and permitted field projection before returning or mutating data. Apply field-level restrictions to source code, hidden tests, financial details, internal ticket comments, audit metadata, and other protected content.
8. **Non-enumerating response:** follow ORG-D36: return 404 for a resource outside the actor's data scope; return 403 when the resource is in scope but the action is not permitted. Use generic error payloads.

### 7.3 Adopted role and scope baseline

| Role | Scope authority | Adopted guardrails that must be reflected in the canonical matrix |
|---|---|---|
| `SUPER_ADMIN` | Platform-wide | Global platform administration. Organization status changes and controlled parent migrations remain subject to the owning module's lifecycle and audit rules. |
| `FINANCE_TEAM` | Assigned College membership | Finance/subscription relationship; creates HOD and Manager accounts and assigns HODs to Departments (OWN-2.4); creates Managers at College + Department level but gets no Section-level permission (OWN-7.11). **No Student-level membership management and no unrestricted Student detail**; may see permitted College-level seat allocation and utilisation (OWN-12.5). Does not directly create Students under AUTH-D21/AUTH-D25. In Module 2, sees basic Department details and aggregate Section counts only; no Section academic detail or Section administration. May assign HOD within its College, but cannot change Department parent or seat fields. |
| `HOD` | Assigned College + Department membership | Sees limited parent-College identity context only; no College administration, College API access, or financial fields. May update the assigned Department name/code only. May administer Sections under the assigned Department as permitted by ORG-D24–D28/D42. Assigns Manager Sections (OWN-7.11); reactivates SUSPENDED Student memberships and moves Students between Sections within the Department (OWN-7.10); manages all Department certificate templates (OWN-3.3); may finalise Contest results 24 hours after close when runs are unresolved, never editing scores (OWN-10.1). |
| `MANAGER` | Explicitly assigned Section membership(s), plus only permitted Group context | Student administration is scoped and limited by AUTH-D12 (no bulk Student import, OWN-2.1/OWN-15.10); cannot reactivate memberships (OWN-7.10). Problem authoring, manual and bulk, only for `SECTION_ONLY` Problems in the assigned Section(s); since OWN-16.40 the Manager also publishes, archives and restores them, and manages Labs, Assessments and Contests of its Sections like the HOD (PROB-D01; OWN-14.1/15.8/16.40). Manager cannot change Student email, password/reset, role, College transfer, or restricted reassignment actions. Module 2 organization-structure visibility is read-only and limited to assigned Section(s) and permitted Group context; no Section administration. |
| `STUDENT` | Self + explicitly permitted academic data | No authority is implied by staff page mappings or by generic View/Create labels. Access depends on the academic owner module's audience, enrollment, assignment, and ownership rules. No Student Audit Logs permission is granted by the Page–DB Mapping. |

**Section 12 additions (23 November 2026):** bulk Problem import per OWN-14.1 — SUPER_ADMIN across Colleges and Departments; HOD within the assigned College and Department; MANAGER only `SECTION_ONLY` Problems for explicitly assigned Sections (no Department-/College-wide Problems; the import never publishes, the Manager publishes afterwards, OWN-16.40); FINANCE_TEAM and STUDENT no access. FINANCE_TEAM cannot send announcements (OWN-13.17). No impersonation in v1 (OWN-13.20). Self-action and last-SUPER_ADMIN safeguards apply to every role (OWN-13.5).

**Section 13 additions (23 November 2026):** no bulk Student import for any role; the stale Manager bulk-import statement is removed (OWN-15.10, OWN-2.1). Manager manual and bulk Problem authoring: `SECTION_ONLY` in the assigned Section(s) only (OWN-14.1, OWN-15.8); publish/archive/restore allowed since OWN-16.40. Import job and error report visible to the uploader, the HOD of that College and Department, and SUPER_ADMIN (OWN-15.6). MFA reset only by another active SUPER_ADMIN (OWN-15.4). DEMO/TRIAL Subscription end-date extension by SUPER_ADMIN only (OWN-15.1).

**Important:** This is the adopted scope baseline, not a complete list of every resource action. Module-specific decisions remain authoritative for the detailed permission rows.

### 7.4 Cross-source corrections required

| Existing mismatch | Canonical interpretation | Required central-matrix change |
|---|---|---|
| `FINANCE_TEAM` exists in source RBAC but not in schema Role enum | It is a first-class tenant role on a College-scoped membership | Add it to the target role model; resolve all tenant roles from membership |
| HOD College View appears in one source matrix | ORG-D12 permits limited parent College identity context only | Remove College administration/API permission; define the safe parent-context projection |
| Section Management has no sufficiently explicit canonical action row | ORG-D24–D28/D42 give SUPER_ADMIN and assigned HOD controlled Section administration; Finance aggregate-only and Manager read-only assigned context | Add explicit page/API/action/scope rows; distinguish archive/restore and migration from ordinary update |
| Manager User Management uses broad CRUD wording | AUTH-D12 allows only scoped Student-management actions with explicit restrictions | Replace generic Update/Delete wording with named actions and field restrictions |
| Finance College scope could imply full hierarchy visibility | ORG-D13/ORG-D26 limit Finance to basic Department details and aggregate Section counts | Use aggregate projections; do not expose Section academic detail through list/detail endpoints |
| Page–DB Mapping lists AuditLog for Student | Page mapping is not authorization and RBAC gives Student no Audit Logs permission | Preserve Student denial pending any future owner decision |
| Generic resource View/Create/Update/Delete may imply lifecycle actions | Owner decisions separate draft edits, publish/archive, assignment, payment/refund, impersonation, and other privileged transitions | Add distinct action permissions; do not infer a transition from CRUD |

### 7.5 Authorization dependencies — status

The owner decisions for Modules 10–18 are adopted (GRP, CON, CERT, NOTIF, TICKET, AUD, ANA, FSM, ERR in the Baseline 2026-11-11; OWN-3.3, 7.10, 7.11, 10.1, 10.10, 10.12, 12.5 in the addendum; OWN-13.4, 13.5, 13.17, 13.20 and 14.1 in its Section 12; OWN-15.1, 15.4, 15.6, 15.8 and 15.10 in its Section 13). What remains is engineering work, not product decisions:

- Encode the adopted Module 10–18 actions in the central matrix (Group/GroupManager, Contest audience and finalisation, Certificate templates/issuance, Announcements, Ticket actions, audit projections, analytics scopes).
- Per-transition permissions from the central state-transition catalogue (OWN-11.4, drafted 28 Nov 2026, not yet approved); transitions it cannot source stay OPEN.
- Complete route-by-route API permission coverage in the OpenAPI contract (OWN-5.2), shared policy naming, and automated authorization test mapping.

### 7.6 Authorization exit checklist

- [ ] Produce one central matrix with a unique row per role + resource + action + scope + field projection.
- [ ] Reconcile every central page/API entry against owner-module decisions; identify the owner decision for each allowed action.
- [ ] Add explicit Section actions and the limited HOD parent-College context.
- [ ] Normalize Manager Student administration and Finance aggregate-only visibility.
- [ ] Encode the adopted Group, Contest, Certificate, Notification, Ticket, Analytics, Audit, State Machine and Edge actions; keep only transitions marked OPEN in the central catalogue (OWN-11.4) blocked.
- [ ] Define and test the server-side membership resolver, parent-status checks, ownership/audience checks, and 404/403 behavior.
- [ ] Prove membership changes revoke only affected sessions and do not broaden or silently transfer scope.
- [ ] Run negative tests for cross-College, cross-Department, cross-Section, cross-Group, hidden-field, and direct-object-reference access.

**Readiness:** Shared identity/scope and request-resolution rules are consolidated and all owner decisions are adopted. The canonical resource/action/page/API matrix remains an open P0 engineering deliverable until it is written from those decisions and the authorization tests pass.
