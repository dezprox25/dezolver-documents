# Module 14 — Support Tickets QA Test Cases

**Version:** 0.3 | **Status:** Detailed QA draft; expected results updated to TICKET-D01–D23 (Baseline 2026-11-11) and OWN-10.11, 10.12, 11.2, 11.6 (2026-11-16)  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> Expected results follow the adopted decisions in the [decision log](./FUNCTION-SPECIFICATIONS.md#decision-log). The two formerly Open details are decided (2026-11-23): reopen target status (OWN-13.15) and no automatic escalation flag on a missed target (OWN-13.16); TICKET-QA-069 and TICKET-QA-078 reflect them.

## Test fixtures
- SUPER_ADMIN global.
- Finance user assigned College A.
- HOD-A College A/Department A; HOD-B Department B.
- Manager-A Section A; Manager-B Section B.
- Student-A, Student-B, Student-C.
- Ticket-A requester Student-A/College A; Ticket-B requester Student-B/College B; scoped tickets assigned/unassigned.
- Comments on tickets with isInternal=true and false.
- Ticket fixtures for every adopted TicketStatus (OPEN, IN_PROGRESS, WAITING_FOR_REQUESTER, RESOLVED, CLOSED), TicketPriority (LOW, NORMAL, HIGH, URGENT) and TicketCategory (GENERAL, ACCOUNT, BILLING, ACADEMIC, BUG, FEATURE_REQUEST).
- College A timezone Asia/Kolkata; College C another timezone; SUPER_ADMIN national holiday calendar.

## QA cases

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| TICKET-QA-001 | F001 | Student-A creates valid ticket for self | Create succeeds with status OPEN, priority default NORMAL, ticket number generated, default routing applied (TICKET-D02; OWN-10.11) | TICKET-D02 |
| TICKET-QA-002 | F001 | Student-A submits requesterId=Student-B | Deny/reject; no ticket for B | Ownership |
| TICKET-QA-003 | F001 | Student-A submits College B ticket | Deny; College scope not forged | Scope |
| TICKET-QA-004 | F001 | Staff creates ticket within authorized scope | Allowed within scope with the requester identity recorded (TICKET-D03) | TICKET-D03 |
| TICKET-QA-005 | F001 | Staff creates ticket outside scope | Deny; no record | RBAC |
| TICKET-QA-006 | F001 | Title exceeds 255 characters | Reject: subject must be 5–160 characters (TICKET-D02) | TICKET-D02 |
| TICKET-QA-007 | F001 | Category invalid enum | Reject; categories GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST only (TICKET-D08) | TICKET-D08 |
| TICKET-QA-008 | F001 | Priority invalid enum | Reject; priorities LOW/NORMAL/HIGH/URGENT only (TICKET-D08) | TICKET-D08 |
| TICKET-QA-009 | F001 | Status invalid enum or client tries to force initial state | Client status ignored/rejected; initial status OPEN (TICKET-D02) | TICKET-D02 |
| TICKET-QA-010 | F001 | Create request times out and client retries | Same Idempotency-Key and payload returns the original ticket; changed payload HTTP 409 (TICKET-D23) | TICKET-D23 |
| TICKET-QA-011 | F002 | Student-A opens My Tickets | Only requesterId=Student-A records returned | RBAC own |
| TICKET-QA-012 | F002 | Student-A forges requesterId=Student-B | No B tickets returned | Ownership |
| TICKET-QA-013 | F002 | Student-A accesses Ticket-B by guessed ID | Deny/safe not-found | Ownership |
| TICKET-QA-014 | F002 | Student has no tickets | Empty state; no unrelated records | TICKET-D14 |
| TICKET-QA-015 | F002 | Student requests out-of-College ticket | Deny/safe not-found | Scope |
| TICKET-QA-016 | F002 | Unauthenticated user requests My Tickets | Deny/auth flow Module 1 | Authentication |
| TICKET-QA-017 | F003 | Student-A opens Ticket-A detail | Own authorized fields returned | Ownership |
| TICKET-QA-018 | F003 | Student-A opens Ticket-B detail | Deny/safe not-found | Ownership |
| TICKET-QA-019 | F003 | Manager-A opens Section-B ticket | Deny/safe not-found | RBAC |
| TICKET-QA-020 | F003 | HOD-A opens Department-B ticket | Deny/safe not-found | RBAC |
| TICKET-QA-021 | F003 | Requester tries to read internal comment | INTERNAL comments never returned to the requester (TICKET-D07) | TICKET-D07 |
| TICKET-QA-022 | F003 | Ticket detail includes comments | Requester projection PUBLIC only; staff projection PUBLIC and INTERNAL (TICKET-D07/D14) | TICKET-D07 |
| TICKET-QA-023 | F004 | Student-A comments on own ticket | Allowed: requester PUBLIC reply (TICKET-D04) | TICKET-D04 |
| TICKET-QA-024 | F004 | Student-A comments on Ticket-B | Deny; no comment created | Ownership |
| TICKET-QA-025 | F004 | Client forges authorId | Server derives authenticated author or rejects | Security |
| TICKET-QA-026 | F004 | Staff adds permitted public reply | Allowed; first staff PUBLIC reply records first-response time; public-reply event (TICKET-D16/D18) | TICKET-D07/D18 |
| TICKET-QA-027 | F004 | Staff adds internal comment | Allowed for scoped staff; visible to staff only; audited (TICKET-D07/D17) | TICKET-D07 |
| TICKET-QA-028 | F004 | Student sets isInternal=true | Rejected; requester comments are always PUBLIC (TICKET-D07) | TICKET-D07 |
| TICKET-QA-029 | F004 | Empty/oversized message | Reject empty message; attachments limited to 5 × 10 MiB PDF/PNG/JPEG/TXT (TICKET-D15) | TICKET-D15 |
| TICKET-QA-030 | F004 | Comment API response includes internal comment to requester | Must not leak internal content | Privacy |
| TICKET-QA-031 | F005 | Super Admin opens ticket queue | Global queue (TICKET-D05); page per OpenAPI/Figma (OWN-5.2; OWN-12.14) | TICKET-D05 |
| TICKET-QA-032 | F005 | Finance user lists College-A tickets | Only BILLING tickets of College A (TICKET-D05/D21) | TICKET-D05/D21 |
| TICKET-QA-033 | F005 | Finance user requests College-B ticket | Deny/safe not-found | Scope |
| TICKET-QA-034 | F005 | HOD-A lists department tickets | Tickets with Department A scope only (TICKET-D05/D22) | TICKET-D05 |
| TICKET-QA-035 | F005 | HOD-A requests Department B ticket | Deny | Scope |
| TICKET-QA-036 | F005 | Manager-A lists section/group tickets | Tickets with Section A scope only (TICKET-D05/D21) | TICKET-D05 |
| TICKET-QA-037 | F005 | Staff queue filters/assignment scope | Scope-wide queue per role (TICKET-D05); filters within scope only | TICKET-D05 |
| TICKET-QA-038 | F006 | Authorized staff assigns eligible user | Allowed for SUPER_ADMIN (global), HOD (Department) or Finance (BILLING, College); assignment history recorded; assigned event (TICKET-D06/D16/D22) | TICKET-D06 |
| TICKET-QA-039 | F006 | Student attempts assignment | Deny | RBAC |
| TICKET-QA-040 | F006 | Staff assigns inactive user | Reject | D06 |
| TICKET-QA-041 | F006 | Staff assigns user outside College/department/section policy | Reject | D06 |
| TICKET-QA-042 | F006 | Client supplies invalid assignedToId | Reject; no invalid assignee | Validation |
| TICKET-QA-043 | F006 | Unauthorized staff reassigns ticket | Denied; Manager cannot assign or transfer (TICKET-D06) | TICKET-D06 |
| TICKET-QA-044 | F006 | Two agents assign concurrently | One succeeds; stale version HTTP 409 (TICKET-D23) | TICKET-D23 |
| TICKET-QA-045 | F007 | Authorized actor changes to valid status transition | Allowed only along OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; status history appended (TICKET-D01/D22) | TICKET-D01 |
| TICKET-QA-046 | F007 | Actor attempts unsupported status transition | Reject; unchanged | D01 |
| TICKET-QA-047 | F007 | Student changes status without permission | Deny | D04 |
| TICKET-QA-048 | F007 | Status outside enum | Reject | Schema |
| TICKET-QA-049 | F007 | RESOLVED status applied | resolvedAt set when RESOLVED; closedAt separate (TICKET-D10) | TICKET-D10 |
| TICKET-QA-050 | F007 | ESCALATED status applied | Not applicable: ESCALATED is not a status in v1 (OWN-10.12); escalation is a flag — see TICKET-QA-073 | OWN-10.12 |
| TICKET-QA-051 | F007 | Status update with stale ticket version | HTTP 409; no overwrite (TICKET-D23) | TICKET-D23 |
| TICKET-QA-052 | F007 | Status update fails | No partial status/timestamp mutation | Atomicity |
| TICKET-QA-053 | F008 | Create ticket with each valid category | All six target categories accepted (TICKET-D08) | TICKET-D08 |
| TICKET-QA-054 | F008 | Create ticket with each valid priority | LOW and NORMAL accepted for requesters; HIGH and URGENT rejected for requesters, allowed for staff (TICKET-D08) | TICKET-D08 |
| TICKET-QA-055 | F008 | Client sends invalid category | Reject | Schema |
| TICKET-QA-056 | F008 | Client sends invalid priority | Reject | Schema |
| TICKET-QA-057 | F008 | Student changes priority after creation | Denied; requester cannot change priority after creation (TICKET-D04) | TICKET-D04 |
| TICKET-QA-058 | F008 | Staff changes category/priority outside scope | Deny | RBAC |
| TICKET-QA-059 | F009 | Staff requests more information | Status WAITING_FOR_REQUESTER; SLA paused; more-info event (TICKET-D09/D16/D18) | TICKET-D09 |
| TICKET-QA-060 | F009 | Unauthorized user requests more info | Deny | RBAC |
| TICKET-QA-061 | F009 | Requester responds to MORE_INFO_REQUESTED ticket | Requester reply returns status to IN_PROGRESS if assigned, else OPEN; SLA resumes (TICKET-D09) | TICKET-D09 |
| TICKET-QA-062 | F009 | Requester response attempts unauthorized status transition | Deny status mutation | D01 |
| TICKET-QA-063 | F009 | Notification delivery fails after request persisted | Ticket and delivery outcome remain distinct | D16 |
| TICKET-QA-064 | F009 | Request-more-info operation is retried | Idempotent replay; no duplicate comment (TICKET-D23) | TICKET-D23 |
| TICKET-QA-065 | F010 | Authorized actor resolves ticket | RESOLVED with resolution notes; resolvedAt set; resolved event (TICKET-D10/D16) | TICKET-D10 |
| TICKET-QA-066 | F010 | Resolve without required resolution notes | Resolution notes requiredness is not set by the Baselines (recommendation: required) | TICKET-D10 |
| TICKET-QA-067 | F010 | Actor closes ticket directly from disallowed state | Reject | D01/D10 |
| TICKET-QA-068 | F010 | Requester closes ticket | Allowed: requester confirms → CLOSED with closedAt (TICKET-D04/D10) | TICKET-D04/D10 |
| TICKET-QA-069 | F010 | Requester reopens resolved/closed ticket | Allowed once within 7 calendar days of resolution (TICKET-D01/D11); a ticket that still has an assignee returns to IN_PROGRESS, an unassigned ticket returns to OPEN (OWN-13.15); history entry recorded | TICKET-D11; OWN-13.15 (amended by OWN-13.15, 2026-11-23) |
| TICKET-QA-070 | F010 | Reopen outside allowed window | After 7 days a new linked ticket is created instead (TICKET-D01/D11) | TICKET-D11 |
| TICKET-QA-071 | F010 | Reopen a ticket repeatedly | Second reopen creates a new linked ticket; history retained (TICKET-D11) | TICKET-D11 |
| TICKET-QA-072 | F010 | Concurrent resolve/reopen actions | One transition succeeds; stale request HTTP 409 (TICKET-D23; FSM-D16) | TICKET-D23 |
| TICKET-QA-073 | F011 | Authorized staff escalates ticket | Escalation flag set with mandatory reason and history entry; status unchanged; higher-level owner notified; audited (OWN-10.12) | OWN-10.12 |
| TICKET-QA-074 | F011 | Student escalates ticket | Denied: escalation is RBAC-restricted to staff (OWN-10.12) | OWN-10.12 |
| TICKET-QA-075 | F011 | Escalation from invalid state | Status is never changed by escalation (OWN-10.12); escalation of a CLOSED ticket is not set by the Baselines (recommendation: reject) | OWN-10.12 |
| TICKET-QA-076 | F011 | Escalation without required reason | Rejected; reason mandatory (OWN-10.12) | OWN-10.12 |
| TICKET-QA-077 | F011 | Escalation target unavailable | Notice goes to the HOD or SUPER_ADMIN per scope through Module 13; delivery failure does not undo the flag (OWN-10.12) | OWN-10.12 |
| TICKET-QA-078 | F011 | Automatic SLA escalation threshold | SLA breach emits SLA-breached event and alerts HOD/SUPER_ADMIN (TICKET-D12/D16); the escalation flag is **not** set automatically; the ticket shows "beyond target"; escalation stays manual (OWN-13.16) | TICKET-D12; OWN-13.16 (amended by OWN-13.16, 2026-11-23) |
| TICKET-QA-079 | F011 | Escalation notification fails | Ticket escalation and delivery status handled separately | D16 |
| TICKET-QA-080 | F012 | HOD-A opens Ticket Verification page | Access limited to HOD; shows resolved Department ACADEMIC tickets (TICKET-D13) | TICKET-D13 |
| TICKET-QA-081 | F012 | Manager opens HOD Ticket Verification | Deny unless explicitly authorized | RBAC |
| TICKET-QA-082 | F012 | HOD-A attempts verify Department-B ticket | Deny | Scope |
| TICKET-QA-083 | F012 | HOD attempts verification before policy is defined | Verification records verifier, time and outcome; ticket not closed by it (TICKET-D13) | TICKET-D13 |
| TICKET-QA-084 | F012 | Verification status/action requested | Verification outcome stored per TICKET-D13; schema per TICKET-D22 | TICKET-D13 |
| TICKET-QA-085 | F012 | Verification attempt should be audited | Verification audited (TICKET-D17) | TICKET-D17 |
| TICKET-QA-086 | F013 | Staff creates internal comment | Allowed for scoped staff; audited (TICKET-D07/D17) | TICKET-D07 |
| TICKET-QA-087 | F013 | Requester views ticket with internal comments | Internal comments must not leak | Privacy |
| TICKET-QA-088 | F013 | Unauthorized role requests internal comment API | Denied/omitted (TICKET-D07/D21) | TICKET-D07 |
| TICKET-QA-089 | F013 | Internal comment is changed to public by unauthorized actor | Reject | Security |
| TICKET-QA-090 | F013 | Internal comment authorId is forged | Server derives author | Security |
| TICKET-QA-091 | F013 | resolutionNotes and escalationNotes are accessed | resolutionNotes visible per projection; escalation reason visible to staff only (OWN-10.12; TICKET-D21) | TICKET-D21 |
| TICKET-QA-092 | F013 | Comment edit/delete requested | Edit within 5 minutes only; later corrections are new linked comments; no delete (TICKET-D20) | TICKET-D20 |

## Historical legacy blueprint regression guards

> These 25 additional cases are documentation/contract regression guards. They prevent blueprint-only legacy recommendations from being mistaken for the current target contract. They are documented, not executed. Any implementation-facing expected result remains subject to the linked open decision.

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| TICKET-QA-093 | Crosswalk | Re-check archived repository tree for a dedicated support/ticket module path | Record legacy absence as historical evidence only; do not infer that current target SupportTicket capability should be removed | Legacy crosswalk |
| TICKET-QA-094 | Crosswalk | Inspect archived repository Prisma root and all 11 schema files | No legacy ticket model is treated as an existing implementation; distinguish the existing Prisma root from the absent ticket model | Legacy crosswalk |
| TICKET-QA-095 | Crosswalk | Inspect archived backend source paths and shared permission guard | No ticket controller/service/permission is claimed as implemented in the snapshot; preserve snapshot scope and report-only frontend evidence | Legacy crosswalk |
| TICKET-QA-096 | F001 | A proposed implementation uses legacy model name Ticket instead of target SupportTicket | Keep target SupportTicket; TICKET-D22 adds fields but does not rename the entity | D22 |
| TICKET-QA-097 | F004 | A proposed implementation uses TicketMessage instead of target TicketComment | Preserve target entity name and relationship unless D22 explicitly approves a schema change | D07/D20/D22 |
| TICKET-QA-098 | F004 | A proposed implementation adds TicketAttachment/S3 fields based only on the old blueprint | Use the adopted private attachment entity, limits, malware scan and short-lived URLs (TICKET-D15/D22); no S3 key exposure | D15/D22 |
| TICKET-QA-099 | F001 | Client sends legacy tenantId instead of target collegeId | Do not accept a legacy field as an implicit alias; derive/validate College association using target identity and scope | D03/D21/D22 |
| TICKET-QA-100 | F001 | Client sends creatorUserId or assignedUserId instead of requesterId or assignedToId | Do not silently translate legacy identifiers; enforce target requester/assignee relationships and authorization | D06/D22 |
| TICKET-QA-101 | F001 | Client submits legacy subject/body fields | Use target title/description fields; do not silently change the target form contract | D02/D22 |
| TICKET-QA-102 | F004 | Client submits legacy isPrivate/isStaff fields for a comment | Target uses PUBLIC/INTERNAL visibility (TICKET-D07); legacy isPrivate/isStaff not accepted | D07/D22 |
| TICKET-QA-103 | F007 | Client attempts to create a ticket with legacy status OPEN | OPEN is the adopted initial status (TICKET-D01/D02); clients still cannot set the initial status | TICKET-D01/D02 |
| TICKET-QA-104 | F007 | Client attempts IN_PROGRESS or WAITING_FOR_USER from the legacy blueprint | IN_PROGRESS is an adopted status reached only by server transition; WAITING_FOR_USER is rejected (target is WAITING_FOR_REQUESTER) (TICKET-D01) | TICKET-D01 |
| TICKET-QA-105 | F008 | Client submits lower-case priority values from the legacy blueprint | Reject lower-case and MEDIUM; target values LOW, NORMAL, HIGH, URGENT (TICKET-D08) | TICKET-D08 |
| TICKET-QA-106 | F001 | UI displays a sequential ticketNumber although target schema has no ticketNumber field | ticketNumber is adopted and generated by the server (TICKET-D22) | TICKET-D22 |
| TICKET-QA-107 | F011 | Worker writes slaDueAt, firstResponseAt, closedAt, or sla_breached from old blueprint | Adopted SLA timestamps (first response, assigned, resolved, closedAt, target date) are persisted (TICKET-D22; OWN-10.11); no sla_breached Boolean is adopted | TICKET-D18/D22 |
| TICKET-QA-108 | F011 | A five-minute SLA watcher is enabled based only on the old blueprint | No specific watcher design is adopted; breach detection must meet TICKET-D12/D18 and OWN-10.11 | TICKET-D12 |
| TICKET-QA-109 | F011 | System applies proposed one-hour/four-hour/eight-hour/24-hour response targets | Apply only the adopted targets: first response URGENT 1h/HIGH 4h/NORMAL 1 bd/LOW 2 bd; resolution URGENT 1/HIGH 3/NORMAL 5/LOW 10 business days (TICKET-D12; OWN-10.11) | TICKET-D12; OWN-10.11 |
| TICKET-QA-110 | F005 | Developer adds faculty, college_admin, support_agent, or support_manager roles from legacy blueprint | Do not introduce roles or role mappings; retain the five RBAC roles (TICKET-D03/D05/D06/D21) | D03/D05/D06/D21 |
| TICKET-QA-111 | F005 | Legacy /me/tickets or /admin/tickets paths are published as approved API routes | Routes come from the OpenAPI contract (OWN-5.2); legacy paths not adopted | D14/D21/D22 |
| TICKET-QA-112 | F003 | WebSocket room ticket:{ticketId} and ticket:message/typing/status events are enabled from legacy blueprint | No WebSocket in v1 (OWN-1.8) | D16 |
| TICKET-QA-113 | F009 | An email is sent using a ticket-reply template from the legacy blueprint | Ticket events are delivered in-app through Module 13 (TICKET-D16; NOTIF-D24); no legacy template | D16 |
| TICKET-QA-114 | F009 | Outbox emits TicketCreated, TicketReplied, TicketSlaBreached, or TicketResolved based only on legacy names | Use the adopted TICKET-D16 event list through the PostgreSQL outbox; names fixed in the catalogue (OWN-10.9) | D16/D17/D23 |
| TICKET-QA-115 | F010 | System auto-closes RESOLVED tickets after seven calendar days | Adopted: RESOLVED auto-closes after 7 days unless the requester confirms earlier (TICKET-D10) | TICKET-D10 |
| TICKET-QA-116 | F010 | Requester reopens a CLOSED ticket within the proposed 14-calendar-day window | Reject the 14-day window; reopen allowed once within 7 calendar days (TICKET-D11) | TICKET-D11 |
| TICKET-QA-117 | F013 | Ticket deletion cascades to comments/attachments or hard-deletes history based on old blueprint | No hard delete or cascade; closed tickets archive after 3 years (TICKET-D19/D20) | D19/D20/D22 |
| TICKET-QA-118 | F001 | ACADEMIC, BILLING and GENERAL tickets created | Default owners: HOD of the requester's Department, FINANCE_TEAM of the College, SUPER_ADMIN respectively; reassignment allowed | OWN-10.11 |
| TICKET-QA-119 | F005 | NORMAL ticket created Friday 17:00 in a College with timezone Asia/Kolkata; the next Monday is a national holiday | Target date counts 5 business days in the College's timezone skipping the holiday; within/beyond indicator shown | OWN-10.11 |
| TICKET-QA-120 | F005 | Same ticket in a College configured with a different timezone | Business hours evaluated in that College's timezone | OWN-10.11 |
| TICKET-QA-121 | F010 | Ticket passes its resolution target without resolution | Shown as beyond target; not auto-closed | OWN-10.11 |
| TICKET-QA-122 | F001 | User creates an 11th ticket within one day | HTTP 429 with Retry-After; no ticket | OWN-11.6 |
| TICKET-QA-123 | F011 | Escalated ticket is then resolved | Status follows TICKET-D01 independently of the flag; escalation history retained | OWN-10.12 |
| TICKET-QA-124 | F005 | SUPER_ADMIN maintains the national holiday calendar; HOD attempts to edit it | SUPER_ADMIN change saved and audited; HOD denied | OWN-10.11 |

## Coverage summary
124 documented cases cover target ticket functions, role/scope and ownership controls, schema/lifecycle validation, and 25 historical-blueprint regression guards. TICKET-QA-118–124 (added in version 0.3) cover OWN-10.11, OWN-10.12 and OWN-11.6. TICKET-QA-050 is not applicable in v1 (ESCALATED is no longer a status). TICKET-QA-069 and TICKET-QA-078 were amended on 2026-11-23 for OWN-13.15 and OWN-13.16 (no new cases). Cases have not been executed.
