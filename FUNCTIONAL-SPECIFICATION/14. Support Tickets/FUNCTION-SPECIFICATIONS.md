# Module 14 — Support Tickets: Function-Level Specifications

**Document ID:** TICKET-FS-FUNCTIONS-001 | **Version:** 0.2 | **Status:** Detailed draft; TICKET-D01–D23 adopted (Baseline 2026-11-11) with OWN-10.11, OWN-10.12, OWN-11.2 and OWN-11.6 (2026-11-16) applied  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Module overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> Function behavior follows the adopted decisions in the [Decision log](#decision-log). The two details formerly Open are decided (2026-11-23): a reopened ticket returns to IN_PROGRESS if it still has an assignee, otherwise OPEN (OWN-13.15); missing a target never sets the escalation flag automatically (OWN-13.16).

## Shared permissions and scope

| Role | Source permission | Scope |
|---|---|---|
| SUPER_ADMIN | V/C/U/D | Global |
| FINANCE_TEAM | V/C/U* | Assigned College |
| HOD | V/C/U* | Assigned College + Department |
| MANAGER | V/C/U* | College + Department + permitted Section/Group |
| STUDENT | C / V OWN | Own records |

RBAC is resource-level; the adopted operation mapping is TICKET-D03–D07/D13/D21 (see functions). Backend checks role, action, scope, and ownership. Ticket and comment permissions are not identical (PUBLIC/INTERNAL — TICKET-D07).

## Historical legacy implementation crosswalk — not target behavior

**Evidence status:** LEGACY-SPEC-REPORTED with a scoped repository-snapshot check. The historical Module 14 report says the prior implementation had no ticket subsystem. The archived repository snapshot independently confirms that the root source and Prisma directories exist, that its 11 Prisma schema files contain no ticket/support model definitions, that the source tree has no support/ticket module path, and that the shared permission guard contains no ticket permission. The broader historical frontend grep is not independently reverified from this repository snapshot because it contains no frontend directory. The report's claim of one advisory frontend mention therefore remains report-only.

The former specification's implementation blueprint is a proposal, not evidence of deployed behavior or an approved target contract.

| Concern | Historical report / blueprint | Current target source contract | Decision boundary |
|---|---|---|---|
| Implementation status | Legacy support subsystem reported absent; no ticket model, route, service, queue worker, permission, or dedicated view. | Current supplied schema, Page–DB Mapping, and RBAC define a target SupportTicket capability. | Do not treat the historical absence as a reason to remove the current target capability. |
| Main entity | Proposed model Ticket in a new support schema. | SupportTicket with the fields documented in the current schema. | Adopted additions per TICKET-D22 (ticketNumber, scope, histories, SLA timestamps). |
| Conversation entity | Proposed TicketMessage with body, isStaff, and isPrivate. | TicketComment with message and isInternal. | These are not field aliases; adopted PUBLIC/INTERNAL and immutability rules TICKET-D07/D20. |
| Attachments | Proposed TicketAttachment with S3 key, size, MIME type, and cascading relation. | No attachment entity or storage fields in the supplied target schema. | Adopted private attachment entity, limits and malware scan (TICKET-D15/D22). |
| Tenant/requester/assignee fields | Proposed tenantId, creatorUserId, and assignedUserId. | Current schema uses collegeId, requesterId, and assignedToId. | Do not silently map tenant identity or user references; use the current target relationships. |
| Ticket content | Proposed subject/body fields. | Current schema uses title (varchar 255) and description. | Adopted: subject 5–160, description 20–10,000 characters (TICKET-D02). |
| Ticket number and SLA fields | Proposed ticketNumber, slaDueAt, firstResponseAt, closedAt, and sla_breached. | These fields are not present in the supplied SupportTicket schema. | Adopted: ticketNumber and SLA timestamps (TICKET-D22; OWN-10.11); no breach Boolean beyond the SLA-breached event. |
| Status lifecycle | Proposed OPEN, IN_PROGRESS, WAITING_FOR_USER, RESOLVED, CLOSED, REOPENED. | Target enum is SUBMITTED, RESOLVED, ESCALATED, MORE_INFO_REQUESTED, CLOSED, REOPENED. | Adopted target statuses OPEN/IN_PROGRESS/WAITING_FOR_REQUESTER/RESOLVED/CLOSED (TICKET-D01); escalation is a flag (OWN-10.12). |
| Priority/category | Proposed lower-case priorities and string category. | Target enums are uppercase LOW/MEDIUM/HIGH/URGENT and TECHNICAL/BILLING/ACADEMIC/ACCOUNT. | Adopted: priority LOW/NORMAL/HIGH/URGENT, category GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST (TICKET-D08). |
| API routes | Proposed /me/tickets and /admin/tickets endpoints. | Supplied target sources do not define ticket API routes. | Endpoint paths come from the OpenAPI contract (OWN-5.2). |
| Roles | Proposed faculty, college_admin, support_agent, and support_manager roles. | Current RBAC roles are SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER, STUDENT with resource-level permissions and scopes. | Do not introduce new roles; adopted scopes TICKET-D03/D05/D06/D21. |
| SLA engine | Proposed priority response/resolution targets and a five-minute SLA watcher. | No SLA fields, working hours, response targets, or watcher are defined by current target sources. | Adopted targets, calendar and timezone (TICKET-D12/D18; OWN-10.11); no watcher design implied. |
| Realtime/email events | Proposed ticket WebSocket room/events, TicketCreated/TicketReplied/TicketSlaBreached/TicketResolved events, and a ticket-reply email template. | Module 13 confirms NotificationType.TICKET only; ticket event, recipient, channel, and template contracts are not defined. | Adopted events TICKET-D16; delivery per Module 13 (in-app); no WebSocket (OWN-1.8). |
| Delete behavior | Proposed cascading deletion of messages/attachments with Ticket. | Target deletion, archive, history, and retention behavior is not specified. | Adopted: no hard delete; archive after 3 years (TICKET-D19/D20). |
| Automatic closure/reopen windows | Proposed auto-close after seven calendar days and reopen within fourteen days. | No closure timer or reopen window is source-defined. | Adopted: 7-day auto-close after RESOLVED and 7-day reopen window (TICKET-D10/D11). |

**Target-source rule:** current target schema and RBAC remain authoritative for documented target entities, fields, enums, roles, permissions, and scopes. The old-code report is used only as a historical implementation crosswalk. The legacy blueprint itself is not adopted; where the target now has similar behavior, it comes from the adopted TICKET decisions and OWN-10.11/10.12.

## Adopted lifecycle and enums (target — supersede the source enums)

| Item | Adopted values / rule | Decision |
|---|---|---|
| TicketStatus | OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED | TICKET-D01 |
| TicketPriority | LOW, NORMAL, HIGH, URGENT; default NORMAL; requester may choose LOW or NORMAL only | TICKET-D02, TICKET-D08 |
| TicketCategory | GENERAL, ACCOUNT, BILLING, ACADEMIC, BUG, FEATURE_REQUEST | TICKET-D08 |
| Escalation | Not a status: escalation flag + mandatory reason + history entry; lifecycle status unchanged | OWN-10.12 |
| Reopen | Requester may reopen once within 7 calendar days of resolution; later or second reopen creates a new linked ticket. A reopened ticket returns to **IN_PROGRESS** if it still has an assignee, otherwise **OPEN** | TICKET-D01, TICKET-D11; OWN-13.15 (amended by OWN-13.15, 2026-11-23) |
| Auto-close | RESOLVED auto-closes after 7 days unless the requester confirms earlier; never auto-closed for missing a resolution target | TICKET-D10; OWN-10.11 |
| Source values withdrawn | SUBMITTED, ESCALATED, MORE_INFO_REQUESTED, REOPENED (status); MEDIUM (priority); TECHNICAL (category). Legacy value mapping is **not applicable — clean start**: no data is migrated from the old application in v1 | TICKET-D01/D08; OWN-13.18 (amended by OWN-13.18, 2026-11-23) |

**Reopen target status (decided, OWN-13.15, 2026-11-23):** a reopened ticket returns to IN_PROGRESS if it still has an assignee, otherwise OPEN. The central state-transition catalogue (OWN-11.4) carries this transition.

## TICKET-F001 — Submit/create support ticket
**Status:** Adopted (TICKET-D02, D03, D08, D15, D23; OWN-10.11, OWN-11.6). **Actors:** any active user for own ticket; staff for another user only within scope and with requester identity recorded (TICKET-D03). **Entry:** Help & Support/API.

**Purpose:** Create a ticket linked to requester, College and, where applicable, Department/Section scope.

**Preconditions:** Authenticated active user with active membership; under the creation limit of **10 new tickets per day per user** (HTTP 429 with Retry-After — OWN-11.6).

**Inputs**
| Field | Type | Required / validation |
|---|---|---|
| requesterId | varchar | Session-derived; staff-on-behalf only within scope (TICKET-D03) |
| collegeId / Department / Section scope | varchar | Derived from the requester's active membership (TICKET-D02, TICKET-D22) |
| title (subject) | varchar(255) | Required; 5–160 characters (TICKET-D02) |
| description | text | Required; 20–10,000 characters (TICKET-D02) |
| category | TicketCategory | Required: GENERAL, ACCOUNT, BILLING, ACADEMIC, BUG, FEATURE_REQUEST (TICKET-D08) |
| priority | TicketPriority | Required; default NORMAL; requester may choose LOW or NORMAL only (TICKET-D02/D08) |
| attachments | file | Optional; max 5 per comment, 10 MiB each, PDF/PNG/JPEG/TXT; private storage, malware scan, short-lived URL (TICKET-D15) |
| status | TicketStatus | System: OPEN (TICKET-D02) |
| ticketNumber, SLA timestamps | System | Generated (TICKET-D22) |
| Idempotency-Key | header | Required (TICKET-D23; ERR-D05) |

**Main flow:** actor opens Help & Support → enters fields → submits → server checks permission, identity, scope, limits and enums → sets OPEN, ticketNumber, created time and resolution target date (OWN-10.11) → applies **default routing**: ACADEMIC → HOD of the requester's Department, BILLING → FINANCE_TEAM of the College, all other categories → SUPER_ADMIN (OWN-10.11) → record created → `created` event to Module 13 (TICKET-D16) → ticket number shown.

**Failure:** invalid/out-of-scope identity: deny/no record; field length or enum invalid: reject; rate limit exceeded: HTTP 429; retry with same key: original ticket returned, changed payload 409 (TICKET-D23); persistence failure: no false success.

**Acceptance:** valid requester/College association; no forged requester; enums validated; requester cannot set HIGH/URGENT; routing applied; limit enforced. **QA:** TICKET-QA-001–010.

## TICKET-F002 — List/view requester’s own tickets
**Status:** Adopted (TICKET-D05, D14). **Actor:** requester. **Entry:** My Tickets.

**Preconditions:** authenticated requester. **Inputs:** session-derived requesterId; filters (status, category); pagination default 20, max 100, newest first (OWN-7.14).

**Flow:** requester opens My Tickets → server derives requester identity → queries own tickets → returns summaries including ticket number, status, target date and within/beyond indicator (OWN-10.11) → UI renders list.

**Rules:** My Tickets is requester-only (TICKET-D14). Students cannot supply requesterId to widen access. **Failures:** expired session per Module 1; empty state; service error Module 18.

**Acceptance:** own tickets only; forged ID cannot expose another user's ticket. **QA:** TICKET-QA-011–016.

## TICKET-F003 — View ticket detail and history
**Status:** Adopted (TICKET-D05, D07, D14, D20–D22). **Actors:** requester and scoped staff. **Entry:** list item/direct API.

**Flow:** select ticket → server loads ticket, comments and history → checks role/scope/ownership → requester projection includes PUBLIC comments only; staff projection includes INTERNAL comments (TICKET-D07/D14) → UI displays detail, status history, assignment history, escalation flag/history and SLA dates (TICKET-D22; OWN-10.11/10.12).

**Rules:** Requester own tickets; SUPER_ADMIN global; Finance BILLING tickets in College; HOD Department; Manager Section (TICKET-D05/D21). Internal notes never appear in the requester API, email or notifications (TICKET-D07).

**Failures:** missing ID safe not-found; out-of-scope safe not-found; API failure Module 18.

**Acceptance:** guessed ID cannot bypass scope; internal confidentiality enforced. **QA:** TICKET-QA-017–022.

## TICKET-F004 — Add ticket comment/reply
**Status:** Adopted (TICKET-D04, D07, D15, D20, D23). **Actors:** requester (PUBLIC replies) and scoped staff (PUBLIC or INTERNAL). **Entry:** ticket detail.

**Inputs:** ticketId; authorId server-derived; message (required); visibility PUBLIC/INTERNAL (requester always PUBLIC); attachments per TICKET-D15; Idempotency-Key.

**Flow:** open authorized ticket → enter message → server checks permission → derives author → validates content/visibility → persists comment → requester reply on WAITING_FOR_REQUESTER returns the ticket to IN_PROGRESS if assigned, else OPEN (TICKET-D09) → first staff PUBLIC reply records first-response time (TICKET-D18; OWN-10.11) → `public-reply` event for PUBLIC staff replies (TICKET-D16).

**Rules:** comments are immutable after 5 minutes; corrections are new linked comments; changes append actor/time history; no hard delete (TICKET-D20). Requester may edit the description only before the first staff reply and within 15 minutes (TICKET-D04).

**Failures:** out-of-scope deny; forged author reject; requester INTERNAL comment reject; invalid message reject.

**Acceptance:** correct ticket/actor relation; internal content protected; immutability enforced. **QA:** TICKET-QA-023–030.

## TICKET-F005 — Staff ticket queue/list and review
**Status:** Adopted (TICKET-D05, D14, D21). **Actors:** SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER. **Entry:** Support Tickets / Help & Support / Ticket Verification.

**Flow:** staff opens queue → server checks role/scope → returns scoped tickets with target date and within/beyond indicator (OWN-10.11), escalation flag (OWN-10.12) and assignee → UI displays list and actions.

**Scope:** SUPER_ADMIN global; Finance BILLING tickets in assigned College; HOD tickets in assigned Department; Manager tickets in assigned Section (TICKET-D05/D21), resolved through the ticket's Department/Section scope recorded at creation (TICKET-D22). Pagination per OWN-7.14.

**Failures:** out-of-scope deny; query failure Module 18. **Acceptance:** list obeys role scope; direct API checks match UI. **QA:** TICKET-QA-031–037.

## TICKET-F006 — Assign/reassign ticket
**Status:** Adopted (TICKET-D06, D22, D23; OWN-10.11). **Actor:** SUPER_ADMIN globally; HOD within Department; Finance for BILLING tickets within College. Manager cannot assign or transfer (TICKET-D06). **Entry:** queue/detail.

**Inputs:** ticketId, assignee User ID, Idempotency-Key, optimistic version.

**Flow:** default routing assigns the owner at creation (OWN-10.11) → authorised actor reassigns → server validates eligible, active, in-scope assignee → persists assignment and assignment history (TICKET-D22) → records assigned time (OWN-10.11) → `assigned` event (TICKET-D16) → audited (TICKET-D17).

**Failures:** invalid/inactive/out-of-scope assignee reject; Manager deny; stale version HTTP 409 (TICKET-D23). **Acceptance:** only authorised assignment; history preserved. **QA:** TICKET-QA-038–044.

## TICKET-F007 — Update ticket status
**Status:** Adopted (TICKET-D01, D09, D10; FSM-D16). **Actor:** assigned or scoped staff; requester only for close/reopen (TICKET-D04). **Entry:** detail/queue.

**Inputs:** ticketId, target status, optimistic version.

**Flow:** choose status → server checks role/scope and the adopted graph OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED → persists status, status history and timestamps (resolvedAt, closedAt — TICKET-D10/D22) → audit (TICKET-D17) and event (TICKET-D16) → returns persisted state.

**Failures:** invalid status or transition reject/no change; unauthorized deny; stale version HTTP 409. **Acceptance:** server validates transitions; history appended; invalid changes do not mutate. **QA:** TICKET-QA-045–052.

## TICKET-F008 — Set/update category and priority
**Status:** Adopted (TICKET-D04, D08, D17). **Actors:** requester at creation (category; priority LOW/NORMAL only); scoped staff afterwards. **Entry:** form/detail.

**Inputs:** category = GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST; priority = LOW/NORMAL/HIGH/URGENT.

**Flow:** submit values → check permission/scope → validate enum → persist → audit priority/category change (TICKET-D17) → recompute resolution target date from the new priority (derived from OWN-10.11).

**Rules:** requester cannot change category/priority after creation (TICKET-D04); a category change may require reassignment under the default routing (OWN-10.11; reassignment allowed).

**Failures:** invalid enum reject; unauthorized update deny. **Acceptance:** allowed actors only; enum-valid values; changes audited. **QA:** TICKET-QA-053–058.

## TICKET-F009 — Request more information and respond
**Status:** Adopted (TICKET-D09, D16, D18). **Actors:** scoped staff request; requester responds. **Entry:** ticket detail.

**Flow:** staff posts a PUBLIC request → status WAITING_FOR_REQUESTER → `more-info` event to the requester (TICKET-D16) → SLA timers pause (TICKET-D09/D18) → requester replies → status returns to IN_PROGRESS if assigned, otherwise OPEN.

**Failures:** unauthorized or invalid transition deny; notification failure handled separately from ticket persistence. **Acceptance:** SLA pause/resume recorded; reply linked to ticket. **QA:** TICKET-QA-059–064.

## TICKET-F010 — Resolve, close, or reopen ticket
**Status:** Adopted (TICKET-D01, D04, D10, D11). **Actors:** staff resolve; requester confirms close or reopens; system auto-closes. **Entry:** detail/queue.

**Flow:** staff resolves with resolution notes → RESOLVED, resolvedAt set (staff work complete) → requester confirms → CLOSED (closedAt), or system auto-closes after 7 days → requester may reopen **once within 7 calendar days**; a later or second reopen creates a new linked ticket; history retained (TICKET-D01/D10/D11) → `resolved`, `reopened`, `closed` events (TICKET-D16).

**Rules:** RESOLVED and CLOSED are distinct with separate timestamps (TICKET-D10). Missing a resolution target never auto-closes a ticket (OWN-10.11). Reopen returns the ticket to IN_PROGRESS if it still has an assignee, otherwise OPEN (OWN-13.15, 2026-11-23).

**Failures:** disallowed transition reject; reopen after 7 days or second reopen → linked new ticket; unauthorized deny. **Acceptance:** graph enforced; timestamps consistent. **QA:** TICKET-QA-065–072.

## TICKET-F011 — Escalate ticket
**Status:** Adopted (OWN-10.12; TICKET-D16, D17). Kept as an **escalation flag, not a status**. **Actors:** RBAC-restricted scoped staff (assignee or scoped HOD/Finance/SUPER_ADMIN under TICKET-D05/D06); the exact role list is not set beyond "RBAC-restricted".

**Flow:** invoke escalation → check actor/scope → **mandatory reason** → set escalation flag, append a history entry (actor, time, reason) → lifecycle status unchanged → notify the higher-level owner (HOD or SUPER_ADMIN per scope) through Module 13 → audit. Escalation is always a manual action: missing a resolution target never sets the flag automatically (OWN-13.16, 2026-11-23).

**Source fields:** escalatedAt and escalationNotes may hold the latest escalation time and reason; full history lives in the history entries (OWN-10.12; TICKET-D22). The source status value ESCALATED is withdrawn.

**Failures:** missing reason reject; unauthorized deny; delivery failure separated from ticket record. **Acceptance:** status never changes on escalation; reason and history recorded; owner notified. **QA:** TICKET-QA-073–079.

## TICKET-F012 — HOD Ticket Verification
**Status:** Adopted (TICKET-D13). **Actor:** HOD. **Entry:** Ticket Verification.

**Flow:** HOD opens page → server checks HOD Department scope → loads **RESOLVED ACADEMIC tickets of the Department** → HOD records a verification outcome → verifier, time and outcome stored → ticket is **not** closed for the requester by this action (TICKET-D13).

**Failures:** out-of-scope deny; non-HOD deny. **Acceptance:** HOD scope enforced; verification recorded and audited (TICKET-D17). **QA:** TICKET-QA-080–085.

## TICKET-F013 — Internal comments and notes
**Status:** Adopted (TICKET-D07, D17, D20). **Actors:** scoped staff. **Entry:** ticket detail.

**Flow:** staff adds an INTERNAL comment → server derives author, validates ticket/message → stores comment → audit internal-note creation (TICKET-D17) → INTERNAL comments are returned only to staff projections and never appear in public API, email or notifications (TICKET-D07).

**Rules:** requester sees PUBLIC comments only; INTERNAL is fixed at creation; same 5-minute immutability rule (TICKET-D20). resolutionNotes/escalationNotes are ticket fields, not comments.

**Failures:** requester INTERNAL attempt rejected; unauthorized read denied. **Acceptance:** internal content protected; actor session-derived. **QA:** TICKET-QA-086–092.

## Service targets, calendar and timezone (OWN-10.11; TICKET-D12/D18)

| Item | Adopted rule |
|---|---|
| First-response targets | URGENT 1 hour, HIGH 4 hours, NORMAL 1 business day, LOW 2 business days (TICKET-D12) |
| Resolution targets (business days) | URGENT 1, HIGH 3, NORMAL 5, LOW 10 (OWN-10.11) |
| Business calendar | Mon–Fri 09:00–18:00 (TICKET-D12) in the **College's timezone** (OWN-10.11; default Asia/Kolkata), excluding the national holiday calendar maintained by SUPER_ADMIN (OWN-10.11) |
| Measurement | First response and resolution measured separately; pause only in WAITING_FOR_REQUESTER or outside support hours (TICKET-D18) |
| Tracked times | created, assigned, first-response and resolved times; target date and within/beyond shown (OWN-10.11) |
| Breach | `SLA-breached` event; HOD/SUPER_ADMIN alerted (TICKET-D12/D16); tickets are never auto-closed for missing a target (OWN-10.11); the escalation flag is **not** set automatically — the ticket shows "beyond target" and escalation stays manual (OWN-13.16) (amended by OWN-13.16, 2026-11-23) |
| Retention | No hard delete; closed tickets archive after 3 years unless legal hold/owner policy extends (TICKET-D19); legal holds and statutory retention apply first (OWN-11.2) |

**Escalation on a missed target (decided, OWN-13.16, 2026-11-23):** missing a resolution target does not set the escalation flag automatically; the ticket shows "beyond target"; escalation stays manual (OWN-10.12). The breach event and HOD/SUPER_ADMIN alert remain as adopted.

## Decision log

| ID | Question / conflict | Impact | Status / adopted v1 decision |
|---|---|---|---|
| TICKET-D01 | Full lifecycle and transition graph? | Workflow | **Adopted** — OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; requester may reopen within 7 calendar days, otherwise new linked ticket (Baseline 2026-11-11). Escalation is a flag, not a status (OWN-10.12). A reopened ticket returns to IN_PROGRESS if it still has an assignee, otherwise OPEN (amended by OWN-13.15, 2026-11-23) |
| TICKET-D02 | Initial status/default category/priority; required fields? | Create contract | **Adopted** — Subject 5–160 chars, description 20–10,000 chars, category/priority required; default NORMAL/OPEN; requester/College from active membership (Baseline 2026-11-11). New tickets limited to 10/day per user (OWN-11.6). |
| TICKET-D03 | Ticket creation eligibility by role/category? | Access | **Adopted** — Active user may create own ticket; staff may create for another user only within scope and with requester identity (Baseline 2026-11-11). |
| TICKET-D04 | Can requester comment, edit, close, reopen, or cancel? | Student workflow | **Adopted** — Requester may reply/close/reopen; cannot change category/priority/assignee/resolve; description edit only before first staff reply and within 15 minutes (Baseline 2026-11-11). |
| TICKET-D05 | Staff visibility: own, assigned, queue, or all within scope? | Privacy | **Adopted** — Requester own tickets; SUPER_ADMIN global; Finance billing tickets in College; HOD Department; Manager Section (Baseline 2026-11-11). |
| TICKET-D06 | Assignment rights, eligible assignee roles, unassign/reassign? | Routing | **Adopted** — SUPER_ADMIN assigns globally; HOD within Department; Finance billing tickets within College; Manager cannot assign/transfer (Baseline 2026-11-11). Default routing ACADEMIC → HOD, BILLING → FINANCE_TEAM, others → SUPER_ADMIN; reassignment allowed (OWN-10.11). |
| TICKET-D07 | TicketComment permissions and public/internal visibility? | Confidentiality | **Adopted** — PUBLIC/INTERNAL comments; requester sees PUBLIC only; internal notes never appear in public API/email/notifications (Baseline 2026-11-11). |
| TICKET-D08 | Category/priority defaults and who can change them? | Triage | **Adopted** — Categories GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST; priority LOW/NORMAL/HIGH/URGENT; requester chooses LOW/NORMAL (Baseline 2026-11-11). Replaces source enums TECHNICAL and MEDIUM. No legacy data migration in v1 (clean start), so legacy value mapping is not applicable (amended by OWN-13.18, 2026-11-23) |
| TICKET-D09 | MORE_INFO_REQUESTED flow and next status? | Response process | **Adopted** — More-info sets WAITING_FOR_REQUESTER; requester reply returns to IN_PROGRESS if assigned else OPEN; SLA pauses (Baseline 2026-11-11). |
| TICKET-D10 | RESOLVED vs CLOSED semantics, notes and timestamps? | Lifecycle | **Adopted** — RESOLVED means staff work complete; CLOSED means requester confirms or 7-day auto-close; separate resolvedAt/closedAt (Baseline 2026-11-11). Never auto-closed for missing a resolution target (OWN-10.11). |
| TICKET-D11 | Reopen eligibility, window, limit, and transitions? | Lifecycle | **Adopted** — One reopen within 7 days; later/second reopen creates linked ticket; history retained (Baseline 2026-11-11). Reopen transition: → IN_PROGRESS if the ticket still has an assignee, otherwise → OPEN (amended by OWN-13.15, 2026-11-23) |
| TICKET-D12 | Escalation destination, reason, trigger, SLA, timer? | Operations | **Adopted (amended by OWN-10.11 2026-11-16)** — Support calendar Mon–Fri 09:00–18:00 in the **College's timezone** (default Asia/Kolkata), excluding the national holiday calendar maintained by SUPER_ADMIN; first response URGENT 1h, HIGH 4h, NORMAL 1 business day, LOW 2 business days (Baseline 2026-11-11); resolution targets URGENT 1, HIGH 3, NORMAL 5, LOW 10 business days (OWN-10.11); overdue alerts HOD/SUPER_ADMIN (Baseline 2026-11-11); manual escalation per OWN-10.12. A missed target never sets the escalation flag automatically; the ticket shows "beyond target" (amended by OWN-13.16, 2026-11-23) |
| TICKET-D13 | HOD Ticket Verification meaning, action, fields? | Page/schema | **Adopted** — HOD Ticket Verification is scoped verification of resolved Department ACADEMIC tickets; record verifier/time/outcome; does not close for requester (Baseline 2026-11-11). |
| TICKET-D14 | Help & Support vs My Tickets page behavior? | UX | **Adopted** — Help & Support scoped list/create; My Tickets requester-only; staff queues are scoped; PUBLIC/INTERNAL comment projection (Baseline 2026-11-11). |
| TICKET-D15 | Attachments, limits, scanning, access? | Security/data | **Adopted** — Max 5 attachments/comment, 10 MiB each, PDF/PNG/JPEG/TXT only; private storage, malware scan, short-lived access URL (Baseline 2026-11-11). |
| TICKET-D16 | Ticket notification events, recipients, channels? | Module 13 | **Adopted** — Emit created/assigned/public-reply/more-info/resolved/reopened/SLA-breached/closed events; Module 13 handles recipient/channel; no comment body in payload (Baseline 2026-11-11). Manual escalation notifies the higher-level owner (OWN-10.12). |
| TICKET-D17 | Ticket/comment audit and retention policy? | Module 15 | **Adopted** — Audit create/assignment/priority/category/internal-note/transition/verification/attachment-access; use Module 15 retention (Baseline 2026-11-11). Escalation (reason, actor, time) audited (OWN-10.12). |
| TICKET-D18 | SLA/support hours/priority meaning/response targets? | Operations | **Adopted** — Measure first response and resolution separately; pause only in WAITING_FOR_REQUESTER or outside support hours (Baseline 2026-11-11). Created, assigned, first-response and resolved times tracked; target date and within/beyond shown (OWN-10.11). |
| TICKET-D19 | Ticket deletion/archive/retention? | Privacy/lifecycle | **Adopted** — No hard delete; closed tickets archive after 3 years unless legal hold/owner policy extends (Baseline 2026-11-11). Legal holds and statutory retention apply first (OWN-11.2). |
| TICKET-D20 | Ticket/comment edit/delete and immutable history? | Integrity | **Adopted** — Comments immutable after 5 minutes; corrections are new linked comments; changes append actor/time history; no hard delete (Baseline 2026-11-11). |
| TICKET-D21 | Finance/HOD/Manager category and scope specifics? | RBAC | **Adopted** — Finance billing in College; HOD Department; Manager Section; Student own; mask internal content by role (Baseline 2026-11-11). |
| TICKET-D22 | Schema needs ticket number, verification fields, comment update time, assignment history? | Schema | **Adopted** — Add ticketNumber, Department/Section scope, status/change history, assignment history, SLA timestamps, comment.updatedAt and private attachment entity (Baseline 2026-11-11). Add escalation flag and escalation history entries (OWN-10.12), closedAt (TICKET-D10), first-response/assigned times and target date (OWN-10.11). |
| TICKET-D23 | Retry/idempotency, duplicates, concurrent updates? | Reliability | **Adopted** — Idempotency for create/reply/assignment with request fingerprint, unique reservation and optimistic version; 409 conflicts; replay creates no duplicate (Baseline 2026-11-11). |
