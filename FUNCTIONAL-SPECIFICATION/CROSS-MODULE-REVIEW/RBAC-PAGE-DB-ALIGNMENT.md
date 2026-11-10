# RBAC, Page and Data-Scope Alignment Review

**Review ID:** DEZ-CMR-001 / Authorization workstream  
**Sources:** RBAC, Page–DB Mapping v2, conceptual schema and Modules 1, 2, 4–6, 8–15.

## 1. Governing principle

The supplied RBAC defines two authorization layers: page/API action permissions and database data scope. It requires backend enforcement, scope filtering and ownership validation. Modules 1 and 2 adopt a global User plus scoped organizational memberships; role and scope should therefore be resolved from the active membership, not trusted from client-supplied fields or legacy direct User organization fields.

Page–DB Mapping is evidence of page/entity association. It does not grant access and does not override RBAC or the owning module's adopted decision.

## 2. Cross-source permission and scope findings

| Priority | Resource / role | Source difference or gap | Adopted owner-module position | Required alignment |
|---|---|---|---|---|
| P0 | All roles / identity model | FINANCE_TEAM is in RBAC but absent from schema Role; UserMembership absent | M1 makes Finance first-class and adopts global User + multiple memberships; ORG-D32 makes membership the authority | Add membership-based identity/scope contract and align API authorization |
| P0 | HOD / College Management | RBAC platform matrix shows HOD College View; API matrix shows no HOD College API | ORG-D12 adopts limited parent College identity context only, no College admin/API access | Normalize matrices and define exact safe parent fields |
| P0 | Section Management | No clear Section Management action row in canonical RBAC | ORG-D24–D28/D42 allow SUPER_ADMIN and assigned HOD to manage; Finance aggregate counts only; Manager reads assigned context | Add explicit Section page/API permission and scope row |
| P1 | User Management / MANAGER | Platform/page/API matrices differ in Manager create/update scope | M1 approves scoped Student create/bulk-import/edit/suspend/deactivate, but denies role/College transfer, permanent delete and restricted security actions | Rewrite User Management matrix around AUTH field/action policy; distinguish Student administration from other User records |
| P1 | Department / FINANCE_TEAM and HOD | General RBAC View/Update lacks field-level boundary | ORG-D13/D20/D29 restrict Finance to basic Department information and HOD to name/code; Finance may provision/assign HOD in its College | Define narrow action-specific API permission; separate HOD assignment from generic Department update |
| P1 | Department/Section visibility / FINANCE_TEAM | College scope could be misread as full academic hierarchy access | ORG-D13/D26 limits Finance to basic Department details and aggregate Section counts, not academic detail or Section administration | Enforce field projections and aggregate counts, not unrestricted College-scoped listing |
| P1 | Courses / FINANCE_TEAM | RBAC grants Course View; Page–DB Mapping has no Finance Courses & Labs page | COURSE-D04 approves metadata-only College-scoped view, no academic detail or mapped page requirement | Decide API-only projection; ensure detail route cannot expand fields |
| P1 | Courses / STUDENT | RBAC has View/Enroll in some matrices | COURSE-D35 resolves to View-only; self-enrollment disabled; enrollment is assignment-driven | Remove self-enroll wording from canonical Student matrix and UI/API rules |
| P1 | Groups / MANAGER | Platform matrix gives Manager Full CRUD; page/API matrices V/C/U; Group has no manager-scope relation | GRP-D01/D03/D16 remain open; safe Manager Group create/update/delete is not approved | Do not enable Manager Group writes until scope relation and permission decisions are adopted |
| P1 | Contests / HOD and MANAGER | RBAC grants scoped Contest administration; Contest schema lacks Department/Section scope | CON-D01/D02 remain open | Resolve Contest scope model and actions before enabling scoped staff access |
| P1 | Support Tickets / staff and Student | Generic staff V/C/U* and Student C/V own do not define ticket actions or internal-comment visibility | TICKET-D03–D07/D20–D23 remain open | Translate CRUD into create, own queue, reply, internal note, assign, transition, resolve and reopen actions |
| P1 | Notifications / staff and Student | Staff CRUD and Student own view, but Notification has no sender/audience model | NOTIF-D04–D07/D19/D24–D28 remain open | Do not treat Staff Create/Update as broadcast until audience/sender workflow is modeled |
| P1 | Audit Logs / staff and Student | RBAC grants scoped staff View and no Student Audit Logs permission; Page–DB Mapping lists AuditLog in Profile & Settings for Finance/HOD/Manager/Student, which is not itself a permission grant | AUD-D05 adopts target-resource scope bounded by active viewer membership; AUD-D12/D16 still govern exact page availability, personal activity vs audit administration and field/detail projection | Preserve Student denial; apply the adopted target-resource predicate to any permitted staff surface; do not infer Student audit permission from Page–DB Mapping |
| P1 | Certificates / HOD and MANAGER | Page map shows staff template/certificate surfaces, but not the exact distinction | CERT-D03–D06/D23–D25 remain open | Separate template administration, issuance and Student certificate view permissions |
| P1 | Code Submission / staff | Generic staff View could imply full details | SUB-D17 restricts HOD/Manager to summaries, SUPER_ADMIN raw audited, Finance denied | Enforce response projections; generic View must not return source, raw JudgeRun or hidden tests |
| P1 | Labs / FINANCE_TEAM | RBAC grants Finance Lab View | LAB-D36 approves metadata-only view; excludes submissions, Student identity/performance, scores, feedback, source and Group member details | Align API fields and prevent detail endpoint bypass |
| P1 | Assessments / MANAGER | Generic V/C/U* can imply lifecycle transitions | ASMT-D01/D10/D26 limit Manager to draft authoring/update; no publish/archive/delete | Separate draft CRUD from lifecycle operation permissions |
| P1 | Problems / MANAGER | Generic V/C/U* does not encode Section-only scope | PROB-D01/D02/D19 limit Manager to Section-only authoring; no publish/archive/restore/delete | Enforce scope and transition permissions explicitly |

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

The RBAC source is not yet fully canonicalized. Update the central platform/page/API matrices to match the adopted owner rules, add missing Section actions, and explicitly resolve the still-open Group, Contest, Ticket, Notification, Certificate and Audit decisions before deriving implementation policies.
