# Module 15 — Audit Logging QA Test Cases

**Document ID:** AUDIT-FS-QA-001 | **Version:** 0.10 | **Status:** QA draft; AUD-D01–D21 and OWN-3.1/3.5/11.3 expected results applied; manifest-dependent tests blocked  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> Expected behavior that depends on open decisions is written as “apply approved decision.” QA must not treat a recommendation or legacy defect as a desired target result. Security-negative cases should be retained even while product behavior is undecided.

## Test fixtures

- SUPER_ADMIN (global).
- FINANCE_TEAM-A (College A), FINANCE_TEAM-B (College B).
- HOD-A (College A / Department A), HOD-B (College A / Department B).
- MANAGER-A (College A / Department A / Section A), MANAGER-B (Section B).
- STUDENT-A and STUDENT-B.
- Audit events in multiple Colleges/departments/sections with varied actor/target scope.
- Events with multiple actions, target types, timestamps including equal timestamps, security events, success/failure outcome, and safe/sensitive metadata.
- Event fixtures with missing actor, missing target, impersonation actor+subject, null IP/user-agent, and large metadata.
- API pagination dataset with enough records to cross several pages.

## QA cases

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-001 | F001 | Operation is an adopted baseline anchor or is classified as required by the owning module's catalogue, then succeeds | Audit record is created with the owner-defined event name, trigger and permitted context | AUD-D02/D17 |
| AUD-QA-002 | F001 | Routine read-only operation is not listed in the owning module's catalogue | No audit event is assumed; read/access auditing occurs only when explicitly classified by the owner module | AUD-D02 |
| AUD-QA-003 | F001 | Catalogue-required operation emits an action name outside the approved event contract | Reject/normalize according to approved action contract; AUD-D02 does not define the full event namespace | AUD-D02/D13/D17 |
| AUD-QA-004 | F001 | Operation affects one resource | Event target is the correct resource | AUD-D01/D04 |
| AUD-QA-005 | F001 | Operation affects multiple resources | Apply approved one-event vs multiple-event rule | AUD-D17 |
| AUD-QA-006 | F001/F009 | Sensitive action affects a resource in an organizational scope | Event scope resolves from the affected target's authoritative College/Department/Section/Group relationship; no tenantId column or actor-membership shortcut is assumed | AUD-D05 |
| AUD-QA-007 | F001/F011 | Audit writer receives an unknown key or unapproved value shape for this event | Default-deny per-event allowlist prevents the unapproved field/value from being persisted; producer may reject or omit it, never silently store it | AUD-D06/D17 |
| AUD-QA-008 | F001 | Audit persistence fails during business operation | Privileged/security-sensitive event on the managed list: the business operation fails. Ordinary event: the operation proceeds and the audit event goes to durable, de-duplicated retry. Failure observable in both cases | AUD-D07/OWN-3.1 |
| AUD-QA-009 | F002 | Normal user performs action | Actor is derived from authenticated principal | Security |
| AUD-QA-010 | F002 | Client submits forged actorId in request body | Stored actor remains authenticated principal; client cannot impersonate | Security |
| AUD-QA-011 | F002 | Admin impersonates user and performs an action on a separate resource | actorId remains the authenticated administrator; impersonated user is recorded separately as subject in approved event context; targetId/targetType identify the affected resource independently; no subjectId column is added | AUD-D04/D06/D17/D19 |
| AUD-QA-012 | F002 | Route param contains a resource ID unrelated to affected entity | Target is not incorrectly inferred from unrelated param | AUD-D04/D17 |
| AUD-QA-013 | F002 | Target ID is unavailable | Apply approved null/unknown target policy | AUD-D04/D17 |
| AUD-QA-014 | F002 | Request is behind trusted reverse proxy | IP is extracted using approved proxy trust policy | AUD-D15 |
| AUD-QA-015 | F002 | User-agent is missing/oversized/malformed | Normalize/truncate/reject according to policy; request does not crash | AUD-D15 |
| AUD-QA-016 | F003 | SUPER_ADMIN requests audit list including unscoped/global events | Global authorized audit entries, including unscoped events, are returned under the existing Full View permission | RBAC/AUD-D05 |
| AUD-QA-017 | F003 | FINANCE_TEAM-A requests audit entries for assigned College A while actor belongs elsewhere | Return events whose affected targets resolve to College A; actor's separate membership does not change target-based visibility | RBAC/AUD-D05 |
| AUD-QA-018 | F003 | FINANCE_TEAM-A supplies a College B filter while assigned to College A | Filter cannot widen server-derived target scope; no College B target event is disclosed | AUD-D05 |
| AUD-QA-019 | F003 | HOD-A queries events for Departments A and B | Return only events whose affected targets resolve within assigned College A + Department A, regardless of actor's membership | RBAC/AUD-D05 |
| AUD-QA-020 | F003 | MANAGER-A queries events for assigned and unassigned Sections/Groups | Return only events whose targets resolve within assigned College/Department and permitted Section/Group scope | RBAC/AUD-D05 |
| AUD-QA-021 | F003 | Student attempts audit endpoint | Deny access | RBAC |
| AUD-QA-022 | F003 | Unauthenticated user requests audit list | Authentication failure; no audit data | Auth |
| AUD-QA-023 | F003 | Scoped user changes actor and organizational query parameters | Actor filter and client College/Department/Section/Group values cannot widen or replace viewer scope or target-resource scope; they can only narrow results | AUD-D05/D12 |
| AUD-QA-024 | F003 | Audit query fails at DB layer | Defined error/telemetry; no accidental data leakage | Module 18 |
| AUD-QA-025 | F004 | Filter by approved action returns matching records | Correct authorized records only | AUD-D12 |
| AUD-QA-026 | F004 | Filter by actor ID | Results match actor and remain scope-protected | AUD-D12 |
| AUD-QA-027 | F004 | Filter by target type and ID | Results match target; scope enforced | AUD-D12 |
| AUD-QA-028 | F004 | Filter by time interval boundaries | Boundary inclusivity follows approved specification | AUD-D12 |
| AUD-QA-029 | F004 | Invalid action/category filter | Validation error; no broad fallback query | AUD-D12/D13 |
| AUD-QA-030 | F004 | Multiple filters are combined | Filter combination follows approved AND/OR semantics | AUD-D12 |
| AUD-QA-031 | F004 | Search for security event category | Category mapping follows approved event taxonomy | AUD-D13 |
| AUD-QA-032 | F005 | Static audit dataset paginated across pages | All records traversed exactly once | Pagination |
| AUD-QA-033 | F005 | Multiple events share timestamp | Stable secondary ordering prevents duplicates/skips | AUD-D12 |
| AUD-QA-034 | F005 | Cursor contains invalid format | Defined cursor error; no unscoped fallback | Module 18 |
| AUD-QA-035 | F005 | Cursor copied from a different user/scope | Cannot reveal data outside current authorization | Security |
| AUD-QA-036 | F005 | Cursor used with changed filters | Apply approved cursor/filter consistency behavior | AUD-D12 |
| AUD-QA-037 | F005 | Page size exceeds maximum | Enforce the approved maximum of 100 (AUD-D12; OWN-13.7) | AUD-D12 (amended by OWN-13.7, 2026-11-23) |
| AUD-QA-038 | F005 | Concurrent new audit entries are inserted while paging | Behavior matches approved consistency strategy | Module 18 |
| AUD-QA-039 | F006 | Authorized user opens entry detail | Correct permitted event fields are returned | AUD-D16 |
| AUD-QA-040 | F006/F009 | User guesses an entry ID whose affected target is outside viewer's scope, even when actor belongs to viewer's scope | Deny/safe not-found; actor membership does not grant access to an out-of-scope target | AUD-D05 |
| AUD-QA-041 | F006/F011 | New event producer attempts to persist a token-like value; separately, a legacy/pre-existing record contains one | New token-like metadata is never persisted under AUD-D06; any pre-existing/legacy value is masked/omitted on display under AUD-D16 | AUD-D06/D16 |
| AUD-QA-042 | F006 | Entry target link is clicked | Target module rechecks its own permissions | Security |
| AUD-QA-043 | F006 | Entry has null actor or target | UI renders safely; no undefined/null crash | Robustness |
| AUD-QA-044 | F006/F011 | Metadata contains an unknown nested key, malformed shape, or oversized value | Unallowlisted/malformed content is not persisted under AUD-D06; rendering remains safe, and viewer masking/size display follows AUD-D16; numeric limits remain to be specified | AUD-D06/D16/D17 |
| AUD-QA-045 | F007 | Super Admin dashboard loads recent activity | Widget displays approved recent event set | AUD-D14 |
| AUD-QA-046 | F007/F009 | Scoped role opens dashboard activity widget, if exposed | Any returned event must satisfy the same target-resource scope predicate as the list/detail APIs; unscoped/ambiguous events remain hidden for scoped roles; widget existence remains AUD-D14 | AUD-D05/D14 |
| AUD-QA-047 | F007 | Dashboard has no audit records | Approved empty state displayed | AUD-D14 |
| AUD-QA-048 | F007 | Audit API fails on dashboard | Error/loading state; no crash or stale cross-scope data | AUD-D14 |
| AUD-QA-049 | F007 | Dashboard activity click-through | Navigates to Audit Logs without bypassing access checks | Security |
| AUD-QA-050 | F008 | Login success event exists and viewer filters security events | Event appears under approved taxonomy | AUD-D13 |
| AUD-QA-051 | F008 | Login failure event occurs | Audit event is captured as required by AUTH-D15 and AUD-D03; credentials, passwords and authentication secrets are not recorded | AUTH-D15/AUD-D03/AUD-D06 |
| AUD-QA-052 | F008 | MFA enrollment/failure event occurs | Category and event visibility follow policy | AUD-D13 |
| AUD-QA-053 | F008 | Session revocation event occurs | Correct actor/target/session linkage follows policy | AUD-D13 |
| AUD-QA-054 | F008 | Impersonation start/end events occur | actorId remains the initiating administrator; impersonated identity is preserved separately as subject context; affected session/resource is independently targeted; exact session linkage remains AUD-D19 | AUD-D04/D06/D17/D19 |
| AUD-QA-055 | F008 | Security tab is filtered by event namespace | No known prefix mismatch; mapping follows canonical taxonomy | AUD-D13 |
| AUD-QA-056 | F008 | Non-security event is queried as security event | Event excluded unless taxonomy explicitly classifies it | AUD-D13 |
| AUD-QA-057 | F009 | Student requests list, detail, dashboard, or export | Deny audit access | RBAC |
| AUD-QA-058 | F009 | Finance College A requests events targeting College B while actor belongs to College A | Deny/exclude College B target events; actor membership cannot grant visibility | RBAC/AUD-D05 |
| AUD-QA-059 | F009 | HOD Department A requests events targeting Department B while actor belongs to Department A | Deny/exclude Department B target events; actor membership cannot grant visibility | RBAC/AUD-D05 |
| AUD-QA-060 | F009 | Manager assigned to Section A requests events targeting unassigned Section B/Group B while actor belongs to Section A | Deny/exclude events outside permitted target scope | RBAC/AUD-D05 |
| AUD-QA-061 | F009 | Frontend hides audit link but user calls API directly | Backend independently denies if unauthorized | RBAC |
| AUD-QA-062 | F009 | Viewer accesses detail using a list cursor or guessed ID | Authorization and scope rechecked | Security |
| AUD-QA-063 | F009 | Role/scope is revoked while token remains active | Apply Module 1 authorization refresh/revocation policy | Module 1 |
| AUD-QA-064 | F009 | Scoped viewer sends no scope filter | Backend derives active membership and target-resource scope server-side; query cannot fall back to global records and excludes unscoped/ambiguous events by default | AUD-D05 |
| AUD-QA-065 | F009 | Actor and target belong to different organizational scopes | Visibility follows the affected target within viewer scope: actor-in-scope/target-out-of-scope is denied; actor-out-of-scope/target-in-scope is allowed if viewer has permission and target lies within scope | AUD-D05 |
| AUD-QA-066 | F010 | Audit database is unavailable | Apply OWN-3.1 by event class (privileged → action fails; ordinary → proceeds with durable retry) and report the failure | AUD-D07/OWN-3.1 |
| AUD-QA-067 | F010 | Audit insert times out after DB may have committed | Retry behavior avoids uncontrolled duplicate events | AUD-D08 |
| AUD-QA-068 | F010 | Audit event insert fails and is retried | Retry follows the shared outbox rule (ERR-D13); terminal failure is quarantined to the DLQ (ERR-D14); no silent loss or duplicate event | AUD-D07/D08; ERR-D13/D14 |
| AUD-QA-069 | F010 | Required privileged Lab audit action cannot durably record its audit event | Lab operation fails closed per LAB-D35, consistent with the OWN-3.1 privileged class | LAB-D35/AUD-D07/OWN-3.1 |
| AUD-QA-070 | F010 | Ordinary (not on the managed list) operation’s audit write fails | Operation proceeds; audit event goes to durable, de-duplicated retry and is never silently discarded | AUD-D07/OWN-3.1 |
| AUD-QA-071 | F010 | Failure is caught by audit writer | Failure is observable through log/metric/alert policy | AUD-D07 |
| AUD-QA-072 | F010 | Audit writer/outbox/queue is unavailable | OWN-3.1 class behavior applies; no silent loss | AUD-D07/OWN-3.1 |
| AUD-QA-073 | F010 | Audit event is written in same transaction as business update | AuditOutbox row commits in the same PostgreSQL transaction as the business update; a rollback leaves neither | AUD-D07 |
| AUD-QA-074 | F011 | Request body contains password/passwordHash and producer attempts to copy the body | Raw body and credential fields are not persisted; only explicitly allowlisted metadata may remain | AUD-D06 |
| AUD-QA-075 | F011 | Request body contains access/refresh token or tokenHash | Token material is never persisted in audit metadata, even if supplied by a manual writer | AUD-D06 |
| AUD-QA-076 | F011 | Request body contains MFA secret, recovery code or recovery secret | Secret material is never persisted in audit metadata | AUD-D06 |
| AUD-QA-077 | F011 | Payment event context contains card data, payment credentials, provider secret or raw provider payload | Prohibited payment data is never persisted; only explicitly allowlisted safe reference/context fields may remain | AUD-D06/SUB-D37 |
| AUD-QA-078 | F011 | Event metadata contains private source code or hidden/private test-case contents | Private source/test content is never persisted as audit metadata | AUD-D06 |
| AUD-QA-079 | F011 | Manual service writer, worker or provider callback bypasses HTTP interceptor | The same strict per-event allowlist/default-deny policy is enforced on every writer path | AUD-D06 |
| AUD-QA-080 | F011 | Metadata exceeds 8 KB or nesting depth 3 | Payload is rejected, never truncated; nothing is persisted outside the contract | AUD-D06/OWN-11.3 |
| AUD-QA-081 | F006/F011 | Viewer is less privileged than an allowlisted metadata field's visibility classification | Viewer-specific masking/omission is applied even though the stored field passed AUD-D06; storage allowlisting does not grant display permission | AUD-D06/D16 |
| AUD-QA-082 | F012 | Login success event is produced | Event persisted with approved identity attribution | AUD-D13 |
| AUD-QA-083 | F012 | Login failure / invalid credential attempt occurs | Audit event is captured under AUTH-D15/AUD-D03; do not persist the submitted password, token, MFA secret or raw credential payload | AUTH-D15/AUD-D03/AUD-D06 |
| AUD-QA-084 | F012 | Logout or logout-all occurs | Event names and actor are consistent | AUD-D13 |
| AUD-QA-085 | F012 | MFA enrollment or challenge fails | Event captures approved result/context without secret | AUD-D13 |
| AUD-QA-086 | F012 | Admin revokes another user’s session | actorId identifies the revoking administrator; target identifies the revoked session/resource; do not substitute the session owner or an impersonated subject as actorId | AUD-D04 |
| AUD-QA-087 | F012 | Impersonation begins | actorId identifies the initiating SUPER_ADMIN; subject is recorded separately only when explicitly allowlisted for this event; affected session/resource is separate target; exact subject key/encoding remains AUD-D17; no subjectId column is added | AUD-D04/D06/D17/D19 |
| AUD-QA-088 | F012 | Impersonation action triggers interceptor and manual log path | Duplicate behavior matches approved dedupe/ownership policy | AUD-D08 |
| AUD-QA-089 | F012 | Unauthorized operation is rejected (403) | Audit only when the owning module has explicitly classified this authorization-failure condition as security-sensitive and required; a generic 403 is not automatically logged | AUD-D03 |
| AUD-QA-090 | F012 | Authentication fails before principal is established | Do not populate actorId with an unverified client-claimed identity; represent the event as anonymous/system according to the approved shared contract; do not invent an impersonation subject | AUD-D04/D17 |
| AUD-QA-091 | F013 | Authorized user requests export | Export only allowed fields and scoped records | AUD-D11 |
| AUD-QA-092 | F013 | User attempts export without export permission | Deny; no file produced | AUD-D11 |
| AUD-QA-093 | F013 | Export includes metadata | Only metadata that passed AUD-D06 storage allowlisting is eligible; export still applies AUD-D11 scope/field policy and AUD-D16 viewer masking; prohibited secrets must never exist in the stored event | AUD-D06/D11/D16 |
| AUD-QA-094 | F013 | Export dataset exceeds limit | Apply approved limit/async job policy | AUD-D11 |
| AUD-QA-095 | F013 | Retention period expires for an entry | Archive/purge/retain according to approved policy | AUD-D10 |
| AUD-QA-096 | F013 | Legal hold is active on audit records | Held records are not purged | AUD-D10 |
| AUD-QA-097 | F013 | Audit log entry is modified/deleted by normal app user | UPDATE/DELETE denied by database grants/trigger; record unchanged | AUD-D09 |
| AUD-QA-098 | F013 | Admin exports or accesses audit data | Apply audit-of-audit access policy | AUD-D20 |

## Historical implementation regression guards

> These cases preserve traceability to the archived implementation. They are documentation/contract regression checks and have not been executed. Their purpose is to stop legacy field names, roles, API behavior, and defects from being mistaken for approved target behavior.

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-099 | F001/F002 crosswalk | Compare archived AuditEntry model with target conceptual AuditLog | Preserve the schema divergence; use canonical target field names and require explicit mapping; do not silently replace or alias the target model | AUD-D01 |
| AUD-QA-100 | F002/F009 | Implementation persists legacy tenantId or new scope columns as though adopted AuditLog fields | Do not add tenantId/collegeId/departmentId/sectionId/groupId columns by inference; resolve target organizational scope through the approved relationship/event contract | AUD-D01/D05/D17 |
| AUD-QA-101 | F002 | Implementation maps legacy actorUserId directly to target actorId without an explicit mapping contract | Require explicit mapping that preserves the actual initiating actor; do not map an impersonated subject into actorId or silently merge actor/subject identities | AUD-D01/D04/D17 |
| AUD-QA-102 | F002/F006 | Implementation maps legacy resourceId/resourceType directly to target targetId/targetType | Require explicit target mapping and type validation; preserve target field limits | AUD-D01 |
| AUD-QA-103 | F002 | Implementation maps legacy occurredAt directly to target createdAt without contract | Require an explicit canonical event timestamp and DTO mapping | AUD-D01/D17 |
| AUD-QA-104 | F001 | Producer writes a result/status column based only on the legacy forensic description | Legacy evidence never justifies a column. The target has exactly one dedicated `outcome` column because AUD-D21 adopts it (SUCCESS/FAILURE/DENIED/ERROR); producers write that enum, not a legacy result/status value or a second column (consistent with AUD-QA-124) | AUD-D01/D03/D21 |
| AUD-QA-105 | F003 | Developer publishes legacy GET /audit/entries as an approved target API path | Treat route as historical only; target API route is not source-defined | AUD-D12/D16 |
| AUD-QA-106 | F009 | Developer reuses legacy read:audit permission string or legacy role names | Do not replace current target role matrix with legacy roles or permission names | RBAC |
| AUD-QA-107 | F009 | Backend uses legacy principal.tenantId and platform_admin bypass as target visibility policy | Do not reuse legacy tenant predicate or role; derive viewer membership and affected target-resource scope under current RBAC/AUD-D05 | AUD-D05 |
| AUD-QA-108 | F001 | Developer treats the prior report's “89 annotated endpoints” as the target coverage catalogue | Do not infer target event coverage or use 89 as a target acceptance number | AUD-D02/D17 |
| AUD-QA-109 | F001/F012 | Legacy success-only interceptor is used for a failed login, failed/timed-out payment attempt, and an unrelated generic 4xx/5xx | Failed login and failed/timed-out payment attempt are captured under AUTH-D15 and SUB-D31/SUB-D37; unrelated failures are not blanket-logged unless their owner catalogue explicitly classifies them | AUD-D03/AUTH-D15/SUB-D31/SUB-D37 |
| AUD-QA-110 | F010 | Audit DB insert is invoked fire-and-forget and errors are swallowed with no observable failure | Do not copy silent audit loss as an accepted target reliability contract | AUD-D07/D18 |
| AUD-QA-111 | F002/F011 | New target impersonation event copies the legacy interceptor and omits subject context or conflates subject with actor/target | Preserve actual actorId and independent target; a subject attribute may persist only if explicitly allowlisted for the event under AUD-D06; exact subject key/encoding follows AUD-D17; no subjectId column | AUD-D04/D06/D17 |
| AUD-QA-112 | F011 | Team assumes presence of legacy LogRedact metadata means all audit writes are redacted | Legacy helper presence is not proof; every target writer must enforce the strict per-event AUD-D06 allowlist/default-deny policy | AUD-D06 |
| AUD-QA-113 | F012 | Impersonation emits both a controller annotation event and a manual service event | Apply the approved single-event/deduplication/actor-subject policy; do not reproduce accidental duplicate writes | AUD-D08/D19 |
| AUD-QA-114 | F008 | Security Events page filters auth. while producer emits user.* | Do not import legacy prefixes; event taxonomy must use one approved target mapping | AUD-D13 |
| AUD-QA-115 | F003/F005 | Backend response is { items, nextCursor } while envelope layer requires { items, pagination } | Do not adopt legacy response shape or assume it is a target pagination contract | AUD-D12 |
| AUD-QA-116 | F006 | Frontend expects actorId/targetId/targetType/createdAt but backend returns actorUserId/resourceId/resourceType/occurredAt | Use canonical target field names and an explicit adapter/DTO; define enrichment and visibility separately; never silently mix legacy persistence fields with the target contract | AUD-D01/D16/D17 |
| AUD-QA-117 | F009 | Frontend route allows only legacy platform_admin/platform_moderator while backend allows college_admin | Do not copy this legacy role/page inconsistency; target page visibility must reconcile target Page–DB Mapping and RBAC | AUD-D05/D12/D16 |
| AUD-QA-118 | F005 | Two events share occurredAt and pagination sorts only by occurredAt while cursoring by id | Target pagination must define stable ordering; do not copy legacy tie instability | AUD-D12; Module 18 |
| AUD-QA-119 | F013 | No export/retention/SIEM path exists in archived implementation | Treat this as historical absence only; target retention/purge follows AUD-D10 and export AUD-D11; external SIEM forwarding is not selected | AUD-D09/D10/D11/D18 |
| AUD-QA-120 | F006 | UI expects actorEmail/actorRole but query returns raw audit rows without user/person join | Do not assume actor enrichment; define an approved target projection and privacy boundary | AUD-D16 |
| AUD-QA-121 | F009 | Audit query has no tenantId field but attempts legacy tenantId filtering | Enforce target-resource scope through authoritative target relationships, bounded by viewer active membership; no new AuditLog scope column is assumed | AUD-D01/D05/D17 |
| AUD-QA-122 | F002/F011 | IP/user-agent values are accepted using legacy field limits (varchar(50) / varchar(500)) | Validate against target schema (varchar(255) / varchar(1000)) and approved trusted-proxy/privacy policy | AUD-D01/D06/D10/D15 |
| AUD-QA-123 | F003/F004 | Query layer adopts legacy actorUserId, from, to, limit=50, and substring action filters as target API semantics | Use AUD-D12 filters (time, actor, action/eventType, target type/ID, outcome) and cursor pagination (default 50, max 100; approved exception to OWN-7.14 by OWN-13.7); do not adopt legacy semantics | AUD-D12 (amended by OWN-13.7, 2026-11-23) |

## Coverage summary

140 documented cases (AUD-QA-001–140; AUD-QA-132 added 2026-11-23 for OWN-13.7; AUD-QA-133–140 added 2026-11-23 for OWN-15.1/15.4/15.6) cover audit creation, actor/target attribution, query/filtering, pagination, dashboard, security events, role/scope isolation, durability, redaction, authentication/impersonation, retention, export, integrity, and historical implementation regression guards.

### Decision-dependent QA gates
- **AUD-D01 is adopted:** tests must enforce the canonical conceptual AuditLog field names and explicit legacy-to-target mapping; this does not approve a migration or runtime implementation.
- **AUD-D02 is adopted:** use the central baseline anchors and the exact event catalogue owned by each relevant module. Module owners must classify applicable RBAC candidates as required or not required with rationale.
- **AUD-D03 is adopted:** every successful catalogue-required action is audited; failures are audited only when the owner module classifies the failure as required. AUTH-D15 failed login and SUB-D31/SUB-D37 failed/timed-out payment attempts are mandatory examples. Generic 4xx/5xx and ordinary 403 responses are not automatically audited.
- **AUD-D04 is adopted:** keep actual actor, impersonated subject and affected target distinct; use event context for the subject and do not add a subjectId AuditLog column. The subject attribute must be explicitly allowlisted under AUD-D06; its exact key/encoding and shared envelope remain AUD-D17; impersonation-session linkage remains AUD-D19.
- **AUD-D05 is adopted:** scoped staff visibility follows affected target-resource scope bounded by viewer active membership; actor/subject membership does not govern visibility, and unscoped/ambiguous events are hidden from scoped roles by default. SUPER_ADMIN retains global view; no scope columns are added.
- **AUD-D06 is adopted:** strict per-event metadata allowlist with default deny; unknown/unapproved fields, raw request bodies and prohibited secret/payment/source/test content are never persisted. Personal data is minimized and the same rule applies to interceptor/manual/worker/provider writers. Viewer masking remains AUD-D16; IP/user-agent handling AUD-D15; exact event key/envelope AUD-D17.
- **OWN-11.3 limits are adopted:** metadata ≤ 8 KB and nesting depth ≤ 3; oversized or invalid payloads are rejected, never truncated. Event-specific keys/value shapes are collected in the central audit event manifest (OWN-11.3), which has **not yet been drafted**; QA cases that depend on exact per-event keys remain blocked until it is approved.
- **AUD-D07–D21 are adopted** (Baseline 2026-11-11). AUD-D07's failure rule is amended by **OWN-3.1 selective fail-closed**; AUD-D09 timing by **OWN-3.5** (no Object Lock/KMS in the pilot; production gate: owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13)).
- Tests whose expected outcome depends on the central manifest are **blocked / policy-dependent**, not failed and not approved. The former AUD-D12/OWN-7.14 pagination-default conflict is resolved: AUD-D12 is an approved exception (OWN-13.7, 2026-11-23).
- **No impersonation in v1** (OWN-13.20, 2026-11-23): impersonation cases (AUD-QA-011, 054, 087, 088, 111, 113) are deferred to the version that builds impersonation; they are not executed against v1 and are not failures.
- Security tests for cross-tenant, cross-department, cross-section, and student access denial are mandatory regardless of unresolved presentation/retention choices.


## Outcome field coverage — AUD-D21

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-124 | F001 | Persist a successful catalogue-required event | Dedicated outcome column contains SUCCESS; no metadata-only substitute | AUD-D03/D21 |
| AUD-QA-125 | F001 | Persist an owner-classified denied operation | Dedicated outcome column contains DENIED | AUD-D03/D21 |
| AUD-QA-126 | F001 | Persist a classified failed operation or processing error | Dedicated outcome is FAILURE or ERROR according to the owner-classified result; never null | AUD-D03/D21 |
| AUD-QA-127 | F001 | Attempt to persist an unsupported outcome or omit outcome | Database/API validation rejects the event; no row is stored without the required enum | AUD-D21 |

## Selective fail-closed, metadata limits and pilot integrity — OWN-3.1 / OWN-3.5 / OWN-11.3 (added 2026-11-16)

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-128 | F010 | A role/permission change (privileged class) is requested while the audit record cannot be stored | The role change is not committed; the caller receives a safe error; the failure is observable; no password, token, source code or hidden test data is written anywhere | OWN-3.1; AUD-D07 |
| AUD-QA-129 | F010 | An ordinary (not on the managed list) audited action succeeds while the audit store is temporarily unavailable | The action is committed; the audit event goes to durable, de-duplicated retry and is stored exactly once after recovery; it is never silently discarded | OWN-3.1; AUD-D07/D08 |
| AUD-QA-130 | F011 | Metadata of exactly 8 KB with nesting depth 3, then 8 KB + 1 byte, then depth 4 | The first payload is accepted; the oversized and too-deep payloads are rejected, never truncated | OWN-11.3; AUD-D06 |
| AUD-QA-131 | F013 | Pilot environment without S3 Object Lock: application or operator attempts UPDATE/DELETE on an AuditLog row | Operation denied; record unchanged; absence of Object Lock never permits modification or deletion. The production-readiness gate (Object Lock, KMS, access restrictions, retention) is checked before production onboarding — gate: owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13) | OWN-3.5; AUD-D09 |

## Audit pagination exception — OWN-13.7 (added 2026-11-23)

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-132 | F005 | Authorized viewer lists audit entries without a page size, then follows the next cursor, over a dataset of 120 in-scope entries | First response returns the 50 newest in-scope entries and a next cursor; following the cursor returns the remaining entries without duplicates or gaps; the audit list does not use the OWN-7.14 default of 20 (cursor-based approved exception); a page size above 100 is never served (AUD-QA-037) | AUD-D12; OWN-13.7 (added by OWN-13.7, 2026-11-23) |

## MFA recovery, Subscription extension and bulk-import events — OWN-15.1 / OWN-15.4 / OWN-15.6 (added 2026-11-23)

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| AUD-QA-133 | F012 | SUPER_ADMIN-B resets SUPER_ADMIN-A's authenticator access through the recovery process, with a reason | One MFA-reset event: actor SUPER_ADMIN-B, target SUPER_ADMIN-A, reason and outcome SUCCESS; the recovery request and its outcome are recorded; no TOTP secret or recovery code in metadata; SUPER_ADMIN-A must re-enrol | OWN-15.4; AUD-D04/D06 (added by OWN-15.4, 2026-11-23) |
| AUD-QA-134 | F010/F012 | MFA reset is requested while the audit record cannot be stored | The reset is not committed (privileged security operation on the OWN-3.1 managed list); safe error; failure observable | OWN-15.4; OWN-3.1 (added by OWN-15.4, 2026-11-23) |
| AUD-QA-135 | F012 | FINANCE_TEAM-A signs in with one of their 10 recovery codes, then tries the same code again | First use: recovery-code-use event (actor = the user, remaining-code count only, never the code); second attempt rejected because codes are single-use; the code value is never stored in audit metadata | OWN-15.4; AUD-D06 (added by OWN-15.4, 2026-11-23) |
| AUD-QA-136 | F012 | User replaces the authenticator device and re-enrols, receiving 10 new recovery codes | Device-replacement/re-enrolment event recorded with actor and outcome; new secret and new codes never appear in metadata | OWN-15.4; AUD-D06 (added by OWN-15.4, 2026-11-23) |
| AUD-QA-137 | F001 | SUPER_ADMIN extends a DEMO/TRIAL Subscription end date with a reason; then retries without a reason; then extends while the audit store is unavailable | First: one audit event (target = Subscription, previous and new end date, reason, SUCCESS); no College status event and College status unchanged. Without reason: rejected (HTTP 400), no change. Audit store unavailable: extension not committed (subscription change on the OWN-3.1 managed list) | OWN-15.1; OWN-3.1; SUB-D37 (added by OWN-15.1, 2026-11-23) |
| AUD-QA-138 | F001 | MANAGER-A uploads a bulk Problem import that completes; a second import fails validation | Job-created and terminal events for each job (job ID, target College/Department, content hash, counts, outcome); no file contents, statements or hidden test data persisted | OWN-14.1; OWN-15.6; AUD-D06 (added by OWN-15.6, 2026-11-23) |
| AUD-QA-139 | F001/F009 | The uploader, the HOD of that College and Department, and SUPER_ADMIN each download the error report; MANAGER-B and FINANCE_TEAM-A try | Three access events recorded with actor and job; MANAGER-B and FINANCE_TEAM-A are refused (safe not-found/403 per ERR-D02) and receive no report content | OWN-15.6; AUD-D05 (added by OWN-15.6, 2026-11-23) |
| AUD-QA-140 | F001 | The same file (same content hash) is uploaded again after a successful import; then after a failed import | After success: HTTP 409 `DUPLICATE_IMPORT` referencing the existing job; no new job; the rejection is audited as an owner-classified failure (outcome FAILURE) referencing the existing job. After failure: accepted as a new job and audited normally | OWN-15.6; AUD-D03/D21 (added by OWN-15.6, 2026-11-23) |
