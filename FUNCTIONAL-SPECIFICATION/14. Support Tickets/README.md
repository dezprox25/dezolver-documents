# DEZOLVER — Module 14: Support Tickets

**Document ID:** TICKET-FS-001  
**Version:** 0.3 — Module 15 AUD-D06 audit metadata policy cross-reference aligned  
**Status:** Detailed draft — source-aligned; ticket workflow and lifecycle decisions remain open  
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Repository inclusion:** Draft only; not approval of target behavior.

## 1. Purpose and module outcome

Module 14 documents the Support Tickets pages, ticket/comment data model, role permissions, and the ticket lifecycle vocabulary visible in the supplied sources.

The source documents establish that DEZOLVER has a support-ticket capability. They do **not** describe the end-to-end ticket workflow, comment visibility, assignment rules, status transition rules, service-level expectations, or notifications. This specification preserves those gaps and identifies candidate functions without presenting their detailed behavior as approved product requirements.

## 2. Scope

### In scope
- Student/Manager Help & Support and My Tickets page mappings.
- Finance Team Support Tickets page mapping.
- HOD Ticket Verification and Help & Support page mappings.
- Ticket submission and requester-owned ticket access.
- Staff ticket access within RBAC scope.
- Ticket comments and isInternal field.
- Assignment, status, priority, resolution, escalation, reopen, and verification as schema/page/RBAC-related function areas.
- Source-based data reference, validations, QA cases, dependencies, and decision log.

### Out of scope / not source-defined
- Exact page layout, navigation routes, ticket list columns, filters, sorting, pagination, search, and UI copy.
- SLA rules, working hours, response/resolution targets, queue ordering, and automatic escalation.
- Email/SMS/push notifications and notification trigger/recipient policy.
- Attachments, screenshots, file uploads, rich text, markdown, and message formatting.
- Ticket merge, duplicate detection, spam handling, rating/satisfaction surveys, knowledge base, chatbot, and analytics.
- Assignment algorithms, agent availability, round-robin, workload balancing, and automatic routing.
- Status transition policy, reopening limits, closure timers, and deletion/retention policy.
- Any behavior not explicitly present in the source docs.

## 3. Source documents and evidence

| Source | Evidence used | Limitations |
|---|---|---|
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Reviewed for ticket/support workflow | No support-ticket workflow is shown |
| [Business Flow original](../../docs/source-text/Business%20Flow.md) | Reviewed for ticket/support workflow | No support-ticket workflow is shown |
| [Page–DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | Role-based Support Tickets, Ticket Verification, Help & Support, My Tickets pages and entities | Page/entity mapping only; no ticket actions or lifecycle |
| [Page–DB Mapping original](../../docs/source-text/Page%20-%20DB%20Mapping.md) | Corresponding role-based ticket/support pages | Mapping does not define detailed interactions |
| [RBAC](../../docs/source-text/RBAC.md) | Support/Tickets role permissions, role scopes, API authorization rule | Does not define TicketComment-specific permission or workflow states |
| [Schema](../../docs/source-text/scheema.md) | SupportTicket, TicketComment, TicketStatus, TicketPriority, TicketCategory, relationships | Schema does not establish lifecycle transition rules or legacy implementation |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Function-level detail, evidence labels, decision log, acceptance criteria, QA requirements | Authoring standard, not product behavior |
| [Historical Module 14 negative reconstruction](../../functional-spec-from-old%20code/module-14-tickets/SPECIFICATION.md) | Reported legacy absence and proposed blueprint | Historical report; proposed blueprint is not target behavior |
| [Archived legacy repository snapshot](https://github.com/dezprox25/Dezolver-old-code-/tree/1225202b5f463309f22c638cf48c10001a61a6c4) | Scoped path/schema/permission-guard verification | No frontend directory in this snapshot; frontend findings remain report-only |

### Evidence labels
- **Source-confirmed:** explicitly present in supplied source.
- **Derived:** logical consequence of source facts, not direct UI/workflow statement.
- **Recommendation:** proposal only; not approved.
- **TBD / Decision Required:** missing, ambiguous, or conflicting source behavior.

### Historical legacy implementation crosswalk — not target behavior

A separate historical Module 14 report records that the prior codebase had no ticketing subsystem and proposes a future architecture. That report must not be read as the current target specification.

**Scoped independent check:** the archived repository snapshot is at commit 1225202b5f463309f22c638cf48c10001a61a6c4. Its repository tree contains the source root and Prisma root, 11 Prisma schema files, and no support/ticket/helpdesk path. All 11 schema files were fetched and contain no SupportTicket/Ticket/TicketComment/TicketMessage model definition. The shared permission guard was also checked and contains no ticket permission. The archived repository snapshot has no frontend directory; therefore, the historical report's frontend route/component findings (including its single advisory string at PersonDetailPage.tsx line 99) were not independently reverified from this snapshot. The report's backend and schema claims are consistent with the scoped checks; its full frontend scan remains report-only.

| Legacy proposal | Current source-first target boundary |
|---|---|
| New Ticket / TicketMessage / TicketAttachment models | Target sources already define SupportTicket and TicketComment. No attachment entity is defined. |
| tenantId / creatorUserId / assignedUserId | Target schema uses collegeId / requesterId / assignedToId. These identifiers are not automatically interchangeable. |
| subject / body / isPrivate / isStaff | Target fields are title / description / message / isInternal. Do not silently translate fields or visibility semantics. |
| ticketNumber, SLA timestamps, SLA breach flag and five-minute watcher | These fields and watcher are absent from the target schema and sources. D18/D22 remain open. |
| OPEN / IN_PROGRESS / WAITING_FOR_USER state machine and 7-/14-day timers | Target enum is SUBMITTED / RESOLVED / ESCALATED / MORE_INFO_REQUESTED / CLOSED / REOPENED. Transitions and timers remain open under D01/D09/D10/D11. |
| /me/tickets and /admin/tickets route set | Target sources do not define endpoint paths. These remain blueprint-only. |
| faculty, college_admin, support_agent, support_manager roles | Target RBAC roles and scopes remain SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT. No legacy roles are adopted. |
| Attachment storage, S3, WebSocket room/events, email template and outbox event names | Not source-defined target contracts. D15/D16/D22/D23 and Module 13 decisions gate any such design. |

See the function-level crosswalk and QA cases for individual regression guards.

## 4. Terminology

| Term | Definition / evidence |
|---|---|
| Support ticket | Schema record in SupportTicket; exact business workflow is TBD |
| Requester | requesterId field and schema relationship user_creates_support_ticket identify the ticket-creating user |
| Assignee | assignedToId field; assignment meaning/rules are not defined |
| Ticket comment | TicketComment record related to a ticket and authored by a User |
| Internal comment | Comment with isInternal boolean; intended visibility and role semantics are TBD |
| Ticket category | Enum: TECHNICAL, BILLING, ACADEMIC, ACCOUNT |
| Ticket priority | Enum: LOW, MEDIUM, HIGH, URGENT |
| Ticket status | Enum: SUBMITTED, RESOLVED, ESCALATED, MORE_INFO_REQUESTED, CLOSED, REOPENED |
| Ticket verification | HOD page name in Page–DB Mapping; exact verification purpose/actions are not defined |
| Resolution / escalation notes | Schema text fields; requiredness, visibility, and editing rules are TBD |

## 5. Actors, permissions, and scope

### 5.1 RBAC source matrix

| Role | Support / Ticket resource permission | Source scope |
|---|---|---|
| SUPER_ADMIN | V/C/U/D | Global |
| FINANCE_TEAM | V/C/U* | Assigned College |
| HOD | V/C/U* | Assigned College + Department |
| MANAGER | V/C/U* | Assigned College + Department + assigned Section / permitted Group |
| STUDENT | C / V OWN | Own ticket records / permitted academic data |

* means the action must additionally pass authorized data-scope checks.

**Important:** RBAC names the Support/Ticket resource. It does not specify whether CRUD permissions apply identically to SupportTicket and TicketComment, nor which staff actions (assign, escalate, resolve, verify, or request more information) are permitted. Those details remain open.

### 5.2 Security and scope
- **Source-confirmed:** SUPER_ADMIN has global scope; FINANCE_TEAM is limited to assigned College; HOD to assigned College + Department; MANAGER to assigned College + Department + permitted Section/Group; STUDENT to own records and permitted academic resources.
- **Source-confirmed:** RBAC requires authentication, role, page/module permission, data scope, and ownership checks where applicable. Backend must independently enforce authorization.
- **Derived:** Student access to ticket records must be constrained to the authenticated requester’s own tickets, consistent with V OWN.
- **Derived:** collegeId, requesterId, and assignedToId received from a client must not be trusted as proof of authorization.
- **TBD:** Whether a Manager can see every ticket in their section, tickets assigned to them, tickets they created, or a combination.
- **TBD:** Whether Finance/HOD staff see all tickets in their scope, only assigned tickets, or specific categories.
- **TBD:** Whether Ticket Verification is a HOD-only permission, a page-level workflow, or a distinct operation.

### 5.3 Page / entry point inventory

| Role | Page | Entities mapped | Evidence |
|---|---|---|---|
| FINANCE_TEAM | Support Tickets | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| HOD | Ticket Verification | SupportTicket, User, College | Page–DB Mapping v2 and original |
| HOD | Help & Support | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| MANAGER | Help & Support | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| MANAGER | My Tickets | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| STUDENT | Help & Support | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| STUDENT | My Tickets | SupportTicket, TicketComment, User, College | Page–DB Mapping v2 and original |
| SUPER_ADMIN | Support/Ticket resource permission | SupportTicket resource per RBAC | No dedicated page listed in Page–DB Mapping |

The page mapping does not define exact routes, page layout, actions, or the distinction between Help & Support and My Tickets.

## 6. Functional inventory

| Function ID | Function | Primary actor | Entry point | Type | Status |
|---|---|---|---|---|---|
| TICKET-F001 | Submit/create support ticket | Student; staff create permission per RBAC | Help & Support / API | Create | Detailed draft; workflow gaps |
| TICKET-F002 | List/view requester’s own tickets | Student / requester | My Tickets | Read | Source-aligned |
| TICKET-F003 | View ticket detail and history | Requester / scoped staff | Ticket item | Read | Decision required |
| TICKET-F004 | Add ticket comment/reply | Requester / authorized staff | Ticket detail | Create | Decision required |
| TICKET-F005 | Staff ticket queue/list and review | Finance/HOD/Manager/Super Admin per RBAC | Support Tickets / Help & Support | Read | Decision required |
| TICKET-F006 | Assign/reassign ticket | Authorized staff | Ticket detail/queue | Update | Schema supports assignee; rules TBD |
| TICKET-F007 | Update ticket status | Authorized staff/requester as approved | Ticket detail/queue | Update/workflow | Status enum source-confirmed; transitions TBD |
| TICKET-F008 | Set/update category and priority | Authorized staff / requester policy TBD | Ticket form/detail | Update | Enum values source-confirmed; edit rules TBD |
| TICKET-F009 | Request more information and respond | Staff/requester | Ticket detail | Workflow/comment | Enum status supports value; flow TBD |
| TICKET-F010 | Resolve, close, or reopen ticket | Authorized actor TBD | Ticket detail/queue | Workflow | Status enum source-confirmed; transitions TBD |
| TICKET-F011 | Escalate ticket | Authorized actor TBD | Ticket detail/queue | Workflow | Schema fields/status support terminology; policy TBD |
| TICKET-F012 | HOD ticket verification | HOD | Ticket Verification page | Review/verification | Page is source-confirmed; behavior TBD |
| TICKET-F013 | Add/view internal comments and notes | Staff | Ticket detail | Comment/update | Schema has isInternal and notes; visibility TBD |

## 7. Data and state reference

### 7.1 SupportTicket entity

| Field | Type | Source meaning / known constraint | Unknowns |
|---|---|---|---|
| id | varchar | Ticket identifier | ID format/generation |
| collegeId | varchar | College association | Requiredness and tenant assignment rule |
| requesterId | varchar | User who requests/creates ticket | Requester eligibility; relationship constraints |
| assignedToId | varchar | Assigned user reference | Optionality, allowed assignee roles, assignment policy |
| category | TicketCategory | Ticket category enum | Default, editability, category routing |
| priority | TicketPriority | Ticket priority enum | Default, who sets it, priority criteria |
| status | TicketStatus | Ticket status enum | Default and valid transitions |
| title | varchar(255) | Ticket title | Requiredness, blank handling |
| description | text | Ticket description | Requiredness, format/size |
| resolutionNotes | text | Resolution notes | Requiredness, visibility, editability |
| escalationNotes | text | Escalation notes | Requiredness, visibility, editability |
| resolvedAt | timestamp | Resolution timestamp | When set/cleared, timezone |
| escalatedAt | timestamp | Escalation timestamp | When set/cleared, timezone |
| createdAt | timestamp | Creation timestamp | Default/immutability/timezone |
| updatedAt | timestamp | Update timestamp | Update semantics |

### 7.2 TicketComment entity

| Field | Type | Source meaning / known constraint | Unknowns |
|---|---|---|---|
| id | varchar | Comment identifier | ID generation |
| ticketId | varchar | Ticket association | FK/requiredness |
| authorId | varchar | User who authored comment | Eligible author roles |
| message | text | Comment content | Requiredness, format/size, attachments |
| isInternal | boolean | Internal/public visibility flag indicator | Default, allowed roles, requester visibility, editing |
| createdAt | timestamp | Comment creation time | Timestamp policy |

Schema relationships:
- College has SupportTickets (college_has_support_tickets).
- User creates SupportTicket (user_creates_support_ticket).
- SupportTicket has TicketComments (ticket_has_comments).
- User writes TicketComment (user_writes_ticket_comment).

The schema does not define comment editing/deletion, ordering, attachment support, or visibility rules.

### 7.3 Enum values

**TicketStatus**
- SUBMITTED
- RESOLVED
- ESCALATED
- MORE_INFO_REQUESTED
- CLOSED
- REOPENED

**TicketPriority**
- LOW
- MEDIUM
- HIGH
- URGENT

**TicketCategory**
- TECHNICAL
- BILLING
- ACADEMIC
- ACCOUNT

The source schema provides enum values, not transition rules, default values, business definitions, or allowed role actions for each value.

### 7.4 Candidate lifecycle vocabulary — not an approved state machine

| Status | Source support | Known limitation |
|---|---|---|
| SUBMITTED | Enum value | Initial/default state not explicitly stated |
| MORE_INFO_REQUESTED | Enum value | Who requests information, response behavior, and next status unknown |
| ESCALATED | Enum value; escalatedAt and escalationNotes fields | Escalation trigger, destination, SLA, and allowed transitions unknown |
| RESOLVED | Enum value; resolvedAt and resolutionNotes fields | Resolution authority and required notes unknown |
| CLOSED | Enum value | Closure rules and whether resolution is prerequisite unknown |
| REOPENED | Enum value | Who can reopen, time window, and next state unknown |

Do not assume that the enum order is a transition sequence. Canonical lifecycle decisions belong in Module 17.

## 8. Business rules and validations

### 8.1 Source-confirmed / derived rules

| Rule ID | Rule | Evidence |
|---|---|---|
| TICKET-BR-001 | SupportTicket has College, requester, assignee, category, priority, status, title, description, notes, timestamps fields | Schema |
| TICKET-BR-002 | TicketComment is associated with a ticket and author | Schema relationships |
| TICKET-BR-003 | Category values are TECHNICAL, BILLING, ACADEMIC, ACCOUNT | Schema enum |
| TICKET-BR-004 | Priority values are LOW, MEDIUM, HIGH, URGENT | Schema enum |
| TICKET-BR-005 | Status values are SUBMITTED, RESOLVED, ESCALATED, MORE_INFO_REQUESTED, CLOSED, REOPENED | Schema enum |
| TICKET-BR-006 | Student Support/Ticket permission is Create and View Own | RBAC |
| TICKET-BR-007 | Staff Support/Ticket actions require role permission and scope checks | RBAC |
| TICKET-BR-008 | Frontend visibility does not replace backend authorization | RBAC security rule |
| TICKET-BR-009 | isInternal is a boolean field on TicketComment; visibility policy must be explicitly resolved | Schema + missing policy |
| TICKET-BR-010 | Business Flow does not define ticket workflow | Source review finding |

### 8.2 Validation reference

| Validation ID | Condition | Validation point | Expected behavior | User feedback |
|---|---|---|---|---|
| TICKET-VAL-001 | Actor is unauthenticated or session expired | Module 1 / API | Deny; no ticket mutation | Shared auth response |
| TICKET-VAL-002 | Actor lacks action permission | Server/API | Deny; no unauthorized change | Shared authorization response |
| TICKET-VAL-003 | Ticket belongs to another requester / out of scope | Server/API | Deny or safe not-found | Message policy TBD |
| TICKET-VAL-004 | Client forges collegeId/requesterId/assignedToId | Server/API | Do not trust input; validate against identity and scope | Message TBD |
| TICKET-VAL-005 | Title exceeds 255 characters | Ticket create/update | Reject | Exact copy TBD |
| TICKET-VAL-006 | Category outside TicketCategory enum | Server/API | Reject | Exact copy TBD |
| TICKET-VAL-007 | Priority outside TicketPriority enum | Server/API | Reject | Exact copy TBD |
| TICKET-VAL-008 | Status outside TicketStatus enum | Server/API | Reject | Exact copy TBD |
| TICKET-VAL-009 | Comment has invalid author/ticket association | Server/API | Reject | Exact copy TBD |
| TICKET-VAL-010 | Comment visibility (isInternal) changed by unauthorized actor | Server/API | Deny/reject; protect private content | Exact copy TBD |
| TICKET-VAL-011 | Status transition not allowed by approved lifecycle | Server/API | Reject and leave state unchanged | Transition message TBD |
| TICKET-VAL-012 | Assignee is invalid, inactive, or out of scope | Server/API | Reject; exact eligible-assignee policy TBD | Message TBD |

## 9. Notifications, audit, and integrations

- **Module 13 — Notifications:** Ticket notifications may be relevant because NotificationType includes TICKET, but no ticket event trigger, recipient, channel, or message content is source-defined. Do not assume notifications are sent on create/comment/assign/status changes.
- **Module 15 — Audit Logging:** AuditLog is a separate module/schema entity. Ticket audit requirements (create, assign, status changes, internal comments, escalation, resolution) are not enumerated in the supplied sources and remain subject to the shared policy. If a Ticket event is classified as audit-required, its metadata must follow AUD-D06 strict per-event allowlist/default deny; Module 14 owns the exact safe keys/value shapes. Do not copy raw ticket descriptions, internal comment bodies, attachments or unnecessary personal information into audit metadata by default.
- **Module 1 — Authentication & User Lifecycle:** identity, active account, and session behavior.
- **Module 2 — Organization Management:** college/department/section scope and ticket ownership.
- No external support platform, email gateway, or service desk integration is named in the supplied sources.

## 10. Cross-module dependencies

- **Module 1:** authentication, account state, actor identity.
- **Module 2:** College/Department/Section/Group scope and staff assignment eligibility.
- **Module 13:** ticket notification events, recipients, delivery.
- **Module 15:** audit action catalog, actor/target/scope, retention.
- **Module 17:** canonical ticket lifecycle/state transitions.
- **Module 18:** shared validation, authorization, concurrency, retry, partial-failure, and error handling.

## 11. Source gaps and conflicts

1. Business Flow v2 and original do not include ticket workflow steps.
2. Page–DB Mapping identifies Support Tickets, Help & Support, My Tickets, and HOD Ticket Verification, but does not define what each page allows.
3. RBAC provides resource-level permissions; it does not map individual operations such as assign, escalate, resolve, close, reopen, verify, or request more information.
4. Student has C/V OWN. It is not stated whether a Student may comment, edit the initial ticket, change category/priority, reopen, or close.
5. TicketComment.isInternal is present, but who can create internal comments and who can see them is not defined.
6. assignedToId is present, but eligible assignee roles, queue/assignment model, and reassign permissions are not specified.
7. TicketStatus enum does not define initial state or allowed transitions.
8. resolvedAt and escalatedAt fields do not define timestamp setting/clearing rules.
9. Category/priority defaults, edit permissions, and operational definitions are absent.
10. Ticket Verification is a page name only; verification outcome, verification criteria, and permissions are unknown.
11. No SLA, escalation timer, support-hours, retention, deletion, attachment, or satisfaction policy is documented.
12. Finance Team, HOD, Manager, and Super Admin ticket visibility/assignment scopes require more precise resource-level policy.

## 12. Decision log

See [TICKET decision log](./FUNCTION-SPECIFICATIONS.md#decision-log). All decisions remain open for the later product review.

## 13. QA and review readiness

- [Function-level specifications](./FUNCTION-SPECIFICATIONS.md)
- [QA test cases](./QA-TEST-CASES.md)

**Readiness:** Source-first detailed draft with a historical legacy crosswalk. Current target entities, enums, RBAC scopes, and page mappings are distinguished from the prior codebase's reported absence and blueprint-only proposals. All TICKET-D01–D23 remain open; no recommendation is adopted and no implementation approval is implied. The historical snapshot check is scoped: its 11 Prisma schemas and backend path/permission evidence were reviewed, but its frontend findings were not independently verified.

### Review checklist
- [x] Source documents identified and reviewed.
- [x] Business Flow absence of ticket process recorded.
- [x] RBAC role/scope matrix included.
- [x] Ticket and comment fields/enums documented.
- [x] Function inventory and detailed drafts included.
- [x] QA cases include expected results.
- [x] Source gaps preserved and linked to decisions.
- [x] Legacy negative findings and proposed target blueprint separated from current target-source contracts.
- [x] Archived repository path/schema/permission evidence scoped and limitations recorded.
- [ ] Ticket lifecycle and action policy approved.
- [ ] Internal comment visibility approved.
- [ ] Target behavior approved.

## 14. Cross-module reconciliation — identity, audit, notifications and lifecycle

**Purpose:** Reuse the approved platform contracts and distinguish target-source facts from ticket product choices. This does not close TICKET-D01–D23 or approve a new Ticket schema.

### 14.1 What the current schema and platform decisions already settle

| Area | Source/owner fact | Required Module 14 interpretation | Still open |
|---|---|---|---|
| Ticket record | SupportTicket fields: id, collegeId, requesterId, assignedToId, category, priority, status, title, description, resolutionNotes, escalationNotes, resolvedAt, escalatedAt, createdAt, updatedAt | These are the supplied target fields. Requester/College/assignee identity is server-validated; do not accept forged IDs as authority. | Required/default fields, assignee selection, assignment history and any new fields. |
| Comment record | TicketComment fields: id, ticketId, authorId, message, isInternal, createdAt | Author is authenticated actor; comment must belong to the ticket; isInternal is a visibility-sensitive field. | Who can post internal/public comments, who may see them, editing/deleting and history. |
| Enums | TicketCategory = TECHNICAL/BILLING/ACADEMIC/ACCOUNT; TicketPriority = LOW/MEDIUM/HIGH/URGENT; TicketStatus = SUBMITTED/RESOLVED/ESCALATED/MORE_INFO_REQUESTED/CLOSED/REOPENED | Use only these current enum values unless an explicit owner-approved schema change is made. An enum is not a transition graph. | Defaults, priority semantics, initial status and permitted transitions. |
| Requester ownership | RBAC gives Student Create/View Own; SupportTicket has requesterId and a User relationship | Student can create and retrieve own tickets only; requester identity comes from the authenticated principal. | Comment, edit, close, reopen, cancellation and category/priority mutation rights. |
| Staff scope | Source RBAC provides Finance College, HOD College+Department, Manager assigned Section/permitted Group and Super Admin global scope | Every operation must resolve active membership and ticket ownership/assignment scope. Use canonical membership/RBAC; page mapping is not a permission grant. | Whether staff can see own, assigned, queue or all in-scope tickets; category and action permissions. |
| Ticket Verification | HOD Ticket Verification page appears in Page–DB Mapping | Page existence alone does not establish what is verified, what changes, or whether a separate action/field is required. | Verification semantics, fields, permissions and state effect. |
| SLA/attachments/history | Not present in the supplied SupportTicket/TicketComment schema | No ticket number, SLA timer, support hours, attachment store, assignment history, comment updatedAt, read receipt or satisfaction model is assumed. | Add only after a business requirement and explicit schema decision. |

### 14.2 Adopted cross-module controls

- **Module 1:** authenticate global User; derive requester/actor identity from the session; enforce active account and affected membership. Do not use client-provided requesterId or assignedToId as permission.
- **Module 2:** resolve Finance/HOD/Manager organization scope through active membership and trusted College/Department/Section relations. A ticket's College ID alone does not prove that a HOD or Manager may access its content.
- **Module 13:** NotificationType.TICKET is only an enum category. No ticket notification is triggered until Module 14 defines the event, recipient and content and Module 13 approves channel/delivery behavior.
- **Module 15:** a Ticket audit event, where Module 14 classifies it as required, follows AUD-D01–D06. The actual actor, affected Ticket/Comment target and any impersonated subject remain distinct. Scoped audit visibility follows the affected target resource and active viewer membership. Ticket descriptions, internal comment bodies, attachments and unneeded personal data are not copied into metadata by default; every permitted metadata key/value shape must be explicitly allowlisted.
- **Module 17:** owns the shared transition framework; Module 14 remains the business owner for Ticket transitions. TICKET-D01/D09/D10/D11/D12 still define the ticket-specific graph/timers.
- **Module 18:** owns idempotency, concurrency, retries and recovery mechanics. It does not choose ticket business semantics or a status transition.

### 14.3 Scope issue requiring explicit design

The current SupportTicket entity has collegeId, requesterId and assignedToId, but no direct departmentId, sectionId or groupId. Therefore:

- College-scoped Finance access may be evaluated against the ticket's College relationship, subject to its permitted fields/actions.
- HOD and Manager access cannot be broadened to every ticket in the same College or inferred from who created/assigned the ticket alone.
- If requester/assignee relationships are used to resolve Department/Section scope, the contract must state which relationship is authoritative, whether the scope is captured at ticket creation or evaluated currently, and how transfer/reassignment/history works.
- Alternatively, an explicit ticket scope relationship/field may be designed, but no such schema addition is approved.
- Until an authoritative target-resource scope is established, deny or hide the ticket from scoped roles whose access cannot be proven. This preserves least privilege and aligns with AUD-D05 for audit visibility.

### 14.4 Genuine ticket decisions that remain open

The following are not answered by the current schema/RBAC: TICKET-D01 lifecycle graph; D02 defaults/required fields; D03 role/category creation eligibility; D04 requester changes; D05 staff queue/assignment visibility; D06 assignment rights; D07 comment permissions/internal visibility; D08 category/priority rules; D09 more-information response; D10 resolved-vs-closed/timestamps; D11 reopen rules; D12 escalation/SLA; D13 HOD verification; D14 page behavior; D15 attachments; D16 notification triggers/recipients/channels; D17 audit and retention; D18 service targets/support hours; D19 deletion/retention; D20 edit/delete history; D21 staff category/scope; D22 added fields; and D23 retry/concurrency policy. Owner modules provide boundaries, not answers to these ticket-specific choices.

### 14.5 Readiness boundary

The source schema and RBAC are now reconciled with identity, audit, notification and state/recovery ownership. Module 14 remains **not implementation-ready** while ticket lifecycle, scope, assignment, internal-comment visibility, SLA/escalation, verification and retention policies remain open.
