# 1. Authentication & User Lifecycle

**Document ID:** DEZ-AUTH-FS-001  
**Document type:** Functional Specification  
**Version:** 0.9 — Addendum Section 13 applied (OWN-15.3, OWN-15.4; 2026-11-23); earlier: Section 12 (OWN-13.1, OWN-13.4, OWN-13.5, OWN-13.20; 2026-11-23); addendum 2026-11-16 (OWN-2.1, OWN-7.3/7.4/7.6/7.8–7.13, OWN-11.1/11.2)  
**Status:** Product decisions AUTH-D01–AUTH-D35 approved (AUTH-D05/D08/D11/D12/D16/D18/D21/D22/D24 amended 2026-11-16; AUTH-D26/D28/D32 refined by Session 12 resolutions OWN-12.3/12.4/12.5; AUTH-D07/D14/D22/D31 amended and AUTH-D34/D35 added 2026-11-23 by OWN-13.4/13.5/13.20; AUTH-D08 confirmed by OWN-13.1; AUTH-D07/D34 amended by OWN-15.4/15.3, 2026-11-23); implementation details and cross-module integration remain subject to technical review  
**Repository target:** `FUNCTIONAL-SPECIFICATION/1. Authentication & User Lifecycle/README.md`  
**Review basis:** Functional Specification Standard v1.0; Business Flow (original and v2); Page-to-DB Mapping (original and v2); RBAC; schema

> **Important:** This document distinguishes source evidence from target requirements. A source page mapping or schema field does not prove a workflow is implemented. Product Owner decisions AUTH-D01–AUTH-D33 are approved target direction; technical details delegated to Modules 2, 3, 13, 15, 17, and 18 remain cross-module work. Approved decisions in Section 16 — and, above them, the [Product Decision Baseline addendum of 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (precedence per OWN-1.12) — supersede conflicting “TBD/decision required” statements retained in older function-level narrative until those sections are normalized. The former follow-ups are decided (addendum Section 11): email transport Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a); accepting the invitation sent to the exact normalised address counts as email verification; no second verification (OWN-12.4); FINANCE_TEAM has no Student membership management and no Student detail, only College-level seat allocation/utilisation information (OWN-12.5).


## Approved target decisions — Product Owner review (2026-11-05)

The decisions in Section 16 are approved target requirements. This section is the concise implementation reference; cross-module ownership and detailed technical design remain applicable.

### Identity, role, login, and onboarding
- One global user identity per person, with globally unique normalized email and one email/password credential for the demo.
- One shared login experience. After authentication, resolve the active role/membership and display role-specific workspace identity/dashboard.
- FINANCE_TEAM is a first-class role and must be added to the role model/schema enum.
- Use a global User identity plus organizational membership records (conceptually UserMembership): membership holds college, role, department/section/group scope, and membership status. A user may hold multiple memberships across colleges and switch active membership after login. SUPER_ADMIN has platform-wide scope; tenant roles are scoped to their memberships.
- Account creation authority is role-specific. All account creation must validate the creator’s role and scope.

| Created by | SUPER_ADMIN | FINANCE_TEAM | HOD | MANAGER | STUDENT |
|---|---:|---:|---:|---:|---:|
| SUPER_ADMIN | — | Yes | Yes | Yes | Yes |
| FINANCE_TEAM | No | No | Yes | Yes | No |
| HOD | No | No | No | Yes | Yes |
| MANAGER | No | No | No | No | Yes |
| STUDENT | No | No | No | No | No |

- Finance Team operates at college scope: manage subscription/plan and finance relationship between the college and Super Admin; create HODs and Managers for departments. Super Admin may create HODs/Managers for a college upon request. Finance Team does not directly create students under the approved creation matrix. Managers are created at College + Department level; the HOD assigns their Sections (AUTH-D21, amended by OWN-7.11).
- **Onboarding is invitation-based (AUTH-D26, OWN-2.1):** an authorised creator provisions the account as INVITED; the system emails a single-use activation link valid 7 days; the user sets a password and the account becomes ACTIVE. Bulk CSV Student import is not in v1. Email transport: Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a). Accepting the invitation sent to the exact normalised address counts as email verification (OWN-12.4).
- **Email is mandatory for every user (AUTH-D27, OWN-7.3):** globally unique, verified before activation; personal or institutional email accepted. Email verification is required for SUPER_ADMIN, FINANCE_TEAM, HOD and MANAGER, and email address and verification are required for every Student account (AUTH-D05, amended by OWN-7.3). Email + password login only; recovery via verified email; no register-number login and no staff-managed password resets in v1. SUPER_ADMIN recovery is only through another active SUPER_ADMIN, audited (AUTH-D32, OWN-7.13).
- Role-specific default destinations: SUPER_ADMIN dashboard, Finance dashboard, HOD dashboard, Manager dashboard, Student dashboard. If a user was redirected to login from an authorized protected route, return them to that route after authentication.

### Credential security and authentication protection
- Demo authentication: email/password. SSO/passwordless/other methods are future extensions, not demo scope.
- Password policy: minimum 12 characters; maximum at least 64; no mandatory character-class combinations; allow spaces and password managers/paste; block commonly used/compromised passwords; password history blocks last 5; use Argon2id (preferred) or appropriately configured bcrypt.
- Login protection: 5 consecutive failed attempts triggers 15-minute account lockout; 10 attempts per IP per 15 minutes; reset consecutive failure count on successful authentication while continuing to monitor repeated abuse.
- Password-reset token: single-use, expires after 15 minutes. Password reset/change revokes all sessions.
- MFA policy is role-based (AUTH-D07, amended by OWN-13.20): **authenticator-app (TOTP) MFA is mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live** (before any real College or real Student data), with secure recovery codes and backend enforcement; recommended for HOD/MANAGER; standard password protection for STUDENT. Recovery (OWN-15.4): 10 single-use recovery codes per user, shown once and stored hashed; a lost authenticator is reset by another active SUPER_ADMIN through an audited recovery process, after which the user re-enrols. See AUTH-F012.
- Shared login, backend authorization, account status, membership scope, and ownership checks must be enforced server-side.

### Status, sessions, and membership lifecycle
- User status enum: INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED. Only ACTIVE global users may authenticate. INVITED, SUSPENDED, DEACTIVATED, and ARCHIVED cannot log in.
- status is authoritative; remove redundant isActive. Email verification, MFA state, and mustChangePassword (if introduced) are independent properties, not account lifecycle status.
- Sessions: 15-minute access token; 7-day refresh session; automatic refresh before access token expiry; multiple concurrent devices allowed; users can log out all devices; logout invalidates immediately. Idle timeout: 30 minutes for admin-class users — SUPER_ADMIN, FINANCE_TEAM, HOD and MANAGER; 7 days for STUDENT. Remember-me (7 days) is available to STUDENT only (AUTH-D08, amended by OWN-7.8; confirmed by OWN-13.1).
- **UserMembership status (AUTH-D28, OWN-7.4):** PENDING / ACTIVE / SUSPENDED / ENDED, independent of User.status. PENDING consumes no seat; an ACTIVE Student membership consumes one seat; SUSPENDED keeps the seat and blocks only that membership; ENDED is terminal and releases the seat once. FINANCE_TEAM has no Student membership management and no Student detail, only College-level seat allocation/utilisation information (OWN-12.5).
- **Reactivation, restore and transfer (AUTH-D31, OWN-7.10):** see Section 12.1. Only SUPER_ADMIN reactivates a DEACTIVATED User (→ ACTIVE); restoring an ARCHIVED User returns it to DEACTIVATED, and reactivation is a separate, explicit step (AUTH-D34, OWN-13.4). Reactivating a Student is rejected with HTTP 409 `SEAT_CAPACITY_EXCEEDED` while no seat is available, and succeeds once one is (AUTH-D34, amended by OWN-15.3).
- **Self-action and last-SUPER_ADMIN safeguards (AUTH-D35, OWN-13.5):** nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated.
- User can view active sessions and revoke individual sessions.
- Invalidation: password change/reset, email change, and account suspension/deactivation/archive/invitation revoke all sessions. Email change requires verification. Role/department/section change revokes sessions for the affected membership; membership suspension/removal revokes that membership’s sessions. Name/profile-photo changes do not revoke sessions.
- **No impersonation (login-as-another-user) functionality in v1** (AUTH-D14, narrowed by OWN-13.20). The concept (reason, audit trail, restricted actions) stays approved for a later version; its restriction matrix, disclosure and termination behavior must be specified before that version.
- No permanent account deletion as an operational action. User removal from operational use is by deactivation/archive only; preserve historical attribution and apply retention rules by status/data type. A verified data-protection erasure request is handled by removing or irreversibly anonymising personal identifiers where legally permitted; archived accounts are anonymised after 3 years unless a legal or institutional retention requirement prevents it (AUTH-D18/D24, amended by OWN-11.1/OWN-11.2).

### User permissions, profile, audit, and notifications
- Manager (within assigned scope): view, create individual students, edit student details, suspend, and deactivate students. Bulk import is not in v1 (OWN-2.1). Email changes, password reset, reactivation, and department/section reassignment are restricted; cannot permanently delete, change role, or transfer college (AUTH-D12, amended by OWN-2.1/OWN-7.10). **Demo rule (OWN-16.13, 24 Nov 2026):** within assigned Sections a Manager can add and remove Students and view Student profiles, but cannot edit a Student's profile. **Add** = invite one Student at a time into an assigned Section; **remove** = take the Student out of that Section only (the Student stays in the College, the seat stays used, history kept, reversible, audited) (OWN-16.21). **This rule also applies in v1 and replaces AUTH-D12** (OWN-16.22, 28 Nov 2026): the Manager rights listed at the start of this bullet (edit, suspend, deactivate) no longer apply.
- Self-editable: full name, email (verify new email and revoke sessions), phone (verify if used for auth/recovery), profile photo (type/size validation), password (current-password verification or secure recovery), and explicitly approved personal fields. Role, college, department, section, register/roll number, and account status are admin-controlled. There is no academic batch in v1 (OWN-7.5). The register/roll number is optional, held on UserMembership, unique per College when present, editable only by authorised staff and audited (AUTH-D16, amended by OWN-7.5/OWN-7.6; AUTH-D29).
- Email is globally unique, normalized (trim + case-insensitive comparison), and database-enforced. Email changes require verification.
- Audit all listed events: successful/failed login, logout/session revocation, password/MFA changes, user creation/update/suspension/deactivation, role/scope changes, impersonation, and profile changes. Apply Module 15 event schema, privacy controls, retention, and exceptions; never log secrets.
- Security-sensitive email notifications: password changed/reset and email changed. Invitation (activation-link) emails are also permitted (AUTH-D26, OWN-2.1), as are the notice to an existing email owner when a membership in another College is created for them (AUTH-D30, OWN-7.9) and the notice after a SUPER_ADMIN recovery (AUTH-D32, OWN-7.13). HOD and Manager assignment changes produce an in-app notification only (AUTH-D33, OWN-7.12). Do not email for MFA enable/disable, role/scope change, account suspension/deactivation, or new-device login (AUTH-D22, amended by OWN-2.1/OWN-7.12).
- Field-level permissions should be defined for sensitive fields; ordinary CRUD/action permissions remain role/scope-based.
- Retention varies by account status and data type; no permanent deletion except lawful erasure/anonymisation under OWN-11.1. Platform defaults per OWN-11.2 (archived accounts: personal identifiers anonymised after 3 years unless a legal or institutional requirement prevents it); detailed category retention belongs to applicable data/governance modules.


## 1. Purpose and module outcome

Define DEZOLVER's identity and account context used by protected application functions: identifying the user, resolving role and organizational scope, managing user records, account status and profile, and handling sessions and security-related context.

The module outcome is a reliable authenticated identity and an authorization context that downstream modules can use without bypassing role, tenant, scope, or ownership checks.

## 2. Scope

### 2.1 In scope
- Authentication entry point and authenticated identity (mechanics remain TBD).
- Role and organizational scope resolution.
- User Management pages and user-record operations identified in RBAC/Page-to-DB Mapping.
- Profile & Settings page mapping.
- Account status fields and lifecycle decisions.
- Session records, expiry/revocation fields, and Security / Sessions page mapping.
- MFA: TOTP enrolment, challenge and recovery codes; mandatory and backend-enforced for SUPER_ADMIN and FINANCE_TEAM before go-live (AUTH-D07, amended by OWN-13.20). Impersonation is not built in v1; AUTH-D14 keeps the concept approved for a later version, and schema fields alone do not enable the workflow (OWN-13.20).
- User/account/security audit context.
- College onboarding context insofar as it affects Finance Team/user provisioning.

### 2.2 Out of scope
- College, department, and section creation/maintenance (Module 2).
- Subscription, seat entitlement, and billing eligibility (Module 3).
- Notification delivery for invites, password recovery, verification, and security events (Module 13).
- Canonical audit event catalog, retention, export, and audit UI (Module 15).
- Canonical account/session state machines (Module 17).
- Shared system failure and retry conventions (Module 18).
- Feature-specific authorization decisions owned by Courses, Labs, Groups, Assessments, Contests, and other modules.

## 3. Evidence labels and interpretation

| Label | Meaning in this document |
|---|---|
| **Source-confirmed** | Explicitly represented in a supplied Business Flow, RBAC, Page-to-DB Mapping, or schema source. |
| **Derived** | A necessary or reasonable conclusion from multiple source facts, identified as derived rather than directly stated. |
| **Recommendation** | Suggested target behavior; not approved. |
| **TBD / Decision Required** | Source is missing, incomplete, or conflicting. Do not implement as settled behavior. |
| **Legacy-verified** | Directly verified in legacy code or forensic evidence. **None is claimed in this draft.** |
| **Target requirement** | Product Owner-approved target behavior; see Section 16. Approved decisions supersede earlier decision-gated draft wording. |

## 4. Sources and evidence traceability

| Source | Relevant evidence | Limitations |
|---|---|---|
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Stakeholder roles; SUPER_ADMIN starts College Onboarding; College Created → Setup → Finance Team → Subscription; Finance Team handles plan/subscription; HOD department administration; Manager assigned-section scope. | Does not define login, user invitation, credential, or session workflows. |
| [Business Flow (original)](../../docs/source-text/Business%20Flow.md) | Earlier version of stakeholder flow and responsibilities. | High-level flow only; not a detailed auth specification. Differences should be reviewed when source versions diverge. |
| [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | Super Admin Login; User Management; Finance Team Management; Finance HOD Accounts; HOD Managers/Lab Staff and Students; Manager Students; Profile & Settings; Security / Sessions. | Page/entity mapping does not define field-level behavior, UI controls, or permissions beyond the associated pages. |
| [Page-to-DB Mapping (original)](../../docs/source-text/Page%20-%20DB%20Mapping.md) | Earlier page mappings for login, User Management, HOD Accounts, Profile & Settings, Security / Sessions. | Screen/entity mapping only. Preserve as source version; do not infer workflows. |
| [RBAC](../../docs/source-text/RBAC.md) | Five role definitions; platform/page/API permission matrices; college/department/section/group/ownership scope; backend enforcement; audit guidance. | User Management permissions differ between platform-level and page/API matrices. |
| [Schema](../../docs/source-text/scheema.md) | User, RefreshSession, AuditLog fields; Role and EntityStatus enums; MFA and impersonation-related fields. | Conceptual schema is not proof of deployed constraints, implementation, or workflow. |

### 4.1 Source facts relevant to this module

- RBAC identifies `SUPER_ADMIN`, `FINANCE_TEAM`, `HOD`, `MANAGER`, and `STUDENT`.
- RBAC scopes: SUPER_ADMIN global; FINANCE_TEAM college; HOD college + department; MANAGER college + department + assigned section/permitted group; STUDENT self + permitted academic data.
- RBAC states that role permission is not enough: backend permission, scope, and ownership checks are required.
- Page mapping lists a **Super Admin Login** page backed by `User` and `RefreshSession`. It does not explicitly map a shared login page for every role.
- Page mapping identifies SUPER_ADMIN User Management, Finance Team Management/HOD Accounts, HOD Managers/Lab Staff and Students, Manager Students, Profile & Settings, and Security / Sessions.
- Source schema includes `User.status`, redundant `User.isActive` (remove in target), MFA fields, and `RefreshSession` expiry/revocation/impersonation fields.
- Business Flow v2 establishes onboarding context but not the mechanics of creating or inviting user accounts.

### 4.2 Source-version comparison (Module 1 relevance)

| Source pair | Confirmed overlap | Relevant differences / authoring treatment |
|---|---|---|
| Business Flow (original) vs v2 | Both describe SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, and STUDENT responsibilities and the college/academic hierarchy. | v2 makes the college-onboarding sequence and Finance Team subscription/plan flow more explicit and adds backend/Judge0 detail to the overall flow. Neither version defines authentication credentials, invitations, login routing, account states, or session behavior. Treat both as business context only. |
| Page-to-DB Mapping (original) vs v2 | Both map Super Admin Login to User/RefreshSession; Super Admin User Management; Finance Team HOD Accounts; HOD/Manager user pages; Profile & Settings; Security / Sessions. | v2 expands related entities on HOD Managers/Lab Staff and Students (including Group/GroupMember-related references) and explicitly includes AuditLog in Profile & Settings mappings for Finance/HOD/Manager/Student. These are page/entity associations, not workflow or field-level requirements. |
| RBAC platform matrix vs Page/API matrices | Both define role and data-scope boundaries and require backend enforcement. | User Management differs for MANAGER in source matrices; AUTH-D12 now resolves the target policy. Source conflict remains historical evidence. |
| RBAC/Business Flow vs schema Role enum | RBAC and Business Flow list FINANCE_TEAM. | Source schema omits FINANCE_TEAM; approved AUTH-D01 requires adding it to the target role enum/model. |

### 4.3 Standard compliance map

| Functional Specification Standard v1.0 requirement | Module 1 location | Compliance treatment |
|---|---|---|
| Metadata/review status | Header | Version, document status, repository path, and behavior-approval distinction are explicit. |
| Purpose, outcome, scope | Sections 1–2 | In/out scope defined. |
| Source evidence and terminology | Sections 3–5, 19 | Both original and v2 source pairs are identified; unsupported behavior remains TBD. |
| Actors, permissions, scope | Section 6 | Source roles, scope, User Management matrix conflict, Profile & Settings matrix, and server-side security principles are captured. |
| Navigation/entry points | Section 7 | Confirmed page mappings separated from unknown routes/actions. |
| Functional inventory | Section 8 | AUTH-F001 onward enumerated; delete is separated from deactivate/archive (AUTH-F016). |
| Function-level template | Section 9 | Function details include actors, permissions/scope, preconditions, entry, inputs, flows, rules, validation, system/data behavior, outcomes, failure/edge paths, audit/privacy, AC, QA, and decisions; system-only UI is N/A and unknown behavior is explicitly TBD. |
| Business rules/validation | Sections 9–10 | Stable AUTH-BR/AUTH-V identifiers. |
| Data/state | Sections 11–12 | Source fields/enums, constraints known vs unknown, and state/session decision gaps. |
| Audit/notifications/privacy/integrations | Section 13 | Module 13/15 ownership referenced; no unapproved triggers assumed. |
| Cross-module dependencies | Section 14 | Dependencies listed. |
| Edge/failure handling | Sections 9, 15 | Function-level and module-level cases. |
| Decision log | Section 16 | Open decisions, recommendations, and owner/status separated. |
| Acceptance and QA | Sections 17 and [QA test case detail](./QA-TEST-CASES.md) | AC included; full QA preconditions/steps/expected results are in linked test artifact. Decision-gated tests are not execution-ready. |
| Review/approval checklist | Section 18 | Explicit product approval gate. |

## 5. Terminology

| Term | Meaning |
|---|---|
| Authenticated user | User identity established by the approved authentication mechanism. |
| Role | RBAC role assigned to the user. |
| Organizational scope | College, department, section, group, or permitted academic scope associated with the user/resource. |
| Ownership | Resource-level check tying a private record to the authenticated user, e.g. student-owned records. |
| Account status | `User.status` enum value from schema. |
| Active flag | Deprecated/redundant `User.isActive`; remove it. `User.status` is the lifecycle source of truth. |
| Refresh session | `RefreshSession` schema record associated with a User. |
| Impersonation | Concept approved for a later version (reason, audit, restricted actions); not built in v1 (AUTH-D14, narrowed by OWN-13.20). |

## 6. Actors, roles, permissions, and scope

### 6.1 Role scope from RBAC

| Role | Source-described responsibility | Maximum source scope |
|---|---|---|
| SUPER_ADMIN | Platform administration | Global |
| FINANCE_TEAM | College billing/subscription administration | Assigned College |
| HOD | Department-level academic administration | College + Department |
| MANAGER | Section-level students and operational activities | College + Department + assigned Section / permitted Group |
| STUDENT | Personal academic activities and submissions | Self + permitted academic resources |

### 6.2 User Management permission evidence

RBAC contains two different User Management permission representations:

| Role | Platform-level matrix | Page/API matrix | Draft treatment |
|---|---|---|---|
| SUPER_ADMIN | Full CRUD | V/C/U/D | Full CRUD source-confirmed. |
| FINANCE_TEAM | View/Create* | V/C* | View/Create within college scope; exact Finance user-creation targets require clarification. |
| HOD | View/Create/Update* | V/C/U* | View/Create/Update within assigned college/department. |
| MANAGER | View* | V/U* | Approved target decision AUTH-D12: Managers may perform approved student management actions within assigned scope; sensitive operations remain restricted. |
| STUDENT | View own | V OWN | Own-user view; profile update is separately covered by Profile & Settings matrix. |

`*` means applicable scope restriction. Delete is only allowed where explicitly listed.

**Approved target decision:** Manager permissions are defined in Section 16/AUTH-D12 and are limited to assigned scope and the sensitive-action restrictions stated there.

### 6.3 Profile & Settings permission evidence

RBAC Page matrix lists:
- SUPER_ADMIN: V/U
- FINANCE_TEAM: V/U
- HOD: V/U
- MANAGER: V/U
- STUDENT: V/U OWN

This confirms the page-level permission labels, but not which fields are editable, how email/credentials are verified, or what happens after a profile change.

### 6.4 User/session page map

| Role | Source-listed page | Source-listed entities | Evidence |
|---|---|---|---|
| SUPER_ADMIN | Super Admin Login | User, RefreshSession | Page-to-DB Mapping v2 |
| SUPER_ADMIN | User Management | User, College, Department, Section | Page-to-DB Mapping v2 |
| SUPER_ADMIN | Finance Team Management | College, User | Page-to-DB Mapping v2 |
| SUPER_ADMIN | Security / Sessions | RefreshSession, User | Page-to-DB Mapping v2 |
| FINANCE_TEAM | HOD Accounts | User, College, Department | Page-to-DB Mapping v2 |
| FINANCE_TEAM | Profile & Settings | User, RefreshSession, AuditLog | Page-to-DB Mapping v2 |
| HOD | Managers / Lab Staff | User, Department, Section, Group | Page-to-DB Mapping v2 |
| HOD | Students | User, Department, Section, CourseEnrollment, GroupMember | Page-to-DB Mapping v2 |
| HOD | Profile & Settings | User, RefreshSession, AuditLog | Page-to-DB Mapping v2 |
| MANAGER | Students | User, College, Department, Section, CourseEnrollment, GroupMember | Page-to-DB Mapping v2 |
| MANAGER | Profile & Settings | User, RefreshSession, AuditLog | Page-to-DB Mapping v2 |
| STUDENT | Profile & Settings | User, RefreshSession, AuditLog | Page-to-DB Mapping v2 |

The mapping establishes page/entity association only. The source does not fully define page routes, list columns, controls, field editability, or record-level actions.

### 6.5 Mandatory authorization principles

**Source-confirmed RBAC:**
1. Authenticate the request.
2. Identify role and required permission.
3. Apply college/department/section/group scope.
4. Apply ownership checks where relevant.
5. Only then perform the operation.
6. Record sensitive events where audit policy requires it.

- Frontend restrictions are not security enforcement.
- A valid role does not authorize access to all records.
- Student private records must use authenticated ownership, not a client-supplied student ID.
- Foreign-tenant or foreign-scope requests must be denied.
- Scope changes must not be accepted merely because the client submits a different `collegeId`, `departmentId`, or `sectionId`.

## 7. Module overview and navigation

### 7.1 Source-supported entry points
- Super Admin Login page.
- Super Admin User Management and Finance Team Management.
- Finance Team HOD Accounts.
- HOD Managers / Lab Staff and Students.
- Manager Students.
- Profile & Settings for Finance Team, HOD, Manager, Student.
- SUPER_ADMIN Security / Sessions.

### 7.2 Entry points not confirmed
- Whether all roles share one login page.
- Login URL and route names.
- Whether a user-management detail page, create-user modal, edit-user form, or user invitation page exists.
- Whether user session listing/revocation is available to end users or only SUPER_ADMIN.
- Exact post-login landing page for each role.

Do not specify visual styling or exact UI copy unless approved.

## 8. Functional inventory

| Function ID | Function | Primary actor | Entry point | Type | Requirement evidence | Specification status |
|---|---|---|---|---|---|---|
| AUTH-F001 | Sign in / establish identity | Any user with ACTIVE status (AUTH-D02/D09) | Shared login (AUTH-D02); routes are UI design | Workflow | Page mapping + User/RefreshSession | Approved target (AUTH-D02/D03/D06/D08/D09/D27); UI copy is design work |
| AUTH-F002 | Resolve authorization context and protect resources | System | Protected page/API request | System/security | RBAC | Source-confirmed principle; integration details TBD |
| AUTH-F003 | Sign out / end current session | User | Logout action (placement is UI design) | Workflow | RefreshSession schema; derived | Approved target (AUTH-D08/D13; OWN-7.8 immediate invalidation) |
| AUTH-F004 | Refresh/renew session | System/user | Automatic refresh before access-token expiry (AUTH-D08) | System workflow | RefreshSession schema | Approved target (AUTH-D08); refresh rotation/storage is engineering design |
| AUTH-F005 | View/list user records | SUPER_ADMIN, Finance, HOD, Manager, Student | Role-mapped User pages | Read | RBAC + page mapping | Approved target (Manager conflict resolved by AUTH-D12) |
| AUTH-F006 | Create/provision user | Creator per AUTH-D04 matrix | User Management / Finance Team Management / Managers & Students | Create | RBAC + page mapping | Approved target (AUTH-D04/D17/D26–D30; OWN-12.3/12.4) |
| AUTH-F007 | Update user record | SUPER_ADMIN, Finance/HOD/Manager within scope | User Management / mapped user pages | Update | RBAC | Approved target (AUTH-D12/D16/D23) |
| AUTH-F008 | Assign/change role and organization scope | SUPER_ADMIN; FINANCE_TEAM (HOD assignment, ORG-D29); HOD (Student Section moves and Manager Section assignment within Department, AUTH-D31/OWN-7.11) | User Management / account admin | Update/security | User schema + RBAC | Approved target (AUTH-D04/D13/D21/D31) |
| AUTH-F009 | Change account status | SUPER_ADMIN (all); HOD/MANAGER for Student memberships in scope (MANAGER cannot reactivate) | User Management | Lifecycle | EntityStatus + isActive schema | Approved target (AUTH-D09/D10/D28/D31; FINANCE_TEAM excluded from Student memberships, OWN-12.5) |
| AUTH-F010 | View/update own profile and settings | All mapped roles, including SUPER_ADMIN (OWN-16.37) | Profile & Settings | Read/Update | RBAC + page mapping | Approved target (AUTH-D16/D17); Super Admin profile page mapping open |
| AUTH-F011 | Credential setup, change, recovery, verification | User (own credential); second active SUPER_ADMIN for SUPER_ADMIN recovery | Invitation link, recovery link, Profile & Settings | Workflow/security | Email/passwordHash schema only | Approved target (AUTH-D05/D06/D26/D32; OWN-12.3/12.4) |
| AUTH-F012 | MFA enrollment/challenge/recovery | Account holder; mandatory for SUPER_ADMIN and FINANCE_TEAM | Login (challenge/enrolment); Profile & Settings / Security | Security workflow | mfaEnabled/mfaSecret schema only | Approved target (AUTH-D07, amended by OWN-13.20): TOTP + recovery codes, backend-enforced, before go-live |
| AUTH-F013 | View/manage sessions | Every user (own sessions, AUTH-D19); SUPER_ADMIN Security / Sessions | Security / Sessions; Profile & Settings entity mapping | Read/revoke | Page mapping + RefreshSession | Approved target (AUTH-D08/D19); SUPER_ADMIN global session-view scope open |
| AUTH-F014 | Audit authentication/account/security actions | System; audit readers per RBAC | System events; Audit Logs page | System/audit | AuditLog schema + RBAC audit guidance | Event scope approved (AUTH-D15); selective fail-closed (OWN-3.1); event manifest pending approval (OWN-11.3) |
| AUTH-F015 | Impersonation session handling | SUPER_ADMIN (AUTH-D14) | None in v1 | Security workflow | RefreshSession fields only | Not built in v1 (AUTH-D14, narrowed by OWN-13.20); concept approved for a later version |
| AUTH-F016 | Remove user from active use (deactivate/archive; no permanent deletion) | SUPER_ADMIN per CRUD matrix; other roles not granted delete in source matrix | User Management; exact action/control is UI design | Lifecycle | RBAC CRUD matrix; User schema | Approved (AUTH-D24, amended by OWN-11.1: lawful erasure/anonymisation only; AUTH-D18 retention amended by OWN-11.2) |

## 9. Detailed function specifications

> For functions whose workflow is absent from source documents, the details below define the questions and evidence needed for product review. They are not approved target behavior. Function-level QA summaries reference [QA-TEST-CASES.md](./QA-TEST-CASES.md), which includes the Standard-required preconditions/test data, steps, expected results, and decision readiness.

### AUTH-F001 — Sign in / establish identity

**Requirement status:** Source-confirmed page/entity mapping; login workflow TBD.  
**Specification status:** Detailed draft; decision required.  
**Priority:** TBD.  
**Primary actor:** User (role-specific availability TBD).  
**Supporting actor:** Authentication service/system.

#### 9.1 Purpose and outcome
Establish an authenticated user identity so protected DEZOLVER operations can apply role and scope checks. The source explicitly maps a Super Admin Login page backed by `User` and `RefreshSession`; approved target behavior extends this to one shared login experience for all roles.

#### 9.2 Permissions and data scope
- Login is an identity-establishment action, not a data-scope bypass.
- Successful login must resolve an existing user and role.
- Account status/access eligibility must be checked according to a future approved status policy (AUTH-D09/D10).
- Use the shared login entry point; role/membership context is resolved after authentication (AUTH-D01/D02/D11).

#### 9.3 Preconditions
- Login entry point is available.
- User has an identity record in the approved account model.
- Demo uses email/password; account creation follows the role-based creator matrix; email verification/recovery follows AUTH-D05.

#### 9.4 Entry point and trigger
- Source-confirmed: Super Admin Login page.
- Other role login entry points: TBD.
- Trigger: user submits login credentials/identity proof; exact form and protocol are TBD.

#### 9.5 UI behavior
Source only confirms a Super Admin Login page. Identifier field, password/SSO controls, MFA challenge, error copy, remember-me, recovery link, and redirect destination are TBD. Do not invent exact labels or layout.

#### 9.6 Inputs

| Input | Source | Type | Required? | Format/default | Validation | Notes |
|---|---|---|---|---|---|---|
| Login identifier | TBD | TBD | TBD | TBD | Must match approved identity method | Schema includes email; does not prove email is the login identifier. |
| Credential / identity proof | TBD | TBD | TBD | TBD | Approved authentication protocol | Schema includes passwordHash; authentication mechanism is not specified. |
| MFA challenge (TOTP code or recovery code) | Authenticator app / recovery code | String | Required when the account has MFA enrolled, and always for SUPER_ADMIN/FINANCE_TEAM | 6-digit TOTP or single-use recovery code (format: security design) | Verified server-side (AUTH-F012) | AUTH-D07, amended by OWN-13.20. |

#### 9.7 Main flow
1. User opens an approved login entry point.
2. UI displays the approved identity/credential controls.
3. User submits identity proof.
4. System locates the account using the approved identity method.
5. System verifies the credential using the approved authentication method.
6. System evaluates account status using the approved account-state policy.
7. If MFA is required (AUTH-F012; mandatory for SUPER_ADMIN/FINANCE_TEAM, OWN-13.20), the system performs the TOTP challenge, or starts enrolment when a mandatory-MFA account has none; no authenticated session is issued until it succeeds.
8. System establishes authenticated identity and role/scope context.
9. System creates/updates session data according to approved session policy.
10. UI navigates to the approved post-login destination.

Steps 4–10 describe the required decision points, not an already source-confirmed implementation.

#### 9.8 Business rules
- AUTH-BR-001: Protected operations require authentication (derived from RBAC security flow).
- AUTH-BR-002: Role and scope are resolved from trusted authenticated account context, not arbitrary client values (source-confirmed RBAC).
- AUTH-BR-003: Only ACTIVE global users may authenticate (AUTH-D09/D10); access to a College workspace additionally requires an ACTIVE membership (AUTH-D28); unverified staff cannot log in (AUTH-D32).
- AUTH-BR-004: Email + password authentication (AUTH-D03/D27); globally unique normalized email (AUTH-D17); TOTP MFA mandatory and backend-enforced for SUPER_ADMIN and FINANCE_TEAM before go-live (AUTH-D07, amended by OWN-13.20); lockout and rate limits per AUTH-D06.

#### 9.9 Validation and feedback

| Validation ID | Condition | Validation point | Expected behavior | Feedback |
|---|---|---|---|---|
| AUTH-V001 | Missing required identifier/credential | Submit; requiredness TBD | Reject request without creating session | Message TBD |
| AUTH-V002 | Invalid identity proof | Server | Reject authentication; no authenticated session | Generic error wording TBD |
| AUTH-V003 | Account status disallows login | Server | Reject per approved status policy | Feedback TBD |
| AUTH-V004 | Required MFA challenge fails | Server | Reject; no authenticated session; failures count toward the AUTH-D06 lockout/rate limits (MFA-V002) | Generic MFA failure message; exact copy is UI design |

#### 9.10 System/backend behavior
- Validate credentials using the approved auth mechanism.
- Do not expose passwordHash, MFA secret, tokenHash, or sensitive session data in client responses.
- Resolve role and scope from server-controlled account data.
- Session issuance, token format, rotation, and storage are not specified; see AUTH-D08.

#### 9.11 Data/state changes
- User: read identity, role, status, isActive, and scope fields.
- RefreshSession: schema includes session record fields; exact creation/issuance timing is TBD.
- AuditLog: login audit event requirement TBD (AUTH-D15).

#### 9.12 Success result
Authenticated context established and user redirected according to approved role routing. Exact response, token/session behavior, and destination TBD.

#### 9.13 Alternate/failure handling
- Invalid credentials: deny; no authenticated access.
- Unknown account: deny without revealing account existence (security recommendation; pending review).
- Suspended/deactivated/archived account: behavior depends on AUTH-D09.
- MFA failure: denied; no session (AUTH-F012, OWN-13.20).
- Authentication provider/network failure: shared Module 18 handling.
- Duplicate/replayed requests: session idempotency behavior TBD.

#### 9.14 Edge cases
- Role/scope updated during authentication.
- User record has missing college/department/section assignment.
- FINANCE_TEAM is not represented in the schema Role enum.
- Multiple user records share an identity field (uniqueness TBD).

#### 9.15 Audit/privacy
Audit event and success/failure logging are TBD under AUTH-D15 / Module 15. Never log raw credentials, passwordHash, MFA secret, or bearer/refresh token values.

#### 9.16 Acceptance criteria
- Login is available only through approved entry points.
- Invalid identity proof never establishes an authenticated session.
- Role/scope comes from trusted account data.
- Account status and MFA behavior follow approved policies.
- Sensitive credential/session values are not returned or logged.
- Post-login destination follows approved routing.

#### 9.17 QA cases
| Test ID | Scenario | Preconditions/data | Steps | Expected result | Trace |
|---|---|---|---|---|---|
| AUTH-QA-001 | Valid login | Active test account; approved auth method | Submit valid identity proof | Authenticated context established | AUTH-D03/D09 |
| AUTH-QA-002 | Invalid credential | Existing account | Submit invalid credential | Denied; no session | AUTH-D03 |
| AUTH-QA-003 | Account blocked by status | INVITED/SUSPENDED/DEACTIVATED/ARCHIVED account | Attempt login | Denied; no session (AUTH-D09) | AUTH-D09 |
| AUTH-QA-004 | Role/scope spoof attempt | Client sends forged role/college/department | Attempt login/request | Server identity/scope unaffected | AUTH-BR-002 |
| AUTH-QA-005 | MFA required but invalid | SUPER_ADMIN/FINANCE_TEAM with TOTP enrolled | Submit invalid challenge | Denied; no session | AUTH-D07 (amended by OWN-13.20) |

#### 9.18 Unresolved items
AUTH-D01–D09, D17; login route, authentication method, provisioning, status policy, MFA, and routing.

---

### AUTH-F002 — Resolve authorization context and protect resources

**Requirement status:** Source-confirmed RBAC principle; system behavior derived.  
**Specification status:** Detailed draft.  
**Priority:** Must-have security principle (source RBAC).  
**Primary actor:** System/backend on behalf of authenticated actor.

**Supporting/system actor(s):** Requesting user/client, authentication context provider, protected backend/resource service.

#### Purpose and outcome
Ensure every protected operation checks identity, role permission, organizational scope, and ownership before accessing or changing data.

#### Permissions and scope
- Applies to all protected pages/APIs.
- SUPER_ADMIN: global.
- FINANCE_TEAM: assigned College.
- HOD: College + Department.
- MANAGER: assigned College + Department + permitted Section/Group.
- STUDENT: own records + permitted academic resources.

#### Preconditions
Request is received; authentication context is available or the request is rejected.

#### Entry/trigger
Every protected page/API request; this is not a user-facing navigation item.

#### Inputs
| Input | Source | Type | Required | Validation |
|---|---|---|---|---|
| Authenticated user identity | Auth system | ID/context | Yes | Trusted server-side context |
| Role | User record/auth context | Role | Yes | Must be valid role |
| Resource/action | Request | Action/resource ID | Yes | Permission lookup |
| Scope/ownership attributes | Trusted resource and user data | IDs | Conditional | Must match permitted scope/owner |

#### Main flow
1. Receive protected request.
2. Validate authenticated identity.
3. Resolve role and required action permission.
4. Determine resource scope from trusted data.
5. Apply college/department/section/group filters.
6. Apply ownership check where applicable.
7. Permit operation only if all checks pass.
8. Return authorized result; record audit/security event where required.

#### Business rules
- AUTH-BR-005: role permission and data scope are both required (RBAC).
- AUTH-BR-006: frontend hiding is not a security control (RBAC).
- AUTH-BR-007: Student-owned records use authenticated student identity, not request-supplied studentId (RBAC).
- AUTH-BR-008: cross-college, cross-department, cross-section, or unauthorized group access is denied (RBAC).
- AUTH-BR-009: authorization failures must not execute the protected database operation (RBAC).

#### Validation/feedback
| ID | Condition | Behavior | Feedback |
|---|---|---|---|
| AUTH-V005 | Missing/invalid auth context | Deny request | Shared auth error TBD |
| AUTH-V006 | Role lacks permission | Deny | Shared access-denied behavior |
| AUTH-V007 | Resource outside scope | Deny | Do not disclose restricted data |
| AUTH-V008 | Student ownership mismatch | Deny | Do not disclose record existence |

#### System/data behavior
No protected data mutation occurs until checks pass. Apply scope filters to read/write operations; do not rely solely on fetching a record by ID then trusting the request. Detailed API contracts are out of scope.

#### Success/failure/edge
- Success: operation continues with permitted resource.
- Failure: deny; no protected mutation/query result returned.
- Edge: resource changes scope between check and operation; concurrency/transaction handling is Module 18/technical design.
- A valid role requesting a record outside scope must still be denied.

#### Audit/privacy
RBAC says failed security-sensitive operations may be recorded where required. Canonical events/retention belong to Module 15. Do not expose sensitive record existence through error messages.

#### Acceptance criteria
- All protected operations apply role, scope, and ownership.
- Client-supplied role/tenant/scope IDs cannot expand permissions.
- A denial prevents protected data mutation.
- Student private data is owner-checked.
- Frontend controls are not the sole authorization barrier.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-006 | User with valid role requests permitted resource | Allow | RBAC |
| AUTH-QA-007 | College A actor requests College B record | Deny | RBAC tenant isolation |
| AUTH-QA-008 | HOD requests foreign department record | Deny | RBAC scope |
| AUTH-QA-009 | Manager requests unassigned section | Deny | RBAC scope |
| AUTH-QA-010 | Student requests another student's submission/profile | Deny | RBAC ownership |
| AUTH-QA-011 | Client forges role or collegeId | No scope expansion | RBAC backend enforcement |

#### Unresolved items
AUTH-D01, D12; role/permission conflict for Manager User Management; shared denial behavior Module 18.


#### Standard-template clarifications
- **UI behavior:** Not applicable as a standalone UI; this is a backend/system authorization function. Protected pages/APIs must rely on the same server-side decision.
- **Data/state:** Reads trusted identity, role/permission, resource scope, and ownership data; does not mutate the target resource when authorization fails.
- **Success result:** The downstream operation proceeds only after all required checks pass.
- **Alternate/failure:** Missing identity, insufficient role permission, out-of-scope resource, ownership mismatch, or stale scope all deny access; exact shared error format is Module 18.
- **Edge cases:** Include nested group/section relationships, changed organization assignments, and concurrent scope changes.

---

---

### AUTH-F003 — Sign out / end current session

**Requirement status:** Derived from session lifecycle need and RefreshSession schema; UI not source-mapped.  
**Specification status:** Product decisions AUTH-D08/AUTH-D15 adopted; current-session revocation implementation and UX remain engineering details.  
**Primary actor:** Authenticated user.

**Supporting/system actor(s):** Authentication/session subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
End the current authenticated session according to an approved logout policy.

#### Permissions/scope
User may request logout for their own current session. Admin session termination is covered by AUTH-F013. This is a recommendation pending confirmation.

#### Preconditions/entry
Authenticated session exists; logout entry point and UI location TBD.

#### Inputs
| Input | Source | Type | Required | Validation |
|---|---|---|---|---|
| Current session identifier/token | Auth/session context | Opaque identifier | Yes | Must identify current session |
| User identity | Auth context | ID | Yes | Server-derived |

#### Main flow
1. User invokes logout.
2. System identifies current session.
3. System applies approved revocation/invalidating behavior.
4. Client clears local session material according to approved design.
5. User is redirected to approved public/login screen.

#### Rules/data changes
- RefreshSession contains `isRevoked`, `expiresAt`, and tokenHash.
- Whether logout sets `isRevoked=true`, removes session, or invalidates another mechanism is TBD (AUTH-D08).
- Logout must not terminate unrelated user sessions unless “logout all” is explicitly chosen.

#### Validation/failure
Invalid/stale session; repeated logout; backend unavailable; session already revoked. Idempotency and feedback are TBD.

#### Audit/privacy
Logout event logging TBD. Never log token values.

#### Acceptance criteria
Logout ends the current session under the approved policy; stale session cannot continue protected access; unrelated sessions remain unaffected unless explicitly requested.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-012 | Logout current session | Current session invalidated immediately; prior tokens rejected | AUTH-D08 (OWN-7.8) |
| AUTH-QA-013 | Repeat logout | Safe/idempotent behavior | AUTH-D08 |
| AUTH-QA-014 | Attempt protected request after logout | Denied | AUTH-F002 |
| AUTH-QA-015 | Logout one device/session | Other sessions remain active | AUTH-D08/D19 |

#### Unresolved
AUTH-D08, AUTH-D15; UI placement and current-session representation.


#### Standard-template clarifications
- **UI behavior:** Logout action, placement, confirmation, and destination are not mapped by source and remain TBD.
- **System/backend:** Identify current session from trusted auth context; apply the approved current-session revocation/invalidating mechanism; do not trust client-supplied session/user IDs.
- **Data/state:** RefreshSession update/delete behavior is AUTH-D08; no other session may be affected by default.
- **Success result:** Current protected access ends and the user reaches the approved public/login state.
- **Alternate/failure:** Already expired/revoked or repeated logout should not re-enable access; backend outage/retry policy is Module 18.
- **Edge cases:** Logout from multiple tabs/devices; logout after role/status change; current session is also an admin session.

---

---

### AUTH-F004 — Refresh/renew session

**Requirement status:** RefreshSession schema source-confirmed; renewal workflow not specified.  
**Specification status:** Product decisions AUTH-D08/AUTH-D13 adopted; rotation, reuse detection and client refresh mechanics remain engineering details.  
**Primary actor:** System/user.

**Supporting/system actor(s):** Authentication/session service.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Maintain or renew an authenticated session according to approved lifetime and refresh policy.

#### Preconditions
A valid session/refresh mechanism exists; session has not expired or been revoked.

#### Entry/trigger
Automatic renewal or user-triggered renewal; trigger is TBD.

#### Inputs
| Input | Source | Type | Required | Validation |
|---|---|---|---|---|
| Refresh credential/token | Auth mechanism | Secret/opaque | TBD | Approved token validation |
| RefreshSession ID | Session context | ID | TBD | Must be current and not revoked |
| Current time | System | Timestamp | Yes | Compare with expiresAt |

#### Main flow
1. Renewal trigger occurs.
2. System validates refresh credential/session.
3. System checks expiry and revocation.
4. System applies approved rotation/reuse policy.
5. System returns/establishes renewed session state or denies renewal.

#### Rules/data changes
RefreshSession fields include tokenHash, expiresAt, isRevoked, createdAt, updatedAt. Rotation, expiry duration, session maximum age, and whether record is updated or replaced are TBD.

#### Failure/alternate paths
Expired, revoked, invalid, reused, or compromised token; account status changed; role/scope changed; service failure. Expected behavior is linked to AUTH-D08/D13 and Module 18.

#### Audit/privacy
Security events for invalid/reused refresh credentials are TBD. Never log token values or tokenHash.

#### Acceptance criteria
A revoked/expired session cannot be renewed; renewal follows the approved token lifecycle; no credential material is exposed.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-016 | Valid refresh | New 15-minute access token; refresh session within its lifetime | AUTH-D08 |
| AUTH-QA-017 | Expired session | Renewal denied | AUTH-D08 |
| AUTH-QA-018 | Revoked session | Renewal denied | AUTH-D08 |
| AUTH-QA-019 | Role/scope changed before refresh | Affected membership sessions revoked; refresh denied | AUTH-D13 |

#### Unresolved
AUTH-D08, D09/D10, D13.


#### Standard-template clarifications
- **Permissions/scope:** Session renewal is only for the authenticated user's own session; administrative session changes are AUTH-F013. Exact protocol remains TBD.
- **Entry/UI:** Background refresh vs explicit user action and any loading/reauthentication UI are not source-mapped.
- **System/data:** Check expiration/revocation and account/role/scope state before renewing. Whether RefreshSession is rotated, updated, or replaced is AUTH-D08.
- **Success result:** New or continued auth state is established only according to the approved session policy.
- **Alternate/failure:** Expired/revoked/invalid/replayed token, changed account status, changed role/scope, or service failure; no refresh credential should be returned to logs or unrelated clients.
- **Edge cases:** simultaneous refresh requests, token reuse, and refresh after account status/role change.

---

---

### AUTH-F005 — View/list user records

**Requirement status:** Page mapping and RBAC source-confirmed.  
**Specification status:** Detailed draft; permission conflict unresolved.  
**Primary actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT (own record).

**Supporting/system actor(s):** User Management service; organization/scope data provider.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Allow each role to view user records only within its authorized function and scope.

#### Entry points
SUPER_ADMIN User Management; Finance HOD Accounts; HOD Managers/Lab Staff and Students; Manager Students; Student/role Profile & Settings (own profile only).

#### Inputs
| Input | Source | Type | Required | Validation |
|---|---|---|---|---|
| Search/filter values | UI TBD | Text/filters | Optional | Validate allowed filters |
| User ID | Page/route | ID | For detail | Scope/ownership check |
| College/department/section filter | Page mapping/RBAC scope | IDs | Optional | Must not expand authenticated scope |

#### Main flow
1. Actor opens mapped user page.
2. System resolves role and permission.
3. System applies scope/ownership filters.
4. System returns only authorized user fields/records.
5. UI displays permitted records.

#### Business rules
- SUPER_ADMIN: global User Management view.
- FINANCE_TEAM: college-scoped User/HOD Accounts view per RBAC.
- HOD: assigned department/college user view.
- MANAGER: assigned section/group scope; User Management action discrepancy AUTH-D12.
- STUDENT: own profile only.
- List columns, filters, sorting, pagination, and sensitive field visibility are TBD.
- PasswordHash, MFA secret, and session token data must never be exposed.

#### Validation/system/data
Reject/ignore forged scope filters; data queries must be scoped server-side. Read-only operation.

#### Failure/edge
No users; foreign user ID; missing organizational assignment; role changed; record moved out of scope; Finance Team account mapping conflict.

#### Audit/privacy
Read audit policy TBD; restrict personal information to necessary fields.

#### Acceptance criteria
Role/scope determines returned user records; student sees own user only; sensitive credential fields are never returned.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-020 | SUPER_ADMIN lists users | Global records allowed | RBAC |
| AUTH-QA-021 | HOD lists department users | Only assigned scope | RBAC |
| AUTH-QA-022 | Manager lists users | Only permitted section; actions per AUTH-D12 | RBAC/AUTH-D12 |
| AUTH-QA-023 | Student requests another user | Denied | RBAC ownership |
| AUTH-QA-024 | API response contains passwordHash/mfaSecret | Must not expose | Schema privacy |

#### Unresolved
AUTH-D01, D11, D12, D16; field visibility and list behavior.


#### Standard-template clarifications
- **Permissions/scope:** Apply the role matrix in Sections 6.2–6.3 and trusted organization scope; student list/detail access is own-record only unless another source-approved academic function grants access.
- **Preconditions:** Actor authenticated; mapped page available; list/detail permission and scope are valid.
- **UI behavior:** Exact columns, filters, pagination, sorting, empty/loading states, and detail route are not specified by source; mark each TBD rather than designing from entity names.
- **System/data:** Read only authorized User fields; apply scope in the query and again for detail access; omit credential/security secrets.
- **Success/failure:** Return only scoped results; empty result is not an authorization failure; foreign ID/invalid scope is denied without revealing restricted data.
- **Edge cases:** Search/filter tampering, moved user, missing role/scope assignment, and duplicate/ambiguous identity.

---

---

### AUTH-F006 — Create/provision user

**Requirement status:** RBAC/page mapping supports user-management create permissions for selected roles; actual provisioning flow is not specified.  
**Specification status:** Product decisions AUTH-D01/AUTH-D04/AUTH-D05/AUTH-D12/AUTH-D17 and AUTH-D26–AUTH-D30 (OWN-2.1, OWN-7.3, OWN-7.4, OWN-7.6, OWN-7.9) adopted; email transport and invitation-as-verification decided (OWN-12.3/12.3a/12.4); delivery implementation gated by Module 3/13.  
**Primary actors:** SUPER_ADMIN; Finance/HOD conditional by matrix.  
**Supporting actors:** College onboarding/Module 2/3, Notifications Module 13.

**Priority:** TBD (not agreed).

#### Purpose/outcome
Create or provision a user account in the correct role and organizational scope.

#### Entry points
SUPER_ADMIN User Management / Finance Team Management; Finance Team HOD Accounts; HOD Managers/Lab Staff and Students. Exact creation controls are not mapped.

#### Preconditions
Actor has approved create permission; target college/department/section exists and is in actor scope; account provisioning policy approved.

#### Inputs
| Field | Schema/source | Type | Required? | Validation |
|---|---|---|---|---|
| email | User.email varchar(255) | Email/text | Yes, every user (AUTH-D27) | Valid format; trimmed, case-insensitive, globally unique (AUTH-D17); an existing email in another College reuses the identity (AUTH-D30) |
| fullName | User.fullName varchar(255) | Text | TBD | Length/requiredness not yet decided (field validation) |
| role | Membership role | Role | Yes | Allowed role per actor (AUTH-D04 creator matrix); FINANCE_TEAM is a role (AUTH-D01) |
| status | User.status | Enum | System | New account starts INVITED (AUTH-D26); new membership starts PENDING (AUTH-D28) |
| isActive | User.isActive boolean | — | Removed | Not used; `status` is authoritative (AUTH-D10) |
| collegeId | User.collegeId | ID | Role-dependent | Must be actor-authorized |
| departmentId | User.departmentId | ID | Role-dependent | Must be in college scope |
| sectionId | Membership Section | ID | Optional for Students at provisioning (ORG-D33, amended by OWN-7.7) | Must be in department scope; once assigned, one active Department + Section per College |
| registerNumber | UserMembership (AUTH-D29) | Text | Optional | Unique per College when present; never blocks activation |
| passwordHash | Schema field | Credential hash | System only | Must not be supplied as plaintext DB field by user/admin |
| MFA fields | Schema | Boolean/secret | — | Not set at provisioning; the account holder enrols in AUTH-F012 (mandatory for SUPER_ADMIN/FINANCE_TEAM, OWN-13.20) |

Academic batch is not collected in v1 (OWN-7.5).

#### Main flow
1. Authorized actor opens user provisioning flow.
2. UI presents fields approved for that role.
3. Actor submits data.
4. System validates role, scope, and required attributes (email mandatory, AUTH-D27).
5. System checks identity uniqueness (AUTH-D17). If the email already belongs to a global User, the existing identity is reused and only a new College membership is created; a duplicate membership in the same College is rejected (AUTH-D30).
6. For a Student, System checks College capacity and, where set, Department allocation, counting active seats plus pending invitation reservations, and reserves a seat atomically (SUB-D42, OWN-7.2).
7. System creates the account as INVITED (new identity) and the membership as PENDING (AUTH-D26/D28), and records organization assignments.
8. System emails a single-use activation link valid 7 days (AUTH-D26). Email is sent through Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a). The user sets a password through the link; acceptance verifies the email address (the invitation was sent to the exact normalised address; no second verification, OWN-12.4); the account becomes ACTIVE and the membership ACTIVE under the normal rules (a Student membership then consumes its reserved seat).
9. System displays outcome; for a reused identity it notifies the email owner without revealing other memberships (AUTH-D30).

#### Business rules
- Role assignment is constrained by actor's permission and scope.
- SUPER_ADMIN global; HOD restricted to assigned college/department.
- Finance/HOD/Manager create permissions follow the AUTH-D04 creator matrix and AUTH-D12; FINANCE_TEAM creates HOD and Manager accounts at College + Department level and the HOD assigns Manager Sections (AUTH-D21, amended by OWN-2.4/OWN-7.11).
- FINANCE_TEAM is a first-class role (AUTH-D01).
- Whether onboarding auto-creates Finance Team/HOD users is not stated in Business Flow v2.
- Invitation, activation, email, seat and uniqueness rules: AUTH-D17, AUTH-D26–D30, SUB-D19/D42. Bulk CSV import is not in v1 (OWN-2.1).

#### Validation
| ID | Condition | Expected behavior | Feedback |
|---|---|---|---|
| AUTH-V009 | Role not assignable by actor | Reject | Message TBD |
| AUTH-V010 | College/department/section outside scope | Reject | Message TBD |
| AUTH-V011 | Email already belongs to a global User | Reuse the identity and create a new College membership; reject a duplicate membership in the same College; never reveal other memberships | AUTH-D17/D30 (OWN-7.9) |
| AUTH-V012 | Required field absent/invalid | Reject | Field message TBD |
| AUTH-V013 | FINANCE_TEAM role selected | Allow only for SUPER_ADMIN creator | AUTH-D01/D04 |
| AUTH-V018 | Email missing | No invitation is sent and the account cannot be activated; a Student without email stays pending | AUTH-D27 (OWN-7.3) |
| AUTH-V019 | Student invitation would exceed College capacity or Department allocation (counting reservations) | Reject invitation; no reservation | SUB-D24/D42 (OWN-7.1/7.2) |

#### System/data
Create User with system-generated ID/timestamps; assign role/scope only after validation. Credential setup is through the single-use 7-day invitation link (AUTH-D26); invitation tokens are securely generated, stored only as hashes and never logged. Do not create a user partially if provisioning fails; transaction/compensation behavior needs technical design.

#### Success/failure
Success: account created and presented according to approved initial state. Failure: no unintended partial account or notification. Duplicate/retry idempotency TBD.

#### Edge cases
Concurrent creation; onboarding rollback; subscription/seat restrictions (Module 3); department/section changes during creation; role enum conflict.

#### Audit/privacy
RBAC lists user creation as sensitive audit candidate. Audit details and notifications are Module 15/13. Never log plaintext password, invite secret, MFA secret.

#### Acceptance criteria
Only authorized roles create accounts; scope cannot be spoofed; role and initial state follow approved rules; account creation respects identity uniqueness; credential material is protected.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-025 | SUPER_ADMIN creates user | Created within approved schema/role | RBAC |
| AUTH-QA-026 | HOD creates department-scoped user | Scope validated | RBAC |
| AUTH-QA-027 | Manager creates student | Allowed within assigned scope; non-student creation denied | AUTH-D04/D12 |
| AUTH-QA-028 | Create Finance Team user | SUPER_ADMIN may create; Finance Team cannot | AUTH-D01/D04 |
| AUTH-QA-029 | Duplicate email/identity | No duplicate identity; new membership on the existing User if authorized | AUTH-D17/D30 |
| AUTH-QA-030 | User create with foreign departmentId | Denied/no record | RBAC |

#### Unresolved
None at product level. AUTH-D01/D04/D05/D11/D12/D17, the invitation/activation flow (AUTH-D26), email transport (OWN-12.3/12.3a) and invitation-as-verification (OWN-12.4) are decided. `fullName` validation remains a field-level detail to define.


#### Standard-template clarifications
- **Permissions/scope:** Use the platform and page/API matrices; SUPER_ADMIN is global, Finance Team is college-scoped, HOD is college+department, and Manager create permission is unresolved. Student cannot provision other users.
- **UI behavior:** Creation is always by invitation (AUTH-D26); form layout, validation timing and cancellation behavior are UI design.
- **System/data:** User creation must be all-or-nothing from the functional perspective; create only approved fields and do not persist raw credential material.
- **Success result:** A new identity is created as INVITED with a PENDING membership and an invitation email is sent (AUTH-D22 as amended by OWN-2.1 permits it; sent through Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a)).
- **Alternate/failure:** Invalid scope/role, duplicate identity, missing required fields, seat/eligibility failure, notification failure, and concurrent create are decision/Module 3/13/18 gated.

---

---

### AUTH-F007 — Update user record

#### Preconditions
- Actor is authenticated.
- Target User exists and is within actor scope.
- User Update permission and field-level allow-list are approved; Manager rights remain blocked by AUTH-D12 until resolved.

**Requirement status:** RBAC permission matrix and user page mapping source-confirmed; editable fields not defined.  
**Specification status:** Product decisions AUTH-D12/AUTH-D17/AUTH-D23 adopted; field-level permissions and membership-scope enforcement remain implementation requirements.  
**Primary actors:** SUPER_ADMIN, HOD; Finance/Manager conditional; Student own profile is AUTH-F010.

**Supporting/system actor(s):** User Management service; organization/scope provider; Module 15 audit subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Update authorized user data without allowing role/tenant/scope escalation through ordinary profile editing.

#### Entry points
User Management, HOD Managers/Lab Staff, Students, Manager Students, Finance HOD Accounts. Exact edit actions are TBD.

#### Inputs
User ID plus approved editable fields per AUTH-D12/D16/D23; candidate fields include fullName, email (verified change, AUTH-D17), Section (Student transfer, AUTH-D31) and membership registerNumber (AUTH-D29). `isActive` is removed (AUTH-D10) and there is no academicBatch in v1 (OWN-7.5).

#### Main flow
1. Actor opens permitted user record.
2. Backend verifies role, action permission, scope, and target user.
3. UI displays only fields actor may edit.
4. Actor submits changes.
5. Backend rechecks permission/scope and validates each field.
6. System updates permitted fields and updatedAt.
7. UI displays updated data.

#### Business rules
- User updates must not change role/organization scope unless actor has separate assignment permission (AUTH-F008).
- Student own profile update follows AUTH-F010, not admin User Management.
- Manager User Management Update follows AUTH-D12 (email change, password reset, reactivation and Department/Section reassignment restricted).
- Email change requires verification of the new address and revokes all sessions (AUTH-D13/D17); verification links are single-use and valid 24 hours (AUTH-D32).
- Avoid updating credential/MFA secrets through generic profile forms.

#### Validation/system/data
Validate field formats and role-specific constraints; apply server-side scope; prevent mass assignment of protected fields. Update only approved fields; concurrency behavior TBD.

#### Failure/edge
Foreign target, stale edit, duplicate email, concurrent update, scope transfer, inactive target.

#### Audit/privacy
RBAC identifies user updates as audit candidates. Record approved changed-field metadata without logging secrets.

#### Acceptance criteria
Unauthorized field changes rejected; user cannot elevate role or change tenant via ordinary profile edit; updates remain scoped; audit event behavior follows Module 15.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-031 | HOD updates user in department | Allowed fields updated | RBAC |
| AUTH-QA-032 | HOD updates user outside department | Denied | RBAC |
| AUTH-QA-033 | User submits role/collegeId in profile update | Protected field not changed | AUTH-D12 |
| AUTH-QA-034 | Duplicate email update | Rejected; normalized email must stay globally unique | AUTH-D17 |
| AUTH-QA-035 | Manager edits user | Permitted details only; restricted fields denied | AUTH-D12/D23 |

#### Unresolved
AUTH-D12, D16, D17; field-level edit matrix, concurrency.


#### Standard-template clarifications
- **Permissions/scope:** Enforce User Management V/C/U matrix; Manager Update conflict remains AUTH-D12. Self-profile updates are AUTH-F010.
- **UI behavior:** Editable fields, save/cancel behavior, change confirmation, and field visibility are TBD pending AUTH-D23.
- **System/data:** Apply field allow-list server-side; recheck target scope at save time; only update permitted fields and system timestamps.
- **Success result:** Approved fields persist and the displayed record reflects the saved version.
- **Alternate/failure:** Stale/concurrent edit, target moved out of scope, duplicate email, unsupported/protected field, and validation failure leave unauthorized fields unchanged.
- **Edge cases:** Bulk edit/mass assignment, role/scope changes submitted alongside ordinary profile edits, and update after user deactivation.

---

---

### AUTH-F008 — Assign/change role and organization scope

**Requirement status:** User schema/RBAC scope source-confirmed; workflow and authority TBD.  
**Specification status:** Product decisions AUTH-D01/AUTH-D13 adopted; session invalidation and active-membership resolution remain engineering requirements.  
**Primary actor:** Authorized administrator TBD.

**Supporting/system actor(s):** User Management service; Module 2 organization hierarchy; Module 15 audit subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Assign or change a user's role and college/department/section scope in a controlled administrative operation.

#### Preconditions
Actor has explicit assignment permission; target user and target organizational entities exist; Module 2 scope hierarchy is valid.

#### Entry point
User Management/account administration; exact route/control TBD.

#### Inputs
| Field | Source | Required | Validation |
|---|---|---|---|
| targetUserId | User.id | Yes | Target is in actor scope |
| role | User.role | Yes for role change | Approved role list; Finance Team enum decision |
| collegeId | User.collegeId | Role-dependent | Actor can assign target college |
| departmentId | User.departmentId | Role-dependent | Department belongs to college |
| sectionId | User.sectionId | Role-dependent | Section belongs to department |
| registerNumber | UserMembership.registerNumber | Optional | Unique per College when present; authorised staff only; audited (AUTH-D29) |

#### Main flow
1. Admin opens assignment workflow.
2. System checks assignment authority.
3. UI offers only roles/scopes the actor can assign.
4. Admin selects new role/scope.
5. Backend validates organizational hierarchy and actor scope.
6. System updates user assignment.
7. System applies approved session invalidation/effective-time policy.
8. Audit event is recorded according to Module 15.

#### Business rules
- Assignment cannot exceed actor's authority.
- HOD assignment is limited to their department/college.
- Manager cannot assign across permitted section scope unless approved.
- Student cannot assign role/scope.
- Role/scope change revokes the affected membership sessions (AUTH-D13); history is preserved (AUTH-D18).
- A Student has at most one active Department + Section per College; a transfer ends the old assignment and starts the new one, with history kept, audit and session revocation. HOD moves Students between Sections within the Department; SUPER_ADMIN moves Students between Departments or Colleges; MANAGER cannot reassign (AUTH-D31; ORG-D33 amended by OWN-7.7).
- Manager Section assignment is made by the HOD within the Department; FINANCE_TEAM has no Section-level permission (AUTH-D21, amended by OWN-7.11).
- Nobody can demote themselves (change their own membership to a lower role or remove their own role); the last active SUPER_ADMIN cannot lose SUPER_ADMIN through deactivation (AUTH-D35, OWN-13.5).

#### Validation/failure
Self-demotion (AUTH-V020); invalid role; role not in enum; department/college mismatch; section/department mismatch; actor unauthorized; target record stale. No partial assignment.

#### Data/state
Update the membership role and College/Department/Section scope (AUTH-D11); the source schema's single User.collegeId/departmentId/sectionId fields are replaced by membership records. There is no academicBatch in v1 (OWN-7.5).

#### Acceptance criteria
Assignment respects scope hierarchy; unauthorized actors cannot elevate roles or transfer users; session effect follows approved policy; historical user-owned records remain attributable.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-036 | SUPER_ADMIN assigns valid role | Allowed, including FINANCE_TEAM | AUTH-D01 |
| AUTH-QA-037 | HOD assigns user within own department | Student Section move and Manager Section assignment allowed within Department | AUTH-D31; OWN-7.11 |
| AUTH-QA-038 | HOD assigns user to foreign department | Denied | RBAC |
| AUTH-QA-039 | Manager attempts role escalation | Denied | RBAC |
| AUTH-QA-040 | Change role while session active | Affected membership sessions revoked | AUTH-D13 |
| AUTH-QA-078 | Actor tries to demote own role | Denied; no change | AUTH-D35 (OWN-13.5) |

#### Unresolved
AUTH-D01, D11, D12, D13, D18; authority matrix and assignment audit.


#### Standard-template clarifications
- **Permissions/scope:** Assignment permission must be separate from ordinary User Update; source does not specify who may assign every role/scope.
- **UI behavior:** Role/scope selectors and allowable choices are TBD; UI must not offer unauthorized options once policy is approved.
- **System/backend:** Validate role against canonical enum, college/department/section hierarchy, and actor's assignment authority.
- **Success result:** User role/scope is changed only after approved validation; session and historical-data effects follow AUTH-D13/D18.
- **Alternate/failure:** Invalid hierarchy, missing target entity, stale assignment, role enum conflict, or privilege escalation attempt must not partially update User.
- **Audit/privacy:** Role/scope changes are sensitive audit candidates; Module 15 defines exact event and metadata.

---

---

### AUTH-F009 — Change account status

#### Preconditions
- Actor is authenticated and has approved status-change authority for the target.
- Target User exists.
- The requested transition is approved in AUTH-D09/D10 and the canonical Module 17 state machine.

**Requirement status:** Status enum and `isActive` field source-confirmed; lifecycle behavior TBD.  
**Specification status:** Product decisions AUTH-D09/AUTH-D10/AUTH-D18/AUTH-D23 adopted; retention/restore details remain delegated to owner modules.  
**Primary actor:** SUPER_ADMIN (all accounts and memberships); HOD and MANAGER for Student memberships in their scope, MANAGER without reactivation (AUTH-D12/D28/D31). FINANCE_TEAM has no Student membership management and no Student detail, only College-level seat allocation/utilisation information (OWN-12.5).

**Supporting/system actor(s):** User Management service; session service; Module 17 state machine; Module 15 audit subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Apply a defined account lifecycle status change while preserving appropriate records and access controls.

#### Source data
`User.status`: INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED (AUTH-D09).  
`User.isActive`: removed; `status` is authoritative (AUTH-D10).  
`UserMembership.status`: PENDING, ACTIVE, SUSPENDED, ENDED (AUTH-D28).

#### Entry point
User Management; exact status action/control TBD.

#### Inputs
User or membership ID, requested status, and a reason (required for reactivation, restore and transfer actions, AUTH-D31; the schema needs a reason field).

#### Main flow
1. Authorized actor opens account status action.
2. System shows current status and approved transitions.
3. Actor selects target status and confirms if required.
4. Backend validates actor permission and transition.
5. System updates canonical status field (must be decided).
6. System applies session invalidation and downstream access policy.
7. Audit event recorded per Module 15.

#### Business rules
- Login/access behavior per status: AUTH-D09 (User) and AUTH-D28 (membership).
- `status` is authoritative; `isActive` is removed (AUTH-D10).
- Allowed transitions, reactivation, restore and transfer authority are defined in Section 12.1 (AUTH-D28/D31/D34). ENDED memberships cannot be reactivated. ARCHIVED is read-only and only SUPER_ADMIN restores it; a restored User returns to DEACTIVATED, and only SUPER_ADMIN reactivates a DEACTIVATED User (→ ACTIVE) as a separate, explicit step (AUTH-D34, OWN-13.4). Reactivating a Student needs a free seat: while none is available (College capacity, and the Department allocation where set, counting active seats plus pending-invitation reservations — SUB-D24, OWN-15.2) it is rejected with HTTP 409 `SEAT_CAPACITY_EXCEEDED` and nothing changes; it succeeds once a seat becomes available (AUTH-D34, amended by OWN-15.3).
- Nobody can suspend, deactivate or archive their own User or membership; the last active SUPER_ADMIN cannot be deactivated. The check is made in the same transaction as the change, so concurrent requests cannot leave no active SUPER_ADMIN (AUTH-D35, OWN-13.5).
- Seat effects: SUSPENDED keeps the seat; reactivation from SUSPENDED consumes no extra seat; deactivation/archival/ENDED releases it exactly once (SUB-D19, amended by OWN-7.2); reactivation of a DEACTIVATED Student consumes a seat again and needs a free one (OWN-15.3).
- Every status change is audited with reason and revokes the affected sessions (AUTH-D13/D31); account activation/deactivation is a fail-closed audit event (OWN-3.1).
- Account status must not delete academic/financial/audit history without an explicit retention policy.

#### Validation/system/data
Reject unknown status and unauthorized transitions. Data update and session effects follow Section 12.1 and AUTH-D13; Module 17 records the canonical state machine.

| Validation ID | Condition | Expected behavior | Trace |
|---|---|---|---|
| AUTH-V020 | Actor targets their own User or membership with suspend, deactivate, archive or demote | Reject; no change; denial audited | AUTH-D35 (OWN-13.5) |
| AUTH-V021 | Deactivation would leave no active SUPER_ADMIN | Reject with HTTP 409; no change | AUTH-D35 (OWN-13.5) |
| AUTH-V022 | Non-SUPER_ADMIN reactivates a DEACTIVATED User, or a restore targets a status other than DEACTIVATED | Reject; no change | AUTH-D34 (OWN-13.4) |
| AUTH-V023 | Reactivation of a DEACTIVATED Student while no seat is available (College capacity or Department allocation, active + pending reservations) | Reject with HTTP 409 `SEAT_CAPACITY_EXCEEDED`; User stays DEACTIVATED; no seat consumed; allowed once a seat is free | AUTH-D34; SUB-D24 (OWN-15.2) (added by OWN-15.3, 2026-11-23) |

#### Success/failure/edge
Repeated same-status action; concurrent status change; active sessions; archived user restoration; user owns historical submissions/certificates.

#### Acceptance criteria
Only approved status transitions are available; account access follows approved state matrix; session effects are consistent; history remains retained per approved policy.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-041 | Change ACTIVE to SUSPENDED | SUSPENDED; login blocked; all sessions revoked; Student seat kept | AUTH-D09/D13/D31 |
| AUTH-QA-042 | Suspended account requests login | Denied; no session | AUTH-D09 |
| AUTH-QA-043 | isActive field removed | Only status governs lifecycle | AUTH-D10 |
| AUTH-QA-044 | Archive user with historical data | History preserved and attributable | AUTH-D18/D24 |
| AUTH-QA-079 | Reactivate a DEACTIVATED User | SUPER_ADMIN only → ACTIVE; HOD/MANAGER/FINANCE_TEAM denied | AUTH-D34 (OWN-13.4) |
| AUTH-QA-080 | Restore an ARCHIVED User | Returns to DEACTIVATED, not ACTIVE; separate reactivation needed | AUTH-D34 (OWN-13.4) |
| AUTH-QA-081 | Actor suspends/deactivates/archives self | Denied; no change | AUTH-D35 (OWN-13.5) |
| AUTH-QA-082 | Deactivate the last active SUPER_ADMIN | Rejected (409), including concurrent cross-deactivation | AUTH-D35 (OWN-13.5) |
| AUTH-QA-087 | Reactivate a DEACTIVATED Student with no free seat | 409 `SEAT_CAPACITY_EXCEEDED`; succeeds after a seat is freed | AUTH-D34 (OWN-15.3) |

#### Unresolved
FINANCE_TEAM authority over Student memberships is decided: none (OWN-12.5). Reactivation of a DEACTIVATED account and the target status of an ARCHIVED-account restore are decided by AUTH-D34 (OWN-13.4). Reactivating a DEACTIVATED Student when the College or Department has no free seat is decided: rejected with HTTP 409 `SEAT_CAPACITY_EXCEEDED` until a seat is available (AUTH-D34, amended by OWN-15.3; AUTH-V023).


#### Standard-template clarifications
- **Permissions/scope:** Account and membership status authority is defined by AUTH-D12/D28/D31 (Section 12.1); FINANCE_TEAM has no Student membership authority (OWN-12.5).
- **UI behavior:** Status controls, confirmation and reason capture are UI design; a reason is mandatory for reactivation, restore and transfer (AUTH-D31).
- **System/data:** Validate transition against Section 12.1 and the Module 17 canonical state machine; `status` is authoritative (AUTH-D10).
- **Success result:** User status and session/access effects reflect the approved transition.
- **Alternate/failure:** Invalid transition, already-in-target-state, concurrent status change, or missing reason (if required) does not produce partial state.
- **Edge cases:** Last active SUPER_ADMIN and own account are blocked (AUTH-D35, OWN-13.5); active sessions; status change during login/refresh.

---

---

### AUTH-F010 — View/update own profile and settings

> **Decided 28 Nov 2026 (OWN-16.37):** SUPER_ADMIN gets the same own profile page as other roles; full name is required, 1–100 characters after trimming.

#### Preconditions
- User is authenticated and the account is available under the approved status policy.
- Self-service field permissions and profile settings have been approved.

**Requirement status:** Profile & Settings page mapping and RBAC permission labels source-confirmed; field rules TBD.  
**Specification status:** Detailed draft; decision required.  
**Primary actor:** FINANCE_TEAM, HOD, MANAGER, STUDENT; SUPER_ADMIN availability TBD.

**Supporting/system actor(s):** Profile service; authentication/authorization subsystem; Module 15 audit subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Allow a user to view and update only the profile/settings fields approved for self-service.

#### Entry point
Profile & Settings page listed for Finance Team, HOD, Manager, Student. SUPER_ADMIN profile page is not explicitly mapped.

#### Inputs
User identity from authenticated context; self-editable fields are defined by AUTH-D16 (full name, email with verification, phone, photo, password). There is no academicBatch in v1 (OWN-7.5).

#### Main flow
1. User opens Profile & Settings.
2. System loads own user profile and permitted settings.
3. UI displays editable/read-only fields per role policy.
4. User submits changes.
5. Backend verifies ownership and validates allowed fields.
6. System saves approved fields and displays updated profile.

#### Business rules
- Student profile data is owner-scoped.
- Profile editing does not grant role or organization-scope editing.
- Email change, verification, password, MFA, and session settings are handled by separate approved workflows.
- Profile page mapping references User, RefreshSession, AuditLog but does not prove all three are displayed.

#### Validation/data
Field format, requiredness, uniqueness, editability, and confirmation are TBD. No cross-user updates. No role/scope fields editable through self-service unless separately approved.

#### Failure/edge
Stale session; account changed by admin; duplicate email; unsupported field; concurrent update.

#### Audit/privacy
Profile update audit is a candidate event under RBAC; final event catalog Module 15. Do not expose credentials or private session data.

#### Acceptance criteria
User can view own permitted fields; cannot view/edit another user; role/scope cannot be changed through self-service; fields follow approved edit policy.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-045 | Student views own profile | Own permitted fields | RBAC |
| AUTH-QA-046 | Student requests another user profile | Denied | RBAC ownership |
| AUTH-QA-047 | Profile update changes role/department | Rejected/ignored | AUTH-D16 |
| AUTH-QA-048 | Email update | Applies after verification; unique; all sessions revoked | AUTH-D13/D16/D17 |

#### Unresolved
AUTH-D16, D17; role-specific profile fields and Super Admin profile access.


#### Standard-template clarifications
- **Permissions/scope:** RBAC Profile & Settings is V/U for SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER; Student V/U OWN. Page mapping does not explicitly list a Super Admin Profile & Settings screen.
- **UI behavior:** Profile fields, settings controls, edit/save/cancel, and exact messages are TBD.
- **System/data:** Use authenticated user identity for self-service; ignore/reject client-supplied target user IDs and protected role/scope fields.
- **Success result:** Only approved self-editable fields change.
- **Alternate/failure:** Email conflict/verification, stale session, changed-by-admin conflict, and unsupported fields follow approved policies.
- **Edge cases:** Student has no optional scope values; user role changes while profile is open; profile email used as login identifier (AUTH-D03/D17).

---

---

### AUTH-F011 — Credential setup, change, recovery, and verification

#### Preconditions
- The relevant credential setup/change/recovery/verification workflow has been approved (AUTH-D03–D06).
- The actor has valid identity/recovery proof for the selected operation, subject to the approved workflow.

**Requirement status:** User.email/passwordHash schema fields source-confirmed; target workflow approved by Product Owner.  
**Specification status:** Approved target (AUTH-D05/D06/D13/D26/D32; OWN-2.1, OWN-7.3, OWN-7.13). Session 12 resolutions applied: email transport Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a); accepting the invitation sent to the exact normalised address counts as email verification; no second verification (OWN-12.4).  
**Primary actor:** User for own credential; a second active SUPER_ADMIN for SUPER_ADMIN recovery. No staff-managed password resets in v1 (OWN-7.3).

**Supporting/system actor(s):** Credential/authentication service; Module 13 notification delivery if approved.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Support approved account credential creation, change, and recovery without exposing or mishandling credential secrets.

#### Evidence
Schema contains `email` and `passwordHash`. This does not confirm password-based authentication, email verification, reset tokens, invitation links, or password policy.

#### Entry points
Not mapped in supplied sources. Possible UI locations are recommendations only: login/recovery and Profile & Settings.

#### Inputs
Invitation token (single-use, 7 days) and new password for first credential setup (AUTH-D26); email-verification token (single-use, 24 hours; resend invalidates the previous one, AUTH-D32); password-reset token (single-use, 15 minutes, AUTH-D06); current password for a change; for SUPER_ADMIN recovery, the approving SUPER_ADMIN identity (AUTH-D32).

#### Main flow
1. **First credential setup (AUTH-D26):** the invited user opens the single-use activation link (valid 7 days), sets a password meeting AUTH-D06, and the account becomes ACTIVE. An expired, revoked or reused link is rejected without state change. Because the invitation was sent to the exact normalised address, acceptance also verifies the email; no second verification is sent (OWN-12.4).
2. **Email verification (AUTH-D05/D32, OWN-12.4):** required for every user. For an invited address it is satisfied by invitation acceptance. The separate 24-hour single-use verification link (resend invalidates the previous link) is used only when a user changes their email address; the new address applies only after verification. Unverified staff cannot log in (backend-enforced). Verification does not by itself activate a PENDING/INVITED account.
3. **Password change:** requires current-password verification; revokes all sessions (AUTH-D13).
4. **Password recovery:** via verified email only; reset token single-use, 15 minutes; anti-enumeration responses (AUTH-D06); revokes all sessions.
5. **SUPER_ADMIN recovery (AUTH-D32):** only through another active SUPER_ADMIN, audited (requester, approver, time, outcome); no unaudited direct reset; no privilege change; email notice afterwards.
6. Tokens are securely generated, stored only as hashes and never logged.

#### Business/validation rules
Password policy, lockout and reset-token rules: AUTH-D06. Verification and recovery: AUTH-D05/D32. Invitation: AUTH-D26. These are Product Owner decisions, not source-confirmed facts.

#### System/data
`passwordHash` is schema-level storage representation; plaintext credentials must not be stored or returned. Any credential changes should be handled by the approved auth mechanism, not generic User Management update.

#### Failure/edge
Expired/used reset token, account enumeration, recovery delivery failure, concurrent password reset, compromised account, credential change during active sessions.

#### Audit/privacy
Credential/security events are audited per AUTH-D15; SUPER_ADMIN recovery records requester, approver, time and outcome (AUTH-D32). Never log plaintext credentials, invitation/verification/reset tokens, or authentication secrets.

#### Acceptance criteria
Credential workflows exist only after their method/policy is approved; secrets are protected; invalid/expired recovery proof cannot change credentials; session effect follows approved policy.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-049 | Credential setup for new user | Password set through single-use 7-day invitation link; account ACTIVE | AUTH-D26 |
| AUTH-QA-050 | Recovery with invalid/expired token | No credential change | AUTH-D05/D06 |
| AUTH-QA-051 | Password/credential changed | All prior sessions revoked | AUTH-D13 |
| AUTH-QA-052 | Recovery request for unknown email | Generic response; account existence not disclosed | AUTH-D05/D06 |

#### Unresolved
None at product level: email transport (OWN-12.3/12.3a) and invitation-as-verification (OWN-12.4) are decided.


#### Standard-template clarifications
- **Permissions/scope:** User credential operations apply only to the account owner unless an approved administrator-assisted reset policy grants a scoped exception.
- **UI behavior:** Set-password, change-password, verification, recovery request, and recovery completion screens/routes are not source-mapped.
- **System/data:** Credential secrets are handled by the approved credential service; passwordHash is not returned or logged. Token storage, expiry, one-time use, and rate limiting are AUTH-D05/D06.
- **Success result:** Credential state changes only after valid proof; account/session behavior follows AUTH-D13.
- **Alternate/failure:** Invalid/expired/reused recovery proof, unknown account, rate limit, and notification delivery failure are policy-gated.
- **Edge cases:** Recovery request races, credential reset while session active, and account status change during recovery.

---

---

### AUTH-F012 — MFA enrollment, challenge, and recovery

> **Decided 28 Nov 2026 (OWN-16.1):** if no other active SUPER_ADMIN exists to reset MFA (OWN-15.4), a documented break-glass procedure applies: the CTO and CPO jointly verify identity offline; MFA is reset with direct database access under audit; an incident is recorded.

#### Preconditions
- The account holder is authenticated with email + password (AUTH-F001) and the account is ACTIVE.
- MFA is mandatory for every User with an active SUPER_ADMIN or FINANCE_TEAM role and must be enforced before go-live, i.e. before any real College or real Student data (AUTH-D07, amended by OWN-13.20).

**Requirement status:** MFA fields source-confirmed; workflow approved by OWN-13.20 (23 Nov 2026).
**Specification status:** Approved target (AUTH-D07, amended by OWN-13.20 and OWN-15.4): authenticator-app (TOTP) MFA with 10 single-use hashed recovery codes, an audited reset by another SUPER_ADMIN, and backend enforcement. Secret storage, TOTP parameters and recovery-code format are Security design.

**Primary actor(s):** Account holder (own factor). MFA is mandatory for SUPER_ADMIN and FINANCE_TEAM, recommended (not enforced) for HOD and MANAGER; STUDENT keeps the standard password baseline (AUTH-D07).
**Supporting/system actor(s):** Authentication/MFA service; security/audit subsystem (Module 15).
**Priority:** Required before go-live (OWN-13.20).

#### Purpose/outcome
Protect privileged accounts with a second factor: enrol an authenticator app (TOTP), challenge it at every sign-in, and allow controlled recovery through single-use recovery codes.

#### Evidence
User schema includes `mfaEnabled` and `mfaSecret`. The source does not define the method; OWN-13.20 sets it to authenticator-app TOTP with secure recovery codes. No recovery-code field exists in the source schema (Section 11.6).

#### Actors/entry
- Enrolment: at sign-in, when a mandatory-MFA account has no enrolled factor; and from Profile & Settings / Security for any eligible user. Exact screens are UI design.
- Challenge: at sign-in (AUTH-F001 step 7) for every account with MFA enrolled.

#### Inputs
| Input | Type | Required | Validation |
|---|---|---|---|
| TOTP enrolment code | 6-digit code from the authenticator app | Yes, to complete enrolment | Must verify against the newly generated secret before MFA is enabled |
| TOTP challenge code | 6-digit code | Yes at sign-in when MFA is enrolled | Verified server-side; failures count toward AUTH-D06 lockout/rate limits |
| Recovery code | Single-use code issued at enrolment (10 per user, OWN-15.4) | Alternative to the TOTP code | Valid, unused and belonging to the account; consumed on success |
| MFA reset request (OWN-15.4) | Target User and reason | Submitted by another active SUPER_ADMIN | Actor is an active, MFA-verified SUPER_ADMIN other than the target; reason required |

#### Main flow
1. **Enrolment.** The backend generates a TOTP secret, shows it once (QR code / key) and asks for a current code. Only after the code verifies does it set `mfaEnabled=true`, store the secret protected, and issue a set of recovery codes shown once to the user.
2. **Challenge.** After a valid password, an account with MFA enrolled must pass the TOTP or recovery-code challenge before any session is issued.
3. **Backend enforcement.** For SUPER_ADMIN and FINANCE_TEAM, the backend issues no full session and allows no protected operation until enrolment is complete and, afterwards, until the challenge succeeds. Hiding UI controls is not enforcement; direct API calls are denied.
4. **Recovery.** A valid unused recovery code may replace a TOTP code once; it is consumed on use. Each user holds **10 single-use recovery codes**, shown once and stored only as hashes (OWN-15.4).
5. **Reset by another SUPER_ADMIN (OWN-15.4).** When an administrator has lost the authenticator, another active SUPER_ADMIN resets that User's authenticator access through an audited recovery process with a reason: the TOTP enrolment is removed, unused recovery codes are revoked and the User's sessions are revoked. The User must re-enrol (step 1) at the next sign-in before any session is issued. Nobody can reset their own factor this way.
6. **Device replacement.** An enrolled, MFA-verified user may replace the authenticator device by re-enrolling; the old secret stops working once the new one is verified.
7. Every enrolment, challenge failure, recovery-code use, recovery/reset and device replacement is audited without secret material (AUTH-D15, OWN-15.4).

#### Validation and feedback
| Validation | Condition | Expected behavior | Feedback |
|---|---|---|---|
| MFA-V001 | Mandatory-MFA account (SUPER_ADMIN/FINANCE_TEAM) has no enrolled factor | No full session; only the enrolment step is reachable; other API calls denied | Prompt to set up the authenticator app |
| MFA-V002 | Invalid challenge or enrolment code | Reject; do not mark MFA enabled; count toward AUTH-D06 lockout/rate limits | Generic MFA failure; exact copy is UI design |
| MFA-V003 | Recovery code invalid, already used or not the account's | Reject; no session | Generic MFA failure |
| MFA-V004 | MFA secret missing/malformed or cannot be safely stored | Do not complete enrolment | Generic error; technical handling per Module 18 |
| MFA-V005 | Attempt to disable MFA on a mandatory-MFA account | Reject | MFA is required for this role (OWN-13.20) |
| MFA-V006 | MFA reset requested by the target User themselves, by a non-SUPER_ADMIN, by a SUPER_ADMIN who is not active and MFA-verified, or without a reason | Reject; no change; denial audited | Not permitted (added by OWN-15.4, 2026-11-23) |
| MFA-V007 | Sign-in after an MFA reset | No full session until TOTP re-enrolment completes; revoked recovery codes rejected | Prompt to set up the authenticator app (added by OWN-15.4, 2026-11-23) |

#### Flow
Decided by OWN-13.20: mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live; method authenticator-app TOTP; recovery through secure recovery codes; backend enforcement. Decided by OWN-15.4: 10 single-use recovery codes per user, shown once and stored hashed; lost-authenticator reset by another active SUPER_ADMIN through an audited recovery process, followed by re-enrolment; recovery, code use, reset and device-replacement events audited. Still to be designed by Security: TOTP parameters and clock tolerance, format of recovery codes, secret encryption, regeneration of recovery codes.

#### Rules/data
- `mfaEnabled` boolean and `mfaSecret` field exist; `mfaEnabled` becomes true only after a verified enrolment code.
- Recovery codes are single-use, shown once and stored only as hashes; 10 per user (OWN-13.20, OWN-15.4); the target schema needs a recovery-code store.
- An MFA reset removes the TOTP enrolment (`mfaEnabled=false`, secret cleared), revokes unused recovery codes and sessions, and records who reset it and when (reason in the audit event); only another active SUPER_ADMIN can perform it (OWN-15.4).
- No secret or recovery code is displayed after enrolment, returned by an API or logged.
- MFA is a property of the global User identity: a User holding any active SUPER_ADMIN or FINANCE_TEAM role must use it.
- MFA should not be treated as enabled merely because the schema fields exist.

#### Failure/edge
Invalid challenge, reused recovery code, lost factor (reset by another SUPER_ADMIN, then re-enrolment — OWN-15.4), self-reset attempt, a sole SUPER_ADMIN losing the factor (no other SUPER_ADMIN can reset it), MFA setup interrupted (no partial enablement), secret leakage, role change granting SUPER_ADMIN/FINANCE_TEAM to a User without MFA (enrolment required at next sign-in).

#### Acceptance criteria
SUPER_ADMIN and FINANCE_TEAM cannot obtain a session or call protected APIs without completed TOTP enrolment and a successful challenge; secret material and recovery codes are protected and never exposed; invalid proof cannot complete challenge or enrolment; each recovery code works once.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-053 | MFA enrollment | TOTP enrolment completes only after a valid code; recovery codes shown once | AUTH-D07 (OWN-13.20) |
| AUTH-QA-054 | Invalid MFA challenge | Denied; no session | AUTH-D07 (OWN-13.20) |
| AUTH-QA-055 | Lost MFA factor | Recovery code accepted once; otherwise denied | AUTH-D07 (OWN-13.20) |
| AUTH-QA-056 | MFA secret returned/logged | Must not expose | AUTH-D07 |
| AUTH-QA-076 | SUPER_ADMIN/FINANCE_TEAM without MFA signs in | Forced to enrol; no full session until done | AUTH-D07 (OWN-13.20) |
| AUTH-QA-077 | Direct API call before MFA completes | Denied (backend enforcement) | AUTH-D07 (OWN-13.20) |
| AUTH-QA-084 | Recovery code reused | Second use rejected | AUTH-D07 (OWN-13.20) |
| AUTH-QA-085 | HOD/MANAGER/STUDENT sign-in | MFA not forced | AUTH-D07 |
| AUTH-QA-086 | MFA events audited | Audited; no secret or recovery code in audit | AUTH-D07/D15 |
| AUTH-QA-088 | Lost authenticator reset by another SUPER_ADMIN | Reset audited with reason; user re-enrols; self-reset denied | AUTH-D07 (OWN-15.4) |
| AUTH-QA-089 | 10 recovery codes; device replacement | 10 hashed single-use codes; device replacement audited | AUTH-D07 (OWN-15.4) |

#### Unresolved
Reset of a lost factor is decided: another active SUPER_ADMIN resets it through an audited recovery process and the user re-enrols; 10 recovery codes per user (AUTH-D07, amended by OWN-15.4). TOTP parameters, recovery-code format/regeneration and secret encryption are Security design.


#### Standard-template clarifications
- **Permissions/scope:** Each account holder manages only their own factor; the only exception is the audited reset of another user's authenticator access by a different active SUPER_ADMIN (OWN-15.4). MFA is mandatory for SUPER_ADMIN and FINANCE_TEAM (OWN-13.20); no administrator can read another user's secret or recovery codes.
- **UI behavior:** Enrolment (QR code/key), challenge and recovery-code screens are UI design; raw secret and recovery codes are shown only once at enrolment.
- **System/data:** Validate proof and update MFA state only after enrolment verification; enforce MFA in the backend for every session issuance and protected request of a mandatory-MFA account.
- **Success result:** MFA enabled after verified enrolment; sign-in succeeds only after a valid TOTP or unused recovery code.
- **Alternate/failure:** Invalid proof, interrupted enrolment, reused recovery code or disabling MFA on a mandatory account must not bypass the policy.
- **Edge cases:** MFA setup in multiple tabs, factor change during an active session, a role change that makes MFA mandatory, and loss of both factor and recovery codes (reset by another SUPER_ADMIN, then re-enrolment — OWN-15.4).

---

---

### AUTH-F013 — View/manage sessions

> **Decided 28 Nov 2026 (OWN-16.37(c)):** each user sees their own active sessions (device, last used) and can sign them out; nobody sees another user's sessions.
> **Confirmed 28 Nov 2026 (OWN-17.13):** the SUPER_ADMIN "Security / Sessions" page shows only the SUPER_ADMIN's own sessions. To end another user's sessions, SUPER_ADMIN suspends or deactivates that account, which revokes them.

#### Preconditions
- Actor is authenticated.
- Session visibility/revocation permissions and scope are approved (AUTH-D19/AUTH-D08).
- Target session exists if a detail/revoke action is requested.

**Requirement status:** Security / Sessions page and RefreshSession entity source-confirmed; actions/actors partly TBD.  
**Specification status:** Detailed draft; decision required.

**Primary actor(s):** SUPER_ADMIN; self-service user access is TBD.
**Supporting/system actor(s):** Session service; authentication subsystem; Module 15 audit subsystem.
**Priority:** TBD (not agreed).

#### Purpose/outcome
Allow authorized actor(s) to inspect and/or terminate sessions under an approved policy.

#### Actors/entry
- Source-confirmed: SUPER_ADMIN Security / Sessions page.
- Profile & Settings maps RefreshSession for Finance Team, HOD, Manager, Student.
- Whether end users can see/revoke their sessions is not specified.
- RBAC does not provide a specific Security / Sessions permission matrix.

#### Inputs
Session ID, target user ID, status/time filters (all UI fields TBD).

#### Main flow
1. Authorized actor opens Security / Sessions.
2. System determines permitted session scope.
3. System returns permitted session metadata only.
4. Actor selects a session termination action if authorized.
5. System applies approved revocation policy.
6. UI reflects resulting session state.

#### Business rules
- RefreshSession fields: id, userId, tokenHash, expiresAt, isRevoked, isImpersonation, actorId, createdAt, updatedAt.
- SUPER_ADMIN global visibility is suggested by platform page mapping, but exact session action permissions are TBD.
- Other roles should not be assumed to inspect all sessions; own-session access requires explicit decision.
- tokenHash and token material must never be displayed.
- Session revoke effects and race handling are TBD (AUTH-D08).

#### Validation/data
Validate session ID and actor scope; never accept arbitrary target user ID without authorization. Revoke semantics are TBD.

#### Failure/edge
Expired session; already revoked; target user outside scope; current session revocation; active impersonation session; account status changed.

#### Audit/privacy
Session viewing/revocation audit policy TBD; revoke events are sensitive. Do not log/display tokenHash.

#### Acceptance criteria
Only authorized session metadata is exposed; unauthorized session termination is denied; revoked sessions cannot be used under approved policy; token material remains secret.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-057 | SUPER_ADMIN opens Security / Sessions | View follows approved global policy | Page mapping |
| AUTH-QA-058 | User attempts to view another user's session | Denied; own sessions only | AUTH-D19 |
| AUTH-QA-059 | User revokes individual session | Selected session revoked; others remain | AUTH-D08/D19 |
| AUTH-QA-060 | API response exposes tokenHash | Must not expose | Schema/security |

#### Unresolved
AUTH-D08, D13, D15; admin/end-user session permissions and display fields.


#### Standard-template clarifications
- **Permissions/scope:** SUPER_ADMIN Security / Sessions page is mapped. Self-session listing/revocation and access by other roles are TBD; do not assume broad session visibility.
- **UI behavior:** Session list columns, device/client metadata, revoke action, confirmation, and empty/loading states are not mapped.
- **System/data:** Return only permitted metadata; never return tokenHash or raw token. Revoke only a session within actor scope and follow AUTH-D08.
- **Success result:** Authorized session action is reflected; a revoked session cannot be used under the approved session policy.
- **Alternate/failure:** Already expired/revoked session, target out of scope, current-session revoke, concurrent revoke, or stale session list.
- **Edge cases:** Impersonation session, account deletion/status change, and user has multiple active sessions.

---

---

### AUTH-F014 — Audit authentication/account/security actions

#### Preconditions
- An authentication/account/security event occurs.
- Module 15 defines whether the event is required to be recorded, its event taxonomy, and its criticality.

**Requirement status:** AUTH-D15 adopts authentication/account/security event scope; AUD-D02/D03 adopt coverage and classified-failure policy; AUD-D04 adopts actor/subject/target separation; AUD-D06 adopts strict per-event metadata allowlist/default deny. Exact event taxonomy belongs to AUD-D13; subject-context key/encoding and shared envelope remain AUD-D17.  
**Specification status:** Detailed draft; Module 15 dependency.

**Primary actor(s):** System event producer; authorized audit reader as defined by RBAC/Module 15.
**Supporting/system actor(s):** Audit subsystem; protected user/account/session modules.
**Priority:** Must-have traceability principle where RBAC requires audit; event catalog remains TBD.

#### Purpose/outcome
Provide traceability for user/account/security changes and selected authentication events.

#### Evidence
AuditLog schema fields: id, action, actorId, targetId, targetType, metadata, ipAddress, userAgent, createdAt. RBAC lists user creation/update/deletion and role/access changes among audit candidates. RBAC describes audit information including actor/user, action, resource, resource ID, timestamp, result/status, and context; exact implementation must follow schema/Module 15.

#### Actors/entry
System event trigger; audit readers per RBAC:
- SUPER_ADMIN: view.
- FINANCE_TEAM/HOD/MANAGER: view with scope restrictions (`*`).
- STUDENT: no Audit Logs page permission.
Audit visibility and record-level filtering are Module 15.

#### Inputs/event data
Event name, actual initiating actor, optional impersonated subject, affected target, allowlisted metadata, IP/user-agent, and timestamp. actorId remains the authenticated administrator during impersonation; the subject is separate event context and the affected resource remains targetId/targetType. No subjectId column is added; any subject attribute must be explicitly allowed for that event under AUD-D06, while its exact key/encoding follows AUD-D17.

#### Validation and feedback
- Validate actor/target/event fields under Module 15. During impersonation, preserve the actual administrator as actorId, record the represented user separately in approved context, and identify the affected resource independently (AUD-D04).
- Apply the strict AUD-D06 per-event allowlist/default-deny rule; unknown, malformed or unapproved fields must not persist. Never include raw request bodies or prohibited credentials/secrets in event metadata; exact reject-versus-omit behavior follows AUD-D17.
- Missing context, event write failure, and redaction failure follow Module 15 criticality/retry policy.

#### Main flow
1. Sensitive auth/account/security operation occurs.
2. System applies the AUD-D02 central baseline and Module 1 owner catalogue; successful required actions are audited and failures follow AUD-D03/AUTH-D15.
3. System writes the event with permitted context.
4. Authorized audit reader can query the event through Module 15 controls.

#### Business rules
- User create/update/delete and role/access changes are audit candidates (RBAC).
- Failed login is mandatory under AUTH-D15/AUD-D03; other failure conditions are audited only when explicitly classified by the owner module.
- Audit metadata must not contain passwords/passwordHash, access/refresh tokens/tokenHash, MFA secrets, recovery codes/secrets, raw credential payloads, or other prohibited secret material. Only event-specific allowlisted attributes may persist; personal data is minimized under AUD-D06.
- AUTH-D15 event scope, AUD-D03 classified-failure coverage, and AUD-D06 strict per-event allowlist/default-deny storage policy are adopted. Event taxonomy (AUD-D13), subject key/envelope encoding (AUD-D17), viewer masking (AUD-D16), retention and immutability remain governed by their Module 15 decisions.

#### System/data
AuditLog record creation per approved Module 15 policy. This module does not define audit UI, export, retention, or purge.

#### Failure/edge
Audit write failure, duplicate event, missing actor (system action), privacy redaction, multi-step partial action. Shared audit failure policy is TBD.

#### Acceptance criteria
Approved sensitive events are traceable; actorId identifies the actual initiating principal; during impersonation the represented subject is separate from actorId and the affected resource is separately targeted; sensitive values are excluded; readers see only permitted audit scope.

#### QA
| Test ID | Scenario | Expected result | Trace |
|---|---|---|---|
| AUTH-QA-061 | User role/access change | Event recorded if required by Module 15 | RBAC audit candidates |
| AUTH-QA-062 | Audit metadata includes credential secret | Must be redacted/excluded | Security |
| AUTH-QA-063 | HOD requests out-of-scope audit record | Denied | RBAC scope |
| AUTH-QA-064 | Audit write fails during operation | Fail-closed for privileged/security-sensitive events; durable retry for ordinary events | OWN-3.1 |

#### Unresolved
AUTH-D15; Module 15 event catalog, retention, audit-failure policy.


#### Standard-template clarifications
- **Permissions/scope:** RBAC audit-reader matrix is scoped; exact visibility/query action belongs to Module 15.
- **UI behavior:** Module 1 produces events; audit page, filters, exports, and detail UI are Module 15, not defined here.
- **System/data:** Write approved events with actual actor and target; for impersonation, preserve the represented subject separately only when the event-specific AUD-D06 allowlist permits it, without adding a subjectId column. Exact subject key/envelope encoding is AUD-D17; taxonomy is AUD-D13.
- **Success result:** Approved event is recorded and visible only to permitted readers.
- **Alternate/failure:** Audit write failure, unavailable event context, system actor, or redaction failure follows Module 15 policy.
- **Edge cases:** Failed auth attempts before principal establishment; actor and subject are the same or different; account deleted/archived; impersonation events and actions; target resource distinct from impersonated subject.

---

---

### AUTH-F015 — Impersonation session handling

> **v1 scope (OWN-13.20, 2026-11-23):** **No login-as-another-user (impersonation) functionality is built in v1.** No endpoint, UI control or session may set `isImpersonation=true`; any such request is rejected. AUTH-D14 is narrowed: the concept stays approved for a later version, and the content below is retained as the decision-gated draft for that version.

#### Preconditions
- AUTH-D14 approves the impersonation concept for SUPER_ADMIN with a reason, audit logging, and restricted actions. The detailed permission/action matrix, target scope, disclosure, session linkage, and termination mechanics remain pending; do not implement the workflow until those technical controls are approved, and not in v1 (OWN-13.20).

**Requirement status:** Impersonation concept approved under AUTH-D14 for a later version; not built in v1 (OWN-13.20).  
**Specification status:** Out of v1 scope; decision-gated technical draft for a later version, not implementation-ready until AUTH-D14 controls are specified and security-reviewed.

**Primary actor(s):** SUPER_ADMIN (concept approved by AUTH-D14); exact permission boundaries and eligible target scope remain pending.
**Supporting/system actor(s):** Session/authentication service; audit/security subsystem if feature approved.
**Priority:** Not in v1 (OWN-13.20); later-version release remains subject to product/engineering planning.

#### Evidence
RefreshSession includes `isImpersonation` and `actorId`. These fields alone do not prove impersonation is supported or enabled.

#### Purpose/outcome
Establish a controlled session in which the authorized SUPER_ADMIN operates in the context of a target user while preserving the original administrator as the actor. Per AUD-D04, the represented user is a separate subject in audit event context; the resource affected by actions remains the target.

#### Actors/entry
No source-defined actor roles, UI, or entry point. SUPER_ADMIN impersonation must not be assumed.

#### Inputs
Actor identity, target user, reason, scope, and session metadata would be required if feature is approved; all are TBD.

#### Main flow
AUTH-D14 approves the concept but does not provide a complete implementation flow. A reviewed technical flow must still define actor authorization, target/scope selection, reason capture, allowed-action enforcement, session establishment, visible disclosure, actor/subject/session linkage, audit, expiry, termination, and revocation. No implementation-ready flow is approved yet.

#### Validation and feedback
- If the actor is not an authorized SUPER_ADMIN, or required reason/scope/action checks fail, reject the request and do not create an impersonation session.
- AUTH-D14 concept approval does not waive the remaining technical controls; all actor/target/scope/session checks, disclosure, termination and failure feedback must be specified and security-reviewed before implementation.

#### Required decisions before specification
- Allowed action list and restricted operations.
- Exact target scope and cross-membership behavior.
- Reason capture/retention and any additional approval requirement.
- Visible acting-as disclosure to the administrator and any target notice.
- Audit event/context mapping under AUD-D04/D06/D17/D19.
- Session separation, expiry, refresh and revocation behavior.
- Termination, forced termination and recovery behavior.

#### Data/privacy
RefreshSession.isImpersonation/actorId fields do not grant permission by themselves. AUTH-D14 keeps the initiating SUPER_ADMIN as the actor; AUD-D04 requires the impersonated identity to be separate subject context in audit events and the affected resource to remain an independent target. No AuditLog subjectId column is added. Any subject field must be explicitly allowlisted for that event under AUD-D06; exact key/envelope encoding follows AUD-D17; session-to-audit linkage follows AUD-D19.

#### Acceptance/QA
v1 acceptance: no impersonation entry point exists and no session is created with `isImpersonation=true` (AUTH-QA-083). No later-version acceptance criteria can be approved until the remaining AUTH-D14 technical controls are specified and security-reviewed; the deferred tests must verify the AUD-D04 actor/subject/target distinction. See AUTH-QA-067, AUTH-QA-068 and AUTH-QA-083 in [QA-TEST-CASES.md](./QA-TEST-CASES.md).

#### Unresolved
None for v1 (not built, OWN-13.20). For a later version: AUTH-D14 technical controls and Security review; AUD-D04 actor/subject/target event attribution; AUD-D06 strict per-event metadata allowlist; AUD-D17 key/envelope encoding; AUD-D19 session linkage.


#### Standard-template clarifications
- **Permissions/scope:** AUTH-D14 approves SUPER_ADMIN impersonation as a concept. The exact allowed-action list, target scope, and enforcement checks remain security/technical gates; do not enable based on schema fields alone.
- **Preconditions/flow:** Before implementation, specify SUPER_ADMIN authorization, target scope, reason, restricted actions, separate session context, disclosure, termination, expiry and revocation. During audit, actorId remains the authenticated admin, the represented user is separate subject context, and the affected resource is the independent target (AUD-D04).
- **UI behavior:** No source page, banner, notice, or control is mapped. All are TBD.
- **System/data:** `isImpersonation` and `actorId` are schema fields, not authorization by themselves. The session actor must preserve the initiating administrator; audit event subject context follows AUD-D04/D06/D17 without adding a subjectId AuditLog column.
- **Success/failure:** In v1 every impersonation request is rejected (OWN-13.20). For a later version, success/failure behavior remains implementation-gated until the technical control set is approved; unauthorized or out-of-scope requests must be denied.
- **Edge cases:** actor loses permission, target changes role/scope/status, sensitive action during impersonation, and session termination.

---

### AUTH-F016 — Remove user from active use (deactivate/archive; no permanent deletion)

**Requirement status:** Source RBAC lists SUPER_ADMIN CRUD Delete, but approved AUTH-D24 supersedes this source action: no permanent deletion is allowed. Use deactivation/archive only.
**Specification status:** Product policy approved; detailed retention/restore behavior is delegated to relevant lifecycle/data modules.
**Priority:** TBD (not prioritized in source).
**Primary actor(s):** SUPER_ADMIN.
**Supporting/system actor(s):** User Management backend; audit subsystem (Module 15); organization and academic modules owning related records.

#### Purpose and outcome
Do not expose or execute a permanent-delete action. When an authorized Super Admin removes a user from operational use, use the approved deactivation/archive lifecycle. Preserve historical records and attribution; apply retention rules by account status and data type.

#### Permissions and data scope
- RBAC User Management: SUPER_ADMIN has Full CRUD / V-C-U-D.
- FINANCE_TEAM, HOD, MANAGER, and STUDENT have no Delete permission in the cited User Management matrices.
- SUPER_ADMIN scope is global per RBAC.
- No other role may delete a user unless a future approved RBAC decision explicitly changes the matrix.

#### Preconditions
- Actor is authenticated as SUPER_ADMIN and passes backend authorization.
- Target User exists.
- Approved AUTH-D24 prohibits permanent deletion; deactivation/archive and retention rules govern the operation.
- Any required retention/legal/audit review has been completed.

#### Entry point and trigger
- Source-supported page: SUPER_ADMIN User Management.
- Delete button/menu, confirmation dialog, route, and exact UI wording are not mapped and remain TBD.
- Trigger: authorized actor requests deletion of a selected user.

#### UI behavior
The source confirms the CRUD permission, not the UI. A delete affordance, confirmation step, warning text, and post-action navigation must be approved before implementation. Do not infer a permanent-delete confirmation dialog from the CRUD label.

#### Inputs
| Input | Source | Type | Required? | Validation / notes |
|---|---|---|---|---|
| Target user ID | User.id | ID | Yes | Must identify existing target; target must be in actor's allowed scope. |
| Confirmation / reason | Not in schema | TBD | TBD | Whether confirmation or reason is required is AUTH-D24; no reason field is shown in User schema. |

#### Main flow (decision-gated)
1. SUPER_ADMIN opens the target user record in User Management.
2. System verifies actor identity, role, and global permission.
3. UI presents the approved delete action and confirmation behavior (TBD).
4. Actor confirms the action if the approved flow requires confirmation.
5. Backend validates target existence and the approved deletion constraints.
6. System applies the approved delete/archive/deactivate/retention behavior (AUTH-D24).
7. System records the approved audit event and any permitted related side effects (Module 15).
8. UI displays the approved outcome and updates the list/detail view.

#### Business rules
- AUTH-BR-013: Permanent deletion is prohibited by approved AUTH-D24; source CRUD Delete is superseded by deactivate/archive.
- AUTH-BR-014: Deactivation/archive must preserve historical submissions, assessments, certificates, billing, and audit attribution; retention is status/data-type-specific.
- AUTH-BR-015: Deletion permission is not implied for Finance Team, HOD, Manager, or Student.
- AUTH-BR-016: AUTH-F016 must use deactivation/archive lifecycle behavior; no permanent deletion endpoint/action is allowed.

#### Validation and feedback
| Validation ID | Condition | Validation point | Expected behavior | Feedback |
|---|---|---|---|---|
| AUTH-V014 | Actor is not SUPER_ADMIN | Backend | Deny; no mutation | Shared access-denied response TBD. |
| AUTH-V015 | Target user does not exist | Backend | No deletion; no unrelated mutation | Not-found feedback TBD. |
| AUTH-V016 | Target has protected/history relationships | Backend | Apply approved retention/dependency policy; if undefined, block implementation | Product feedback TBD. |
| AUTH-V017 | Permanent-delete request | Backend | Not offered; deactivate/archive instead (AUTH-D24). Erasure requests follow the verified OWN-11.1 workflow | Shared response per Module 18. |

#### System/backend behavior
- Enforce permission server-side; frontend visibility is not authorization.
- Validate related records and referential/retention constraints according to approved behavior.
- Avoid partial deletion of user and related data. Transaction, archive, anonymization, cascade, and restore mechanics are not specified in source and must not be guessed.

#### Data changes and state transitions
Potentially affected object: User and related records. The source does not establish which records are deleted, retained, anonymized, detached, or archived. Permanent deletion is not approved. Deactivation/archive is approved; data retention specifics follow the approved cross-module policy. Preserve actor/target traceability according to Module 15.

#### Success result
The account is deactivated or archived, never permanently deleted; historical records remain according to retention policy.

#### Alternate/failure handling
- Unauthorized actor: deny; no data change.
- Target not found: no data change.
- Related historical records exist: apply approved retention behavior; do not silently cascade.
- Concurrent deletion/status change: conflict behavior TBD under Module 18.
- Audit failure: follow Module 15 critical-event policy.

#### Edge cases
- SUPER_ADMIN attempts to delete own account.
- User is the only SUPER_ADMIN / only administrator for an organization.
- Target owns historical submissions, scores, certificates, support tickets, or billing records.
- Target has active RefreshSession rows or impersonation context.
- Duplicate/retry request or simultaneous status change.

#### Audit, notification, and privacy
RBAC identifies User deletion as a sensitive audit candidate. Event name, before/after metadata, notification behavior, and retention are owned by Modules 15 and 13. Never include credential hashes, MFA secrets, tokenHash, or raw session secrets in audit metadata.

#### Acceptance criteria
- Only SUPER_ADMIN can invoke the source-defined User Management Delete permission.
- Unauthorized attempts do not mutate user or related data.
- Deletion semantics are explicitly approved and are not inferred from `status`/`isActive`.
- Related historical records follow an approved retention/attribution policy.
- Audit and session effects follow approved Module 15/13/17 decisions.

#### QA
See AUTH-QA-065 and AUTH-QA-066 in [QA-TEST-CASES.md](./QA-TEST-CASES.md). AUTH-D24 is approved; both cases are ready. Self-action and last-SUPER_ADMIN safeguards: AUTH-QA-081 and AUTH-QA-082 (AUTH-D35, OWN-13.5).

#### Unresolved items
Last-admin and self-deactivation safeguards are decided: nobody can deactivate or archive themselves, and the last active SUPER_ADMIN cannot be deactivated (AUTH-D35, OWN-13.5; AUTH-V020/V021). Retention defaults are set by OWN-11.2 (archived accounts anonymised after 3 years unless a requirement prevents it); restore of ARCHIVED is SUPER_ADMIN-only (AUTH-D31). Legal review is required before real students are onboarded (OWN-11.1).


#### Standard-template clarifications
- **Permissions/scope:** Only SUPER_ADMIN Delete is source-confirmed; no Delete for other roles in the User Management matrix.
- **UI behavior:** No delete control/confirmation screen is source-mapped.
- **System/data:** No physical delete or cascade (AUTH-D24). Deactivation/archive is the operational path. Anonymisation is permitted only through a verified data-protection erasure request or the archived-account retention rule (AUTH-D18/D24, amended by OWN-11.1/OWN-11.2).
- **Success/failure:** The account is deactivated or archived; unauthorized requests must not mutate records.
- **Edge cases:** self-deactivation/archive and deactivating the last active SUPER_ADMIN are rejected (AUTH-D35, OWN-13.5); active sessions; historical user-owned records.

---

---

## 10. Business rules and validation summary

| Rule ID | Rule | Evidence/status |
|---|---|---|
| AUTH-BR-001 | Protected operations require authenticated identity. | Derived from RBAC authorization flow |
| AUTH-BR-002 | Role/scope come from trusted account context, not arbitrary client values. | Source-confirmed RBAC principle |
| AUTH-BR-003 | Only ACTIVE global users may log in; a College workspace also requires an ACTIVE membership; unverified staff cannot log in. | Approved — AUTH-D09/D10/D28/D32 |
| AUTH-BR-004 | Email + password; globally unique normalized email; TOTP MFA mandatory and backend-enforced for SUPER_ADMIN/FINANCE_TEAM before go-live; lockout/rate limits and recovery per AUTH-D06/D05. | Approved — AUTH-D03/D05/D06/D07/D17/D27 (AUTH-D07 amended by OWN-13.20) |
| AUTH-BR-005 | Permission + scope + ownership checks must pass before protected operation. | Source-confirmed RBAC |
| AUTH-BR-006 | Frontend visibility is not security enforcement. | Source-confirmed RBAC |
| AUTH-BR-007 | Student private records use authenticated ownership. | Source-confirmed RBAC |
| AUTH-BR-008 | Cross-college/department/section/group access is denied. | Source-confirmed RBAC |
| AUTH-BR-009 | Authorization denial must not execute protected mutation. | Source-confirmed RBAC |
| AUTH-BR-010 | Manager User Management permissions follow AUTH-D12 (source matrix conflict resolved). | Approved — AUTH-D12 |
| AUTH-BR-011 | FINANCE_TEAM is a first-class role; add it to the target role enum (source schema omits it). | Approved — AUTH-D01 |
| AUTH-BR-012 | User.status is authoritative; User.isActive is removed. | Approved — AUTH-D10 |
| AUTH-BR-013 | CRUD Delete means deactivate/archive; no permanent deletion except lawful erasure/anonymisation. | Approved — AUTH-D24 (amended by OWN-11.1) |
| AUTH-BR-014 | Historical user-owned records must not be silently cascade-deleted by an unapproved account deletion workflow. | Derived safety requirement; retention decision AUTH-D24 |
| AUTH-BR-015 | User Management Delete is source-listed only for SUPER_ADMIN. | RBAC platform/page/API matrices |
| AUTH-BR-016 | Delete and account-status change are separate functions until approved otherwise. | Source/schema distinction; AUTH-D24 |
| AUTH-BR-017 | Nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated. | Approved — AUTH-D35 (OWN-13.5) |
| AUTH-BR-018 | Only SUPER_ADMIN reactivates a DEACTIVATED User; an ARCHIVED restore returns the User to DEACTIVATED; reactivating a Student without a free seat is rejected (HTTP 409 `SEAT_CAPACITY_EXCEEDED`). | Approved — AUTH-D34 (OWN-13.4) (amended by OWN-15.3, 2026-11-23) |
| AUTH-BR-019 | No impersonation in v1. | Approved — AUTH-D14 (narrowed by OWN-13.20) |

## 11. Data and state reference

### 11.1 User entity (source schema)

| Field | Schema type | Source meaning/functional relevance | Required/editable/constraints |
|---|---|---|---|
| id | varchar | User identifier | Generation/constraints: engineering design |
| email | varchar(255) | Email/identity/contact field | Required for every user; trimmed, case-insensitive, globally unique, database-enforced; verified; self-editable with verification (AUTH-D16/D17/D27) |
| passwordHash | varchar(255) | Credential hash field | Email/password (AUTH-D03); Argon2id preferred or configured bcrypt (AUTH-D06); never exposed |
| fullName | varchar(255) | Display name | Self-editable (AUTH-D16); requiredness/length validation not yet decided |
| role | Role enum / membership role | Role authorization | Add FINANCE_TEAM; target role/scope resides on membership for tenant roles |
| status | UserStatus | Global account lifecycle | INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED; only ACTIVE authenticates |
| isActive | boolean | Redundant lifecycle flag | Remove from target schema; status is authoritative |
| mfaEnabled | boolean | MFA state flag | Set only after verified TOTP enrolment; required for SUPER_ADMIN/FINANCE_TEAM before go-live (AUTH-D07, amended by OWN-13.20) |
| mfaSecret | varchar(255) | MFA secret field | TOTP secret; encrypted at rest (storage design is Security work); never exposed or logged (AUTH-D07, OWN-13.20) |
| collegeId | varchar | Source single-college scope | Move tenant scope to membership relation in target identity model |
| departmentId | varchar | Source single-department scope | Move department scope to membership relation in target identity model |
| sectionId | varchar | Source single-section scope | Move section scope to membership relation in target identity model |
| academicBatch | varchar | Academic batch | Removed — no academic batch field or entity in v1 (OWN-7.5) |
| createdAt | timestamp | Creation timestamp | System-managed |
| updatedAt | timestamp | Update timestamp | System-managed |

**UserMembership (target, AUTH-D11):** role; College/Department/Section scope; `status` PENDING / ACTIVE / SUSPENDED / ENDED (AUTH-D28); optional `registerNumber`, unique per College when present, may repeat across Colleges, editable only by authorised staff, audited, never blocks activation, history preserved (AUTH-D29). A Student may have no Section at provisioning; once assigned, exactly one active Department + Section per College (ORG-D33, amended by OWN-7.7).

### 11.2 Role enum and target identity model

Source schema lists SUPER_ADMIN, HOD, MANAGER, STUDENT and omits FINANCE_TEAM. Approved target role set includes FINANCE_TEAM. Add it to the target enum/model.

The target identity model is global User + organizational membership records (e.g. UserMembership). Keep globally unique normalized email and credentials on User. Membership records hold role and college/department/section/group scope and membership status. SUPER_ADMIN is platform-wide; tenant roles use membership scope. A user may have multiple college memberships and switch membership/workspace after authentication. Exact physical schema, migration, and foreign-key design are Engineering deliverables.

### 11.3 Account status target enum

- INVITED
- ACTIVE
- SUSPENDED
- DEACTIVATED
- ARCHIVED

Approved AUTH-D09/D10: `status` is authoritative; remove `isActive`. Only ACTIVE global users may authenticate. INVITED, SUSPENDED, DEACTIVATED, and ARCHIVED are blocked from login. ARCHIVED is read-only (AUTH-D31). Membership-level status (PENDING / ACTIVE / SUSPENDED / ENDED, AUTH-D28) separately governs access to a particular college membership.

### 11.4 RefreshSession entity (source schema)

| Field | Type | Meaning in source | Functional rules |
|---|---|---|---|
| id | varchar | Session identifier | Generation/constraints: engineering design |
| userId | varchar | Associated User | Ownership/scope checks required |
| tokenHash | varchar(255) | Token hash | Never return/log; rotation/storage is engineering design under AUTH-D08 |
| expiresAt | timestamp | Expiry timestamp | Refresh session 7 days; access token 15 minutes; idle expiry 30 minutes for SUPER_ADMIN/FINANCE_TEAM/HOD/MANAGER and 7 days for STUDENT; remember-me 7 days, STUDENT only (AUTH-D08, amended by OWN-7.8) |
| isRevoked | boolean | Revocation flag | Revoked on logout (immediate), individual revoke, and AUTH-D13 events; revoked sessions cannot refresh (AUTH-D08/D13/D19) |
| isImpersonation | boolean | Impersonation flag | Always false in v1 (AUTH-D14, narrowed by OWN-13.20); concept approved for a later version |
| actorId | varchar | Actor associated with impersonation | Actual SUPER_ADMIN actor (AUTH-D14, AUD-D04); controls open |
| createdAt | timestamp | Creation timestamp | System-managed |
| updatedAt | timestamp | Update timestamp | System-managed |

### 11.5 AuditLog entity (source schema)

| Field | Type | Meaning | Functional rules |
|---|---|---|---|
| id | varchar | Audit identifier | Generation TBD |
| action | varchar(100) | Action name | Canonical event catalog Module 15 |
| actorId | varchar | Actor | System actor semantics TBD |
| targetId | varchar(255) | Target record | Optionality TBD |
| targetType | varchar(100) | Target type | Canonical taxonomy TBD |
| metadata | json | Context | Redaction/privacy rules Module 15 |
| ipAddress | varchar(255) | IP context | Collection/retention policy TBD |
| userAgent | varchar(1000) | Client context | Collection/retention policy TBD |
| createdAt | timestamp | Event time | System-managed |

### 11.6 Schema gaps / cautions
- No explicit invitation, email-verification or reset-token entity is shown. Target requires: single-use invitation token valid 7 days (AUTH-D26); single-use verification token valid 24 hours, invalidated on resend (AUTH-D32); single-use reset token valid 15 minutes (AUTH-D06). Tokens are stored as hashes and never logged.
- No UserMembership status or registerNumber field is shown (AUTH-D28/D29).
- Source schema lacks multi-membership; target requires a global User identity plus membership relation (e.g. UserMembership) holding tenant role/scope. One person can have multiple memberships and switch active membership/workspace.
- No account lockout/failure counter field is shown.
- No explicit session device/name/last-used fields are shown.
- No canonical impersonation authorization relation is shown.
- No MFA recovery/backup-code fields are shown; OWN-13.20 requires secure recovery codes, so a recovery-code store (hashed, single-use, 10 per user — OWN-15.4) is needed in the target schema, together with MFA-reset attribution (reset by, reset at; reason in the audit event).
- Conceptual schema does not establish whether constraints exist in the deployed database.

## 12. State and lifecycle reference

### 12.1 Account status transition table

**Global User status (AUTH-D09/D13/D26/D31; OWN-2.1, OWN-7.10).** Every action is audited with a reason and revokes the affected sessions.

| Current status | Trigger / actor | Next status | Login/access/session effect | Status |
|---|---|---|---|---|
| INVITED | User sets a password through the valid single-use 7-day invitation link | ACTIVE | Login allowed; membership becomes ACTIVE (a Student consumes the reserved seat) | Approved — AUTH-D26; acceptance also verifies the email (OWN-12.4) |
| INVITED | Invitation link expires, is revoked or is reused | INVITED (no change) | No login; a Student seat reservation is released on expiry/revocation (SUB-D42) | Approved — AUTH-D26, OWN-7.2 |
| ACTIVE | Suspend | SUSPENDED | Login blocked; all sessions revoked; Student seat kept | Approved — AUTH-D09/D13, OWN-7.2 |
| ACTIVE | Deactivate | DEACTIVATED | Login blocked; all sessions revoked; Student seat released once | Approved — AUTH-D09/D13/D24, SUB-D19 |
| ACTIVE / SUSPENDED / DEACTIVATED | Archive | ARCHIVED | Read-only; login blocked; all sessions revoked; seat released once if held | Approved — AUTH-D24/D31 |
| SUSPENDED | Reactivate — SUPER_ADMIN (anywhere) | ACTIVE | Login allowed; no extra seat consumed | Approved — AUTH-D31 |
| DEACTIVATED | Reactivate — SUPER_ADMIN only (separate, explicit step) | ACTIVE | Login allowed; an ACTIVE Student membership consumes a seat again (SUB-D19) | Approved — AUTH-D34 (OWN-13.4) |
| DEACTIVATED (Student) | Reactivate while no seat is available | — (stays DEACTIVATED) | Rejected with HTTP 409 `SEAT_CAPACITY_EXCEEDED`; succeeds once a seat is free | Approved — AUTH-D34 (amended by OWN-15.3, 2026-11-23) |
| ARCHIVED | Restore — SUPER_ADMIN only, after validating account, membership, College and seats | DEACTIVATED | Login still blocked until a separate reactivation; restore does not reactivate SUSPENDED or ENDED memberships | Approved — AUTH-D31; target status AUTH-D34 (OWN-13.4) |
| Any | Actor targets own account (suspend, deactivate, archive) | — | Rejected | Approved — AUTH-D35 (OWN-13.5) |
| ACTIVE (SUPER_ADMIN) | Deactivate the last active SUPER_ADMIN | — | Rejected (HTTP 409) | Approved — AUTH-D35 (OWN-13.5) |

**UserMembership status (AUTH-D28/D31; OWN-7.4, OWN-7.7, OWN-7.10).** SUPER_ADMIN manages all memberships; HOD and MANAGER manage Student memberships in their scope; Students cannot change their own. FINANCE_TEAM has no Student membership authority and sees only College-level seat allocation/utilisation (OWN-12.5).

| Current status | Trigger / actor | Next status | Effect | Status |
|---|---|---|---|---|
| — | Membership created by provisioning or invitation | PENDING | No seat consumed (a Student invitation holds a reservation, SUB-D42) | Approved — AUTH-D28 |
| PENDING | Account/membership activation | ACTIVE | Student membership consumes one seat | Approved — AUTH-D28, SUB-D19 |
| ACTIVE | Suspend — SUPER_ADMIN; HOD/MANAGER for Students in scope | SUSPENDED | Access to that membership only is blocked; its sessions revoked; seat kept | Approved — AUTH-D12/D28 |
| SUSPENDED | Reactivate — HOD (own Department Students), SUPER_ADMIN (anywhere); MANAGER cannot | ACTIVE | No extra seat | Approved — AUTH-D12/D31 |
| PENDING / ACTIVE / SUSPENDED | End — SUPER_ADMIN; HOD/MANAGER for Students in scope | ENDED | Terminal; seat released exactly once if held; sessions revoked | Approved — AUTH-D28 |
| ENDED | Reactivate | — | Not allowed; a new membership is required | Approved — AUTH-D28/D31 |
| ACTIVE (Student) | Transfer — HOD between Sections in own Department; SUPER_ADMIN between Departments or Colleges | Old assignment ended, new assignment started | History kept; audited with reason; sessions revoked; seat effect per SUB-D19 | Approved — AUTH-D31, ORG-D33 (amended by OWN-7.7) |

Module 17 records the canonical state machine; these rows are the Module 1 product baseline.

### 12.2 Session lifecycle

| State/condition | Source representation | Behavior |
|---|---|---|
| Created | RefreshSession row | Issued at successful login (AUTH-D08); multiple devices allowed |
| Valid | expiresAt in future and isRevoked=false | Access token 15 minutes, refreshed automatically; idle expiry 30 minutes for SUPER_ADMIN/FINANCE_TEAM/HOD/MANAGER and 7 days for STUDENT; remember-me (7 days) STUDENT only (AUTH-D08, amended by OWN-7.8) |
| Expired | expiresAt reached | Renewal denied; user signs in again (AUTH-D08) |
| Revoked | isRevoked=true | Reuse denied. Revoked by logout (immediate), individual revoke, logout-all, and AUTH-D13 events (AUTH-D08/D13/D19) |
| Impersonation | isImpersonation=true | Never created in v1 (AUTH-D14, narrowed by OWN-13.20); concept approved for a later version |

## 13. Audit, notifications, and privacy

### 13.1 Audit
- RBAC lists User creation/update/deletion and role/access changes as audit candidates.
- User and Profile & Settings mappings include AuditLog in several roles; Super Admin Audit Logs page is separately mapped.
- Final event names, success/failure inclusion, actor/target metadata, retention, and access belong to Module 15.
- Never log password, passwordHash, MFA secret, tokenHash, access/refresh tokens, or recovery secrets.

### 13.2 Notifications
Business Flow/Page mapping does not specify auth notification triggers or recipients; the Product Owner decided them. Email: invitation/activation link (AUTH-D26), email-verification link (AUTH-D32), password reset and password/email changed (AUTH-D22), notice to an existing email owner when a membership in another College is created (AUTH-D30), and notice after SUPER_ADMIN recovery (AUTH-D32). In-app only: HOD/Manager assignment changes (AUTH-D33). No notifications for MFA, general role/scope changes, suspension/deactivation or new-device login (AUTH-D22). Module 13 owns delivery and templates; email is sent through Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a).

### 13.3 Privacy
- User profile and academic ownership must follow RBAC scope.
- Student cannot access another student's private profile/submissions/assessment attempt.
- Credential and session secrets are never exposed.
- Audit data is sensitive and scope-limited.
- Data protection (OWN-11.1): verified access, correction and erasure request workflows apply; erasure removes or irreversibly anonymises personal identifiers where legally permitted, keeping academic, financial and audit records only where a documented retention requirement applies. Legal review is required before onboarding real students.

## 14. Cross-module dependencies

| Module | Dependency |
|---|---|
| 2 — College / Department / Section | Organizational hierarchy and assignment validity |
| 3 — Subscription & Seat Management | User provisioning/eligibility may depend on seats/subscription; rules not established here |
| 4 — Course & Enrollment | Student identity, enrollment, academic scope |
| 10 — Groups | Group membership and permitted Group scope |
| 13 — Notifications | Invite, verification, recovery, security notification delivery |
| 15 — Audit Logging | Event catalog, retention, visibility, export |
| 17 — Functional State Machines | Account/session lifecycle transitions |
| 18 — Edge Cases & Failure Handling | Shared errors, retries, conflict, service failure |
| All protected modules | Authentication, role, scope, ownership context from this module/RBAC |

## 15. Edge cases and failure handling

| Case | Expected treatment | Evidence/status |
|---|---|---|
| Unauthenticated request to protected resource | Deny before protected operation | RBAC source-confirmed |
| Correct role, wrong college | Deny | RBAC source-confirmed |
| HOD requests foreign department | Deny | RBAC source-confirmed |
| Manager requests unassigned section/group | Deny | RBAC source-confirmed |
| Student requests another student's private record | Deny | RBAC source-confirmed |
| Client submits forged role/tenant/scope | Ignore/reject; no access expansion | Derived from RBAC |
| User.status and isActive conflict | `status` is authoritative; `isActive` removed | AUTH-D10 |
| FINANCE_TEAM login/account role | FINANCE_TEAM is a first-class role; add to enum | AUTH-D01 |
| Role/scope changed while session active | Affected membership sessions revoked | AUTH-D13 |
| User deactivated while active | Login blocked; all sessions revoked | AUTH-D09/D13 |
| Duplicate user identity | Rejected; existing identity reused for a new College membership | AUTH-D17/D30 |
| Refresh session expires/revoked | Renewal denied | AUTH-D08 |
| Invitation link expired, revoked or reused | Rejected; account stays INVITED; Student seat reservation released on expiry/revocation | AUTH-D26, SUB-D42 |
| Student provisioned without email | Cannot be invited or activated; stays pending | AUTH-D27 |
| MFA secret or tokenHash returned/logged | Must not expose | Security requirement derived from sensitive schema |
| Audit write failure | Privileged/security-sensitive events (account activation/deactivation, role/permission changes) fail the action; ordinary events retry durably | OWN-3.1 |
| Impersonation field present but feature disabled | Do not enable feature by inference; no impersonation in v1 | Source/schema caution; OWN-13.20 |
| SUPER_ADMIN/FINANCE_TEAM without enrolled MFA signs in | No full session until TOTP enrolment completes; direct API calls denied | AUTH-D07 (OWN-13.20) |
| Actor suspends/deactivates/archives/demotes self, or deactivates the last active SUPER_ADMIN | Rejected; no change | AUTH-D35 (OWN-13.5) |

## 16. Decision log

**Decision owner:** Product Owner. AUTH-D01–AUTH-D25 were approved by the Product Owner on 2026-11-05. The [Product Decision Baseline addendum of 2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) amended several rows (marked “amended by OWN-x.y”) and added AUTH-D26–AUTH-D33. Section 12 of the addendum (23 Nov 2026) amended AUTH-D07/D14/D22/D31, confirmed AUTH-D08 and added AUTH-D34–AUTH-D35. Section 13 (23 Nov 2026) amended AUTH-D07 (OWN-15.4) and AUTH-D34 (OWN-15.3). Cross-module implementation details are noted where applicable.

| Decision ID | Approved target decision | Impact / implementation note | Status |
|---|---|---|---|
| AUTH-D01 | FINANCE_TEAM is a first-class role. | Add to target role enum/model and RBAC. | Approved |
| AUTH-D02 | One shared login/authentication experience; role-specific workspace identity and dashboard after login. | Do not create separate role authentication systems. | Approved |
| AUTH-D03 | Demo uses email/password. | Other methods may be added later; not demo scope. | Approved |
| AUTH-D04 | Account creation authority varies by creator role. See creator matrix below. | Enforce role + college/department/section scope server-side. | Approved |
| AUTH-D05 | Email verification required for SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER; email address and verification required for every Student account. Email reset for all; Super Admin also has admin recovery, through another active SUPER_ADMIN (AUTH-D32). | Notification delivery/templates belong to Module 13. Accepting an invitation sent to the exact normalised address counts as verification (OWN-12.4). | Approved (amended by OWN-7.3/7.13/12.4, 2026-11-16) |
| AUTH-D06 | Password/security defaults: min 12 chars; max at least 64; no character-class requirements; allow spaces/paste/password managers; reject common/compromised passwords; 5 consecutive failures → 15-minute lockout; IP limit 10 attempts/15 minutes; last 5 passwords blocked; reset token single-use/15 minutes; Argon2id preferred; password reset invalidates all sessions. | Engineering/Security must implement lockout/rate-limit safely and avoid account-enumeration leakage. | Approved |
| AUTH-D07 | Role-based MFA: **authenticator-app (TOTP) MFA mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live** (before any real College or real Student data), with secure recovery codes and backend enforcement; recommended for HOD/MANAGER; student standard password baseline. | MFA is no longer open-ended; enrolment, challenge and recovery are specified in AUTH-F012. **Recovery (OWN-15.4):** 10 single-use recovery codes per user, shown once and stored hashed; a lost authenticator is reset by another active SUPER_ADMIN through an audited recovery process and the user re-enrols; recovery, code use, reset and device-replacement events are audited. Secret storage and TOTP parameters are Security design. | Approved (amended by OWN-13.20, 2026-11-23) (amended by OWN-15.4, 2026-11-23) |
| AUTH-D08 | Access token 15 minutes; refresh session 7 days; automatic refresh; multiple devices allowed; logout all devices supported; logout invalidates immediately. Idle timeout 30 minutes for admin-class users (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER) and 7 days for students. Remember-me (7 days) for STUDENT only; the earlier 30-day remember-me value is superseded by OWN-7.8. | Refresh rotation, cookie/storage implementation, and session risk controls require Engineering/Security design. | Approved (amended by OWN-7.8, 2026-11-16; remember-me 7 days, STUDENT only, confirmed by OWN-13.1, 2026-11-23) |
| AUTH-D09 | User lifecycle status includes INVITED, ACTIVE, SUSPENDED, DEACTIVATED, ARCHIVED. Only ACTIVE global users may authenticate. | Membership status separately governs a particular college membership. | Approved |
| AUTH-D10 | status is the single authoritative global lifecycle field; remove redundant isActive. | Update target schema/migration; emailVerifiedAt/MFA remain independent. | Approved |
| AUTH-D11 | Global User identity + multiple organizational memberships; one global normalized email/credential; membership holds role, scope and status (PENDING / ACTIVE / SUSPENDED / ENDED, AUTH-D28); user can belong to multiple colleges and switch memberships. SUPER_ADMIN is platform-wide. | Introduce conceptual UserMembership relation; exact DB shape/migration is Engineering design. | Approved (amended by OWN-7.4, 2026-11-16) |
| AUTH-D12 | Manager can view/create individual students, edit student details, suspend and deactivate within scope. Bulk import is not in v1. Email changes, password reset, reactivation, and department-section reassignment restricted; cannot delete, change role, or transfer college. | Sensitive actions require explicit higher authority; reactivation and transfer authority per AUTH-D31. **Demo (OWN-16.13):** in assigned Sections a Manager adds and removes Students and views their profiles, but does not edit them; **Replaced for v1 by OWN-16.22 (28 Nov 2026):** the same Manager rule applies after the demo; add = invite one Student at a time, remove = from the Section only (OWN-16.21). | Approved (amended by OWN-2.1/7.10, 2026-11-16) (replaced by OWN-16.21/16.22, 2026-11-28) |
| AUTH-D13 | Password change/reset, account status to suspended/deactivated/archived/invited, and email change revoke all sessions. Email change also requires verification. Role/department/section changes revoke affected membership sessions; membership suspend/remove revokes its sessions. Name/photo edits do not revoke sessions. | Membership-scoped session invalidation must be represented in target session model. | Approved |
| AUTH-D14 | Super Admin impersonation allowed with reason, audit logging, and restricted actions — **concept approved for a later version; no login-as-another-user functionality is built in v1**. | Allowed action list, disclosure, actor/target separation, and termination mechanics must be detailed before a later version implements it. | Approved (concept; not in v1) (amended by OWN-13.20, 2026-11-23) |
| AUTH-D15 | Audit all: successful/failed login, logout/session revocation, password/MFA changes, user create/update/suspend/deactivate, role/scope changes, impersonation, and profile changes. | Module 15 defines canonical events, privacy/redaction, retention, and failure policy. | Approved (event scope) |
| AUTH-D16 | Self-edit full name, email, phone, photo, password, and only explicitly approved personal fields. Role, college, department, section, register/roll number (on UserMembership, AUTH-D29), and account status are admin-controlled. There is no academic batch in v1. | Email verification/session invalidation follows D13/D17. | Approved (amended by OWN-7.5/7.6, 2026-11-16) |
| AUTH-D17 | Email globally unique, normalized by trim + case-insensitive comparison, database-enforced. New email requires verification. | Use one identity across memberships; no duplicate account per college. | Approved |
| AUTH-D18 | Retention differs by account status and data type. Archived accounts: personal identifiers anonymised after 3 years unless a legal or institutional requirement prevents it; Colleges may lengthen with a documented reason; legal holds and statutory retention apply first. | Preserve historical attribution; detailed category retention owned by applicable data/governance modules. | Approved (policy; details cross-module) (amended by OWN-11.2, 2026-11-16) |
| AUTH-D19 | Users can view active sessions and revoke individual sessions. | Session UI exposes safe metadata only; never tokenHash/raw tokens. | Approved |
| AUTH-D20 | Role-specific default dashboards; return to originally requested authorized page where appropriate. | SUPER_ADMIN/Finance/HOD/Manager/Student each have their own dashboard. | Approved |
| AUTH-D21 | Finance Team manages college subscription/plan/financial relationship, creates HODs and Managers at College + Department level, and assigns HODs to Departments; Super Admin may create HODs/Managers on college request. The HOD assigns a Manager's Sections (one or more) within the Department; Finance Team has no Section-level permission. | Align with Business Flow v2 and Module 2/3 provisioning dependencies (ORG-D29/D34). | Approved (amended by OWN-2.4/7.11, 2026-11-16) |
| AUTH-D22 | Email notifications for password changed/reset, email changed, and invitation/activation emails (AUTH-D26); also the notices in AUTH-D30 and AUTH-D32. HOD/Manager assignment changes notify in-app only (AUTH-D33). No notifications for MFA enable/disable, general role/scope changes, suspension/deactivation, or new-device login. | Module 13 owns delivery and templates. Email transport: Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a). The former “(MFA deferred)” rationale is removed; the no-notification rule for MFA is unchanged. | Approved (amended by OWN-2.1/7.12/12.3, 2026-11-16) (amended by OWN-13.20, 2026-11-23) |
| AUTH-D23 | Define field-level permissions for sensitive fields only; ordinary fields follow role/action/scope permissions. | Do not create a blanket field-by-field matrix for every ordinary field. | Approved |
| AUTH-D24 | No permanent deletion as an operational action. Deactivate/archive only. A verified data-protection erasure request removes or irreversibly anonymises personal identifiers where legally permitted; academic, financial and audit records are kept only where a documented legal or institutional retention requirement applies. | Replace source CRUD Delete affordance with deactivate/archive; retain historical records and apply status/data-type retention. Legal review required before onboarding real students. | Approved (amended by OWN-11.1, 2026-11-16) |
| AUTH-D25 | Finance Team is college-scoped: subscription/plan and college↔Super Admin financial management; create HOD/Manager accounts per department. | Detailed billing/financial capabilities remain in Module 3 and related finance specs; creator matrix applies. FINANCE_TEAM has no Student membership management and no Student detail, only College-level seat allocation/utilisation information (OWN-12.5); staff (HOD/Manager) provisioning unchanged. | Approved (scope; cross-module detail pending) |
| AUTH-D26 | Invitation-based activation: an authorised creator provisions the account as INVITED; the system emails a single-use activation link valid 7 days; the user sets a password; the account becomes ACTIVE. Bulk CSV Student import only if separately approved (not in v1). | Email transport: Amazon SES (ap-south-1), sender `no-reply@dezprox.com` (OWN-12.3/12.3a); the earlier “existing SMTP” wording is superseded. Accepting a valid invitation sent to the exact normalised address counts as email verification; no second verification (OWN-12.4). Supersedes the former “decision required” status of AUTH-F011. | Approved (OWN-2.1, refined by OWN-12.3/12.3a/12.4, 2026-11-16) |
| AUTH-D27 | Email is mandatory for every user, globally unique and verified before activation; personal or institutional email accepted. Email + password login only; recovery via verified email; no register-number login and no staff-managed password resets in v1. A Student without email stays pending. | Extends AUTH-D03/D05/D17. | Approved (OWN-7.3, 2026-11-16) |
| AUTH-D28 | UserMembership.status = PENDING / ACTIVE / SUSPENDED / ENDED, independent of User.status. PENDING consumes no seat; ACTIVE Student consumes one; SUSPENDED keeps the seat and blocks access to that membership only; ENDED is terminal (new membership needed) and releases the seat once. SUPER_ADMIN manages all memberships; HOD (Department) and MANAGER (assigned Sections/Groups, no reactivation per AUTH-D12) manage Student provisioning, membership status and Section assignment; Students cannot change their own. FINANCE_TEAM has no Student-level membership management and no unrestricted Student detail, only permitted College-level seat allocation/utilisation information; any expansion needs a new Product Owner decision. Changes are audited and revoke affected membership sessions; no double seat consumption or release. | FINANCE_TEAM staff provisioning (HOD/Manager, AUTH-D21) unchanged. | Approved (OWN-7.4, amended by OWN-12.5, 2026-11-16) |
| AUTH-D29 | Register/roll number: optional, on UserMembership, unique per College when present (may repeat across Colleges), editable only by authorised staff, audited; never blocks activation; history preserved. | Defines the AUTH-D16 field. | Approved (OWN-7.6, 2026-11-16) |
| AUTH-D30 | Existing email in another College: reuse the global User identity and create a new College membership; no duplicate user, no password reset; normal activation rules; notify the email owner; the provisioning actor sees only their own scope; responses never reveal other memberships; no duplicate membership in the same College. | Resolves AUTH-V011. | Approved (OWN-7.9, 2026-11-16) |
| AUTH-D31 | Reactivation and transfers: HOD reactivates SUSPENDED Student memberships and moves Students between Sections within their Department; SUPER_ADMIN reactivates anywhere and moves Students between Departments or Colleges; MANAGER cannot reactivate. ENDED cannot be reactivated. ARCHIVED (User-level) is read-only, blocks login, and only SUPER_ADMIN restores it, with validation of account, membership, College and seats; restore does not reactivate SUSPENDED/ENDED memberships. All actions audited with reason; sessions revoked. | Replaces the “decision required” rows of Section 12.1. Reactivation of DEACTIVATED accounts and the restored status of an ARCHIVED account are decided by AUTH-D34. | Approved (OWN-7.10, 2026-11-16) (amended by OWN-13.4, 2026-11-23) |
| AUTH-D32 | Email verification links are single-use and valid 24 hours and are used for email-address changes (an invited address is verified by accepting the invitation, OWN-12.4); resend invalidates the previous link; unverified staff cannot log in (backend-enforced). Verification does not by itself activate a PENDING/INVITED account. SUPER_ADMIN recovery only through another active SUPER_ADMIN, audited (requester, approver, time, outcome); no unaudited direct reset; no privilege change; email notice afterwards. Tokens securely generated, stored and never logged. | No second verification for an invited address (OWN-12.4). | Approved (OWN-7.13, amended by OWN-12.4, 2026-11-16) |
| AUTH-D33 | In-app notification only (no email) when an HOD is assigned/replaced/removed for a Department or a Manager for a Section. General role/permission change notifications remain prohibited (AUTH-D22). Delivered through Module 13; delivery failure does not roll back the assignment; audit is independent. | Aligns ORG-D40 with AUTH-D22. | Approved (OWN-7.12, 2026-11-16) |
| AUTH-D34 | Only SUPER_ADMIN reactivates a DEACTIVATED User (→ ACTIVE). Restoring an ARCHIVED User returns it to DEACTIVATED; reactivation is a separate, explicit step. **Reactivating a Student is rejected while no seat is available (HTTP 409 `SEAT_CAPACITY_EXCEEDED`); it succeeds once a seat becomes available.** | Complements AUTH-D31 (memberships, OWN-7.10). Audited with reason; sessions stay revoked until reactivation. Seat availability per SUB-D24/OWN-7.2 (active seats + pending reservations, OWN-15.2). | Approved (added by OWN-13.4, 2026-11-23) (amended by OWN-15.3, 2026-11-23) **(amended by OWN-16.4, 2026-11-28):** SUPER_ADMIN may override seat capacity to reactivate a Student when no seat is free, with a mandatory reason, audited; without that override the 409 still applies. |
| AUTH-D35 | Nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated. | Enforced server-side in the same transaction as the change (concurrency-safe); applies to User status, membership status and role changes. | Approved (added by OWN-13.5, 2026-11-23) |

### 16.1 Creator authority matrix

| Created by | Finance Team | HOD | Manager | Student |
|---|---:|---:|---:|---:|
| SUPER_ADMIN | Yes | Yes | Yes | Yes |
| FINANCE_TEAM | No | Yes | Yes | No |
| HOD | No | No | Yes | Yes |
| MANAGER | No | No | No | Yes |
| STUDENT | No | No | No | No |

All account creation is restricted to the actor's authorized organizational scope. SUPER_ADMIN is global; Finance Team is college-scoped; HOD is college + department; Manager is assigned department/section scope.

## 17. Acceptance criteria and QA coverage summary

### 17.1 Module-level acceptance criteria
1. The role list is consistent across Business Flow, RBAC, and schema (AUTH-D01 resolved).
2. Every protected operation authenticates and checks permission, scope, and ownership.
3. College, department, section, group, and ownership isolation are enforced server-side.
4. User Management actions are limited by the approved role/action matrix.
5. Student access to user/private records is limited to self and permitted academic data.
6. User provisioning validates role and organizational scope.
7. Account status and `isActive` behavior follow an approved canonical state policy.
8. Session renewal, logout, revocation, and session administration follow approved policy.
9. MFA and impersonation are explicitly enabled or excluded; schema fields alone do not enable them.
10. Profile self-service cannot change role/tenant scope unless a separate approved function authorizes it.
11. Credentials, MFA secrets, tokenHash, and recovery secrets are not exposed or logged.
12. Sensitive user/account changes are audited according to Module 15.
13. No source conflict is silently treated as an approved target requirement.

### 17.2 QA coverage
Detailed test preconditions, data, steps, expected results, and decision-readiness are maintained in [QA-TEST-CASES.md](./QA-TEST-CASES.md), as permitted by Standard v1.0. The function-level QA tables in this README are the traceability summaries. AUTH-QA-001–089 cover (AUTH-QA-069–075 added 2026-11-16 for invitation activation, mandatory email, membership status, admin-class sessions, invitation-as-verification/email-change verification and FINANCE_TEAM exclusion from Student memberships; AUTH-QA-076–086 added 2026-11-23 for TOTP MFA and recovery codes, DEACTIVATED/ARCHIVED rules, self-action and last-SUPER_ADMIN safeguards and no impersonation in v1; AUTH-QA-087–089 added 2026-11-23 for reactivation without a free seat and MFA recovery/reset, OWN-15.3/15.4):
- Login identity and invalid credentials.
- Account status and MFA decisions.
- Authentication context, role/scope/ownership, tenant isolation.
- Logout, refresh, expiry, revocation, multi-device behavior.
- User list/view permissions.
- User creation, role/scope validation, duplicate identity.
- User update and field-level authorization.
- Account status transition and session effect.
- Profile self-service and ownership.
- Credential recovery and verification.
- MFA enrollment/challenge/recovery.
- Session view/revoke privacy.
- Audit events, redaction, and scope.

QA cases marked with unresolved decisions become executable only after the linked decisions are approved.

## 18. Review and approval checklist

- [ ] Module structure follows Functional Specification Standard v1.0.
- [ ] Source facts are traceable to Business Flow, Page-to-DB Mapping, RBAC, and schema.
- [x] FINANCE_TEAM enum conflict is resolved in target requirements (schema update required).
- [x] User Management MANAGER permission discrepancy is resolved in target requirements.
- [x] Authentication method, login routing, and credential lifecycle are approved.
- [x] Role-based account creation authority is approved.
- [x] Finance Team account creation authority/targets and onboarding relationship are approved (AUTH-D21/D25).
- [x] Account status and removal of `isActive` are approved.
- [x] Session lifetime, refresh, logout, revocation, and self-service session visibility are approved.
- [x] Role-based MFA policy is approved: TOTP MFA mandatory for SUPER_ADMIN/FINANCE_TEAM before go-live (OWN-13.20); impersonation concept approved but not built in v1 (OWN-13.20).
- [x] Sensitive-field permissions and Manager student-management boundaries are approved.
- [x] Profile editable-field policy is approved.
- [ ] Audit event and notification dependencies are reviewed by Modules 15 and 13.
- [ ] QA cases in [QA-TEST-CASES.md](./QA-TEST-CASES.md) have complete preconditions, steps, expected results, and decision trace; decision-gated tests are not executed prematurely.
- [x] Product Owner approved target decisions AUTH-D01–AUTH-D25 on 2026-11-05.
- [x] Product Decision Baseline addendum 2026-11-16 applied: AUTH-D26–AUTH-D33 added and AUTH-D05/D08/D11/D12/D16/D18/D21/D22/D24 amended.
- [x] Session 12 follow-ups resolved and applied: email transport (OWN-12.3/12.3a), invitation as email verification (OWN-12.4), no FINANCE_TEAM Student membership authority (OWN-12.5).
- [x] Section 12 (23 Nov 2026) applied: remember-me confirmed (OWN-13.1), DEACTIVATED/ARCHIVED rules (OWN-13.4, AUTH-D34), self-action and last-SUPER_ADMIN safeguards (OWN-13.5, AUTH-D35), TOTP MFA and no impersonation in v1 (OWN-13.20, AUTH-D07/D14).
- [x] Section 13 (23 Nov 2026) applied: reactivation without a free seat rejected (OWN-15.3, AUTH-D34); MFA recovery codes and reset by another SUPER_ADMIN (OWN-15.4, AUTH-D07).

**Readiness status:** Product decisions AUTH-D01–AUTH-D35 are approved, including the Session 12 and Section 12 (23 Nov 2026) resolutions. Module 1 is now a target requirements baseline, but not yet implementation-ready until Engineering resolves membership/session schema, MFA secret and recovery-code storage, and cross-module integration (Modules 2, 3, 13, 15, 17, and 18). Impersonation is out of v1 (OWN-13.20).

## 19. Source references

1. [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md)
2. [Business Flow (original)](../../docs/source-text/Business%20Flow.md)
3. [Page-to-DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md)
4. [Page-to-DB Mapping (original)](../../docs/source-text/Page%20-%20DB%20Mapping.md)
5. [RBAC](../../docs/source-text/RBAC.md)
6. [Schema](../../docs/source-text/scheema.md)
7. [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)
8. [Module 1 QA Test Cases](./QA-TEST-CASES.md)

---