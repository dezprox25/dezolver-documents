# DEZOLVER — Module 15: Audit Logging

**Document ID:** AUDIT-FS-001  
**Version:** 0.10 — Product Decision Baselines applied: AUD-D07–D21 (2026-11-11); OWN-3.1, OWN-3.5, OWN-11.3 (2026-11-16)  
**Status:** Detailed draft — AUD-D01–D21 adopted; AUD-D07 amended by OWN-3.1 (selective fail-closed); central audit event manifest, physical schema and implementation pending  

> **Demo scope (OWN-16.17, 24 Nov 2026):** the demo records the main events of each area, not every action; list (approved 28 Nov 2026, OWN-17.16): [DEMO-AUDIT-EVENT-LIST.md](../CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md). OWN-3.1 selective fail-closed is unchanged.
**Precedence:** the [Product Decision Baselines](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) win over this document (OWN-1.12).  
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
- product/security decisions about event coverage, failure auditing, data minimization, immutability, retention, export, and tenant visibility (AUD-D01–D21 adopted; see §10).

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
- Failure coverage, metadata allowlist governance, retention, export, and audit integrity (policies adopted under AUD-D03/D06/D09–D11 and OWN-3.1/3.5/11.3; per-event detail goes into the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted)).

### Out of scope
- Authentication and session management mechanics themselves (Module 1); only their audit events are in scope.
- Security session revocation mechanics (security/session module); only corresponding audit event visibility/recording is in scope.
- Ticket audit policy implementation (Module 14), except cross-reference.
- Notification delivery mechanics (Module 13), except whether audit events should trigger notifications.
- Analytics aggregation (Module 16).
- Physical implementation of retention/legal hold, forensic export and immutable storage (policies adopted under AUD-D09–D11; S3 Object Lock/KMS deferred for the pilot behind the OWN-3.5 production gate).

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
| Earlier Module 15 forensic reconstruction — archived at commit `3b73b7c`: `functional-spec-from-old code/module-15-audit/SPECIFICATION.md` | Legacy audit schema, interceptor, endpoint, UI/service, RBAC and defects | Secondary forensic artifact; source paths/lines are included there and need source checkout validation before implementation. |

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
| Action | Event/action name, such as a sensitive administrative action. Namespaces follow AUD-D13; exact event names are listed in the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted). |
| Metadata | Contextual JSON governed by AUD-D06: strict per-event allowlist with default deny, data minimization, and prohibited-secret exclusion. Exact event-specific keys/value shapes are owned by the producer module and collected in the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted). Metadata is limited to 8 KB and nesting depth 3; oversized or invalid payloads are rejected, never truncated (OWN-11.3). |
| Audit Logs page | Super Admin page mapped to AuditLog and User. |
| Scope | For audit visibility, the organizational boundary resolved from the affected target resource; the viewer's active membership determines the maximum permitted boundary. Actor/subject organizational memberships do not independently determine event visibility under AUD-D05. |
| Security event | Authentication/session/authorization or other security-relevant event; taxonomy follows the AUD-D13 namespaces; the exact event list belongs to the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted). |
| Immutable/append-only | AUD-D09: append-only; application roles INSERT/SELECT only; database grants/trigger deny UPDATE/DELETE. OWN-3.5: S3 Object Lock and dedicated KMS protection are deferred for the pilot behind a mandatory production-readiness gate; their absence never permits modifying or deleting audit records. |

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
- **Not resolved by AUD-D05 or AUD-D17:** AUD-D17 adopts a target-scope attribute in the event envelope, but event-time versus current target scope after a target is moved/archived, and multi-target scope representation, remain **Open** technical details for the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted). No scope column or migration is approved.
- **Adopted — AUD-D16:** audit access is defined only for SUPER_ADMIN (full allowlisted DTO), FINANCE_TEAM/HOD/MANAGER (actor/action/target/time/outcome plus safe approved metadata) and STUDENT (no Audit Logs permission). No other audit-access role is defined.

## 6. Module overview and entry points

| Surface | Source reference | Evidence status |
|---|---|---|
| Super Admin Audit Logs page | Page–DB Mapping original/v2: Super Admin → Audit Logs → AuditLog + User | Source-confirmed page/entity mapping |
| Super Admin dashboard recent audit activity | Page–DB Mapping original/v2 maps AuditLog to dashboard | Source-confirmed entity mapping; AUD-D14: 10 newest scoped rows, manual refresh, 60-second freshness |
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
| AUD-F004 | Filter/search audit logs | AUD-D12 filters: time, actor, action/eventType, target type/ID, outcome; free-text search not selected |
| AUD-F005 | Cursor pagination and ordering | AUD-D12 cursor pagination (default 50, max 100; scope applied before pagination); approved exception to OWN-7.14 (OWN-13.7, 2026-11-23); legacy stable-ordering defect reported |
| AUD-F006 | View audit entry details/context | Derived from audit log purpose; detail view not explicit |
| AUD-F007 | Display recent audit activity on dashboard | AUD-D14: 10 newest scoped rows; SUPER_ADMIN global, staff target-resource scoped; manual refresh; 60-second freshness |
| AUD-F008 | View security/session events | Security/session page source-confirmed; AUD-D13 namespaces; exact event list in the central audit event manifest (OWN-11.3, to be drafted) |
| AUD-F009 | Enforce audit access permissions and data scope | Source-confirmed RBAC rules |
| AUD-F010 | Handle audit write failures | AUD-D07 AuditOutbox and AUD-D08 dedupe; **selective fail-closed per OWN-3.1** (replaces the global AUD-D07 wording) |
| AUD-F011 | Redact/minimize sensitive metadata | AUD-D06 strict per-event allowlist/default deny; OWN-11.3 limits (≤ 8 KB, nesting depth ≤ 3, reject never truncate); exact allowed keys/shapes go into the central audit event manifest (to be drafted) |
| AUD-F012 | Audit authentication and impersonation events | Module 1 AUTH-D15 explicitly includes successful and failed login plus identity/session events; failed-login audit coverage is adopted under AUD-D03; taxonomy AUD-D13; outcome AUD-D21; anonymous/system actor serialization remains Open for the central audit event manifest |
| AUD-F013 | Retain, export, or purge audit records | AUD-D10 retention/legal hold/dual-approved purge; AUD-D11 no self-service export, optional audited SUPER_ADMIN forensic export; OWN-3.5 production gate; OWN-11.1 lawful erasure qualification |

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

### 8.1.1 Adopted target schema delta — AUD-D21

The source extract above is preserved unchanged. The target AuditLog adds a required `outcome` enum field with exactly `SUCCESS`, `FAILURE`, `DENIED`, or `ERROR`. Every persisted event must supply one value. This is a target schema requirement and requires an explicit migration; it is not part of the original source PDF extract.

### 8.2 Archived legacy schema — source rechecked
The archived backend prisma/audit/schema.prisma defines model AuditEntry in PostgreSQL schema audit, mapped to audit_entries. Fields are id (UUID), nullable tenantId, nullable actorUserId, action (varchar(128)), nullable resourceType (varchar(64)), nullable resourceId (UUID), nullable ipAddress (varchar(50)), nullable userAgent (varchar(500)), metadata (JSON, default {}), and occurredAt (timestamptz). Indexes are declared on (tenantId, action), actorUserId, and occurredAt.

**Schema divergence:** the supplied conceptual source defines AuditLog fields `id`, `action` (varchar(100)), `actorId`, `targetId` (varchar(255)), `targetType` (varchar(100)), `metadata`, `ipAddress` (varchar(255)), `userAgent` (varchar(1000)), and `createdAt`. It does not define `tenantId`, `subjectId`, or `outcome`; AUD-D21 adopts `outcome` as a new required target field. The source extract remains unchanged. The archived legacy schema contains nullable `tenantId`, but no `subjectId` or result/status column, and uses different names/types/lengths. **AUD-D01 is adopted:** the conceptual target field names are canonical. Any legacy-to-target translation during migration or integration must be explicit; this decision does not approve a database migration, runtime schema, or code implementation. **AUD-D04 adopts the conceptual actor/subject/target distinction without adding a `subjectId` column:** an impersonated subject is separately represented in event context. **AUD-D06 adopts strict per-event metadata allowlists with default deny:** only explicitly approved keys/values may be persisted; exact subject-context key/encoding and shared envelope remain AUD-D17. Scope semantics remain AUD-D05. No AuditLog field or migration is introduced by AUD-D06.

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
Audit events are modeled as historical records. The source schema contains no status/state field. **Adopted — AUD-D09:** AuditLog is append-only; application roles have INSERT/SELECT only and database grants/trigger deny UPDATE/DELETE. **OWN-3.5:** no S3 Object Lock/dedicated KMS protection for the pilot; a mandatory production-readiness gate (Object Lock, KMS, access restrictions, retention verified) applies before production onboarding. Gate: owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13).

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
| Failure capture and durability | The interceptor uses RxJS tap for successful emissions, creates a fire-and-forget Prisma write, and swallows rejected insert promises with an empty catch. Failed request paths do not run that success callback. | AUD-D03 now requires module-classified failures as well as successful catalogue-required actions; legacy success-only instrumentation is not the target rule. Audit-store durability, retry and observability follow adopted AUD-D07/D08/D17/D18; failure behavior is the OWN-3.1 selective fail-closed rule. |
| Redaction | LogRedact metadata and redactFields helper exist, but AuditInterceptor does not read the redaction metadata key or call the helper. | No legacy redaction guarantee is adopted. AUD-D06 now adopts strict per-event allowlist/default-deny storage policy for every writer; the presence of legacy helpers is not evidence that it is enforced. |
| Actor/impersonation | Auth service directly writes user.login.success and user.impersonate.start; the impersonation controller is also decorated with the same user.impersonate.start action. | Actor/subject/target meaning is adopted under AUD-D04; duplicate ownership/deduplication remains AUD-D08 and session linkage remains AUD-D19. |
| Query API | Backend exposes GET /audit/entries with action, actorUserId, from, to, limit (default 50), and cursor filters. Access requires legacy read:audit. | Target sources do not specify API routes, parameters, defaults, DTOs, or pagination. Do not treat this endpoint as approved. AUD-D12/D16. |
| Query scope | Backend applies tenantId = principal.tenantId unless the principal has legacy role platform_admin; that role receives global querying. | Target RBAC roles are SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT, with College/Department/Section/Group scope. Target AuditLog schema does not list tenantId; current scope implementation needs an explicit model. AUD-D05. |
| Legacy roles and route access | Backend grants read:audit to college_admin, platform_moderator, and platform_admin; frontend route allows only platform_admin and platform_moderator. | Neither legacy roles nor their route gate override target RBAC. AUD-D05 adopts target-resource data scope for scoped staff; field/detail projections follow AUD-D16 and dashboard activity AUD-D14. |
| Read response contract | Controller returns { items, nextCursor }; EnvelopeInterceptor only treats data as paginated when items and pagination are both present. The frontend service expects an array at res.data.data and pagination at res.data.pagination. | No target wire response or API contract is source-defined. This legacy mismatch is not a target response requirement. AUD-D01/D12. |
| Frontend field contract | Legacy frontend expects target-style actorId, targetId, targetType, and createdAt fields plus optional actorEmail/actorRole; backend model returns actorUserId, resourceId, resourceType, and occurredAt, and the list query does not join user/person fields. | Canonical AuditLog field names are adopted under AUD-D01; actor enrichment, response DTO shape, and role-based projection remain unspecified under AUD-D16. |
| Pagination ordering | Controller orders by occurredAt DESC while using an ID cursor without an explicit ID tie-break sort. | AUD-D12 adopts cursor pagination; a stable tie-break ordering is still required (Open technical detail); coordinate with Module 18. |
| Security event display | Legacy frontend filters auth. actions; backend emits auth/session actions under user.*, including user.login.success, user.logout, user.logout.all, and user.mfa.*. | AUD-D13 adopts namespaced owner catalogues (auth/identity/org/…); do not import either legacy prefix. |
| Export/retention/SIEM | Earlier forensic report states the legacy system has no export endpoint, automated retention/archive/purge, or external SIEM integration. These absence claims are retained as report evidence. | Target policy is AUD-D09 (append-only/tamper evidence), AUD-D10 (retention/purge), AUD-D11 (no self-service export), AUD-D18 (logs separate from audit) and AUD-D20 (audit-of-audit). External SIEM forwarding is not selected. |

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
| Module 1 — AUTH-D15 | Successful/failed login; logout/session revocation; password/MFA changes; user create/update/suspend/deactivate; role/scope changes; impersonation; profile changes. MFA recovery, recovery-code use, MFA reset by another active SUPER_ADMIN, and authenticator device replacement/re-enrolment are required; codes and secrets are never recorded (amended by OWN-15.4, 2026-11-23) |
| Module 2 — ORG-D04, ORG-D22, ORG-D27; RBAC source | Onboarding review actions; controlled College/Department hierarchy migrations explicitly requiring audit; other College/Department/Section mutations remain RBAC candidates pending owner classification |
| Module 3 — SUB-D37 | Plan versions; quotes; subscription changes; invoices; payment attempts/confirmation/refunds; seat purchases/allocations/overrides; access impact. DEMO/TRIAL Subscription end-date extension by SUPER_ADMIN (reason required; previous and new end date; College status unchanged) is required (amended by OWN-15.1, 2026-11-23) |
| Module 5 — OWN-14.1 / OWN-15.6 | Bulk Problem import job creation and terminal outcome; error-report access by the uploader, the HOD of that College and Department, or SUPER_ADMIN; duplicate rejection (HTTP 409 `DUPLICATE_IMPORT`, referencing the existing job). No file contents, statements or test data in metadata (added by OWN-15.6, 2026-11-23) |
| Remaining owning modules — RBAC source | Course/Lab/academic-resource administration; Assessment/Contest administration; Group membership/access; important configuration and other sensitive administrative operations. Exact event inclusion must be decided and documented by the relevant owner module. |

### 9.3 Success and failure event coverage — AUD-D03

**Decision:** Option A — successful catalogue-required actions plus failures explicitly classified by the owning module. Adopted by the product owner on 2026-11-10.

- Every successful operation included in an approved owner-module event catalogue must produce its defined audit event.
- A failed operation produces an audit event only when the owning module has explicitly classified that failure condition as audit-required. The module must identify the failure class/trigger in its catalogue; the rule is not a blanket instruction to log all failed requests.
- Existing adopted failure anchors remain mandatory:
  - **Failed login:** Module 1 AUTH-D15 explicitly includes successful and failed login. Failed login attempts must therefore be audited, without recording passwords, tokens, MFA secrets, recovery codes, or raw credential payloads.
  - **Failed or timed-out payment attempt:** Module 3 SUB-D31 requires failed/time-out attempts to remain traceable, while SUB-D37 adopts audit coverage for payment attempts. Treat the failed/time-out attempt as part of the Module 3 audited payment-attempt catalogue; preserve its retry/reconciliation identity and never fabricate payment success.
  - **Other security/authorization failures:** capture only where the owner module classifies the failure as security-sensitive and required. A 403 response by itself does not automatically create an audit event.
- Do not automatically audit every HTTP 4xx/5xx, validation error, malformed request, ordinary business-rule rejection, or dependency error. The owning module may classify a specific failure class as required where the risk and expected value justify it.
- **Audit persistence failure is a separate concern:** failure to durably write a required audit event is governed by AUD-D07/D08, OWN-3.1 and Module 18, not by the business-operation failure rule in AUD-D03.
- **Selective fail-closed — OWN-3.1 (supersedes the global AUD-D07 "fail closed for required audit events" wording):** privileged and security-sensitive events fail the action if the audit record cannot be stored — privileged admin operations, role/permission changes, account activation/deactivation, subscription and seat-limit changes, and other events on a centrally managed list (kept in the central audit event manifest, OWN-11.3, to be drafted). Ordinary events let the action proceed and go to durable, de-duplicated retry; they are never silently discarded. Audit records never contain passwords, tokens, source code or hidden test data. LAB-D35 (required privileged Lab audit actions fail closed) remains in force and falls within this privileged class.
- AUD-D03 itself does not add a `result`/`status` column. The dedicated `outcome` enum (SUCCESS/FAILURE/DENIED/ERROR) was later adopted under AUD-D21; it supersedes the earlier no-outcome-column assumption.

| Failure category | Audit requirement after AUD-D03 | Owner evidence |
|---|---|---|
| Successful catalogue-required operation | Audit event required | AUD-D02 and owning module catalogue |
| Failed login | Audit event required | AUTH-D15 |
| Failed/timed-out payment attempt | Audit event required as a classified payment-attempt event; preserve retry/reconciliation linkage | SUB-D31 and SUB-D37 |
| Specific authorization/security failure | Audit only when the owning module explicitly classifies it as required | RBAC source says failed operations may be recorded where required; owner catalogue must define scope |
| Ordinary validation/business-rule rejection or generic 4xx/5xx | No blanket audit event; owner may explicitly classify a particular condition | AUD-D03 |
| Audit writer/database/queue unavailable | Privileged/security-sensitive event on the managed list: the action fails. Ordinary event: the action proceeds and the audit event goes to durable, de-duplicated retry; never silently discarded. Do not confuse persistence failure with business-operation failure | OWN-3.1; AUD-D07/D08; Module 18 |
| Required privileged Lab audit action cannot be durably recorded | Fail closed | LAB-D35; within the OWN-3.1 privileged class |

### 9.4 Adopted metadata and privacy policy — AUD-D06

**Decision:** Option A — strict per-event allowlist with default deny. Adopted by the product owner on 2026-11-10.

- Every audit event must have an explicitly defined metadata allowlist owned through the relevant event/module specification. The allowlist identifies permitted keys and expected value shapes/types. A field is not permitted merely because it exists in a request, domain object, database row, or legacy metadata payload.
- **Default deny:** only explicitly approved keys and values may be persisted. Unknown, unapproved, malformed, or out-of-contract fields must not be persisted. Oversized or invalid payloads are rejected, never truncated (OWN-11.3). Whether a single unapproved key makes the payload invalid (reject) or is omitted is set per event in the central audit event manifest (OWN-11.3, to be drafted); until then it is **Open**.
- Raw request bodies and unrestricted object dumps must never be copied into audit metadata.
- The following must never be persisted in audit metadata: passwords/password hashes, access/refresh tokens and token hashes, MFA secrets, recovery codes/secrets, payment credentials/card data/provider secrets/raw payment payloads, and private source code or hidden/private test-case contents.
- Personal information must be minimized. Include only attributes necessary for the approved audit purpose and explicitly allowlisted for that event; the allowlist is not blanket approval to collect available user data.
- The same policy applies to every write path, including HTTP interceptor/decorator writers, manual service writers, workers, provider callbacks, and future producers. A path that bypasses the HTTP interceptor does not bypass AUD-D06.
- Validate permitted metadata against its event-specific structure, value types and field constraints before persistence. **OWN-11.3:** metadata ≤ 8 KB and nesting depth ≤ 3; oversized payloads are rejected, never truncated; see AUD-QA-080 and AUD-QA-130.
- This is a storage-time rule. Viewer-specific masking/projection remains AUD-D16; IP/user-agent collection and retention remain AUD-D15/D10; exact event-context key/serialization and shared envelope remain AUD-D17. A masked UI is not a substitute for excluding secrets from storage.
- AUD-D06 does not change the conceptual AuditLog schema, add columns, prescribe automatic hashing, or authorize implementation/migration. Exact per-event allowlists are collected into the central audit event manifest (OWN-11.3; to be drafted by an agent for Product Owner approval — not yet drafted); producer modules use that manifest.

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

## 10. Decision log

| ID | Decision required | Options / considerations | Status |
|---|---|---|---|
| AUD-D01 | Canonical audit field naming and schema | Adopt the conceptual target `AuditLog` schema as canonical; explicitly map legacy fields only where migration/integration requires it | **Adopted — Option A (2026-11-10)** |
| AUD-D02 | Audit event coverage catalogue | Central mandatory baseline anchors from adopted owner decisions plus detailed event catalogues owned by each relevant module; owners classify source RBAC candidates as required/not required with rationale | **Adopted — Option A (2026-11-10)** |
| AUD-D03 | Success and failure event coverage | Audit every successful catalogue-required action; also audit only those failed conditions explicitly classified as required by the owning module, preserving adopted failed-login and failed/timed-out payment-attempt requirements; do not log every 4xx/5xx | **Adopted — Option A (2026-11-10)** |
| AUD-D04 | Actor vs subject/target representation | Keep the actual authenticated initiating principal as actorId; represent an impersonated subject separately in approved event context; identify the affected resource independently as targetId/targetType; do not add a subjectId AuditLog column | **Adopted — Option A (2026-11-10)** |
| AUD-D05 | Tenant/department/section scope semantics | Derive event visibility from the affected target resource's authoritative organizational relationship, bounded by the viewer's active membership and Audit Logs View permission; actor/subject memberships do not independently govern visibility; unscoped/ambiguous events are not shown to scoped roles by default; SUPER_ADMIN retains global view | **Adopted — Option A (2026-11-10)** |
| AUD-D06 | Metadata allowlist and PII redaction | Strict per-event allowlist with default deny; only approved keys/values persist; unknown fields are rejected or omitted; exclude secrets/raw request bodies/private source code; minimize necessary personal data; apply consistently to interceptor and manual writers. Limits added by OWN-11.3: ≤ 8 KB, nesting depth ≤ 3, reject never truncate | **Adopted — Option A (2026-11-10)**; limits OWN-11.3 (2026-11-16) |
| AUD-D07 | Audit durability on DB/queue failure | Same-transaction AuditOutbox. Failure rule amended by **OWN-3.1 selective fail-closed**: privileged/security-sensitive events on the managed list fail the action; ordinary events proceed with durable, de-duplicated retry | Adopted — 2026-11-11; amended by OWN-3.1 (2026-11-16) |
| AUD-D08 | Duplicate audit event policy | UUID eventId; same-payload duplicate is idempotent; changed-payload reuse quarantined | Adopted — 2026-11-11 |
| AUD-D09 | Record immutability and tamper evidence | Append-only DB roles/trigger; canonical SHA-256; daily signed immutable manifests. **OWN-3.5:** Object Lock/KMS deferred for the pilot; mandatory production-readiness gate before production onboarding; gate owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13) | Adopted — 2026-11-11; timing amended by OWN-3.5 (2026-11-16) |
| AUD-D10 | Retention, purge, legal hold, and archival | 3-year default retention; legal hold; dual-approved purge; signed checkpoints retained 7 years | Adopted — 2026-11-11 |
| AUD-D11 | Export capability | No self-service export; optional audited/redacted SUPER_ADMIN forensic export | Adopted — 2026-11-11 |
| AUD-D12 | Audit Logs UI filters and search | Time/actor/action/target/outcome filters; cursor pagination default 50/max 100; approved exception to the OWN-7.14 pagination rule; retention stays AUD-D10 | Adopted — 2026-11-11 (amended by OWN-13.7, 2026-11-23) |
| AUD-D13 | Security event taxonomy | Namespaced action catalogue owned by each producing domain | Adopted — 2026-11-11 |
| AUD-D14 | Dashboard recent activity | 10 newest scoped records; manual refresh; 60-second freshness | Adopted — 2026-11-11 |
| AUD-D15 | IP/user-agent handling | Trusted-proxy IP extraction, encrypted storage (AES-256-GCM in the application, with a key number; a queued event carries the IP address only encrypted and never the user agent), 500-character user-agent cap | Adopted — 2026-11-11; clarified by OWN-18.9 (2026-12-24) |
| AUD-D16 | Audit record detail and metadata visibility | SUPER_ADMIN full allowlisted DTO; scoped staff minimal projection; Student denied | Adopted — 2026-11-11 |
| AUD-D17 | Cross-module event contract | Versioned event envelope with eventId/type/version/actor/subject/target/scope/outcome/correlation context | Adopted — 2026-11-11 |
| AUD-D18 | Logging/audit separation | Business/security attribution in AuditLog; diagnostics/performance in logs/metrics/traces | Adopted — 2026-11-11 |
| AUD-D19 | Impersonation session-to-audit linkage | Real admin actor + impersonated subject context; shared correlation/session reference across lifecycle. Not built in v1: no impersonation in v1 (OWN-13.20); applies when a later version builds impersonation | Adopted — 2026-11-11 (amended by OWN-13.20, 2026-11-23) |
| AUD-D20 | Audit data access auditing | Audit sensitive raw-detail reads, forensic export, policy changes and immutable-checkpoint access; not routine list/filter | Adopted — 2026-11-11 |
| AUD-D21 | Dedicated outcome/result field | Required AuditLog.outcome enum: SUCCESS, FAILURE, DENIED, ERROR | Adopted — 2026-11-11 |



**OWN-3.1 / OWN-3.5 / OWN-11.3 decision record — 2026-11-16** ([Baseline addendum](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)): (1) OWN-3.1 replaces the global AUD-D07 fail-closed wording with selective fail-closed: privileged and security-sensitive events fail the action when the audit record cannot be stored; ordinary events proceed and go to durable, de-duplicated retry, never silently discarded; the shared Module 15 AuditLog is used. (2) OWN-3.5 defers S3 Object Lock/dedicated KMS audit protection for the pilot and adds a mandatory production-readiness gate (Object Lock, KMS, access restrictions, retention verified before production onboarding); absence of Object Lock never permits modifying or deleting audit records; gate owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13). (3) OWN-11.3: an agent drafts a central audit event manifest (event ID, trigger, actor, scope, target, permitted metadata, required fields, sensitivity, retention) for approval; metadata ≤ 8 KB and nesting depth ≤ 3; oversized or invalid payloads rejected, never truncated; prohibited data never stored. **The manifest has not been drafted yet.**

**AUD-D06 decision record — 2026-11-10:** Option A was selected by the product owner. Audit metadata follows a strict per-event allowlist with default deny. Each owning event/module specification must enumerate permitted metadata keys and value shapes/types. Unknown, unapproved, malformed, or out-of-contract fields are not persisted; the producer may reject invalid metadata or omit unapproved fields, with exact reject-versus-omit and error behavior remaining a technical contract detail. Raw request bodies and unrestricted object dumps are prohibited. Passwords/password hashes, access/refresh tokens/token hashes, MFA secrets, recovery codes/secrets, payment credentials/card data/provider secrets/raw payment payloads, and private source code or hidden/private test-case contents must never be persisted. Personal data is minimized and only specifically necessary allowlisted attributes may be stored. The rule applies uniformly to interceptor, manual service, worker, and provider-callback writers. Permitted metadata must be validated for structure, types and approved size/nesting limits; exact numerical limits and overflow behavior remain open technical details. Viewer masking remains AUD-D16, IP/user-agent handling AUD-D15, and exact event-context key/serialization/shared envelope AUD-D17. AUD-D06 does not alter the AuditLog schema, prescribe automatic hashing, or authorize implementation/migration. No runtime enforcement is claimed.

**AUD-D05 decision record — 2026-11-10:** Option A was selected by the product owner. For FINANCE_TEAM, HOD and MANAGER, the organizational scope of the affected target resource determines whether an audit event is visible, and the viewer's own active membership scope is the maximum boundary. The viewer must also have the existing Audit Logs View permission. The actor's and any impersonated subject's organizational memberships do not independently grant or restrict event visibility. Server-side target-resource scope must be applied in the database query before pagination and consistently for list, detail, cursor, and any available dashboard/export surfaces. Client-provided filters may narrow but never widen the scope. Events without an authoritative organizational target, with unresolved scope, or with an unsafe multi-target/cross-scope mapping are not visible to scoped roles by default; SUPER_ADMIN retains the existing global view. Do not infer scope from actorId, subject context, client-supplied IDs, or an unverified login identifier. AUD-D05 does not add tenantId/collegeId/departmentId/sectionId/groupId columns to AuditLog and does not approve a migration. Event-time versus current scope after target movement/archive and multi-target scope representation remain technical/event-contract dependencies under AUD-D17 and owner-module review. Exact page availability and field/detail projection remain AUD-D12/D16. No implementation is authorized.

**AUD-D04 decision record — 2026-11-10:** Option A was selected by the product owner. The authenticated initiating principal remains the actor and is recorded as `actorId`; during authorized impersonation, the impersonated person is represented separately as the subject in approved event context; the actual affected resource is independently represented by `targetId`/`targetType`. Actor, subject and target must not be conflated. The canonical AuditLog schema remains unchanged: no dedicated `subjectId` column is added. AUD-D06 adopts strict per-event default-deny metadata allowlists, so a subject attribute may be stored only when explicitly approved for that event; exact key, encoding and shared envelope remain AUD-D17. The exact impersonation-session linkage remains AUD-D19. Where no authenticated principal exists (for example, a failed login before principal establishment), an unverified client-claimed identity must not be written as `actorId`; anonymous/system actor representation remains a separate contract detail. This is a documentation/product decision only and does not authorize implementation or migration.

**AUD-D03 decision record — 2026-11-10:** Option A was selected by the product owner. Every successful catalogue-required action must generate its defined audit event. A failed operation must generate an audit event only when the owning module explicitly classifies that failure condition as required. This preserves mandatory failed-login capture in AUTH-D15 and failed/timed-out payment-attempt traceability/audit in SUB-D31/SUB-D37. Other security/authorization failures may be captured when explicitly classified; ordinary 403s and generic 4xx/5xx are not automatically audited. Audit-writer/database/queue failures remain AUD-D07/D08/Module 18, and LAB-D35 remains a Lab-only fail-closed rule for required privileged Lab audit actions. AUD-D03 does not add a result/status column or determine the event outcome representation. No implementation is authorized.

**AUD-D02 decision record — 2026-11-10:** Option A was selected by the product owner. Audit governance uses a central mandatory baseline plus module-owned event catalogues. The concrete baseline anchors are existing adopted event scopes from Module 1 AUTH-D15, Module 2 ORG-D04/ORG-D22/ORG-D27, and Module 3 SUB-D37. Additional candidate actions are drawn from the source RBAC audit list and must be classified by their owning module as required or not required, with rationale. Each owner defines the precise event names and triggers. This decision does not make every database write or routine read auditable; at the time of adoption, actor/subject representation was separately unresolved and has since been decided under AUD-D04. Scope, metadata, retention, event envelope, durability, and deduplication remain governed by their owner decisions. No implementation is authorized.

**AUD-D01 decision record — 2026-11-10:** Option A was selected by the product owner. The conceptual target `AuditLog` fields listed in §8.1 are canonical: `id`, `action`, `actorId`, `targetId`, `targetType`, `metadata`, `ipAddress`, `userAgent`, and `createdAt`. Archived `AuditEntry` names such as `actorUserId`, `resourceId`, `resourceType`, and `occurredAt` are legacy-only and require an explicit mapping if encountered during migration or integration. No `tenantId`, `subjectId`, or result/status column is added to the target schema by this decision. AUD-D04 defines subject as a separate logical identity in event context, and AUD-D05 defines target-resource-based visibility; neither decision adds a schema field. These are documentation/product decisions only and do not authorize schema migration, database or code changes.

## 11. Document review status

- **Draft completion:** Function inventory, evidence mapping, legacy discrepancies, and decision register prepared.
- **Product approval:** AUD-D01–D21 adopted; D01–D06 on 2026-11-10 and D07–D21 on 2026-11-11. Physical migration and enforcement remain pending.
- **Security/privacy approval:** Pending.
- **Target behavior approval:** Pending.
- **Implementation readiness:** Product decisions are adopted. Implementation remains blocked on the central audit event manifest (OWN-11.3, not yet drafted), physical schema/migration, operational controls, privacy/security sign-off (legal review before real students, OWN-11.1), QA execution and migration/backfill evidence. Immutable storage/KMS is required only at the OWN-3.5 production gate (owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13)).
- **Repository status:** Draft; commit does not imply approval.

## 12. Readiness checklist

- [x] Business Flow original/v2 reviewed; lack of audit workflow noted.
- [x] Page–DB Mapping original/v2 reviewed.
- [x] RBAC audit role/scope matrix captured.
- [x] Conceptual AuditLog schema captured.
- [x] Earlier Module 15 forensic reconstruction reviewed as legacy evidence.
- [x] Schema mismatch and prior implementation defects explicitly separated.
- [x] Function-level specifications and QA companion created.
- [x] Product outcome-field contract selected under AUD-D21; physical schema/DTO migration remains pending.
- [x] Event coverage governance model (central baseline + module-owned catalogues) adopted under AUD-D02.
- [x] Actor/subject/target conceptual separation adopted under AUD-D04; no subjectId column added.
- [x] Target-resource audit visibility policy adopted under AUD-D05; no scope columns added.
- [x] Strict per-event metadata allowlist/default-deny policy adopted under AUD-D06; exact owner event allowlists remain to be specified.
- [ ] Central audit event manifest (OWN-11.3) drafted and approved, including the OWN-3.1 managed fail-closed list.
- [x] Outcome enum selected under AUD-D21; [ ] owner event manifests, subject serialization, durability/privacy enforcement and retention controls implemented.
- [x] Retention/export policy selected (AUD-D10/D11; OWN-11.1/11.2 qualify erasure and retention). [ ] Privacy/security sign-off and OWN-3.5 production gate.
- [ ] Target requirements approved.

## 13. Review and approval workflow

1. Product decisions AUD-D01–D21 are adopted (AUD-D07 amended by OWN-3.1; AUD-D09 timing by OWN-3.5). Owning-module event catalogues and metadata allowlists are consolidated in the central audit event manifest (OWN-11.3) before implementation.
2. Security/privacy reviews event coverage, per-event metadata allowlists, failure capture, actor attribution, viewer masking, and retention.
3. Architecture reviews durability, event schema, and cross-module producer contract.
4. QA updates blocked tests with approved expected results.
5. Adopted requirements may proceed to design/migration review; no database/runtime implementation is authorized by this document alone.

## 14. Module 14 Support Ticket audit boundary

**Status:** Cross-module ownership guidance. TICKET-D17 and AUD-D07–D21 are adopted (Baseline 2026-11-11); this section records the Ticket producer boundary and does not create a new audit event.

### 14.1 Ownership

- Module 14 owns the SupportTicket and TicketComment business records and must classify which ticket operations are audit-required.
- Module 15 owns canonical AuditLog semantics, central event governance, actor/subject/target attribution, metadata privacy, visibility policy and retention decisions.
- Module 13 owns notification delivery. NotificationType.TICKET does not imply an audit event and an audit event does not imply a notification.
- Module 17 owns the shared transition framework; Module 14 owns its Ticket-specific transition graph.
- Module 18 owns shared retry, idempotency and recovery. It does not choose which Ticket operation is business-critical or audit-required.

### 14.2 Adopted audit rules that apply to any Ticket event

1. The initiating authenticated user is the actor; an impersonated user, if applicable, is a separate subject context under AUD-D04; the SupportTicket or TicketComment is the affected target.
2. For scoped staff viewers, AUD-D05 visibility must be derived from the affected target resource and bounded by the viewer's active membership. Actor or requester membership does not independently grant audit visibility.
3. The source Ticket schema has collegeId but no direct Department/Section/Group scope field; TICKET-D22 adds Department/Section scope to the target Ticket model. Until that schema exists, scoped audit visibility cannot be implemented. If scope is unknown or ambiguous, the record is hidden from scoped roles by default; Super Admin retains global view.
4. AUD-D06 applies to every Ticket audit writer: strict per-event allowlist with default deny. Module 14 must list the exact permitted metadata keys and value shapes/types for each required ticket event before implementation.
5. Do not persist raw ticket description, internal comment body, attachments, access credentials, secrets or unrestricted ticket/comment snapshots as audit metadata. A ticket identifier or safe status/action reference may be considered only if explicitly included in the event's allowlist.
6. AUD-D03 applies to failures: a Ticket failure is audited only when Module 14 classifies that exact failure as required. No generic 4xx/5xx or all unauthorized ticket requests are automatically audited.
7. AUD-D07/D08 and OWN-3.1 govern audit writer durability and duplicate handling: a Ticket event fails closed only if it is on the centrally managed privileged list; otherwise the action proceeds and the event goes to durable, de-duplicated retry. Do not silently catch audit persistence failure.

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
| Durability | OWN-3.1 class (managed privileged list or ordinary) and AUD-D07 AuditOutbox; Module 18 retry |
| Retention | TICKET-D19 (closed tickets archive after 3 years) and AUD-D10 (3-year audit retention, legal hold) |

Potential candidate operations such as create, assign/reassign, public reply, internal comment, status change, escalation, resolution, closure, reopen and HOD verification are **not automatically mandatory events**. Module 14 must classify them; Module 15 then consolidates the resulting owner catalogue under AUD-D02/D03.

### 14.4 Readiness

TICKET-D05/D06/D07/D13/D17/D21/D22 (adopted) establish ticket scope, actor rights and record relationships; TICKET-D16 determines notification linkage. Ticket audit events are listed in the central audit event manifest (OWN-11.3, to be drafted). No new AuditLog column or migration is implied beyond AUD-D21 `outcome`.
