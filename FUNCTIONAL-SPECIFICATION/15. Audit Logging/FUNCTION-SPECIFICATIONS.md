# Module 15 — Audit Logging: Function-Level Specifications

**Document ID:** AUDIT-FS-FUNCTIONS-001 | **Version:** 0.10 | **Status:** AUD-D01–D21 adopted; OWN-3.1 (selective fail-closed), OWN-3.5 (pilot integrity gate) and OWN-11.3 (metadata limits) applied 2026-11-16; central audit event manifest and implementation pending  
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
- **AUD-D06 adopted:** metadata storage is default-deny and uses a strict allowlist for each event. Only explicitly approved keys and value shapes/types may persist; unknown or unapproved fields are rejected or omitted. Secrets, raw request bodies, payment credentials/payloads, private source code and hidden/private test contents are never stored. Personal data is minimized. Metadata ≤ 8 KB and nesting depth ≤ 3; oversized/invalid payloads are rejected, never truncated (OWN-11.3). Exact per-event allowlists go into the central audit event manifest (OWN-11.3, to be drafted).
- Viewer-specific masking remains AUD-D16; exact subject-context key/encoding and shared event envelope remain AUD-D17.
- Audit writes, audit reads, exports, and failure events may have different policy. Do not collapse them into a single “audit permission” assumption.

---

## Historical legacy implementation crosswalk — not target behavior

**Archived backend:** dezprox25/Dezolver-old-code- at 1225202b5f463309f22c638cf48c10001a61a6c4.  
**Archived frontend:** dezprox25/Dezolver-frontend at 6a4291fae561c02edba5448615317e366c241390.

| Target function / concern | Legacy source evidence | Target boundary / decision gate |
|---|---|---|
| AUD-F001 / F002 event write | AuditAction decorator and global AuditInterceptor are present. The interceptor reads action metadata and writes after successful handler emission. | AUD-D02 adopts a central baseline plus owner catalogues. AUD-D03 now requires every successful catalogue-required action and only explicitly module-classified failures (including AUTH-D15 failed login and SUB-D31/SUB-D37 failed/timed-out payment attempts). Generic 4xx/5xx are not automatically logged; outcome is the dedicated AUD-D21 field; event envelope uses AUD-D17. |
| AUD-F002 actor/target/context | Interceptor derives actor from req.principal, but does not set resourceType/resourceId and hardcodes metadata to {}. | AUD-D04 adopts actual initiating principal as actor, impersonated person as a separate subject in event context, and affected resource as independent target; no subjectId column is added. Exact context encoding/allowlist remains AUD-D06/D17. |
| AUD-F010 failure/durability | Write is fire-and-forget and insert errors are swallowed; the interceptor tap callback runs on successful emissions rather than thrown request errors. | Business-operation failure coverage is governed by adopted AUD-D03; audit-store durability follows AUD-D07/D08/D18 with the OWN-3.1 selective fail-closed rule; LAB-D35 falls within the privileged class. |
| AUD-F011 redaction | LogRedact and redactFields exist, but the audit interceptor does not inspect their metadata or invoke the redaction helper. | Do not treat legacy decorator presence as functioning redaction. AUD-D06. |
| AUD-F012 identity events | Auth service writes user.login.success and user.impersonate.start; impersonation controller also carries AuditAction(user.impersonate.start). | AUTH-D15/AUD-D03 define included successful/failed identity events; AUD-D04 adopts actor/subject/target separation; event taxonomy remains AUD-D13 and duplicate/session-linkage policy remains AUD-D08/D19. |
| AUD-F003/F004/F005 query | Legacy GET /audit/entries filters by action, actorUserId, from, to, limit (default 50), and cursor; order is occurredAt DESC without explicit stable ID tie-break. | Endpoint, filters, pagination, ordering, and DTO are not target contracts. AUD-D01/D12/D16; Module 18. |
| AUD-F006 read contract | Backend emits legacy AuditEntry field names; frontend expects target-style actorId/targetId/targetType/createdAt fields and optional actor email/role enrichment. Query does not join actor details. | Use canonical target field names from AUD-D01; define actor enrichment and response projection separately. Do not treat a UI DTO as a database-field alias. AUD-D16. |
| AUD-F007 dashboard | Legacy platform dashboard consumes audit pages and renders recent activity using frontend DTO fields. | AUD-D14: 10 newest scoped rows, manual refresh, 60-second freshness; projection AUD-D16. |
| AUD-F008 security events | Legacy UI filters auth. while backend auth actions use user.*. | AUD-D13 adopts namespaced owner catalogues; the exact category mapping is part of the central audit event manifest (OWN-11.3). |
| AUD-F009 authorization/scope | Legacy backend read:audit belongs to college_admin, platform_moderator, platform_admin; all except platform_admin are tenant-filtered. Legacy frontend route admits only platform_admin and platform_moderator. | Current target roles/scopes are different; target AuditLog schema has no tenantId field. Do not reuse old role gates or tenant predicate. AUD-D05. |
| AUD-F013 export/retention | Earlier forensic report says no export, automatic retention/archive/purge, or external SIEM feature was found. | Reported absence is historical only. Target policy: AUD-D09/D10/D11/D18/D20 and OWN-3.5. |

The conceptual target AuditLog field names are adopted under AUD-D01: actorId, targetId, targetType, and createdAt are canonical. The archived backend AuditEntry instead uses actorUserId, resourceId, resourceType, and occurredAt; any migration/integration translation must be explicit. The source schema does not define tenantId or outcome. AUD-D21 adds the dedicated outcome field to the target model; AUD-D17 defines the versioned envelope and correlation context.

The old backend returns { items, nextCursor }, but the legacy envelope interceptor requires { items, pagination } before producing a paginated envelope. The legacy frontend service expects an array at res.data.data and separate pagination at res.data.pagination. This is a historical contract defect, not a target API response shape.

The old frontend platform/audit route only admits platform_admin and platform_moderator, although the legacy backend read:audit matrix also allows college_admin. The target Page–DB Mapping and target RBAC create a separate page-availability question. AUD-D05 adopts target-resource data scope; AUD-D12/D16 still govern whether scoped staff receive a dedicated page or Profile & Settings surface and their field/detail projections.

**Coverage caveat:** prior forensic report states 89 AuditAction-annotated endpoints; this pass confirms the decorator/interceptor code and selected flows but does not independently re-count all endpoint annotations. No target coverage number is inferred.

## AUD-F001 — Record a sensitive action

**Evidence/status:** Source-confirmed audit intent; AUD-D02 coverage governance and AUD-D03 success/classified-failure rules adopted; exact owner event names/triggers and technical enforcement remain to be implemented; the dedicated outcome enum is adopted under AUD-D21; archived write instrumentation is historical evidence only.  
**Actors:** Authenticated user, service/system actor, controller/service producing a sensitive action.  
**Entry:** Successful or failed operation requiring an audit event.

### Purpose and outcome
Record an event that can answer who performed what action, against which target, when, and with what permitted context.

### Preconditions
- The owning module has classified the operation as audit-required in its event catalogue, following the AUD-D02 baseline anchors and documenting whether relevant RBAC candidates are required or not required.
- Actor identity is available or event is explicitly classified as system/anonymous.
- Action name and target semantics conform to the approved event contract.

### Inputs
| Field | Source / validation |
|---|---|
| action | Required canonical target field; maximum length 100 per conceptual schema; namespace per AUD-D13; exact names in the central audit event manifest (OWN-11.3) |
| actorId | Canonical target field. Legacy actorUserId is not an alias and may be translated only through an explicit mapping; anonymous/system actor representation is **Open** for the central audit event manifest |
| targetId | Canonical target field. Legacy resourceId is not an alias and may be translated only through an explicit mapping; nullability is **Open** for the central audit event manifest |
| targetType | Canonical target field. Legacy resourceType is not an alias and may be translated only through an explicit mapping; nullability/validation is **Open** for the central audit event manifest |
| createdAt | Canonical target timestamp field, persisted in UTC (Baseline platform rule; AUD-D17 occurredAt). Legacy occurredAt requires explicit mapping |
| metadata | JSON context governed by adopted AUD-D06: strict per-event allowlist/default deny; only owner-approved keys and value shapes/types may persist. Prohibited secrets/raw request bodies are excluded. Metadata ≤ 8 KB, nesting depth ≤ 3; oversized/invalid payloads rejected, never truncated (OWN-11.3). Exact per-event manifests are part of the central audit event manifest (to be drafted). |
| ipAddress | Schema field; AUD-D15: only from the trusted proxy chain, normalized and encrypted (AES-256-GCM in the application, OWN-18.9); restricted access |
| userAgent | Schema field; AUD-D15: maximum 500 characters; retention AUD-D10 |
| outcome | Required target field under AUD-D21; enum SUCCESS, FAILURE, DENIED, ERROR; required on every persisted event. This is a target schema delta, not present in the source extract. |

### Candidate main flow
1. A sensitive operation begins.
2. The owning module's catalogue determines whether this operation is audit-required, applying the adopted baseline anchors and its documented candidate classifications.
3. Actor and target are resolved from trusted server context, not blindly from client payload.
4. Metadata is constructed from approved fields only.
5. The event is persisted through the approved durable mechanism.
6. The caller receives the operation’s result; audit failure handling follows AUD-D07 as amended by OWN-3.1 (selective fail-closed).

### Business rules and system behavior
- Apply AUD-D06 to every writer: persist only event-specific allowlisted keys/value shapes; never persist passwords/hashes, access/refresh tokens/hashes, MFA or recovery secrets, payment credentials/card/provider secrets/raw payment payloads, private source code, hidden/private test contents, raw request bodies, or unrestricted object dumps. Minimize personal information.
- Actor identity must represent the real initiating principal; impersonation actor/subject distinctions remain AUD-D04/AUD-D19.
- **LEGACY-SOURCE-VERIFIED:** `AuditAction` decorator and global `AuditInterceptor` are present. The interceptor writes audit entries after successful handler emissions; it derives the actor from the principal but leaves resource fields unset and writes empty metadata. The prior report's 89 endpoint count was not independently recounted.

### Success / failure
- Each successful operation classified as audit-required must produce its defined audit event.
- A failed operation produces an audit event only when its failure condition is explicitly classified as required by the owning module. Failed login (AUTH-D15) and failed/timed-out payment attempts (SUB-D31/SUB-D37) are adopted examples; generic 4xx/5xx are not automatically logged.
- **Session 15 audit-required events (added by OWN-15.1/15.6, 2026-11-23):** (1) **Subscription end-date extension** of a DEMO/TRIAL Subscription by SUPER_ADMIN, with mandatory reason; safe context: subscription, previous and new end date, reason; College status is not changed and no College status event is written (OWN-15.1). It is a subscription change on the OWN-3.1 managed list, so the extension fails if its audit record cannot be stored. (2) **Bulk Problem import job** creation and terminal outcome (completed/failed); **error-report access** (download/view by the uploader, the HOD of that College and Department, or SUPER_ADMIN; read access explicitly classified as audit-required); and **duplicate rejection** (HTTP 409 `DUPLICATE_IMPORT`, recorded as an owner-classified failure referencing the existing job). Safe context: job ID, target College/Department, content hash, Problem/error counts, outcome; never file contents, statements or hidden test data (AUD-D06) (OWN-15.6). Module 3 (Subscription) and Module 5 (import) own the exact event names in their catalogues and the central audit event manifest (OWN-11.3).
- Persist the required AUD-D21 outcome enum on every event. Do not place outcome only in metadata. The audit event is written through the AUD-D07 AuditOutbox in the same PostgreSQL transaction as the business mutation.
- Audit persistence failure follows OWN-3.1: a privileged/security-sensitive event on the managed list fails the business action; an ordinary event lets the action proceed and goes to durable, de-duplicated retry, never silently discarded. AUD-D08 and Module 18 govern retry and dedupe.

### Acceptance criteria
- An approved audit-required operation produces a record with correct actor/action/time.
- Target and context follow the approved schema/event mapping.
- No unapproved sensitive values are persisted.
- Audit persistence failure follows an explicit policy and is observable.

### QA trace
AUD-QA-001–008, AUD-QA-099, AUD-QA-104, AUD-QA-108, AUD-QA-109, AUD-QA-128, AUD-QA-129, AUD-QA-137–140 (OWN-15.1/15.6). **AUD-D02/D03 adopted:** central baseline + owner catalogues; successful required actions plus module-classified failures. **Adopted:** AUD-D02/D03 event coverage and AUD-D04 actor/subject/target separation; AUD-D06 strict per-event metadata allowlist/default deny. **Adopted:** AUD-D07/D08 durability/deduplication and AUD-D17 envelope/outcome context; owner-module event manifests and implementation evidence remain.

---

## AUD-F002 — Resolve actor, subject, target, and request context

> **Decided 28 Nov 2026 (OWN-16.36(c)):** actions with no logged-in user show the actor as "Anonymous" (IP address masked) or "System" with the job name.

**Evidence/status:** Canonical target fields adopted under AUD-D01; actor/subject/target semantics adopted under AUD-D04; AUD-D06 adopts strict per-event default-deny metadata allowlists. The subject attribute must be allowlisted for that event; exact key/encoding and envelope remain AUD-D17; session linkage remains AUD-D19.  
**Actors:** Audit producer/interceptor/service.

### Purpose and outcome
Attach correct identity and resource context to an audit event.

### Inputs
- Authenticated principal/user ID.
- Optional impersonated subject ID.
- Trusted request parameters/resource ID.
- Resource type/action metadata.
- Request IP and user-agent.
- Approved contextual fields.

### Candidate flow
1. Resolve the actual authenticated initiating principal from trusted server/session context and preserve that identity as actorId.
2. If authorized impersonation is active, resolve the impersonated person separately as the subject; never overwrite actorId with the subject.
3. Resolve the actual affected resource independently as targetId/targetType; the subject is not automatically the target.
4. Preserve a subject attribute in event context only when that event's strict AUD-D06 allowlist explicitly includes it; do not add a subjectId column to AuditLog. Exact key and serialization follow AUD-D17.
5. Extract IP/user-agent only through approved trusted-proxy rules.
6. Apply the event-specific AUD-D06 allowlist before persistence; reject or omit unknown/unapproved fields. Apply viewer-side masking separately under AUD-D16.
7. Persist the normalized event through the approved durability contract.

### Rules and gaps
- The target conceptual schema uses `actorId`, `targetId`, `targetType`, `createdAt`; archived legacy Prisma uses `actorUserId`, `resourceId`, `resourceType`, `occurredAt`.
- Do not assume both field sets coexist in the final model.
- Route parameters are not guaranteed to identify the actual modified resource.
- **Adopted under AUD-D04:** actor is the actual authenticated initiating principal; subject is the person being represented during authorized impersonation; target is the resource affected. Keep all three distinct.
- The canonical AuditLog schema has no subjectId column. Subject identity is a separate logical attribute in event context only when the event's AUD-D06 allowlist permits it; exact key/encoding is AUD-D17.
- When no authenticated principal exists, do not use an unverified client-claimed identity as actorId; anonymous/system representation remains a separate contract detail.

### Failure/edge cases
- Missing actor (system event, public endpoint, auth failure): do not populate actorId with an unverified client-claimed identity; anonymous/system representation remains to be specified under AUD-D17.
- Impersonation subject missing or inconsistent with session context: do not silently substitute it into actorId; reject/quarantine or handle according to the approved session/event contract.
- Target ID unavailable: nullable/unknown handling is **Open** for the central audit event manifest (OWN-11.3).
- Multiple affected resources: one event vs multiple events is **Open** for the central audit event manifest (OWN-11.3).
- IP behind proxy and malformed user-agent follow AUD-D15. Metadata structure/size is validated under AUD-D06 with the OWN-11.3 limits (≤ 8 KB, depth ≤ 3, reject never truncate).

### Acceptance criteria
- The record does not attribute an event to a client-forged actor.
- During impersonation, actorId remains the authenticated administrator; the impersonated identity is represented separately in event context; targetId/targetType identify the affected resource independently.
- No dedicated subjectId column is introduced by this decision; event-context encoding follows AUD-D06/D17.
- No incorrect target is inferred solely from a coincidental URL param.
- Unknown identity/target cases are represented according to policy.

### QA trace
AUD-QA-009–015, AUD-QA-099–103, AUD-QA-111, AUD-QA-122. **AUD-D01/D04 adopted:** canonical target field names and separate actor/subject/target semantics. **Adopted:** AUD-D06 storage allowlist/default-deny policy applies to any subject context. **Adopted:** AUD-D15 IP/user-agent policy and AUD-D19 session linkage; anonymous/system actor serialization and implementation evidence remain.

---

## AUD-F003 — Query and list audit entries

> **Decided 28 Nov 2026 (OWN-16.36(b)(d)):** an action touching many records writes one entry per record, all sharing one batch ID; list filters combine with AND. The viewer screen comes after the demo (OWN-16.12).

**Evidence/status:** Audit Logs page and AuditLog/User mapping source-confirmed; archived backend exposes `GET /audit/entries`.  
**Actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER subject to role/scope.

### Purpose
Retrieve authorized audit events for investigation and compliance review.

### Preconditions
- User is authenticated.
- User has Audit Logs View permission.
- Server can determine role and organizational scope.

### Inputs
- Query filters, pagination/cursor, date range, action, actor, target, and category fields as permitted by final design.
- AUD-D12 filters: time, actor, action/eventType, target type/ID, outcome; cursor pagination default 50, maximum 100 — an approved exception to the platform-wide OWN-7.14 rule (OWN-13.7, 2026-11-23).

### Candidate flow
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

### Rules
- Students are denied.
- SUPER_ADMIN global view is source-confirmed.
- AUD-D05 adopts affected-target scope: FINANCE_TEAM sees only targets within its assigned College; HOD only targets within its assigned College + Department; MANAGER only targets within its assigned College + Department + permitted Section/Group. Student has no audit permission.
- Actor/subject scope is not a visibility shortcut. An in-scope actor does not make an out-of-scope target visible; an out-of-scope actor does not hide an in-scope target.
- Events with no resolvable organizational target or unsafe multi-target/cross-scope relationship are excluded for scoped roles by default; SUPER_ADMIN retains global view.
- Client-supplied tenant/College/Department/Section/Group filters must not override server-derived viewer or target scope; filters can only narrow results.

### Failure handling
- 401 unauthenticated; 403 insufficient permission; 404 for an out-of-scope detail (ERR-D02); invalid query/cursor returns a validation error in the ERR-D01 envelope.
- Query failure must not return partial data as complete without an explicit contract.

### Acceptance
- Role and scope are enforced for every page/cursor.
- Unauthorized audit data is never returned.
- Filter/pagination parameters cannot widen scope.
- Response schema matches frontend DTO and envelope.

### QA trace
AUD-QA-016–024, AUD-QA-105, AUD-QA-115, AUD-QA-123. **AUD-D05 adopted:** target-resource scope bounded by viewer membership, with unscoped/ambiguous events excluded for scoped roles. **Adopted:** AUD-D12/D16/D17/D20. **Open:** temporal/multi-target scope details (central audit event manifest).

---

## AUD-F004 — Filter and search audit entries

**Evidence/status:** Archived frontend filter tabs/search were inspected; target filters adopted under AUD-D12; free-text search is not selected.  
**Actors:** Authorized audit viewer.

### Purpose
Narrow audit results to a useful subset without weakening access controls.

### Candidate filters
- Time interval
- Actor
- Action/event namespace
- Target type and target ID
- Security category
- Outcome/result
- Text search (if approved)

### Candidate flow
1. Viewer selects filters.
2. Frontend validates filter shape and submits request.
3. Backend validates values and applies them after/alongside scope predicates.
4. Backend returns matching authorized records.
5. UI updates results, count/empty state, and cursor.

### Rules/gaps
- AUD-D12 approves time, actor, action/eventType, target type/ID and outcome filters.
- Filter combinations, case sensitivity, text search semantics and maximum date range are not set by AUD-D12 and remain **Open**.
- Security tab taxonomy is AUD-D13.
- **LEGACY-SOURCE-VERIFIED:** Archived frontend security filter uses `auth.` action prefixes while archived backend authentication events use `user.*`; do not carry either namespace into target taxonomy without AUD-D13.

### Acceptance
- Filters only narrow results.
- Scope predicate is always applied.
- Invalid filters produce validation errors.
- Empty results are not misrepresented as access errors.
- Security-category results match the approved event taxonomy.

### QA trace
AUD-QA-025–031, AUD-QA-123. **Adopted:** AUD-D12, D13. **Open:** filter-combination and date-range details.

---

## AUD-F005 — Paginate and order audit results

> **Decided 28 Nov 2026 (OWN-16.36(d)):** newest first, ties broken by entry ID.

**Evidence/status:** Archived backend uses an ID cursor while sorting by `occurredAt DESC` without an explicit tie-break field. Target: AUD-D12 cursor pagination, default 50, maximum 100, scope before pagination.  
**Approved exception (OWN-13.7, 2026-11-23):** audit log pagination is cursor-based with default 50 and maximum 100, as in AUD-D12. This is an approved exception to the platform-wide OWN-7.14 rule (default 20, choices 20/50/100). Retention is defined separately (AUD-D10).  
**Actors:** Authorized viewer; API client.

### Purpose
Navigate large audit datasets without omissions or duplicates.

### Inputs
- Cursor token (shape TBD).
- Page size/limit: default 50, maximum 100, backend-enforced (AUD-D12; approved exception to OWN-7.14 by OWN-13.7, 2026-11-23).
- Ordering: newest first (OWN-7.14); stable tie-breaker field is an Open technical detail.

### Candidate flow
1. Initial list request is made without a cursor.
2. Backend applies authorization scope and filters.
3. Backend uses deterministic order and returns page + next cursor.
4. Client requests next page with cursor.
5. Backend validates cursor and repeats scope/filter conditions.
6. Client appends results without duplicates.

### Rules/gaps
- Timestamp-only order can be ambiguous when events share a timestamp; stable tie-breaker policy required.
- Cursor must not expose raw sensitive data or be usable across user scopes unless permitted.
- Snapshot consistency under concurrent inserts remains an Open technical detail.

### Failure handling
Malformed/expired cursor should return a defined validation error; no fallback to an unscoped query.
Concurrent inserts and changes in sort keys require a chosen consistency strategy.

### Acceptance
- Stable order.
- No duplicate/omitted records for static dataset under pagination.
- Cursor reuse cannot bypass filters/scope.
- Cursor validation and invalid-cursor response are defined.

### QA trace
AUD-QA-032–038, AUD-QA-115, AUD-QA-118, AUD-QA-132. **Adopted:** AUD-D05, AUD-D12 (approved exception to OWN-7.14, OWN-13.7). **Open:** tie-break ordering (technical detail).

---

## AUD-F006 — View audit entry detail and metadata

**Evidence/status:** AuditLog schema has metadata; detailed entry page is not explicitly specified.  
**Actors:** Authorized audit viewer.

### Purpose
Inspect a single event with permitted actor, target, timestamp, and contextual details.

### Candidate flow
1. Viewer selects an event.
2. Backend verifies audit permission and scope for that event.
3. Backend returns approved fields.
4. UI renders event summary and metadata with masking.
5. Target navigation is available only if the viewer is independently authorized for the target resource.

### Rules/gaps
- The existence of metadata does not imply it should be rendered raw.
- Raw metadata may contain secrets or personal information.
- Target-link behavior must not bypass the target module’s access checks.
- Actor email/role and other joined identity fields are not in the conceptual AuditLog field list. AUD-D16: SUPER_ADMIN sees the full allowlisted DTO; FINANCE_TEAM/HOD/MANAGER see actor/action/target/time/outcome plus safe approved metadata.

### Acceptance
- Entry detail respects same or stricter scope than list.
- Sensitive metadata is masked/omitted according to policy.
- Clicking target cannot grant access to a resource otherwise forbidden.
- Missing target/actor does not crash the page.

### QA trace
AUD-QA-039–044, AUD-QA-102, AUD-QA-116, AUD-QA-120. **AUD-D05 adopted:** detail must apply the same or stricter target-resource/viewer-scope predicate as list. **Adopted:** AUD-D16 viewer-specific projection. Storage-time metadata allowlisting is adopted under AUD-D06.

---

## AUD-F007 — Display recent audit activity on dashboard

**Evidence/status:** Page–DB Mapping maps AuditLog to Super Admin Dashboard; AUD-D14 adopts 10 newest scoped rows, manual refresh and 60-second freshness.  
**Actors:** SUPER_ADMIN and any additional approved roles.

### Purpose
Show recent platform activity at a glance.

### Candidate inputs
- Dashboard context and authorized scope.
- Recent entries query: 10 newest scoped rows (AUD-D14); fields per AUD-D16.

### Candidate flow
1. Dashboard loads.
2. Frontend requests recent activity.
3. Backend checks permission/scope and returns authorized events.
4. Widget renders a summary.
5. User may navigate to Audit Logs.

### Rules/gaps
- The mapping only establishes AuditLog entity association, not exact recent count, sort, refresh interval, fields, or page availability.
- **AUD-D05 adopted:** if a dashboard activity widget is exposed to a scoped role, it must apply the same target-resource scope predicate bounded by the viewer's active membership as list/detail queries. Unscoped/ambiguous events are excluded for scoped roles by default.
- Whether the widget reuses the audit list endpoint or a dedicated endpoint is an API design choice for the OpenAPI contract (OWN-5.2).

### Failure handling
Loading, empty, forbidden, and service-error UI states are a UI design item (OWN-5.1, Figma prototype https://dezolver.figma.site/, OWN-12.14); the UI must not crash or expose stale unauthorized results.

### Acceptance
- Widget access and data scope are independently enforced.
- Only approved fields are shown.
- Widget limit/order/refresh behavior is approved before implementation.
- Failure states are distinct from an empty audit stream.

### QA trace
AUD-QA-045–049. **AUD-D05 adopted:** any dashboard activity is restricted by the same affected-target/viewer-membership predicate as list and detail. **Adopted:** AUD-D14, D16.

---

## AUD-F008 — View security and session events

**Evidence/status:** Security / Sessions page mapping source-confirmed; archived frontend/backend namespace mismatch inspected; target taxonomy AUD-D13; exact event list in the central audit event manifest (OWN-11.3, to be drafted).  
**Actors:** Authorized staff roles; student denied audit-view access under RBAC.

### Purpose
Inspect security-related actions such as authentication, MFA, session revocation, and impersonation where included by policy.

### Candidate flow
1. Viewer opens security activity view/tab.
2. UI applies the approved security event category.
3. Backend authorizes viewer and scope.
4. Query returns events mapped to the approved security taxonomy.
5. UI presents actor, event, time, outcome, and safe context.

### Rules/gaps
- RBAC source mentions security-sensitive operations and says failed requests may be recorded where applicable.
- Exact events, prefixes, and mapping from action strings to security category are AUD-D13.
- Failed login is required (AUTH-D15/AUD-D03). MFA recovery, recovery-code use, MFA reset and authenticator device replacement are required security events (OWN-15.4) (amended by OWN-15.4, 2026-11-23). Inclusion of other MFA failures, token revocations, permission denials and session expiry is set per event in the central audit event manifest (OWN-11.3) — **Open** until it is drafted and approved.
- Legacy prior-audit claim: the frontend filter uses `auth.` but some backend event labels are `user.*`; revalidate before accepting as a defect.

### Acceptance
- Security filter uses approved canonical taxonomy.
- Events are neither silently excluded nor misclassified.
- Security event detail is masked and scope-protected.
- Failure event policy is explicit.

### QA trace
AUD-QA-050–056, AUD-QA-114, AUD-QA-133–136 (OWN-15.4). **Adopted:** AUD-D03, D13, D19. **Open:** exact event list (central audit event manifest).

---

## AUD-F009 — Enforce audit access permission and scope

> **Decided 28 Nov 2026 (OWN-16.36(a)):** visibility follows the scope recorded when the event happened; later moves or archiving do not change it.

**Evidence/status:** Target RBAC source-confirmed; archived backend permission and tenant-filtering behavior inspected separately.  
**Actors:** Backend authorization layer.

### Purpose
Prevent disclosure of audit data to unauthorized users or across organizational boundaries.

### Preconditions
- Request is authenticated where endpoint requires auth.
- Principal role/scope is available from trusted auth context.

### Candidate flow
1. Authenticate request.
2. Check Audit Logs View permission.
3. Resolve principal’s authorized scope.
4. Apply scope predicates at query time.
5. Return only permitted audit records.
6. Deny access if authorization fails.

### Rules
- Frontend role guards are not sufficient.
- User-supplied College/Department/Section/Group filters may only further narrow permitted target-resource scope.
- SUPER_ADMIN global access is source-confirmed.
- FINANCE_TEAM/HOD/MANAGER visibility follows the affected target resource's authoritative organizational relationship, bounded by active membership scope (AUD-D05).
- Actor/subject organization does not independently widen or narrow event visibility.
- Events without an authoritative organizational target or with unresolved multi-scope representation are hidden from scoped roles by default; do not derive scope from actorId, subject context, or client input.
- Scope is enforced in database queries for list, detail, cursor and any exposed dashboard/export path; pagination is applied after filtering.

### Acceptance
- Student/unauthorized roles cannot read audit data.
- Scoped users cannot access out-of-scope events via list, detail, cursor, filters, or dashboard.
- Permission and scope failures do not mutate application state.
- Role changes are reflected according to token/session authorization policy (Module 1).

### QA trace
AUD-QA-057–065, AUD-QA-100, AUD-QA-106, AUD-QA-107, AUD-QA-117, AUD-QA-121. **AUD-D05 adopted:** target-resource scope bounded by viewer membership, no actor-scope visibility shortcut, and safe fallback for unscoped events. **Adopted:** AUD-D12, D16, D17. **Open:** historical/multi-target scope mechanics.

---

## AUD-F010 — Handle audit write failures and durability

**Evidence/status:** Archived backend audit persistence inspected; write errors are caught and ignored. Target policy: AUD-D07 AuditOutbox + AUD-D08 dedupe + **OWN-3.1 selective fail-closed**.  
**Actors:** Audit writer, database/queue/outbox infrastructure.

### Purpose
Define how the application behaves when it cannot persist a required audit event.

### Candidate failure cases
- Database unavailable.
- Connection pool exhausted.
- Transaction rolled back.
- Queue/outbox unavailable.
- Timeout or network interruption.
- Event inserted but acknowledgement lost.

### Candidate flow
1. Audit producer emits a normalized event.
2. Durable mechanism attempts persistence.
3. Success is confirmed or accepted under approved async contract.
4. Failure is recorded in telemetry/retry mechanism.
5. Business request fails if the event is privileged/security-sensitive (OWN-3.1 managed list); otherwise it proceeds and the audit event goes to durable, de-duplicated retry.

### Rules/gaps
- **Adopted — OWN-3.1 (replaces the global AUD-D07 wording):** fail-closed applies by event class. Privileged admin operations, role/permission changes, account activation/deactivation, subscription and seat-limit changes and other events on the centrally managed list fail the action if the audit record cannot be stored. Ordinary events proceed; their audit events go to durable, de-duplicated retry and are never silently discarded. The managed list is kept in the central audit event manifest (OWN-11.3, to be drafted).
- No silent catch-and-ignore without approved observability.
- Retry/deduplication behavior is AUD-D08 and Module 18 (ERR-D13/D14).
- AUD-D07: the AuditOutbox row commits in the same PostgreSQL transaction as the audit-requiring mutation.
- Module 8 LAB-D35 (required privileged Lab audit actions fail closed) falls within the OWN-3.1 privileged class.

### Acceptance
- Audit failures are observable.
- Critical events are not silently lost.
- Business operation behavior matches approved failure policy.
- Retries do not create uncontrolled duplicates.

### QA trace
AUD-QA-066–073, AUD-QA-110, AUD-QA-128, AUD-QA-129. **Adopted:** AUD-D07 (amended by OWN-3.1), D08, D17. **Open:** contents of the managed fail-closed list (central audit event manifest, not yet drafted).

---

## AUD-F011 — Redact and minimize sensitive audit metadata

**Evidence/status:** Target schema provides a JSON metadata field; archived LogRedact helper exists but is not called by AuditInterceptor. AUD-D06 adopts strict per-event allowlist/default-deny storage policy; OWN-11.3 sets metadata ≤ 8 KB and nesting depth ≤ 3 (reject, never truncate); exact event-specific key/type manifests are part of the central audit event manifest (to be drafted).  
**Actors:** Audit producer, redaction/normalization layer, authorized viewer.

### Purpose
Preserve useful forensic context while avoiding unnecessary sensitive-data capture.

### Candidate flow
1. Producer supplies event context.
2. Resolve the allowlist owned by that event's module specification.
3. Retain only explicitly approved keys and value shapes/types; reject or omit unknown, unapproved, malformed, or out-of-contract fields.
4. Exclude prohibited secrets/raw payloads and minimize personal information; never copy a raw request body or unrestricted object.
5. Validate field constraints, nested shape (depth ≤ 3) and size (≤ 8 KB) before persistence; reject oversized or invalid payloads, never truncate (OWN-11.3).
6. Persist only the allowlisted metadata using the approved durability contract.
7. Apply viewer-specific field masking/projection separately under AUD-D16.

### Rules/gaps
- **AUD-D06 adopted:** default-deny per-event metadata allowlist; every permitted key and value shape/type must be explicit in the event owner's specification. Unknown, unapproved, malformed, or out-of-contract fields must not persist.
- Raw request bodies and unrestricted object dumps are prohibited. Password/passwordHash, access/refresh tokens/tokenHash, MFA secrets, recovery material, payment credentials/card data/provider secrets/raw payment payloads, private source code and hidden/private test contents must never persist.
- Minimize personal information; only attributes necessary for the event's audit purpose and explicitly allowlisted may be stored.
- Apply the same policy to interceptor, manual service, worker and provider-callback writers; bypassing the HTTP interceptor does not bypass the rule.
- Validate structure, types, field constraints, nesting depth ≤ 3 and total size ≤ 8 KB; oversized or invalid payloads are rejected, never truncated (OWN-11.3; AUD-QA-080, AUD-QA-130). Exact per-event manifests are part of the central audit event manifest (to be drafted).
- IP/user-agent collection and retention are AUD-D15/D10; viewer-side masking is AUD-D16; exact context key and event envelope are AUD-D17. UI masking does not replace storage-time exclusion.

### Acceptance
- Only explicitly allowlisted metadata keys/value shapes persist; unknown/unapproved fields never persist.
- Prohibited secrets, raw request bodies, payment credentials/payloads and private source/test content never persist.
- The same allowlist is enforced for interceptor, manual service, worker and provider-callback writers.
- Metadata structure and size are validated against the OWN-11.3 limits; oversized payloads are rejected, never truncated.
- Viewer-specific masking/projection is separately enforced under AUD-D16.

### QA trace
AUD-QA-074–081, AUD-QA-112, AUD-QA-122, AUD-QA-130. **Adopted:** AUD-D06 (strict per-event default-deny allowlist and prohibited-secret classes), AUD-D15/D16 and OWN-11.3 limits. **Open:** exact per-event allowlists (central audit event manifest, not yet drafted).

---

## AUD-F012 — Record authentication, session, and impersonation events

**Evidence/status:** AUTH-D14 approves the impersonation concept (technical controls pending); AUTH-D15 adopts identity/session event scope; AUD-D03 adopts classified failure coverage; AUD-D04 adopts separate actor/subject/target attribution; AUD-D06 adopts strict per-event metadata allowlists. Exact subject-context key/encoding and shared event envelope remain AUD-D17; event taxonomy and session linkage remain AUD-D13/AUD-D19.  
**Actors:** Auth service, session service, security controller, admin initiating impersonation.

### Purpose
Provide traceability for security-sensitive identity lifecycle actions.

### Adopted event scope and remaining catalogue detail
- AUTH-D15 requires successful/failed login, logout/session revocation, password/MFA changes, user create/update/suspend/deactivate, role/scope changes, impersonation, and profile changes.
- AUTH-D15 does not itself enable MFA; MFA events apply when the feature is available. Authenticator-app (TOTP) MFA with recovery codes is mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live (OWN-13.20, 2026-11-23), so MFA enrolment, challenge and recovery-code events are in scope for v1; secrets and recovery codes are never stored in audit metadata (AUD-D06).
- **MFA recovery events (added by OWN-15.4, 2026-11-23):** each user has **10 single-use recovery codes**, shown once and stored hashed. The following are audit-required: **recovery-code use** (actor = the user; remaining-code count allowed, never the code); **MFA reset** of an administrator's authenticator access by **another active SUPER_ADMIN** through the audited recovery process (actor = resetting SUPER_ADMIN, target = affected user, reason; the affected user re-enrols); the **recovery request and its outcome**; and **authenticator device replacement / re-enrolment** (new secret and new codes never recorded). MFA reset is a privileged security operation on the OWN-3.1 managed list: it fails if its audit record cannot be stored. Same dual-control principle as OWN-7.13.
- **No impersonation in v1** (OWN-13.20, 2026-11-23, narrowing AUTH-D14): the impersonation event and actor/subject rules below (AUD-D04/AUD-D19) stay approved for the later version that builds impersonation; v1 has no impersonation events to record.
- Specific authorization-denial events are included only when the relevant owner module classifies the failure as required; not every 403 is audited.
- AUD-D04 adopts the identity model: actorId is the actual initiating authenticated principal; impersonated subject is separate context; target remains the affected resource. The subject attribute may persist only when explicitly included in the event's AUD-D06 allowlist; exact key/encoding and outcome representation remain AUD-D17. Exact event names remain AUD-D13. Anonymous/system actor handling remains to be detailed.

### Candidate flow
1. Identity/security operation occurs.
2. Event category and outcome are determined.
3. Resolve actorId from the actual administrator principal; resolve the impersonated subject separately; link the impersonation session through the AUD-D19 shared correlation/session reference; resolve any affected target independently.
4. Sensitive authentication material is excluded.
5. Event is persisted according to AUD-D07.
6. Security event UI maps it to approved taxonomy.

### Rules/gaps
- **AUD-D04 adopted:** actorId remains the actual authenticated administrator; the impersonated user is a separate subject in event context; targetId/targetType describe the affected resource and are not aliases for the subject.
- Never store raw token, password, MFA secret, or recovery code.
- Failed login capture is required by AUTH-D15 and AUD-D03. Other failed authentication/security conditions must follow explicit owner-module classification.
- Authentication failures before principal establishment must not use an unverified claimed username/account ID as actorId; anonymous/system representation remains to be specified under AUD-D17.
- Legacy prior-audit report claims login success is manually logged and impersonation may be double-logged; target duplicate behavior remains AUD-D08/D19.

### Acceptance
- Security events have consistent taxonomy and attribution.
- Secrets are excluded.
- Duplicate events are controlled or explicitly accepted.
- Failed authentication/security events follow approved coverage.

### QA trace
AUD-QA-082–090, AUD-QA-109, AUD-QA-113, AUD-QA-133–136 (OWN-15.4). **AUD-D03/D04 adopted:** failed login is required; actor/subject/target are distinct; other failures need owner classification. **Adopted:** AUD-D03/D04/D06 — failed-login coverage, actor/subject/target separation, and strict per-event metadata allowlist/default deny. **Adopted:** AUD-D08 deduplication, AUD-D13 taxonomy, AUD-D17 event envelope, AUD-D21 outcome and AUD-D19 session linkage. **Open:** anonymous/system actor serialization (central audit event manifest).

---

## AUD-F013 — Retain, export, archive, or purge audit records

**Evidence/status:** Conceptual schema provides records; target policy adopted under AUD-D09/D10/D11/D20, OWN-3.5 and OWN-11.1/11.2.  
**Actors:** Authorized administrator/compliance actor; scheduled system process if approved.

### Purpose
Define lifecycle and portability of audit data.

### Preconditions
Policy is adopted (AUD-D10/D11/D20); implementation still needs the physical design, legal review before real students (OWN-11.1) and, before production onboarding, the OWN-3.5 production-readiness gate.

### Candidate capabilities
- Retention period and archival.
- Legal hold.
- CSV/JSON export.
- Export redaction and limits.
- Audit of audit-log access/export.
- Purge or anonymization after expiry.

### Rules/gaps
- No export or retention behavior is source-confirmed; target behavior comes from the adopted decisions below.
- **AUD-D09:** append-only; UPDATE/DELETE denied. **OWN-3.5:** no Object Lock/KMS in the pilot; absence never permits modification or deletion; mandatory production-readiness gate (owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13)).
- **AUD-D10:** default retention 3 years; legal hold suspends purge; owner/legal rules may extend; purge is privileged, dual-approved and audited; signed checkpoints retained 7 years.
- **AUD-D11:** no self-service export; optional SUPER_ADMIN forensic export is audited, redacted and scope/date-limited with an immutable export record. **AUD-D20:** forensic export, raw-detail reads, audit-policy changes and checkpoint access are themselves audited.
- **OWN-11.1/11.2:** lawful erasure/anonymisation applies; audit records are kept only where a documented legal or institutional retention requirement applies; legal holds and statutory retention apply first. The interaction between College-level erasure requests and audit retention remains **Open** for the legal review required by OWN-11.1.

### Acceptance
- No export/purge is enabled before policy approval.
- Export includes only authorized records and approved fields.
- Retention and legal hold are enforced consistently.
- Export/purge activity is traceable if approved.

### QA trace
AUD-QA-091–098, AUD-QA-119, AUD-QA-131. **Adopted:** AUD-D09, D10, D11, D20; OWN-3.5. OWN-12.13 sets the gate owner (Dinesh, CTO) and deadline (before the first paid College goes live).

---

## Function coverage and review status

| Function | Status |
|---|---|
| AUD-F001–F013 | Detailed functional drafts prepared |
| Approved target requirements | None inferred from legacy behavior |
| Product/security decisions | AUD-D01–D21 adopted; OWN-3.1/3.5/11.3 applied (2026-11-16). OWN-12.13 gate owner/deadline set. AUD-D12 pagination confirmed as an approved exception to OWN-7.14 (OWN-13.7); no impersonation in v1 (OWN-13.20). Session 15 audit-required events added: MFA recovery, recovery-code use, reset and device replacement (OWN-15.4); Subscription end-date extension (OWN-15.1); import job, error-report access and duplicate rejection (OWN-15.6). Open: central audit event manifest (OWN-11.3) not yet drafted (amended by OWN-13.7/13.20, 2026-11-23; amended by OWN-15.1/15.4/15.6, 2026-11-23) |
| Implementation readiness | Not implementation-ready: central manifest, physical schema/migration, security/privacy sign-off and QA execution pending |
