# DEZOLVER — Module 15: Audit Logging

**Document ID:** AUDIT-FS-001  
**Version:** 1.0 — AUD-D01–D06 adopted; AUD-D07–D22 remain open; function specs aligned to Standard v1.0  
**Status:** Detailed draft — 22 decisions tracked; AUD-D01–D06 adopted; AUD-D07–D22 open; security/privacy approval pending  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Repository inclusion:** Draft only; inclusion/commit does not constitute approval of target behavior.

> **Scope note:** The legacy implementation was rechecked from separate archived source repositories. Relevant backend files were fetched from dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4; relevant frontend files were fetched from dezprox25/Dezolver-frontend at commit 6a4291fae561c02edba5448615317e366c241390. Findings directly observed in those snapshots are marked LEGACY-SOURCE-VERIFIED. They describe historical implementation, not the target contract. The earlier forensic report's count of 89 AuditAction-annotated endpoints was not independently recounted in this pass.

## 1. Purpose and module outcome

Audit Logging provides accountability and forensic visibility for sensitive platform actions. The supplied business/schema/RBAC material calls for logging important administrative and data-changing operations and provides an AuditLog data shape. Page–DB Mapping identifies Audit Logs in the Super Admin area, AuditLog data in the Super Admin dashboard, and audit records in Profile & Settings mappings.

This specification captures:
- audit event recording and actor/action/resource/context fields;
- role- and scope-governed audit log viewing;
- Audit Logs page, dashboard activity usage, filtering/search/pagination concepts;
- security and session event visibility;
- legacy implementation findings and known cross-layer defects;
- open product/security decisions about event coverage, failure auditing, data minimization, immutability, retention, export, and tenant visibility.

**Important distinction:** The source documents describe audit requirements and data mapping, not a complete approved target design. The legacy implementation is not automatically the target behavior.

## 2. Scope

### In scope
- AuditLog data model and source/legacy schema comparison.
- Capturing actor, action, target/resource, timestamp, request context, and metadata where defined.
- Auditing sensitive administrative/data-changing actions.
- Audit Logs list/detail view and role-scoped query access.
- Dashboard recent audit activity.
- Security/session action logging and audit category filtering.
- Tenant/college, department, section/group, and ownership scope boundaries.
- Failure coverage, metadata allowlist governance, retention, export, and audit integrity as policy areas with remaining owner/technical detail.

### Out of scope
- Authentication and session management mechanics themselves (Module 1); only their audit events are in scope.
- Security session revocation mechanics (security/session module); only corresponding audit event visibility/recording is in scope.
- Ticket audit policy implementation (Module 14), except cross-reference.
- Notification delivery mechanics (Module 13), except whether audit events should trigger notifications.
- Analytics aggregation (Module 16).
- Final retention/legal hold policy, export authorization, and target audit architecture until product/security approval.

## 3. Source documents and evidence

| Source | Relevant evidence | Limitations |
|---|---|---|
| [Business Flow original](../../docs/source-text/Business%20Flow.md) | Overall actor/domain flow | Does not describe audit event lifecycle or log views. |
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Backend is intermediary for coding flows; stakeholder relationships | Audit logging not separately detailed. |
| [Page–DB Mapping original](../../docs/source-text/Page%20-%20DB%20Mapping.md) | Super Admin Dashboard maps AuditLog; Audit Logs page maps AuditLog + User; Profile & Settings maps AuditLog | Page/entity mapping only. |
| [Page–DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | Same Audit Logs / dashboard / settings references | No list filters, detail layout, or page interactions. |
| [RBAC](../../docs/source-text/RBAC.md) | Audit Logs: SUPER_ADMIN full view, FINANCE_TEAM/HOD/MANAGER view*; student no access; * scope restrictions | Role/resource-level matrix, not audit-specific filter semantics. |
| [Schema](../../docs/source-text/scheema.md) | Conceptual AuditLog fields: id, action, actorId, targetId, targetType, metadata, ipAddress, userAgent, createdAt; User creates audit logs | Diagram schema, not proof of deployed schema. |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Evidence labels, detailed function template, decision log, QA and review gates | Authoring standard, not product behavior. |
| [Earlier Module 15 forensic reconstruction](../../functional-spec-from-old%20code/module-15-audit/SPECIFICATION.md) | Legacy audit schema, interceptor, endpoint, UI/service, RBAC and defects | Secondary forensic artifact; source paths/lines are included there and need source checkout validation before implementation. |

### Evidence labels used here
- **Source-confirmed:** explicitly present in supplied business flow, Page–DB Mapping, RBAC, or schema documents.
- **LEGACY-SOURCE-VERIFIED:** directly observed by fetching the archived backend/frontend source snapshots and identified by repository commit and file path.
- **LEGACY-SPEC-REPORTED:** stated only in the prior forensic reconstruction and not independently re-counted or re-scanned in this pass.
- **Derived:** conclusion drawn from multiple supplied sources.
- **Recommendation:** proposal only; not approved.
- **TBD / Decision Required:** missing, conflicting, or requiring product/security/technical approval.

## 4. Terminology

| Term | Meaning / evidence |
|---|---|
| Audit event / AuditLog | A record of an action performed in the platform. The conceptual schema calls it AuditLog. |
| Actor | The actual authenticated user or system principal that initiated the operation; during impersonation, actorId remains the initiating administrator, not the impersonated person. |
| Subject | The person whose identity/context the actor is operating under during authorized impersonation. Subject is recorded separately in approved event context; no dedicated subjectId column is added to AuditLog by AUD-D04. The subject attribute must be explicitly allowlisted under AUD-D06; its exact key/encoding and shared envelope remain AUD-D17. |
| Target / resource | The actual entity/resource affected by the operation; conceptual schema uses targetId and targetType. It is distinct from both actor and subject. |
| Action | Event/action name, such as a sensitive administrative action. Exact canonical naming policy is TBD. |
| Metadata | Contextual JSON governed by AUD-D06: strict per-event allowlist with default deny, data minimization, and prohibited-secret exclusion. Exact event-specific keys/value shapes are owned by the producer module; numeric size/nesting limits and overflow behavior remain technical deliverables. |
| Audit Logs page | Super Admin page mapped to AuditLog and User. |
| Scope | For audit visibility, the organizational boundary resolved from the affected target resource; the viewer's active membership determines the maximum permitted boundary. Actor/subject organizational memberships do not independently determine event visibility under AUD-D05. |
| Security event | Authentication/session/authorization or other security-relevant event; exact taxonomy is TBD. |
| Immutable/append-only | Audit record integrity expectation; source documents do not explicitly define the enforcement mechanism. |

## 5. Actors, permissions, and data scope

### 5.1 Source RBAC matrix

| Role | Audit Logs permission | Scope |
|---|---|---|
| SUPER_ADMIN | Full View | Global |
| FINANCE_TEAM | View* | Assigned College |
| HOD | View* | Assigned College + Department |
| MANAGER | View* | Assigned College + Department + permitted Section/Group |
| STUDENT | — | No audit log access |

`*` means scope restriction is required. RBAC also states that frontend restrictions are not sufficient; backend authorization and data-scope validation are mandatory.

### 5.2 Security requirements
- **Source-confirmed:** Audit log viewing is role-gated; student access is not granted by the matrix.
- **Source-confirmed:** Role permission alone does not grant unrestricted access; backend data-scope validation is mandatory.
- **Adopted — AUD-D05:** The affected target resource determines the event's organizational scope. A viewer may see an event only when the target's authoritative organizational relationship falls within that viewer's active membership scope and the viewer has Audit Logs View permission.
- **Adopted — AUD-D05:** Actor and impersonated-subject organizational memberships do not independently grant or restrict visibility. An in-scope actor acting on an out-of-scope target does not make the event visible; an out-of-scope actor acting on an in-scope target does not make the event invisible.
- **Adopted — AUD-D05:** Client-supplied College/Department/Section/Group filters can only narrow server-derived target scope; they cannot replace or widen it. Enforce the target-scope predicate in the database query before pagination and on detail/cursor paths. Any available dashboard/export surface must use the same predicate.
- **Adopted safe fallback — AUD-D05:** Events with no authoritative organizational target, an unresolved target scope, or a cross-scope/multi-target mapping that cannot be safely represented are not visible to FINANCE_TEAM/HOD/MANAGER by default. The existing global SUPER_ADMIN permission remains the global audit view. Do not infer scope from actorId, an impersonated subject, a client-supplied ID, or an unverified login identifier.
- **Not resolved by AUD-D05:** Event-time versus current target scope after a target is moved/archived, and representation of multi-target scope in the shared event contract remain technical dependencies under AUD-D17 and owner-module schema review. No scope column or migration is approved.
- **TBD:** Whether impersonated users, support agents, auditors, or external compliance roles receive separate audit access.

## 6. Module overview and entry points

| Surface | Source reference | Evidence status |
|---|---|---|
| Super Admin Audit Logs page | Page–DB Mapping original/v2: Super Admin → Audit Logs → AuditLog + User | Source-confirmed page/entity mapping |
| Super Admin dashboard recent audit activity | Page–DB Mapping original/v2 maps AuditLog to dashboard | Source-confirmed entity mapping; widget behavior TBD |
| Profile & Settings audit records | Page–DB Mapping original/v2 maps AuditLog + User | Source-confirmed mapping; view/actions TBD |
| Security / Sessions page | Page–DB Mapping maps RefreshSession + User | Source-confirmed page mapping; audit-event linkage TBD |
| Audit query endpoint | Prior forensic reconstruction: `GET /audit/entries` | Legacy-verified in prior forensic record |
| Cross-module write instrumentation | Prior forensic reconstruction: `@AuditAction`, AuditInterceptor, explicit AuthService inserts | Legacy-verified in prior forensic record |

## 7. Functional inventory

| ID | Function | Evidence / status |
|---|---|---|
| AUD-F001 | Record audit events for sensitive actions | Successful catalogue-required operations and module-classified failures are covered by adopted AUD-D03; exact event names/triggers remain owner-module responsibilities |
| AUD-F002 | Record actor/action/target/time/context fields | Source-confirmed schema fields; legacy resource/context capture defect reported |
| AUD-F003 | Query and list audit logs | Page/entity mapping source-confirmed; legacy endpoint reported |
| AUD-F004 | Filter/search audit logs | UI legacy filters reported; target filter vocabulary TBD |
| AUD-F005 | Cursor pagination and ordering | Legacy endpoint reported; stable ordering defect reported |
| AUD-F006 | View audit entry details/context | Derived from audit log purpose; detail view not explicit |
| AUD-F007 | Display recent audit activity on dashboard | Source-confirmed mapping; exact limit/columns TBD |
| AUD-F008 | View security/session events | Security/session page source-confirmed; event taxonomy and filter mapping TBD |
| AUD-F009 | Enforce audit access permissions and data scope | Source-confirmed RBAC rules |
| AUD-F010 | Handle audit write failures | Prior legacy failure mode reported; target durability policy TBD |
| AUD-F011 | Redact/minimize sensitive metadata | AUD-D06 adopts strict per-event allowlist/default-deny storage policy; exact allowed keys/shapes and size limits remain owner/technical deliverables |
| AUD-F012 | Audit authentication and impersonation events | Module 1 AUTH-D15 explicitly includes successful and failed login plus identity/session events; failed-login audit coverage is adopted under AUD-D03, while taxonomy and actor/outcome representation remain open |
| AUD-F013 | Retain, export, or purge audit records | No source-defined export/retention/purge behavior; capability/policy TBD |

## 8. Data and state reference

### 8.1 Conceptual source schema (Schema document)
| Field | Type | Source description |
|---|---|---|
| id | varchar | Record identifier |
| action | varchar(100) | Action/event name |
| actorId | varchar | Actor user identifier |
| targetId | varchar(255) | Target record identifier |
| targetType | varchar(100) | Target entity type |
| metadata | json | Context |
| ipAddress | varchar(255) | Request IP |
| userAgent | varchar(1000) | Client user-agent |
| createdAt | timestamp | Event timestamp |

### 8.2 Archived legacy schema — source rechecked
The archived backend prisma/audit/schema.prisma defines model AuditEntry in PostgreSQL schema audit, mapped to audit_entries. Fields are id (UUID), nullable tenantId, nullable actorUserId, action (varchar(128)), nullable resourceType (varchar(64)), nullable resourceId (UUID), nullable ipAddress (varchar(50)), nullable userAgent (varchar(500)), metadata (JSON, default {}), and occurredAt (timestamptz). Indexes are declared on (tenantId, action), actorUserId, and occurredAt.

**Schema divergence:** the supplied conceptual target source defines AuditLog fields `id`, `action` (varchar(100)), `actorId`, `targetId` (varchar(255)), `targetType` (varchar(100)), `metadata`, `ipAddress` (varchar(255)), `userAgent` (varchar(1000)), and `createdAt`. It does not define `tenantId`, `subjectId`, or a dedicated result/status field. The archived legacy schema contains nullable `tenantId`, but no `subjectId` or result/status column, and uses different names/types/lengths. **AUD-D01 is adopted:** the conceptual target field names are canonical. Any legacy-to-target translation during migration or integration must be explicit; this decision does not approve a database migration, runtime schema, or code implementation. **AUD-D04 adopts the conceptual actor/subject/target distinction without adding a `subjectId` column:** an impersonated subject is separately represented in event context. **AUD-D06 adopts strict per-event metadata allowlists with default deny:** only explicitly approved keys/values may be persisted; exact subject-context key/encoding and shared envelope remain AUD-D17. Scope semantics remain AUD-D05. No AuditLog field or migration is introduced by AUD-D06.

#### Archived-to-target field correspondence (reference only; not a migration specification)

| Canonical target field | Archived legacy field | Boundary / validation note |
|---|---|---|
| `id` | `id` | Target source says varchar; legacy source uses UUID. Representation conversion requires technical validation. |
| `action` | `action` | Target length is varchar(100); legacy length is varchar(128). No truncation/normalization behavior is approved here. |
| `actorId` | `actorUserId` | Explicit mapping only; AUD-D04 requires this to preserve the actual initiating actor, not overwrite it with an impersonated subject. Session linkage remains AUD-D19. |
| `targetId` | `resourceId` | Target source says varchar(255); legacy source uses UUID. Validate conversion and target semantics. |
| `targetType` | `resourceType` | Explicit mapping only; target and legacy length limits differ. |
| `metadata` | `metadata` | Transfer is subject to the adopted AUD-D06 strict per-event allowlist/default-deny policy; only fields approved for that event may be persisted. Exact event key/type/size manifest remains to be specified. |
| `ipAddress` | `ipAddress` | Target length is varchar(255); legacy length is varchar(50). Trusted-proxy/privacy handling remains AUD-D15. |
| `userAgent` | `userAgent` | Target length is varchar(1000); legacy length is varchar(500). Privacy/normalization remains AUD-D15. |
| `createdAt` | `occurredAt` | Target source says timestamp; legacy source uses timestamptz. Time-zone and conversion semantics require technical validation under AUD-D17. |
| — | `tenantId` | No corresponding target AuditLog field is defined. Scope/relationship design remains AUD-D05; do not copy this column by default. |
| — | No legacy field | Target source does not define `subjectId` or a dedicated result/status column. AUD-D04 adopts a separate logical subject in event context, not a new column; AUD-D06 requires any subject attribute to be explicitly allowlisted for that event; exact key/encoding remains AUD-D17. |

This correspondence documents field lineage only. It does not specify SQL transformations, nullability, constraints, indexes, tenant-scope joins, compatibility DTOs, backfill rules, or deployment steps.

### 8.3 State/lifecycle
Audit events are modeled as historical records. The source schema contains no status/state field. **Derived:** events should not be treated as mutable workflow records. Whether update/delete are technically prevented is TBD.

## 9. Cross-module consistency

| Module | Relationship | Issue / coordination |
|---|---|---|
| 1 Authentication & User Lifecycle | Login, logout, MFA, session revocation, impersonation | AUTH-D15 owns event scope; AUD-D03 governs classified failure capture; AUD-D04 adopts actual actor vs impersonated subject vs affected target. D06/D17 define safe event-context encoding. |
| 2 College / Department / Section Management | Organizational scope changes | Audit tenant/department/section mutations and scope changes. |
| 3 Subscription & Seat Management | Billing and subscription actions | Sensitive financial event coverage and data minimization. |
| 4 Course & Enrollment | Academic resource mutations | Audit create/update/delete and enrollment changes where policy requires. |
| 5 Problem Management | Problem/test-case administration | Audit administrative changes; avoid recording secret test case contents. |
| 6 Code Submission & Judge0 | Student submissions/execution | Decide whether code submissions are audit events; avoid source-code/secret leakage. |
| 7 Test Case Evaluation | Verdict/grading updates | Define audit vs operational logs and regrade event capture. |
| 9 Assessments | Assessment create/update/review | Audit publication, configuration, access, and anti-cheat review. |
| 10 Groups | Membership/access boundary changes | Audit membership changes where policy requires. |
| 11 Contests | Registration, scoring, ranking/admin actions | Audit sensitive contest administration. |
| 12 Certificates | Issuance/revocation | Audit credential issuance and revocation. |
| 13 Notifications | Audit event notification delivery | Event-to-notification policy is not defined. |
| 14 Support Tickets | Ticket/comment/verification actions | Module 14 decision TICKET-D17 references audit policy; keep linked. |
| 16 Student Analytics | Audit data may feed reports | Do not treat raw audit logs as analytics without approved privacy/aggregation rules. |
| 17 Functional State Machines | Lifecycle changes | Define which transitions must emit audit events. |
| 18 Edge Cases & Failure Handling | retries, duplicates, consistency | Define audit behavior on retries, concurrency, and partial failures. |

### 9.1 Historical implementation crosswalk — legacy behavior is not target policy

**Archived backend snapshot:** dezprox25/Dezolver-old-code- at commit 1225202b5f463309f22c638cf48c10001a61a6c4.  
**Archived frontend snapshot:** dezprox25/Dezolver-frontend at commit 6a4291fae561c02edba5448615317e366c241390.

| Area | Legacy behavior directly observed | Current target-source boundary |
|---|---|---|
| Persistence model | Backend Prisma defines AuditEntry in audit.audit_entries; its fields and lengths differ from the conceptual target AuditLog. | Canonical target field names are adopted under AUD-D01; explicit legacy translation is summarized in §8.2. No migration or runtime persistence design is approved. |
| Write instrumentation | AuditAction metadata decorator exists; AuditInterceptor reads it and invokes an audit insert after a successful handler emission. | The target event catalogue and required coverage are not specified by the schema or RBAC. Do not infer target annotation coverage from legacy instrumentation. AUD-D02/D17. |
| Event context | The interceptor writes actor/action/IP/user-agent but does not populate resourceType/resourceId and hardcodes metadata to {}. | AUD-D04 adopts separate actor/subject/target concepts. AUD-D06 adopts default-deny per-event metadata allowlists; any subject attribute must be approved in that event's allowlist. Exact key/encoding and envelope remain AUD-D17; do not copy legacy omissions as target rules. |
| Failure capture and durability | The interceptor uses RxJS tap for successful emissions, creates a fire-and-forget Prisma write, and swallows rejected insert promises with an empty catch. Failed request paths do not run that success callback. | AUD-D03 now requires module-classified failures as well as successful catalogue-required actions; legacy success-only instrumentation is not the target rule. Audit-store durability, fail-open/fail-closed behavior, retry, and observability remain AUD-D07/D08/D17/D18. |
| Redaction | LogRedact metadata and redactFields helper exist, but AuditInterceptor does not read the redaction metadata key or call the helper. | No legacy redaction guarantee is adopted. AUD-D06 now adopts strict per-event allowlist/default-deny storage policy for every writer; the presence of legacy helpers is not evidence that it is enforced. |
| Actor/impersonation | Auth service directly writes user.login.success and user.impersonate.start; the impersonation controller is also decorated with the same user.impersonate.start action. | Actor/subject/target meaning is adopted under AUD-D04; duplicate ownership/deduplication remains AUD-D08 and session linkage remains AUD-D19. |
| Query API | Backend exposes GET /audit/entries with action, actorUserId, from, to, limit (default 50), and cursor filters. Access requires legacy read:audit. | Target sources do not specify API routes, parameters, defaults, DTOs, or pagination. Do not treat this endpoint as approved. AUD-D12/D16. |
| Query scope | Backend applies tenantId = principal.tenantId unless the principal has legacy role platform_admin; that role receives global querying. | Target RBAC roles are SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT, with College/Department/Section/Group scope. Target AuditLog schema does not list tenantId; current scope implementation needs an explicit model. AUD-D05. |
| Legacy roles and route access | Backend grants read:audit to college_admin, platform_moderator, and platform_admin; frontend route allows only platform_admin and platform_moderator. | Neither legacy roles nor their route gate override target RBAC. AUD-D05 adopts target-resource data scope for scoped staff; exact page availability and field/detail projections remain open under AUD-D12/D16. |
| Read response contract | Controller returns { items, nextCursor }; EnvelopeInterceptor only treats data as paginated when items and pagination are both present. The frontend service expects an array at res.data.data and pagination at res.data.pagination. | No target wire response or API contract is source-defined. This legacy mismatch is not a target response requirement. AUD-D01/D12. |
| Frontend field contract | Legacy frontend expects target-style actorId, targetId, targetType, and createdAt fields plus optional actorEmail/actorRole; backend model returns actorUserId, resourceId, resourceType, and occurredAt, and the list query does not join user/person fields. | Canonical AuditLog field names are adopted under AUD-D01; actor enrichment, response DTO shape, and role-based projection remain unspecified under AUD-D16. |
| Pagination ordering | Controller orders by occurredAt DESC while using an ID cursor without an explicit ID tie-break sort. | Target ordering/cursor consistency is not specified; coordinate with Module 18. AUD-D12 and Module 18. |
| Security event display | Legacy frontend filters auth. actions; backend emits auth/session actions under user.*, including user.login.success, user.logout, user.logout.all, and user.mfa.*. | Target security taxonomy is not defined. Do not import either prefix without an approved taxonomy. AUD-D13. |
| Export/retention/SIEM | Earlier forensic report states the legacy system has no export endpoint, automated retention/archive/purge, or external SIEM integration. These absence claims are retained as report evidence. | Current target sources do not select whether these capabilities exist. AUD-D09/D10/D11/D18/D20. |

**Target-source tension:** Page–DB Mapping gives the dedicated Audit Logs page to SUPER_ADMIN, while RBAC grants scoped View permission to FINANCE_TEAM, HOD, and MANAGER; Profile & Settings mappings also include AuditLog without describing the UI behavior. AUD-D05 now resolves the data-scope rule as target-resource scope, but it does not determine whether scoped staff receive a dedicated page or a Profile & Settings surface, nor their field/detail projections. Keep those UI and visibility details under AUD-D12/D16. Page–DB Mapping does not grant Student access; RBAC grants Student no Audit Logs permission.

**Evidence limitation:** the earlier report claims exactly 89 annotated controller endpoints; this pass verified the decorator/interceptor mechanism and relevant individual source files but did not independently recount all annotations. Do not use 89 as a target coverage requirement.

### 9.2 Adopted audit coverage governance — AUD-D02

**Decision:** Option A — central mandatory baseline plus module-owned event catalogues. The governance model was adopted by the product owner on 2026-11-10.

#### Mandatory baseline anchors and source candidates

The central baseline must preserve these concrete owner-module requirements already present in adopted product decisions:

1. **Security, identity, authentication and sessions — Module 1 AUTH-D15:** successful/failed login, logout/session revocation, password/MFA changes, user creation/update/suspension/deactivation, role/scope changes, impersonation, and profile changes. AUTH-D15 does not itself enable the MFA feature; MFA events apply only when that feature is available.
2. **Organisational structure and review history — Module 2 ORG-D04, ORG-D22 and ORG-D27:** onboarding review actions must remain in audit history; controlled College/Department hierarchy migrations specifically identified by adopted decisions require audit.
3. **Commercial and financial administration — Module 3 SUB-D37:** Plan, quote, subscription, invoice, payment, refund, seat purchase/allocation/override, and access-impact actions must be audited.

The source RBAC document additionally identifies candidate areas for owner-module catalogues: College creation/update/deletion; Department/Section changes; subscription changes; invoice/payment administration; Course/Lab/academic-resource changes; Assessment/Contest administration; Group membership/access changes; important configuration changes; and other sensitive administrative operations. These are source candidates, not individually approved event definitions merely because they appear in the RBAC list. Each relevant module must confirm whether each candidate is required or not required and document the rationale.

#### Module-owned catalogue responsibility

- Each relevant module maintains the exact actions, trigger conditions, and event names for the operations it owns, following the central baseline anchors above.
- The owning module must classify applicable source RBAC candidates as **required** or **not required**, with a rationale. Do not leave the RBAC candidate list as an unreviewed implicit requirement.
- The module owning the business operation defines the functional event trigger and expected business context. Module 15 maintains the shared audit policy and consolidated coverage view.
- A database write is not automatically an audit event merely because it is a write. Routine page views/reads are not automatically included; read/access auditing must be explicitly classified.
- A prior legacy endpoint/decorator count is not a target coverage catalogue. Historical instrumentation is evidence only and cannot replace module-owned catalogues.
- AUD-D07/D08, AUD-D13, and AUD-D15–D20 continue to govern durability, duplicate handling, taxonomy, IP/user-agent, cross-module contract, audit integrity/access, and retention. AUD-D04 adopts actor/subject/target separation; AUD-D06 now governs strict per-event metadata allowlists/default deny, while exact subject-context key/encoding and the shared envelope remain AUD-D17. AUD-D03 separately defines classified failure coverage.

| Owner / evidence | Adopted or source-defined coverage to carry into the catalogue |
|---|---|
| Module 1 — AUTH-D15 | Successful/failed login; logout/session revocation; password/MFA changes; user create/update/suspend/deactivate; role/scope changes; impersonation; profile changes |
| Module 2 — ORG-D04, ORG-D22, ORG-D27; RBAC source | Onboarding review actions; controlled College/Department hierarchy migrations explicitly requiring audit; other College/Department/Section mutations remain RBAC candidates pending owner classification |
| Module 3 — SUB-D37 | Plan versions; quotes; subscription changes; invoices; payment attempts/confirmation/refunds; seat purchases/allocations/overrides; access impact |
| Remaining owning modules — RBAC source | Course/Lab/academic-resource administration; Assessment/Contest administration; Group membership/access; important configuration and other sensitive administrative operations. Exact event inclusion must be decided and documented by the relevant owner module. |

### 9.3 Success and failure event coverage — AUD-D03 and AUD-D21

**Decision:** Option A — successful catalogue-required actions plus failures explicitly classified by the owning module. Adopted by the product owner on 2026-11-10.

- Every successful operation included in an approved owner-module event catalogue must produce its defined audit event.
- A failed operation produces an audit event only when the owning module has explicitly classified that failure condition as audit-required. The module must identify the failure class/trigger in its catalogue; the rule is not a blanket instruction to log all failed requests.
- Existing adopted failure anchors remain mandatory:
  - **Failed login:** Module 1 AUTH-D15 explicitly includes successful and failed login. Failed login attempts must therefore be audited, without recording passwords, tokens, MFA secrets, recovery codes, or raw credential payloads.
  - **Failed or timed-out payment attempt:** Module 3 SUB-D31 requires failed/time-out attempts to remain traceable, while SUB-D37 adopts audit coverage for payment attempts. Treat the failed/time-out attempt as part of the Module 3 audited payment-attempt catalogue; preserve its retry/reconciliation identity and never fabricate payment success.
  - **Other security/authorization failures:** capture only where the owner module classifies the failure as security-sensitive and required. A 403 response by itself does not automatically create an audit event.
- Do not automatically audit every HTTP 4xx/5xx, validation error, malformed request, ordinary business-rule rejection, or dependency error. The owning module may classify a specific failure class as required where the risk and expected value justify it.
- **Audit persistence failure is a separate concern:** failure to durably write a required audit event is governed by AUD-D07/D08 and Module 18, not by the business-operation failure rule in AUD-D03.
- **Preserve the Module 8 exception:** LAB-D35 requires fail-closed behavior for required privileged Lab audit actions when audit cannot be durably recorded. This remains a Lab-owned adopted rule; it must not be generalized to every module without owner approval.
- AUD-D03 does not add a `result`/`status` column to the canonical AuditLog schema. How an event's outcome is represented in the action name, metadata, or shared event envelope remains a separate schema/privacy/contract question under AUD-D06/D13/D17.

| Failure category | Audit requirement after AUD-D03 | Owner evidence |
|---|---|---|
| Successful catalogue-required operation | Audit event required | AUD-D02 and owning module catalogue |
| Failed login | Audit event required | AUTH-D15 |
| Failed/timed-out payment attempt | Audit event required as a classified payment-attempt event; preserve retry/reconciliation linkage | SUB-D31 and SUB-D37 |
| Specific authorization/security failure | Audit only when the owning module explicitly classifies it as required | RBAC source says failed operations may be recorded where required; owner catalogue must define scope |
| Ordinary validation/business-rule rejection or generic 4xx/5xx | No blanket audit event; owner may explicitly classify a particular condition | AUD-D03 |
| Audit writer/database/queue unavailable | Apply AUD-D07/D08 and Module 18; do not confuse persistence failure with business-operation failure | AUD-D07; Module 18 |
| Required privileged Lab audit action cannot be durably recorded | Fail closed for the Lab-owned action class | LAB-D35; do not generalize globally |

### 9.4 Adopted metadata and privacy policy — AUD-D06

**Decision:** Option A — strict per-event allowlist with default deny. Adopted by the product owner on 2026-11-10.

- Every audit event must have an explicitly defined metadata allowlist owned through the relevant event/module specification. The allowlist identifies permitted keys and expected value shapes/types. A field is not permitted merely because it exists in a request, domain object, database row, or legacy metadata payload.
- **Default deny:** only explicitly approved keys and values may be persisted. Unknown, unapproved, malformed, or out-of-contract fields must not be persisted. The producer may reject invalid metadata or omit the unapproved field; the exact reject-versus-omit behavior and error/telemetry contract remain technical details under AUD-D17/AUD-D07.
- Raw request bodies and unrestricted object dumps must never be copied into audit metadata.
- The following must never be persisted in audit metadata: passwords/password hashes, access/refresh tokens and token hashes, MFA secrets, recovery codes/secrets, payment credentials/card data/provider secrets/raw payment payloads, and private source code or hidden/private test-case contents.
- Personal information must be minimized. Include only attributes necessary for the approved audit purpose and explicitly allowlisted for that event; the allowlist is not blanket approval to collect available user data.
- The same policy applies to every write path, including HTTP interceptor/decorator writers, manual service writers, workers, provider callbacks, and future producers. A path that bypasses the HTTP interceptor does not bypass AUD-D06.
- Validate permitted metadata against its event-specific structure, value types, field constraints, and approved total-size/nesting limit before persistence. Numerical limits and exact overflow behavior remain to be specified; see AUD-QA-080.
- This is a storage-time rule. Viewer-specific masking/projection remains AUD-D16; IP/user-agent collection and retention remain AUD-D15/D10; exact event-context key/serialization and shared envelope remain AUD-D17. A masked UI is not a substitute for excluding secrets from storage.
- AUD-D06 does not change the conceptual AuditLog schema, add columns, prescribe automatic hashing, or authorize implementation/migration. Exact per-event allowlist manifests remain part of owner-module event-catalogue work.

| Data category | AUD-D06 storage rule | Related owner |
|---|---|---|
| Passwords, password hashes, tokens/token hashes, MFA secrets, recovery material | Never persist | Module 1 / all producers |
| Payment credentials, card data, provider secrets, raw payment payloads | Never persist | Module 3 / all payment producers |
| Private source code, hidden/private test-case contents | Never persist as audit metadata | Modules 5–7 / all producers |
| Personal/user context | Minimize; persist only event-specific allowlisted attributes necessary for the audit purpose | Owning module / AUD-D17 |
| Unknown or unapproved metadata keys | Reject or omit; never persist | Every audit producer |
| IP address and user-agent | Governed separately; do not treat metadata allowlist as permission to collect them | AUD-D15 |

### 9.5 Shared metadata ownership — AUD-D06

AUD-D06 is a platform-wide storage rule, while the module that owns an audited operation owns the exact allowlist for that event. Each producer module must document the permitted metadata keys and value shapes/types in its own event/function specification; fields must not be inferred from request bodies, database objects, or legacy payloads. The same rule applies to interceptor/decorator writers, manual service writers, workers, and provider callbacks. Module 15 owns the common policy and review boundary, not an unrestricted generic payload schema.

Cross-module guardrails include: Module 1 must never emit credential material; Module 2 should use only approved organization-change facts rather than raw entity snapshots; Module 3 may use only explicitly approved safe financial references and must exclude payment credentials/provider payloads; Modules 5–7 must exclude source code and hidden/private test content; Module 8 must exclude Student source/Judge0/hidden-test data; and Module 14 must not copy internal ticket/comment bodies by default. These examples do not define the final per-event manifests. Each owner remains responsible for specifying its exact allowlist before implementation.

### 9.6 Business rules and validations

- Only successful actions classified as required in the central baseline/owner catalogue are audited; failures are captured only when the owning module explicitly classifies them (AUD-D02/D03).
- Actor, impersonated subject, and affected target remain distinct (AUD-D04). Scoped visibility follows the target resource and viewer membership (AUD-D05).
- Metadata uses a strict per-event allowlist with default deny; prohibited secret/raw content classes remain excluded (AUD-D06).
- Result/Status representation remains open (AUD-D21). TargetType-to-organization mapping and unavailable-target handling remain open (AUD-D22).
- The field-level source constraints and audit validations are detailed in AUD-F001–F013, especially 6.6/6.9.

### 9.7 Notifications, audit, and integrations

- The owning module controls business-event classification and producer metadata manifests; Module 15 controls the central audit contract.
- Module 13 owns notification recipients/channels/delivery; an audit record does not imply a notification.
- Module 18 owns shared retry/recovery mechanics; AUD-D07/D08 remain open for audit durability and duplicate handling.
- Cross-module event names, shared envelope, outcome representation, and target-scope resolution remain open under AUD-D17/D21/D22.

### 9.8 Edge cases and failure handling

- Unscoped, ambiguous, deleted, archived, moved, or unresolvable targets must not be shown to scoped roles unless an adopted resolver establishes safe scope (AUD-D05/D22).
- Failed login and failed/timed-out payment attempts remain required owner-classified examples (AUTH-D15, SUB-D31/SUB-D37); generic 4xx/5xx are not automatically audited (AUD-D03).
- Audit-store failure must not be silently ignored; operation response, durability, retry, and deduplication remain AUD-D07/D08 and Module 18.
- Preserve LAB-D35 only for required privileged Lab audit actions; do not generalize that fail-closed rule to all modules.
- All writer paths must enforce AUD-D06 before persistence.

### 9.9 Acceptance criteria and QA coverage

The 13 function specifications AUD-F001–F013 are traced to the 123 cases in [QA-TEST-CASES.md](./QA-TEST-CASES.md). Decision-dependent cases remain blocked/policy-dependent until their referenced decisions are adopted. The QA suite has not been executed or marked passed by this document repair.

### 9.10 Source references

The authoritative source set and evidence labels are listed in §3. Key permitted sources for this audit module are `docs/source-text/RBAC.md` §9 and its audit matrix, the conceptual AuditLog schema, and Page–DB Mapping v2. Adopted owner anchors used here are AUTH-D15, ORG-D04/ORG-D22/ORG-D27, and SUB-D37. Archived implementation descriptions remain historical evidence only.

## 10. Decision log

**Decision inventory:** 22 decisions total; AUD-D01–D06 adopted (6); AUD-D07–D22 open (16). No D07–D22 option has been adopted.

| ID | Decision required | Options / considerations | Status |
|---|---|---|---|
| AUD-D01 | Canonical audit field naming and schema | Adopt the conceptual target `AuditLog` schema as canonical; explicitly map legacy fields only where migration/integration requires it | **Adopted — Option A (2026-11-10)** |
| AUD-D02 | Audit event coverage catalogue | Central mandatory baseline anchors from adopted owner decisions plus detailed event catalogues owned by each relevant module; owners classify source RBAC candidates as required/not required with rationale | **Adopted — Option A (2026-11-10)** |
| AUD-D03 | Success and failure event coverage | Audit every successful catalogue-required action; also audit only those failed conditions explicitly classified as required by the owning module, preserving adopted failed-login and failed/timed-out payment-attempt requirements; do not log every 4xx/5xx | **Adopted — Option A (2026-11-10)** |
| AUD-D04 | Actor vs subject/target representation | Keep the actual authenticated initiating principal as actorId; represent an impersonated subject separately in approved event context; identify the affected resource independently as targetId/targetType; do not add a subjectId AuditLog column | **Adopted — Option A (2026-11-10)** |
| AUD-D05 | Tenant/department/section scope semantics | Derive event visibility from the affected target resource's authoritative organizational relationship, bounded by the viewer's active membership and Audit Logs View permission; actor/subject memberships do not independently govern visibility; unscoped/ambiguous events are not shown to scoped roles by default; SUPER_ADMIN retains global view | **Adopted — Option A (2026-11-10)** |
| AUD-D06 | Metadata allowlist and PII redaction | Strict per-event allowlist with default deny; only approved keys/values persist; unknown fields are rejected or omitted; exclude secrets/raw request bodies/private source code; minimize necessary personal data; apply consistently to interceptor and manual writers | **Adopted — Option A (2026-11-10)** |
| AUD-D07 | Audit durability on DB/queue failure | Synchronous transaction, outbox, durable queue, fail-closed vs fail-open | Open |
| AUD-D08 | Duplicate audit event policy | Idempotency key/event ID; accept duplicate attempts; dedupe rules | Open |
| AUD-D09 | Record immutability and tamper evidence | DB constraints/permissions, append-only storage, hash chain/WORM/other | Open |
| AUD-D10 | Retention, purge, legal hold, and archival | Retention period, archive, deletion/hold authority | Open |
| AUD-D11 | Export capability | No export; CSV/JSON; privileged export; redaction and audit of export itself | Open |
| AUD-D12 | Audit Logs UI filters and search | Time range, actor, action, target type/id, result, security category, text search | Open |
| AUD-D13 | Security event taxonomy | Canonical event prefixes and mapping for auth/session/MFA/impersonation/authorization | Open |
| AUD-D14 | Dashboard recent activity | Count, sort, fields, scope, refresh, empty/error states | Open |
| AUD-D15 | IP/user-agent handling | trusted proxy rules, normalization, retention, privacy limits | Open |
| AUD-D16 | Audit record detail and metadata visibility | Role-based masking; internal sensitive metadata; target link behavior | Open |
| AUD-D17 | Cross-module event contract | Common schema, event names, producer ownership, versioning; coordinate AUD-D21 outcome representation and AUD-D22 target-scope mapping | Open |
| AUD-D18 | Logging/audit separation | What belongs in audit records vs application logs/metrics/traces | Open |
| AUD-D19 | Impersonation session-to-audit linkage | Session reference/correlation, lifecycle linkage and event attribution details while preserving AUD-D04 actor/subject/target separation | Open |
| AUD-D20 | Audit data access auditing | Whether every audit query/export must itself be recorded | Open |
| AUD-D21 | Audit outcome representation | RBAC §9.2 calls for Result/Status (succeeded/failed), but AuditLog has no such field; options are allowlisted metadata, action-name encoding, or a new column (conflicts with AUD-D01) | Open |
| AUD-D22 | TargetType-to-organization scope mapping and unavailable targets | Define authoritative relationship per targetType and safe handling for deleted, archived, moved, multi-target, or unresolvable resources; no new AuditLog scope columns assumed | Open |



**AUD-D01 decision record — 2026-11-10:** Option A was selected by the product owner. The conceptual target `AuditLog` fields listed in §8.1 are canonical: `id`, `action`, `actorId`, `targetId`, `targetType`, `metadata`, `ipAddress`, `userAgent`, and `createdAt`. Archived `AuditEntry` names such as `actorUserId`, `resourceId`, `resourceType`, and `occurredAt` are legacy-only and require an explicit mapping if encountered during migration or integration. No `tenantId`, `subjectId`, or result/status column is added to the target schema by this decision. AUD-D04 defines subject as a separate logical identity in event context, and AUD-D05 defines target-resource-based visibility; neither decision adds a schema field. These are documentation/product decisions only and do not authorize schema migration, database or code changes.

**AUD-D02 decision record — 2026-11-10:** Option A was selected by the product owner. Audit governance uses a central mandatory baseline plus module-owned event catalogues. The concrete baseline anchors are existing adopted event scopes from Module 1 AUTH-D15, Module 2 ORG-D04/ORG-D22/ORG-D27, and Module 3 SUB-D37. Additional candidate actions are drawn from the source RBAC audit list and must be classified by their owning module as required or not required, with rationale. Each owner defines the precise event names and triggers. This decision does not make every database write or routine read auditable; at the time of adoption, actor/subject representation was separately unresolved and has since been decided under AUD-D04. Scope, metadata, retention, event envelope, durability, and deduplication remain governed by their owner decisions. The outcome gap is tracked as AUD-D21 and targetType-to-organization resolution as AUD-D22; both remain Open. No implementation is authorized.

**AUD-D03 decision record — 2026-11-10:** Option A was selected by the product owner. Every successful catalogue-required action must generate its defined audit event. A failed operation must generate an audit event only when the owning module explicitly classifies that failure condition as required. This preserves mandatory failed-login capture in AUTH-D15 and failed/timed-out payment-attempt traceability/audit in SUB-D31/SUB-D37. Other security/authorization failures may be captured when explicitly classified; ordinary 403s and generic 4xx/5xx are not automatically audited. Audit-writer/database/queue failures remain AUD-D07/D08/Module 18, and LAB-D35 remains a Lab-only fail-closed rule for required privileged Lab audit actions. AUD-D03 does not add a result/status column or determine the event outcome representation. AUD-D21 remains open to decide whether the outcome is stored through an event-specific metadata key, action-name encoding, or a schema change; a new column conflicts with adopted AUD-D01 unless reopened. No implementation is authorized.

**AUD-D04 decision record — 2026-11-10:** Option A was selected by the product owner. The authenticated initiating principal remains the actor and is recorded as `actorId`; during authorized impersonation, the impersonated person is represented separately as the subject in approved event context; the actual affected resource is independently represented by `targetId`/`targetType`. Actor, subject and target must not be conflated. The canonical AuditLog schema remains unchanged: no dedicated `subjectId` column is added. AUD-D06 adopts strict per-event default-deny metadata allowlists, so a subject attribute may be stored only when explicitly approved for that event; exact key, encoding and shared envelope remain AUD-D17. The exact impersonation-session linkage remains AUD-D19. Where no authenticated principal exists (for example, a failed login before principal establishment), an unverified client-claimed identity must not be written as `actorId`; anonymous/system actor representation remains a separate contract detail. This is a documentation/product decision only and does not authorize implementation or migration.

**AUD-D05 decision record — 2026-11-10:** Option A was selected by the product owner. For FINANCE_TEAM, HOD and MANAGER, the organizational scope of the affected target resource determines whether an audit event is visible, and the viewer's own active membership scope is the maximum boundary. The viewer must also have the existing Audit Logs View permission. The actor's and any impersonated subject's organizational memberships do not independently grant or restrict event visibility. AUD-D22 remains open for the authoritative targetType-to-organization mapping and behavior when a target is moved, deleted, archived, or unresolvable. Server-side target-resource scope must be applied in the database query before pagination and consistently for list, detail, cursor, and any available dashboard/export surfaces. Client-provided filters may narrow but never widen the scope. Events without an authoritative organizational target, with unresolved scope, or with an unsafe multi-target/cross-scope mapping are not visible to scoped roles by default; SUPER_ADMIN retains the existing global view. Do not infer scope from actorId, subject context, client-supplied IDs, or an unverified login identifier. AUD-D05 does not add tenantId/collegeId/departmentId/sectionId/groupId columns to AuditLog and does not approve a migration. Event-time versus current scope after target movement/archive and multi-target scope representation remain open under AUD-D17 and AUD-D22; the exact targetType-to-organization resolver and deleted/archived/unresolvable-target handling are not adopted. Exact page availability and field/detail projection remain AUD-D12/D16. No implementation is authorized.

**AUD-D06 decision record — 2026-11-10:** Option A was selected by the product owner. Audit metadata follows a strict per-event allowlist with default deny. Each owning event/module specification must enumerate permitted metadata keys and value shapes/types. Unknown, unapproved, malformed, or out-of-contract fields are not persisted; the producer may reject invalid metadata or omit unapproved fields, with exact reject-versus-omit and error behavior remaining a technical contract detail. Raw request bodies and unrestricted object dumps are prohibited. Passwords/password hashes, access/refresh tokens/token hashes, MFA secrets, recovery codes/secrets, payment credentials/card data/provider secrets/raw payment payloads, and private source code or hidden/private test-case contents must never be persisted. Personal data is minimized and only specifically necessary allowlisted attributes may be stored. The rule applies uniformly to interceptor, manual service, worker, and provider-callback writers. Permitted metadata must be validated for structure, types and approved size/nesting limits; exact numerical limits and overflow behavior remain open technical details. Viewer masking remains AUD-D16, IP/user-agent handling AUD-D15, and exact event-context key/serialization/shared envelope AUD-D17. AUD-D06 does not alter the AuditLog schema, prescribe automatic hashing, or authorize implementation/migration. No runtime enforcement is claimed.



**AUD-D21 decision record — Open:** The RBAC source (Section 9.2) lists Result/Status (succeeded or failed) as required audit information, but the conceptual AuditLog schema contains no dedicated result/status field and adopted AUD-D01 adds none. This gap affects AUD-D03 because success/failure classification needs an agreed representation and may affect AUD-D12 filters and AUD-D17 event-envelope consumers. **Options:** (a) encode an outcome key/value in event metadata, permitted only when explicitly included in that event's AUD-D06 allowlist; (b) encode outcome in the canonical action name, which requires consistent taxonomy rules under AUD-D13/D17; (c) add a dedicated schema column, which requires reopening the adopted AUD-D01 schema decision and a separate migration. **Recommendation (unapproved):** prefer (a) only if an explicit per-event allowlisted key/value contract is adopted; otherwise keep outcome in the action taxonomy under a documented convention. Do not add a column or assume a value shape now. **Owner:** Module 15/Product Owner, with Security/Privacy, Architecture, QA and producing-module owners. **Dependencies:** AUD-D01/D03/D06/D12/D13/D17 and producer event manifests. **Status: Open.**

**AUD-D22 decision record — Open:** AUD-D05 adopts target-resource-based visibility but the AuditLog schema stores only targetId and targetType; it does not store an organizational scope column. The platform therefore needs a server-side mapping from each supported targetType to its authoritative College/Department/Section/Group relationship, including behavior when the resource is moved, deleted, archived, missing, or spans multiple scopes. **Options:** (a) an owner-maintained resolver per targetType using the resource's authoritative current organization relationships; (b) an owner-approved event-time scope snapshot in event context, subject to AUD-D06 per-event allowlisting and AUD-D17 envelope rules; (c) fail closed for scoped viewers whenever the target cannot be resolved unambiguously, with SUPER_ADMIN retaining global view. These options may be combined only through an explicit owner decision. **Recommendation (unapproved):** require a documented owner resolver for each targetType and retain AUD-D05's safe exclusion for any unresolved/unsafe target; decide event-time versus current-scope history separately. Do not add scope columns to AuditLog by inference. **Owner:** Module 15 with each target-resource owning module and Module 2 for organizational relationships; Product Owner adopts policy. **Dependencies:** AUD-D05/D17, M1/M2 membership, owner entity relationships, and AUD-D10 retention/history. **Status: Open.**
## 11. Document review status

- **Decision inventory:** 22 total; 6 adopted (AUD-D01–D06); 16 open (AUD-D07–D22).
- **Draft completion:** Function inventory, evidence mapping, legacy discrepancies, and decision register prepared.
- **Product approval:** Partial — AUD-D01–D06 adopted on 2026-11-10; AUD-D07–D22 remain open.
- **Security/privacy approval:** Pending.
- **Target behavior approval:** Pending.
- **Implementation readiness:** Not ready until the remaining decisions AUD-D07–D22, exact module-owned event catalogues and per-event metadata allowlists, subject-context/outcome encoding, scope persistence and historical-target behavior, durability/privacy enforcement, and required product, security/privacy, and architecture approvals are complete.
- **Repository status:** Draft; commit does not imply approval.

## 12. Readiness checklist

- [x] Business Flow original/v2 reviewed; lack of audit workflow noted.
- [x] Page–DB Mapping original/v2 reviewed.
- [x] RBAC audit role/scope matrix captured.
- [x] Conceptual AuditLog schema captured.
- [x] Earlier Module 15 forensic reconstruction reviewed as legacy evidence.
- [x] Schema mismatch and prior implementation defects explicitly separated.
- [x] Function-level specifications and QA companion created.
- [ ] Canonical schema/DTO approved.
- [x] Event coverage governance model (central baseline + module-owned catalogues) adopted under AUD-D02.
- [x] Actor/subject/target conceptual separation adopted under AUD-D04; no subjectId column added.
- [x] Target-resource audit visibility policy adopted under AUD-D05; no scope columns added.
- [x] Strict per-event metadata allowlist/default-deny policy adopted under AUD-D06; exact owner event allowlists remain to be specified.
- [ ] Exact module-owned event lists and cross-module producer contract completed.
- [ ] Subject-context encoding, outcome representation, audit durability, privacy, and retention approved.
- [ ] Retention/export/privacy/security policy approved.
- [ ] Target requirements approved.

## 13. Review and approval workflow

1. Product reviews the remaining decisions AUD-D07–D22 and completes the exact event catalogues and metadata allowlists with each owning module.
2. Security/privacy reviews event coverage, per-event metadata allowlists, failure capture, actor attribution, viewer masking, and retention.
3. Architecture reviews durability, event schema, and cross-module producer contract.
4. QA updates blocked tests with approved expected results.
5. Only approved decisions may be converted into target requirements.

## 14. Module 14 Support Ticket audit boundary

**Status:** Cross-module ownership guidance. This section does not adopt TICKET-D17, create a new audit event, or close AUD-D07–D22.

### 14.1 Ownership

- Module 14 owns the SupportTicket and TicketComment business records and must classify which ticket operations are audit-required.
- Module 15 owns canonical AuditLog semantics, central event governance, actor/subject/target attribution, metadata privacy, visibility policy and retention decisions.
- Module 13 owns notification delivery. NotificationType.TICKET does not imply an audit event and an audit event does not imply a notification.
- Module 17 owns the shared transition framework; Module 14 owns its Ticket-specific transition graph.
- Module 18 owns shared retry, idempotency and recovery. It does not choose which Ticket operation is business-critical or audit-required.

### 14.2 Adopted audit rules that apply to any Ticket event

1. The initiating authenticated user is the actor; an impersonated user, if applicable, is a separate subject context under AUD-D04; the SupportTicket or TicketComment is the affected target.
2. For scoped staff viewers, AUD-D05 visibility must be derived from the affected target resource and bounded by the viewer's active membership. Actor or requester membership does not independently grant audit visibility.
3. The current Ticket schema has collegeId but no direct Department/Section/Group scope field. Module 14 must define an authoritative ticket target-scope resolution before scoped audit visibility can be implemented. If scope is unknown or ambiguous, the record is hidden from scoped roles by default; Super Admin retains global view.
4. AUD-D06 applies to every Ticket audit writer: strict per-event allowlist with default deny. Module 14 must list the exact permitted metadata keys and value shapes/types for each required ticket event before implementation.
5. Do not persist raw ticket description, internal comment body, attachments, access credentials, secrets or unrestricted ticket/comment snapshots as audit metadata. A ticket identifier or safe status/action reference may be considered only if explicitly included in the event's allowlist.
6. AUD-D03 applies to failures: a Ticket failure is audited only when Module 14 classifies that exact failure as required. No generic 4xx/5xx or all unauthorized ticket requests are automatically audited.
7. AUD-D07/D08 still govern audit writer durability and duplicate handling. Do not silently catch audit persistence failure. Preserve LAB-D35 as a Lab-only fail-closed rule; it is not a global Ticket or platform policy.

### 14.3 Required Module 14 producer manifest

Before an event is treated as required, Module 14 must provide:

| Manifest item | Required owner detail |
|---|---|
| Action/event name | Exact event name and the Ticket operation it represents |
| Trigger | Successful operation and any explicitly classified failure condition |
| Target | SupportTicket or TicketComment target type/ID and parent relationship where needed |
| Actor/subject | Authenticated actor; separate impersonated subject only where relevant and allowlisted |
| Context | Minimal event-specific metadata key/value allowlist, including types and value shapes |
| Scope | Authoritative target-resource College/Department/Section resolution and behavior after reassignment/transfer |
| Deduplication | Stable event identity/operation identity to be reconciled under AUD-D08 and Module 18 |
| Durability | Required event delivery and operation response behavior, pending AUD-D07 and Module 18 |
| Retention | Ticket and audit retention/legal-hold alignment, pending TICKET-D17/AUD-D10 |

Potential candidate operations such as create, assign/reassign, public reply, internal comment, status change, escalation, resolution, closure, reopen and HOD verification are **not automatically mandatory events**. Module 14 must classify them; Module 15 then consolidates the resulting owner catalogue under AUD-D02/D03.

### 14.4 Readiness

Ticket event governance cannot be finalized from the current SupportTicket schema alone. TICKET-D05/D06/D07/D13/D17/D21/D22 must establish authoritative ticket scope, actor rights and record relationships; TICKET-D16 determines any notification linkage. AUD-D07–D22 remain governed by their own open decisions. No new AuditLog column or migration is implied.


## 15. Open decision sheets — not adopted

The following sheets prepare product-owner choices only. Every decision remains **Open**. Recommendations are explicitly unapproved and must not be implemented as target requirements until selected by the Product Owner.

### AUD-D07 — Audit durability on DB/queue failure

**Question:** What durability boundary must a business operation meet before the system acknowledges success when a required audit event cannot be stored or delivered?

**Why it matters / what is blocked:** AUD-F001/F010 cannot define operation response, transaction atomicity, retry, or acknowledgement. Modules 3, 6–9, 13, 15 and 17 depend on reliable event/audit behavior.

**Options:**
- **A — Synchronous audit write in the business transaction.** The business mutation and audit record commit atomically; audit failure rolls back the operation. Strong atomicity, but audit database/pool availability can block business operations and cross-database domains may not share a transaction.
- **B — Transactional outbox.** Business state and durable audit intent commit in the same owner transaction; a worker delivers the audit record. Preserves durable intent across downstream outage, but creates asynchronous visibility, worker/consumer recovery, dedupe and monitoring requirements.
- **C — Durable queue-first acceptance.** The producer waits for durable queue acceptance before acknowledging. Decouples the audit store, but atomicity with the business transaction and duplicate/uncertain-acceptance behavior require a defined protocol.
- **D — Operation-class policy.** Define which operation classes require synchronous durability/fail-closed and which may proceed after another durable acceptance/fail-open boundary. More precise than one global rule, but requires owner classification and consistent enforcement.

**Recommendation (unapproved):** Evaluate B for durable event intent, combined with an explicit operation-class response matrix rather than a universal fail-open/fail-closed rule. This is not adopted.

**Impact if unresolved:** AUD-F001/F010 remain blocked on operation response/acknowledgement; cross-module writers cannot claim a common durability guarantee.

**Owner:** Module 15/Product Owner, Architecture, Security/Privacy, Module 18, and producing-module owners.

**Dependencies:** AUD-D08/D17; ERR-D13/D14/D20/D29/D30; FSM-D15; owner-specific transactions. Preserve LAB-D35 solely as the existing Lab-specific exception.

**Status: Open.**

### AUD-D08 — Duplicate audit event policy

**Question:** How should the system handle repeated delivery or repeated producer attempts for one logical audit action?

**Why it matters / what is blocked:** A timeout or lost acknowledgement may cause re-delivery; duplicate audit rows affect traceability, count accuracy, export and forensic interpretation.

**Options:**
- **A — Stable event identity plus durable deduplication.** Producers/consumers use a stable event/operation identity; replay does not create a second logical audit record. Strong traceability, but requires identity and retention/consumer rules.
- **B — Accept duplicates.** Preserve each delivery/attempt as a separate row. Simple transport behavior, but reports and timelines can double-count one logical action.
- **C — Heuristic composite deduplication.** Compare actor/action/target/time window. Avoids a new event identity contract, but can incorrectly merge legitimate repeated actions or fail to merge delayed duplicates.

**Recommendation (unapproved):** Prefer a stable event identity and durable deduplication, with explicit handling for legitimate repeated actions. The identity format and storage location are not selected.

**Impact if unresolved:** AUD-F001/F010/F012 and cross-module event consumers cannot assert whether one logical action results in one record.

**Owner:** Module 15/Product Owner and Architecture; Module 18 and event producer owners implement only after adoption.

**Dependencies:** AUD-D07/D17/D19; ERR-D05–D08/D25/D29/D30; FSM-D14/D15.

**Status: Open.**

### AUD-D09 — Record immutability and tamper evidence

**Question:** What integrity guarantees must protect stored audit records from alteration or deletion, including by privileged operators?

**Why it matters / what is blocked:** Audit evidence can lose trust if privileged edits, database compromise, or silent deletion cannot be detected. Export, retention, legal hold and operational support depend on the integrity model.

**Options:**
- **A — Append-only application/database controls.** Restrict update/delete permissions, separate writer/read/admin roles, and log privileged maintenance. Lower operational complexity, but does not independently prove records were not altered below the application layer.
- **B — Cryptographic hash chain or signed batches.** Detect modification/reordering when verification material is protected. Adds key management, verification and repair complexity.
- **C — External immutable/WORM archive.** Store periodic or continuous copies in a separately controlled immutable system. Stronger separation, but adds cost, operational dependencies, retention alignment and restore tooling.
- **D — Layered controls.** Append-only access controls plus tamper-evident batches or an immutable archive according to risk. Strongest combined posture, but highest design/operations cost.

**Recommendation (unapproved):** Define minimum append-only permissions and separation of duties first, then assess tamper-evident or immutable archival requirements based on compliance/risk. No storage technology is selected.

**Impact if unresolved:** AUD-F013 cannot define allowed corrections, deletion, tamper detection, or evidence preservation.

**Owner:** Product Owner, Security, Architecture, Operations and Module 15.

**Dependencies:** AUD-D07/D10/D18/D20; retention/legal requirements and platform operations.

**Status: Open.**

### AUD-D10 — Retention, purge, legal hold, and archival

**Question:** How long must audit records remain available, when may they be archived/purged, and who can place/release a legal hold?

**Why it matters / what is blocked:** Storage cost, regulatory evidence, privacy minimization, deletion requests and cross-module retention obligations cannot be reconciled without policy.

**Options:**
- **A — One uniform retention period.** Simple to operate and explain, but may over-retain some events and under-retain others.
- **B — Event/category/owner-class retention.** Retention follows event risk and source-domain needs, with explicit legal holds. More precise, but needs ownership and classification for every event type.
- **C — Indefinite retention by default.** Reduces risk of premature deletion, but maximizes privacy/storage exposure and may conflict with minimization obligations.
- **D — Owner-specific retention with a central minimum/maximum and hold framework.** Supports domain obligations while maintaining platform governance, but requires harmonized deletion and archive behavior.

**Recommendation (unapproved):** Evaluate D, with owner-class retention and a controlled legal-hold process. No duration, archive provider, or purge schedule is adopted.

**Impact if unresolved:** AUD-F013 cannot enable retention, archive, export-before-purge, legal hold or deletion behavior.

**Owner:** Product Owner, Security/Privacy, Legal/Compliance, Module 15 and each source-data owner.

**Dependencies:** AUD-D09/D11/D18/D20; Module 18 ERR-D21; source-module retention obligations.

**Status: Open.**

### AUD-D17 — Cross-module audit event contract

**Question:** What common event/context contract must producer modules follow so Module 15 can persist, scope, deduplicate and expose audit events consistently?

**Why it matters / what is blocked:** Per-module event catalogues need a compatible event identity, actor/subject/target context, action, outcome, metadata allowlist and target-scope relationship. Without a shared contract, producers can encode the same concept differently or omit necessary attribution.

**Options:**
- **A — Versioned shared event envelope.** Define common event identity/type/version, producer, aggregate/target, event time/correlation, actor/subject context and allowlisted minimal payload; owner modules define event names/triggers and per-event keys. Consistent for consumers, but requires cross-module adoption/versioning discipline.
- **B — Independent module payloads with a Module 15 adapter.** Each owner publishes its own event contract and Module 15 maps it into canonical AuditLog. Preserves producer autonomy, but increases adapter complexity and may lose information or diverge.
- **C — Treat the AuditLog row itself as the cross-module contract.** Producers write directly to canonical fields. Simpler persistence model, but weaker event versioning, consumer interoperability and separation between event delivery and storage.

**Recommendation (unapproved):** Evaluate A, with module-owned event catalogues and AUD-D06 metadata allowlists. The field names, event ID, outcome encoding, target-scope resolver and envelope version are not approved here.

**Impact if unresolved:** AUD-F001/F002/F003/F009/F010/F012 and the producers/consumers across Modules 1–18 lack a final compatible event contract.

**Owner:** Module 15/Product Owner and Architecture, with each producing module and Module 18.

**Dependencies:** AUD-D04/D05/D06/D07/D08/D21/D22; ERR-D04/D13/D29/D30; FSM-D17/D22.

**Status: Open.**
