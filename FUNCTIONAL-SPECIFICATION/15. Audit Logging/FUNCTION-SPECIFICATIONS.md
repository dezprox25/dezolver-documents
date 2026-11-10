# Module 15 — Audit Logging: Function-Level Specifications

**Document ID:** AUDIT-FS-FUNCTIONS-001 | **Version:** 0.9 | **Status:** Detailed draft; decision-dependent behavior open  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Module overview](./README.md) · [QA test cases](./QA-TEST-CASES.md)

> **Evidence rule:** LEGACY-SOURCE-VERIFIED refers to direct inspection of the archived backend/frontend repositories at the commit references in the module README. These observations remain historical evidence, not target behavior. The earlier report's exact count of 89 annotated endpoints is not independently recounted here. Candidate flow and TBD are not approved target behavior.

## Shared authorization, data-scope, and audit invariants

| Role | Source permission | Scope |
|---|---|---|
| SUPER_ADMIN | Full View | Global |
| FINANCE_TEAM | View* | Assigned College |
| HOD | View* | Assigned College + Department |
| MANAGER | View* | Assigned College + Department + permitted Section/Group |
| STUDENT | None | No audit log view access |

- Source-confirmed RBAC says backend authorization and scope validation are mandatory; UI visibility is not a security boundary.
- **Adopted — AUD-D05:** Event visibility for scoped viewers is derived from the affected target resource's authoritative organizational relationship, bounded by the viewer's active membership scope. Actor/subject membership does not independently grant or restrict visibility.
- **Adopted — AUD-D05:** Unscoped, unresolved, or unsafe cross-scope/multi-target events are not exposed to scoped roles by default; SUPER_ADMIN retains global view.
- **Adopted — AUD-D05:** User-provided filters may only narrow scope. Apply target-scope predicates in the database before pagination and consistently to list/detail/cursor and any available dashboard/export surface.
- **Technical dependency — AUD-D17:** event-time/current scope behavior after resource move/archive and safe representation of events affecting multiple organizational scopes remain unapproved. Do not add scope columns to AuditLog by inference.
- **AUD-D06 adopted:** metadata storage is default-deny and uses a strict allowlist for each event. Only explicitly approved keys and value shapes/types may persist; unknown or unapproved fields are rejected or omitted. Secrets, raw request bodies, payment credentials/payloads, private source code and hidden/private test contents are never stored. Personal data is minimized. Exact per-event manifests and size/nesting limits remain owner/technical deliverables.
- Viewer-specific masking remains AUD-D16; exact subject-context key/encoding and shared event envelope remain AUD-D17.
- Audit writes, audit reads, exports, and failure events may have different policy. Do not collapse them into a single “audit permission” assumption.

---

## Historical legacy implementation crosswalk — not target behavior

**Archived backend:** dezprox25/Dezolver-old-code- at 1225202b5f463309f22c638cf48c10001a61a6c4.  
**Archived frontend:** dezprox25/Dezolver-frontend at 6a4291fae561c02edba5448615317e366c241390.

| Target function / concern | Legacy source evidence | Target boundary / decision gate |
|---|---|---|
| AUD-F001 / F002 event write | AuditAction decorator and global AuditInterceptor are present. The interceptor reads action metadata and writes after successful handler emission. | AUD-D02 adopts a central baseline plus owner catalogues. AUD-D03 now requires every successful catalogue-required action and only explicitly module-classified failures (including AUTH-D15 failed login and SUB-D31/SUB-D37 failed/timed-out payment attempts). Generic 4xx/5xx are not automatically logged; outcome/event envelope contract remains AUD-D17. |
| AUD-F002 actor/target/context | Interceptor derives actor from req.principal, but does not set resourceType/resourceId and hardcodes metadata to {}. | AUD-D04 adopts actual initiating principal as actor, impersonated person as a separate subject in event context, and affected resource as independent target; no subjectId column is added. Exact context encoding/allowlist remains AUD-D06/D17. |
| AUD-F010 failure/durability | Write is fire-and-forget and insert errors are swallowed; the interceptor tap callback runs on successful emissions rather than thrown request errors. | Business-operation failure coverage is governed by adopted AUD-D03; audit-store durability, retry, and visibility remain open under AUD-D07/D08/D18. Preserve LAB-D35 as a Lab-only fail-closed rule. |
| AUD-F011 redaction | LogRedact and redactFields exist, but the audit interceptor does not inspect their metadata or invoke the redaction helper. | Do not treat legacy decorator presence as functioning redaction. AUD-D06. |
| AUD-F012 identity events | Auth service writes user.login.success and user.impersonate.start; impersonation controller also carries AuditAction(user.impersonate.start). | AUTH-D15/AUD-D03 define included successful/failed identity events; AUD-D04 adopts actor/subject/target separation; event taxonomy remains AUD-D13 and duplicate/session-linkage policy remains AUD-D08/D19. |
| AUD-F003/F004/F005 query | Legacy GET /audit/entries filters by action, actorUserId, from, to, limit (default 50), and cursor; order is occurredAt DESC without explicit stable ID tie-break. | Endpoint, filters, pagination, ordering, and DTO are not target contracts. AUD-D01/D12/D16; Module 18. |
| AUD-F006 read contract | Backend emits legacy AuditEntry field names; frontend expects target-style actorId/targetId/targetType/createdAt fields and optional actor email/role enrichment. Query does not join actor details. | Use canonical target field names from AUD-D01; define actor enrichment and response projection separately. Do not treat a UI DTO as a database-field alias. AUD-D16. |
| AUD-F007 dashboard | Legacy platform dashboard consumes audit pages and renders recent activity using frontend DTO fields. | Target mapping confirms AuditLog on Super Admin Dashboard, but widget count/content/refresh is open. AUD-D14/D16. |
| AUD-F008 security events | Legacy UI filters auth. while backend auth actions use user.*. | Target security taxonomy and category mapping remain open. AUD-D13. |
| AUD-F009 authorization/scope | Legacy backend read:audit belongs to college_admin, platform_moderator, platform_admin; all except platform_admin are tenant-filtered. Legacy frontend route admits only platform_admin and platform_moderator. | Current target roles/scopes are different; target AuditLog schema has no tenantId field. Do not reuse old role gates or tenant predicate. AUD-D05. |
| AUD-F013 export/retention | Earlier forensic report says no export, automatic retention/archive/purge, or external SIEM feature was found. | Reported absence does not choose a target feature or policy. AUD-D09/D10/D11/D18/D20. |

The conceptual target AuditLog field names are adopted under AUD-D01: actorId, targetId, targetType, and createdAt are canonical. The archived backend AuditEntry instead uses actorUserId, resourceId, resourceType, and occurredAt; any migration/integration translation must be explicit. The target schema does not define tenantId or a dedicated outcome/result field. Scope, actor/subject semantics, outcome representation, privacy, and event-contract details remain governed by AUD-D03–D05, AUD-D15, AUD-D17, and AUD-D19.

The old backend returns { items, nextCursor }, but the legacy envelope interceptor requires { items, pagination } before producing a paginated envelope. The legacy frontend service expects an array at res.data.data and separate pagination at res.data.pagination. This is a historical contract defect, not a target API response shape.

The old frontend platform/audit route only admits platform_admin and platform_moderator, although the legacy backend read:audit matrix also allows college_admin. The target Page–DB Mapping and target RBAC create a separate page-availability question. AUD-D05 adopts target-resource data scope; AUD-D12/D16 still govern whether scoped staff receive a dedicated page or Profile & Settings surface and their field/detail projections.

**Coverage caveat:** prior forensic report states 89 AuditAction-annotated endpoints; this pass confirms the decorator/interceptor code and selected flows but does not independently re-count all endpoint annotations. No target coverage number is inferred.

## AUD-F001 — Record a sensitive action

**Evidence/status:** Source-confirmed audit intent; AUD-D02 coverage governance and AUD-D03 success/classified-failure rules adopted; exact event names/triggers and outcome representation remain to be specified; archived write instrumentation is historical evidence only.  
**Actors:** Authenticated user, service/system actor, controller/service producing a sensitive action.  
**Entry:** Successful or failed operation requiring an audit event.

#### 6.1 Purpose and outcome
Record an event that can answer who performed what action, against which target, when, and with what permitted context.

#### 6.2 Permissions and data scope

The source action's owner permission governs event production; Module 15 grants no separate business-action permission.

#### 6.3 Preconditions
- The owning module has classified the operation as audit-required in its event catalogue, following the AUD-D02 baseline anchors and documenting whether relevant RBAC candidates are required or not required.
- Actor identity is available or event is explicitly classified as system/anonymous.
- Action name and target semantics conform to the approved event contract.

#### 6.4 Entry point and trigger

The originating module owns the user-facing action; the audit writer does not redefine its response.

#### 6.5 User interface behavior

Actor/target from trusted owner context; action from owner catalogue; metadata from event-specific allowlist; outcome representation remains AUD-D21.

#### 6.6 Inputs and field definitions
| Field | Source / validation |
|---|---|
| action | Required canonical target field; maximum length 100 per conceptual schema; event namespace remains TBD under AUD-D13/D17 |
| actorId | Canonical target field. Legacy actorUserId is not an alias and may be translated only through an explicit mapping; nullable/anonymous handling remains TBD |
| targetId | Canonical target field. Legacy resourceId is not an alias and may be translated only through an explicit mapping; nullability and target resolution remain TBD |
| targetType | Canonical target field. Legacy resourceType is not an alias and may be translated only through an explicit mapping; nullability/validation remain TBD |
| createdAt | Canonical target timestamp field. Legacy occurredAt requires explicit mapping; timezone conversion and server-time semantics remain TBD under AUD-D17 |
| metadata | JSON context governed by adopted AUD-D06: strict per-event allowlist/default deny; only owner-approved keys and value shapes/types may persist. Prohibited secrets/raw request bodies are excluded. Exact per-event manifests, numeric size/nesting limits, and overflow/reject-versus-omit behavior remain technical deliverables under AUD-D06/D17. |
| ipAddress | Schema field; trusted proxy extraction TBD |
| userAgent | Schema field; truncation/retention TBD |
| outcome/result | RBAC document suggests status/result is relevant; schema does not include a dedicated result column; placement TBD |

#### 6.7 Main flow — candidate
1. A sensitive operation begins.
2. The owning module's catalogue determines whether this operation is audit-required, applying the adopted baseline anchors and its documented candidate classifications.
3. Actor and target are resolved from trusted server context, not blindly from client payload.
4. Metadata is constructed from approved fields only.
5. The event is persisted through the approved durable mechanism.
6. The caller receives the operation’s result; audit failure handling follows AUD-D07.

#### 6.8 Business rules
- Apply AUD-D06 to every writer: persist only event-specific allowlisted keys/value shapes; never persist passwords/hashes, access/refresh tokens/hashes, MFA or recovery secrets, payment credentials/card/provider secrets/raw payment payloads, private source code, hidden/private test contents, raw request bodies, or unrestricted object dumps. Minimize personal information.
- Actor identity must represent the real initiating principal; impersonation actor/subject distinctions remain AUD-D04/AUD-D19.
- **LEGACY-SOURCE-VERIFIED:** `AuditAction` decorator and global `AuditInterceptor` are present. The interceptor writes audit entries after successful handler emissions; it derives the actor from the principal but leaves resource fields unset and writes empty metadata. The prior report's 89 endpoint count was not independently recounted.

#### 6.9 Validation rules and user feedback

No domain state is added; an AuditLog record is the only target record written by this function.

#### 6.10 System / backend behavior

A required audit event is persisted/accepted under the eventual AUD-D07 contract; exact acknowledgement remains open.

#### 6.11 Data changes and state transitions

DB/queue outage, uncertain commit, duplicate, absent actor/target, unknown metadata; no silent loss.

#### 6.12 Success result
- Each successful operation classified as audit-required must produce its defined audit event.
- A failed operation produces an audit event only when its failure condition is explicitly classified as required by the owning module. Failed login (AUTH-D15) and failed/timed-out payment attempts (SUB-D31/SUB-D37) are adopted examples; generic 4xx/5xx are not automatically logged.
- Outcome representation and acknowledgement contract remain open under AUD-D17; a metadata outcome value may be persisted only where that event's AUD-D06 allowlist explicitly permits it. No result/status column is added by AUD-D03.
- Audit persistence failure follows AUD-D07/D08 and Module 18.

#### 6.13 Alternate flows and failure handling

Preserve actor/target distinction (AUD-D04), target scope (D05), allowlist (D06); notifications stay M13-owned; no re-audit is implied.

#### 6.14 Edge cases

Only owner-catalogued events persist; prohibited secrets/raw bodies never persist; failure behavior follows D07/D08.

#### 6.15 Audit, notification, and privacy impact

QA trace remains in QA-TEST-CASES.md; relevant open items AUD-D02/D03/D07/D08/D17/D21.

#### 6.16 Acceptance criteria
- An approved audit-required operation produces a record with correct actor/action/time.
- Target and context follow the approved schema/event mapping.
- No unapproved sensitive values are persisted.
- Audit persistence failure follows an explicit policy and is observable.

#### 6.17 QA test cases
AUD-QA-001–008, AUD-QA-099, AUD-QA-104, AUD-QA-108, AUD-QA-109. **AUD-D02/D03 adopted:** central baseline + owner catalogues; successful required actions plus module-classified failures. **Adopted:** AUD-D02/D03 event coverage and AUD-D04 actor/subject/target separation; AUD-D06 strict per-event metadata allowlist/default deny. **Open:** AUD-D07/D08 durability/deduplication, AUD-D17 shared envelope/outcome representation, and owner-module event manifests.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D02/D03/D07/D08/D17/D21. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F002 — Resolve actor, subject, target, and request context

**Evidence/status:** Canonical target fields adopted under AUD-D01; actor/subject/target semantics adopted under AUD-D04; AUD-D06 adopts strict per-event default-deny metadata allowlists. The subject attribute must be allowlisted for that event; exact key/encoding and envelope remain AUD-D17; session linkage remains AUD-D19.  
**Actors:** Audit producer/interceptor/service.

#### 6.1 Purpose and outcome
Attach correct identity and resource context to an audit event.

#### 6.2 Permissions and data scope

No new business permission: the originating operation's owner role applies. Viewer permissions follow the M15 audit RBAC matrix.

#### 6.3 Preconditions

Trusted principal/session or approved anonymous/system producer context; client-claimed actor is not authoritative.

#### 6.4 Entry point and trigger

Producer/interceptor/service/worker prepares context before persistence.

#### 6.5 User interface behavior

Actual principal as actorId; separate subject context; targetId/targetType; metadata allowlist; IP/UA subject to D15.

#### 6.6 Inputs and field definitions
- Authenticated principal/user ID.
- Optional impersonated subject ID.
- Trusted request parameters/resource ID.
- Resource type/action metadata.
- Request IP and user-agent.
- Approved contextual fields.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Resolve the actual authenticated initiating principal from trusted server/session context and preserve that identity as actorId.
2. If authorized impersonation is active, resolve the impersonated person separately as the subject; never overwrite actorId with the subject.
3. Resolve the actual affected resource independently as targetId/targetType; the subject is not automatically the target.
4. Preserve a subject attribute in event context only when that event's strict AUD-D06 allowlist explicitly includes it; do not add a subjectId column to AuditLog. Exact key and serialization follow AUD-D17.
5. Extract IP/user-agent only through approved trusted-proxy rules.
6. Apply the event-specific AUD-D06 allowlist before persistence; reject or omit unknown/unapproved fields. Apply viewer-side masking separately under AUD-D16.
7. Persist the normalized event through the approved durability contract.

#### 6.8 Business rules
- The target conceptual schema uses `actorId`, `targetId`, `targetType`, `createdAt`; archived legacy Prisma uses `actorUserId`, `resourceId`, `resourceType`, `occurredAt`.
- Do not assume both field sets coexist in the final model.
- Route parameters are not guaranteed to identify the actual modified resource.
- **Adopted under AUD-D04:** actor is the actual authenticated initiating principal; subject is the person being represented during authorized impersonation; target is the resource affected. Keep all three distinct.
- The canonical AuditLog schema has no subjectId column. Subject identity is a separate logical attribute in event context only when the event's AUD-D06 allowlist permits it; exact key/encoding is AUD-D17.
- When no authenticated principal exists, do not use an unverified client-claimed identity as actorId; anonymous/system representation remains a separate contract detail.

#### 6.9 Validation rules and user feedback

Normalizes context only; business entity state is not changed.

#### 6.10 System / backend behavior

A normalized record is supplied to the audit writer; exact envelope/ack remains D07/D17.

#### 6.11 Data changes and state transitions

No authenticated principal; anonymous/system events; inconsistent impersonation; missing target; unknown context.

#### 6.12 Success result

Failed login before actorId; impersonation; multi-target event; target moved or deleted.

#### 6.13 Alternate flows and failure handling
- Missing actor (system event, public endpoint, auth failure): do not populate actorId with an unverified client-claimed identity; anonymous/system representation remains to be specified under AUD-D17.
- Impersonation subject missing or inconsistent with session context: do not silently substitute it into actorId; reject/quarantine or handle according to the approved session/event contract.
- Target ID unavailable: nullable/unknown handling TBD.
- Multiple affected resources: one event vs multiple events TBD.
- IP behind proxy and malformed user-agent follow AUD-D15. Metadata structure/size must be validated under AUD-D06; exact per-event manifests and numeric size/nesting limits remain technical detail.

#### 6.14 Edge cases

Do not use client-claimed identity; store only explicitly allowlisted context.

#### 6.15 Audit, notification, and privacy impact

Existing QA trace applies; unresolved AUD-D15/D17/D19/D21/D22.

#### 6.16 Acceptance criteria
- The record does not attribute an event to a client-forged actor.
- During impersonation, actorId remains the authenticated administrator; the impersonated identity is represented separately in event context; targetId/targetType identify the affected resource independently.
- No dedicated subjectId column is introduced by this decision; event-context encoding follows AUD-D06/D17.
- No incorrect target is inferred solely from a coincidental URL param.
- Unknown identity/target cases are represented according to policy.

#### 6.17 QA test cases
AUD-QA-009–015, AUD-QA-099–103, AUD-QA-111, AUD-QA-122. **AUD-D01/D04 adopted:** canonical target field names and separate actor/subject/target semantics. **Adopted:** AUD-D06 storage allowlist/default-deny policy applies to any subject context. **Open:** AUD-D15 IP/user-agent handling, AUD-D17 exact context key/envelope and anonymous/system actor representation, and AUD-D19 session linkage.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D15/D17/D19/D21/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F003 — Query and list audit entries

**Evidence/status:** Audit Logs page and AuditLog/User mapping source-confirmed; archived backend exposes `GET /audit/entries`.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER subject to role/scope.

#### 6.1 Purpose and outcome
Retrieve authorized audit events for investigation and compliance review.

#### 6.2 Permissions and data scope

SUPER_ADMIN global; FINANCE_TEAM assigned College; HOD College+Department; MANAGER assigned Section/permitted Group; STUDENT denied.

#### 6.3 Preconditions
- User is authenticated.
- User has Audit Logs View permission.
- Server can determine role and organizational scope.

#### 6.4 Entry point and trigger

Audit Logs page/list request (Page–DB Mapping v2). Exact API route not specified.

#### 6.5 User interface behavior

Viewer, filters, cursor, page size; exact filter contract remains D12.

#### 6.6 Inputs and field definitions
- Query filters, pagination/cursor, date range, action, actor, target, and category fields as permitted by final design.
- Filter names, optionality, limits, and defaults are TBD.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. User opens Audit Logs.
2. Frontend sends approved query parameters.
3. Backend authenticates and checks audit-view permission.
4. Backend resolves the viewer's active membership and maximum authorized scope from trusted server context.
5. Query derives each event's organizational scope from the affected target resource's authoritative relationship; actor/subject memberships do not define event visibility.
6. Query applies the viewer-scope/target-scope predicate **in the database query, before pagination**; unscoped or unsafe ambiguous events are excluded for scoped roles.
7. User-supplied filters may further narrow the authorized target scope but cannot widen it.
8. Results are sorted and paginated under a stable ordering contract.
9. Response is serialized using the approved API envelope.
10. UI renders the entries and pagination state.

#### 6.8 Business rules
- Students are denied.
- SUPER_ADMIN global view is source-confirmed.
- AUD-D05 adopts affected-target scope: FINANCE_TEAM sees only targets within its assigned College; HOD only targets within its assigned College + Department; MANAGER only targets within its assigned College + Department + permitted Section/Group. Student has no audit permission.
- Actor/subject scope is not a visibility shortcut. An in-scope actor does not make an out-of-scope target visible; an out-of-scope actor does not hide an in-scope target.
- Events with no resolvable organizational target or unsafe multi-target/cross-scope relationship are excluded for scoped roles by default; SUPER_ADMIN retains global view.
- Client-supplied tenant/College/Department/Section/Group filters must not override server-derived viewer or target scope; filters can only narrow results.

#### 6.9 Validation rules and user feedback

Read projection uses canonical target fields; exact DTO not approved.

#### 6.10 System / backend behavior

Only records within viewer permission and target scope are returned.

#### 6.11 Data changes and state transitions

401/403/validation/query failure; no partial unauthorized result.

#### 6.12 Success result

Deleted/archived/unresolvable/multi-target scope; membership changes during cursor traversal (D22).

#### 6.13 Alternate flows and failure handling
- 401 unauthenticated; 403 insufficient permission; invalid query/cursor validation response; safe not-found/empty behavior TBD.
- Query failure must not return partial data as complete without an explicit contract.

#### 6.14 Edge cases

Every list/cursor path enforces the same server-derived scope.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D05/D12/D17/D20/D22.

#### 6.16 Acceptance criteria
- Role and scope are enforced for every page/cursor.
- Unauthorized audit data is never returned.
- Filter/pagination parameters cannot widen scope.
- Response schema matches frontend DTO and envelope.

#### 6.17 QA test cases
AUD-QA-016–024, AUD-QA-105, AUD-QA-115, AUD-QA-123. **AUD-D05 adopted:** target-resource scope bounded by viewer membership, with unscoped/ambiguous events excluded for scoped roles. **Unresolved:** AUD-D12, D16, D17 (scope persistence/multi-target contract), D20.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D05/D12/D17/D20/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F004 — Filter and search audit entries

**Evidence/status:** Archived frontend filter tabs/search were inspected; target filters and search behavior TBD.  
**Actors:** Authorized audit viewer.

#### 6.1 Purpose and outcome
Narrow audit results to a useful subset without weakening access controls.

#### 6.2 Permissions and data scope

Same scoped roles as audit list; Student denied.

#### 6.3 Preconditions

Authorized audit viewer.

#### 6.4 Entry point and trigger

Filter/search controls on the Audit Logs page; exact UI not specified.

#### 6.5 User interface behavior

Time, actor, action, target type/id, security category, outcome, text if adopted; D12 controls shape.

#### 6.6 Inputs and field definitions
- Time interval
- Actor
- Action/event namespace
- Target type and target ID
- Security category
- Outcome/result
- Text search (if approved)

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Viewer selects filters.
2. Frontend validates filter shape and submits request.
3. Backend validates values and applies them after/alongside scope predicates.
4. Backend returns matching authorized records.
5. UI updates results, count/empty state, and cursor.

#### 6.8 Business rules
- No filter names/default ranges are approved by the supplied sources.
- Filter combinations, case sensitivity, text search semantics, and maximum date range are TBD.
- Security tab taxonomy is AUD-D13.
- **LEGACY-SOURCE-VERIFIED:** Archived frontend security filter uses `auth.` action prefixes while archived backend authentication events use `user.*`; do not carry either namespace into target taxonomy without AUD-D13.

#### 6.9 Validation rules and user feedback

Query validation and supported filter fields are open D12.

#### 6.10 System / backend behavior

Matching authorized records and updated list state.

#### 6.11 Data changes and state transitions

Invalid filter/query or unavailable service; no unscoped fallback.

#### 6.12 Success result

Conflicting filters; timezone boundaries; text contains sensitive terms.

#### 6.13 Alternate flows and failure handling

Viewer masking D16; outcome filter depends D21; target map D22.

#### 6.14 Edge cases

Filters cannot widen viewer scope.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D12/D13/D22.

#### 6.16 Acceptance criteria
- Filters only narrow results.
- Scope predicate is always applied.
- Invalid filters produce validation errors.
- Empty results are not misrepresented as access errors.
- Security-category results match the approved event taxonomy.

#### 6.17 QA test cases
AUD-QA-025–031, AUD-QA-123. **Unresolved:** AUD-D12, D13.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D12/D13/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F005 — Paginate and order audit results

**Evidence/status:** Archived backend uses an ID cursor while sorting by `occurredAt DESC` without an explicit tie-break field. Target pagination contract TBD.  
**Actors:** Authorized viewer; API client.

#### 6.1 Purpose and outcome
Navigate large audit datasets without omissions or duplicates.

#### 6.2 Permissions and data scope

Same scoped roles as audit list; Student denied.

#### 6.3 Preconditions

Authorized viewer and query context.

#### 6.4 Entry point and trigger

Initial list load or next-page cursor action.

#### 6.5 User interface behavior

Cursor/page size/order; D12 controls format and limits.

#### 6.6 Inputs and field definitions
- Cursor token (shape TBD).
- Page size/limit (default and maximum TBD).
- Ordering fields and direction (TBD).

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Initial list request is made without a cursor.
2. Backend applies authorization scope and filters.
3. Backend uses deterministic order and returns page + next cursor.
4. Client requests next page with cursor.
5. Backend validates cursor and repeats scope/filter conditions.
6. Client appends results without duplicates.

#### 6.8 Business rules
- Timestamp-only order can be ambiguous when events share a timestamp; stable tie-breaker policy required.
- Cursor must not expose raw sensitive data or be usable across user scopes unless permitted.
- Limit defaults, maximums, and snapshot consistency are TBD.

#### 6.9 Validation rules and user feedback

No new persistence; cursor is a query token only.

#### 6.10 System / backend behavior

Next authorized page returned.

#### 6.11 Data changes and state transitions

Malformed/expired cursor; service failure; no unscoped fallback.

#### 6.12 Success result

Equal timestamps, concurrent inserts, cursor reuse across users or filters.

#### 6.13 Alternate flows and failure handling
Malformed/expired cursor should return a defined validation error; no fallback to an unscoped query.
Concurrent inserts and changes in sort keys require a chosen consistency strategy.

#### 6.14 Edge cases

Cursor cannot bypass scope or filters.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D12/D22.

#### 6.16 Acceptance criteria
- Stable order.
- No duplicate/omitted records for static dataset under pagination.
- Cursor reuse cannot bypass filters/scope.
- Cursor validation and invalid-cursor response are defined.

#### 6.17 QA test cases
AUD-QA-032–038, AUD-QA-115, AUD-QA-118. **Unresolved:** AUD-D12, D05, Module 18.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D12/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F006 — View audit entry detail and metadata

**Evidence/status:** AuditLog schema has metadata; detailed entry page is not explicitly specified.  
**Actors:** Authorized audit viewer.

#### 6.1 Purpose and outcome
Inspect a single event with permitted actor, target, timestamp, and contextual details.

#### 6.2 Permissions and data scope

Same scoped roles as audit list; Student denied.

#### 6.3 Preconditions

Authorized viewer and event ID within target-resource scope.

#### 6.4 Entry point and trigger

Audit Logs row/detail selection; detailed page not source-confirmed.

#### 6.5 User interface behavior

AuditLog id or equivalent canonical target record identity.

#### 6.6 Inputs and field definitions

Candidate detail rendering remains open D16.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Viewer selects an event.
2. Backend verifies audit permission and scope for that event.
3. Backend returns approved fields.
4. UI renders event summary and metadata with masking.
5. Target navigation is available only if the viewer is independently authorized for the target resource.

#### 6.8 Business rules
- The existence of metadata does not imply it should be rendered raw.
- Raw metadata may contain secrets or personal information.
- Target-link behavior must not bypass the target module’s access checks.
- Actor email/role and other joined identity fields are not in the conceptual AuditLog field list; whether they are joined/displayed is TBD.

#### 6.9 Validation rules and user feedback

Canonical record fields only; metadata not automatically rendered raw.

#### 6.10 System / backend behavior

Authorized event detail projection returned.

#### 6.11 Data changes and state transitions

Unknown event, out-of-scope target, deleted target, masked metadata.

#### 6.12 Success result

Actor enrichment absent; target link not authorization; sensitive metadata.

#### 6.13 Alternate flows and failure handling

D06 storage allowlist; D16 viewer masking; no notification.

#### 6.14 Edge cases

Detail applies same or stricter scope as list.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D05/D16/D17/D22.

#### 6.16 Acceptance criteria
- Entry detail respects same or stricter scope than list.
- Sensitive metadata is masked/omitted according to policy.
- Clicking target cannot grant access to a resource otherwise forbidden.
- Missing target/actor does not crash the page.

#### 6.17 QA test cases
AUD-QA-039–044, AUD-QA-102, AUD-QA-116, AUD-QA-120. **AUD-D05 adopted:** detail must apply the same or stricter target-resource/viewer-scope predicate as list. **Open:** AUD-D16 viewer-specific field masking/projection. Storage-time metadata allowlisting is already adopted under AUD-D06.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D05/D16/D17/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F007 — Display recent audit activity on dashboard

**Evidence/status:** Page–DB Mapping maps AuditLog to Super Admin Dashboard; exact widget contract TBD.  
**Actors:** SUPER_ADMIN and any additional approved roles.

#### 6.1 Purpose and outcome
Show recent platform activity at a glance.

#### 6.2 Permissions and data scope

SUPER_ADMIN global is the only Page–DB mapped dashboard surface confirmed here.

#### 6.3 Preconditions

Authenticated SUPER_ADMIN; any further role requires a separate permission/page decision.

#### 6.4 Entry point and trigger

Super Admin Dashboard load (Page–DB Mapping v2).

#### 6.5 User interface behavior

Authorized query; count/order/fields/refresh remain D14.

#### 6.6 Inputs and field definitions
- Dashboard context and authorized scope.
- Recent entries query, with count/limit, sort, and fields TBD.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Dashboard loads.
2. Frontend requests recent activity.
3. Backend checks permission/scope and returns authorized events.
4. Widget renders a summary.
5. User may navigate to Audit Logs.

#### 6.8 Business rules
- The mapping only establishes AuditLog entity association, not exact recent count, sort, refresh interval, fields, or page availability.
- **AUD-D05 adopted:** if a dashboard activity widget is exposed to a scoped role, it must apply the same target-resource scope predicate bounded by the viewer's active membership as list/detail queries. Unscoped/ambiguous events are excluded for scoped roles by default.
- Whether the widget reuses the audit list endpoint or a dedicated endpoint is TBD.

#### 6.9 Validation rules and user feedback

No additional entity/fields are authorized.

#### 6.10 System / backend behavior

Approved widget data only, if finalized.

#### 6.11 Data changes and state transitions

Loading/empty/error must not be confused with unauthorized or stale data.

#### 6.12 Success result

No events, role changes, event store outage, target scope lookup failure.

#### 6.13 Alternate flows and failure handling
Loading, empty, forbidden, and service-error UI states are TBD; the UI must not crash or expose stale unauthorized results.

#### 6.14 Edge cases

Only approved fields and authorized event records display.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D05/D14/D16/D22.

#### 6.16 Acceptance criteria
- Widget access and data scope are independently enforced.
- Only approved fields are shown.
- Widget limit/order/refresh behavior is approved before implementation.
- Failure states are distinct from an empty audit stream.

#### 6.17 QA test cases
AUD-QA-045–049. **AUD-D05 adopted:** any dashboard activity is restricted by the same affected-target/viewer-membership predicate as list and detail. **Unresolved:** AUD-D14, D16.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D05/D14/D16/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F008 — View security and session events

**Evidence/status:** Security / Sessions page mapping source-confirmed; archived frontend/backend namespace mismatch inspected; target security taxonomy TBD.  
**Actors:** Authorized staff roles; student denied audit-view access under RBAC.

#### 6.1 Purpose and outcome
Inspect security-related actions such as authentication, MFA, session revocation, and impersonation where included by policy.

#### 6.2 Permissions and data scope

Audit-view roles only under existing role/scope matrix; Student denied.

#### 6.3 Preconditions

Authorized audit viewer.

#### 6.4 Entry point and trigger

Security / Sessions page (Page–DB Mapping v2) or taxonomy filter.

#### 6.5 User interface behavior

Security category/action names; taxonomy D13 open.

#### 6.6 Inputs and field definitions

Security event categorization is candidate until D13.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Viewer opens security activity view/tab.
2. UI applies the approved security event category.
3. Backend authorizes viewer and scope.
4. Query returns events mapped to the approved security taxonomy.
5. UI presents actor, event, time, outcome, and safe context.

#### 6.8 Business rules
- RBAC source mentions security-sensitive operations and says failed requests may be recorded where applicable.
- Exact events, prefixes, and mapping from action strings to security category are AUD-D13.
- Login failures, MFA failures, token revocations, impersonation, permission denials, and session expiry inclusion is TBD.
- Legacy prior-audit claim: the frontend filter uses `auth.` but some backend event labels are `user.*`; revalidate before accepting as a defect.

#### 6.9 Validation rules and user feedback

No separate security-event schema/enum inferred.

#### 6.10 System / backend behavior

Events mapped to approved categories display.

#### 6.11 Data changes and state transitions

Unmapped action or failed event not classified by owner.

#### 6.12 Success result

Failed login before actor; session revoke; MFA; impersonation; prefix mismatch.

#### 6.13 Alternate flows and failure handling

D03 failure policy; D06 allowlist; D15 IP/UA privacy; D17 context.

#### 6.14 Edge cases

No unapproved event category is invented.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D03/D13/D15/D17.

#### 6.16 Acceptance criteria
- Security filter uses approved canonical taxonomy.
- Events are neither silently excluded nor misclassified.
- Security event detail is masked and scope-protected.
- Failure event policy is explicit.

#### 6.17 QA test cases
AUD-QA-050–056, AUD-QA-114. **Unresolved:** AUD-D03, D13, D19.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D03/D13/D15/D17. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F009 — Enforce audit access permission and scope

**Evidence/status:** Target RBAC source-confirmed; archived backend permission and tenant-filtering behavior inspected separately.  
**Actors:** Backend authorization layer.

#### 6.1 Purpose and outcome
Prevent disclosure of audit data to unauthorized users or across organizational boundaries.

#### 6.2 Permissions and data scope

SUPER_ADMIN global; Finance/HOD/Manager scoped; Student denied.

#### 6.3 Preconditions
- Request is authenticated where endpoint requires auth.
- Principal role/scope is available from trusted auth context.

#### 6.4 Entry point and trigger

Authorization middleware/query guard before data retrieval.

#### 6.5 User interface behavior

Principal, permission, active membership, targetId/targetType and authoritative target-to-organization relation.

#### 6.6 Inputs and field definitions

No independent UI action: backend authorization invariant.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Authenticate request.
2. Check Audit Logs View permission.
3. Resolve principal’s authorized scope.
4. Apply scope predicates at query time.
5. Return only permitted audit records.
6. Deny access if authorization fails.

#### 6.8 Business rules
- Frontend role guards are not sufficient.
- User-supplied College/Department/Section/Group filters may only further narrow permitted target-resource scope.
- SUPER_ADMIN global access is source-confirmed.
- FINANCE_TEAM/HOD/MANAGER visibility follows the affected target resource's authoritative organizational relationship, bounded by active membership scope (AUD-D05).
- Actor/subject organization does not independently widen or narrow event visibility.
- Events without an authoritative organizational target or with unresolved multi-scope representation are hidden from scoped roles by default; do not derive scope from actorId, subject context, or client input.
- Scope is enforced in database queries for list, detail, cursor and any exposed dashboard/export path; pagination is applied after filtering.

#### 6.9 Validation rules and user feedback

No new scope column; target resolver mapping open D22.

#### 6.10 System / backend behavior

Only authorized rows/details returned.

#### 6.11 Data changes and state transitions

Unauthenticated/unauthorized/out-of-scope or unresolvable target.

#### 6.12 Success result

Deleted/archived/moved/cross-scope target; membership change.

#### 6.13 Alternate flows and failure handling

D05 visibility; D16 projection; D20 access auditing open.

#### 6.14 Edge cases

All read paths enforce identical scope including detail/cursor/dashboard/export if offered.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D05/D16/D20/D22.

#### 6.16 Acceptance criteria
- Student/unauthorized roles cannot read audit data.
- Scoped users cannot access out-of-scope events via list, detail, cursor, filters, or dashboard.
- Permission and scope failures do not mutate application state.
- Role changes are reflected according to token/session authorization policy (Module 1).

#### 6.17 QA test cases
AUD-QA-057–065, AUD-QA-100, AUD-QA-106, AUD-QA-107, AUD-QA-117, AUD-QA-121. **AUD-D05 adopted:** target-resource scope bounded by viewer membership, no actor-scope visibility shortcut, and safe fallback for unscoped events. **Unresolved:** AUD-D12, D16, D17 historical/multi-target scope mechanics.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D05/D16/D20/D22. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F010 — Handle audit write failures and durability

**Evidence/status:** Archived backend audit persistence inspected; write errors are caught and ignored. Target failure policy TBD.  
**Actors:** Audit writer, database/queue/outbox infrastructure.

#### 6.1 Purpose and outcome
Define how the application behaves when it cannot persist a required audit event.

#### 6.2 Permissions and data scope

Originating operation's owner permission; persistence failure action depends on operation class under D07.

#### 6.3 Preconditions

Audit writer plus database/queue/outbox dependencies.

#### 6.4 Entry point and trigger

DB unavailable, pool exhausted, transaction rollback, queue/outbox outage, timeout, lost acknowledgement.

#### 6.5 User interface behavior

Normalized event, business-operation identity, persistence result/failure class.

#### 6.6 Inputs and field definitions

Infrastructure function; no separate user-facing audit page.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Audit producer emits a normalized event.
2. Durable mechanism attempts persistence.
3. Success is confirmed or accepted under approved async contract.
4. Failure is recorded in telemetry/retry mechanism.
5. Business request proceeds or fails according to approved fail-open/fail-closed policy.

#### 6.8 Business rules
- Fail-open vs fail-closed must be decided by operation class (e.g., financial/admin vs ordinary activity) or a global policy.
- No silent catch-and-ignore without approved observability.
- Retry/deduplication behavior is AUD-D08 and Module 18.
- Transactional atomicity vs asynchronous durability is AUD-D07.
- Preserve Module 8 LAB-D35: required privileged Lab audit actions fail closed if audit cannot be durably recorded. This is a Lab-owned adopted rule, not a global fail-closed rule for all modules.

#### 6.9 Validation rules and user feedback

Audit failure must be observable; no silent catch-and-ignore.

#### 6.10 System / backend behavior

A durable record or accepted intent only per adopted D07; exact contract open.

#### 6.11 Data changes and state transitions

Do not generalize Lab D35 to platform operations.

#### 6.12 Success result

Commit uncertainty, queue unavailable, duplicate, DB pool exhaustion.

#### 6.13 Alternate flows and failure handling
- Database unavailable.
- Connection pool exhausted.
- Transaction rolled back.
- Queue/outbox unavailable.
- Timeout or network interruption.
- Event inserted but acknowledgement lost.

#### 6.14 Edge cases

Audit failures observable and operation response matches adopted policy.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D07/D08/D17/D18.

#### 6.16 Acceptance criteria
- Audit failures are observable.
- Critical events are not silently lost.
- Business operation behavior matches approved failure policy.
- Retries do not create uncontrolled duplicates.

#### 6.17 QA test cases
AUD-QA-066–073, AUD-QA-110. **Unresolved:** AUD-D07, D08, D17.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D07/D08/D17/D18. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F011 — Redact and minimize sensitive audit metadata

**Evidence/status:** Target schema provides a JSON metadata field; archived LogRedact helper exists but is not called by AuditInterceptor. AUD-D06 adopts strict per-event allowlist/default-deny storage policy; exact event-specific key/type manifests and numeric size limits remain to be completed.  
**Actors:** Audit producer, redaction/normalization layer, authorized viewer.

#### 6.1 Purpose and outcome
Preserve useful forensic context while avoiding unnecessary sensitive-data capture.

#### 6.2 Permissions and data scope

Owning module's business permission; no independent permission created by M15.

#### 6.3 Preconditions

Interceptor, manual service, worker, or provider callback; owner event manifest required.

#### 6.4 Entry point and trigger

Before persistence on every writer path.

#### 6.5 User interface behavior

Event-specific metadata keys, value shapes/types, field limits, JSON structure, IP/UA separated.

#### 6.6 Inputs and field definitions

No standalone UI; validation is producer-side.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Producer supplies event context.
2. Resolve the allowlist owned by that event's module specification.
3. Retain only explicitly approved keys and value shapes/types; reject or omit unknown, unapproved, malformed, or out-of-contract fields.
4. Exclude prohibited secrets/raw payloads and minimize personal information; never copy a raw request body or unrestricted object.
5. Validate field constraints, nested shape, and approved metadata size limits before persistence.
6. Persist only the allowlisted metadata using the approved durability contract.
7. Apply viewer-specific field masking/projection separately under AUD-D16.

#### 6.8 Business rules
- **AUD-D06 adopted:** default-deny per-event metadata allowlist; every permitted key and value shape/type must be explicit in the event owner's specification. Unknown, unapproved, malformed, or out-of-contract fields must not persist.
- Raw request bodies and unrestricted object dumps are prohibited. Password/passwordHash, access/refresh tokens/tokenHash, MFA secrets, recovery material, payment credentials/card data/provider secrets/raw payment payloads, private source code and hidden/private test contents must never persist.
- Minimize personal information; only attributes necessary for the event's audit purpose and explicitly allowlisted may be stored.
- Apply the same policy to interceptor, manual service, worker and provider-callback writers; bypassing the HTTP interceptor does not bypass the rule.
- Validate structure, types, field constraints, nested shape and approved total size. Exact per-event manifests and numeric limits/overflow behavior remain technical deliverables (AUD-QA-080).
- IP/user-agent collection and retention are AUD-D15/D10; viewer-side masking is AUD-D16; exact context key and event envelope are AUD-D17. UI masking does not replace storage-time exclusion.

#### 6.9 Validation rules and user feedback

AuditLog metadata JSON; no raw request body or unrestricted object dumps.

#### 6.10 System / backend behavior

Only approved metadata persists.

#### 6.11 Data changes and state transitions

Malformed value, unknown key, over-size/nesting, writer bypass.

#### 6.12 Success result

Worker/webhook includes raw provider payload; nested data/PII; storage-time vs UI masking.

#### 6.13 Alternate flows and failure handling

D06 storage allowlist; D15 IP/UA; D16 viewer masking; D17 envelope.

#### 6.14 Edge cases

All writers enforce identical approved allowlist before persistence.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D06 technical manifest/size completion; AUD-D15/D16/D17.

#### 6.16 Acceptance criteria
- Only explicitly allowlisted metadata keys/value shapes persist; unknown/unapproved fields never persist.
- Prohibited secrets, raw request bodies, payment credentials/payloads and private source/test content never persist.
- The same allowlist is enforced for interceptor, manual service, worker and provider-callback writers.
- Metadata structure and size are validated; exact maximums/overflow behavior must be specified before implementation.
- Viewer-specific masking/projection is separately enforced under AUD-D16.

#### 6.17 QA test cases
AUD-QA-074–081, AUD-QA-112, AUD-QA-122. **AUD-D06 adopted:** strict per-event default-deny allowlist and prohibited-secret classes. **Unresolved:** AUD-D15/D16; exact owner event manifests and numeric size/overflow details remain to be completed.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D06 technical manifest/size completion; AUD-D15/D16/D17. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F012 — Record authentication, session, and impersonation events

**Evidence/status:** AUTH-D14 approves the impersonation concept (technical controls pending); AUTH-D15 adopts identity/session event scope; AUD-D03 adopts classified failure coverage; AUD-D04 adopts separate actor/subject/target attribution; AUD-D06 adopts strict per-event metadata allowlists. Exact subject-context key/encoding and shared event envelope remain AUD-D17; event taxonomy and session linkage remain AUD-D13/AUD-D19.  
**Actors:** Auth service, session service, security controller, admin initiating impersonation.

#### 6.1 Purpose and outcome
Provide traceability for security-sensitive identity lifecycle actions.

#### 6.2 Permissions and data scope

Source action's owner roles/permissions; Audit Logs viewer roles separate.

#### 6.3 Preconditions

Auth/session service, security controller, initiating admin where impersonation.

#### 6.4 Entry point and trigger

Successful/failed login, logout/session revocation, password/MFA, user lifecycle, role/scope change, impersonation, profile change per AUTH-D15.

#### 6.5 User interface behavior

Trusted actor, optional subject context, target, event category and allowed metadata.

#### 6.6 Inputs and field definitions

Source action UI belongs to Module 1/owner; M15 displays approved events only.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate
1. Identity/security operation occurs.
2. Event category and outcome are determined.
3. Resolve actorId from the actual administrator principal; resolve the impersonated subject separately; link the impersonation session under the still-open AUD-D19 contract; resolve any affected target independently.
4. Sensitive authentication material is excluded.
5. Event is persisted according to AUD-D07.
6. Security event UI maps it to approved taxonomy.

##### Additional rules and gaps
- **AUD-D04 adopted:** actorId remains the actual authenticated administrator; the impersonated user is a separate subject in event context; targetId/targetType describe the affected resource and are not aliases for the subject.
- Never store raw token, password, MFA secret, or recovery code.
- Failed login capture is required by AUTH-D15 and AUD-D03. Other failed authentication/security conditions must follow explicit owner-module classification.
- Authentication failures before principal establishment must not use an unverified claimed username/account ID as actorId; anonymous/system representation remains to be specified under AUD-D17.
- Legacy prior-audit report claims login success is manually logged and impersonation may be double-logged; target duplicate behavior remains AUD-D08/D19.

#### 6.8 Business rules — adopted event scope
- AUTH-D15 requires successful/failed login, logout/session revocation, password/MFA changes, user create/update/suspend/deactivate, role/scope changes, impersonation, and profile changes.
- AUTH-D15 does not itself enable MFA; MFA events apply when the feature is available.
- Specific authorization-denial events are included only when the relevant owner module classifies the failure as required; not every 403 is audited.
- AUD-D04 adopts the identity model: actorId is the actual initiating authenticated principal; impersonated subject is separate context; target remains the affected resource. The subject attribute may persist only when explicitly included in the event's AUD-D06 allowlist; exact key/encoding and outcome representation remain AUD-D17. Exact event names remain AUD-D13. Anonymous/system actor handling remains to be detailed.

#### 6.9 Validation rules and user feedback

No new AuditLog subjectId or result/status column implied.

#### 6.10 System / backend behavior

Owner-classified identity event persisted under D07.

#### 6.11 Data changes and state transitions

Pre-auth failure lacks actorId; duplicate impersonation event; missing session linkage.

#### 6.12 Success result

Anonymous/system actor, subject not allowlisted, repeated event, session correlation.

#### 6.13 Alternate flows and failure handling

D03/D04/D06; D13 taxonomy; D17 outcome/context; D19 session linkage.

#### 6.14 Edge cases

Correct source event and attribution; no secrets.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D08/D13/D17/D19/D21.

#### 6.16 Acceptance criteria
- Security events have consistent taxonomy and attribution.
- Secrets are excluded.
- Duplicate events are controlled or explicitly accepted.
- Failed authentication/security events follow approved coverage.

#### 6.17 QA test cases
AUD-QA-082–090, AUD-QA-109, AUD-QA-113. **AUD-D03/D04 adopted:** failed login is required; actor/subject/target are distinct; other failures need owner classification. **Adopted:** AUD-D03/D04/D06 — failed-login coverage, actor/subject/target separation, and strict per-event metadata allowlist/default deny. **Open:** AUD-D08 deduplication, AUD-D13 taxonomy, AUD-D17 event envelope/outcome encoding, and AUD-D19 session linkage.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D08/D13/D17/D19/D21. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## AUD-F013 — Retain, export, archive, or purge audit records

**Evidence/status:** Conceptual schema provides records; retention/export/purge behavior not defined.  
**Actors:** Authorized administrator/compliance actor; scheduled system process if approved.

#### 6.1 Purpose and outcome
Define lifecycle and portability of audit data.

#### 6.2 Permissions and data scope

Existing audit-view RBAC does not by itself authorize export/purge; separate permissions remain undecided.

#### 6.3 Preconditions
A retention/export policy and authorization matrix must be approved before behavior can be implemented.

#### 6.4 Entry point and trigger

Only after D09/D10/D11/D20 adoption.

#### 6.5 User interface behavior

Retention class/date range, legal hold, export format, field redaction, scope, destination; all remain open.

#### 6.6 Inputs and field definitions

No export/purge UI or endpoint inferred.

| Input | Source | Required / optional | Type / constraint | Decision dependency |
|---|---|---|---|---|
| Authenticated viewer / actor context | Trusted session or producer context | Required except approved system/anonymous cases | Never accept client-claimed identity as authority | AUD-D04/D17 |
| Target identity | Owning resource and producer context | Required where an affected resource exists; missing-target handling open | targetId varchar(255), targetType varchar(100) | AUD-D05/AUD-D22 |
| Event action | Owner event catalogue | Required for event write | action varchar(100); taxonomy not globally selected | AUD-D02/D13/D17 |
| Event metadata | Owner event allowlist | Optional/required per event | JSON; approved keys/value shapes only; default deny | AUD-D06/D17 |
| Query filters/cursor | Authorized viewer request | Optional | Names/defaults/page-size/cursor open | AUD-D12 |
| Outcome/result | Owning operation | RBAC source describes succeeded/failed result | No AuditLog result/status column | AUD-D21

#### 6.7 Main flow — candidate

No export/purge before decision; do not delete/modify records without adopted integrity/retention policy.

#### 6.8 Business rules
- No export or retention behavior is source-confirmed.
- Audit logs should not be deleted/modified without a clear integrity/legal policy; this is a recommendation, not an approved requirement.
- Export itself can expose sensitive activity and may require a separate permission and an audit event.
- Legal hold and tenant deletion interactions are TBD.

#### 6.9 Validation rules and user feedback

AuditLog fields only; new export/retention columns not authorized.

#### 6.10 System / backend behavior
- Retention period and archival.
- Legal hold.
- CSV/JSON export.
- Export redaction and limits.
- Audit of audit-log access/export.
- Purge or anonymization after expiry.

#### 6.11 Data changes and state transitions

Legal hold, expiry conflict, cross-scope export, repeated purge.

#### 6.12 Success result

User/College deletion; archive restore; operator replay; access log requirements.

#### 6.13 Alternate flows and failure handling

D06 redaction; D09 integrity; D10 retention; D11 export; D20 audit-of-audit.

#### 6.14 Edge cases

No capability enabled prematurely.

#### 6.15 Audit, notification, and privacy impact

QA trace remains; unresolved AUD-D09/D10/D11/D18/D20.

#### 6.16 Acceptance criteria
- No export/purge is enabled before policy approval.
- Export includes only authorized records and approved fields.
- Retention and legal hold are enforced consistently.
- Export/purge activity is traceable if approved.

#### 6.17 QA test cases
AUD-QA-091–098, AUD-QA-119. **Unresolved:** AUD-D09, D10, D11, D20.

---

#### 6.18 Unresolved items

**Unresolved items:** AUD-D09/D10/D11/D18/D20. These are open dependencies, not adopted requirements.

- `docs/source-text/RBAC.md` §9 (audit actions and Result/Status information).
- `docs/source-text/scheema.md` AuditLog entity.
- `docs/source-text/Page - DB Mapping v2.md` (Audit Logs, Security/Sessions, Super Admin Dashboard).
- Adopted owner decisions: AUD-D01–D06; AUTH-D15; ORG-D04/ORG-D22/ORG-D27; SUB-D37.

---

## Function coverage and review status

| Function | Status |
|---|---|
| AUD-F001–F013 | Detailed functional drafts prepared |
| Approved target requirements | None inferred from legacy behavior |
| Product/security decisions | AUD-D01–D06 adopted; remaining open decisions AUD-D07–D22 |
| Implementation readiness | Blocked until applicable decisions are approved |
