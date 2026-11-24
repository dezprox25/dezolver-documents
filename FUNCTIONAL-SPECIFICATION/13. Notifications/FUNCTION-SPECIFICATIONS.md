# Module 13 — Notifications: Function-Level Specifications

**Document ID:** NOTIF-FS-FUNCTIONS-001 | **Version:** 0.3 | **Status:** Detailed draft; NOTIF-D01–D28 adopted (Baseline 2026-11-11) with OWN-1.8, 2.1, 7.12, 10.8, 10.9, 10.10, 12.3/12.3a (2026-11-16) applied  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Overview](./README.md) · [QA cases](./QA-TEST-CASES.md)

> Function behavior below follows the adopted decisions in the [Decision log](#decision-log). The notification **catalogue** itself is not defined here: it is to be drafted for Product Owner approval before implementation (OWN-10.9).

## Shared actor and permission context

| Role | Source permission | Scope |
|---|---|---|
| SUPER_ADMIN | V/C/U/D | Global |
| FINANCE_TEAM | V/C/U* | Assigned College |
| HOD | V/C/U* | Assigned College + Department |
| MANAGER | V/C/U* | College + Department + permitted Section/Group |
| STUDENT | V OWN | Own records |

RBAC resource-level C/U permissions are settled as: every role reads only its own inbox (NOTIF-D05); HOD and MANAGER create scoped in-app announcements and edit only their own unsent drafts (NOTIF-D04; OWN-10.10); **FINANCE_TEAM cannot send announcements** — its RBAC C/U does not extend to announcements (OWN-13.17, 2026-11-23); no unrestricted broadcast (NOTIF-D20). Student access is own-only. Backend authorization must enforce role, scope, and ownership independently of UI visibility.

## Historical function/channel crosswalk — legacy implementation is not target behavior

**Evidence status: LEGACY-SPEC-REPORTED.** The historical Module 13 report identifies the following behavior in the old codebase. This review inspected the old-code report only; raw application files were not independently retrieved. The route, channel, queue and event names below are traceability data, not target contracts.

| Target function / concern | Legacy routes or implementation reported | Target boundary |
|---|---|---|
| NOTIF-F001 List | No backend notification list endpoint; Zustand store held only frames received in current browser memory. | Target schema provides persistent per-recipient Notification data. Adopted list behavior NOTIF-D05/D08/D22; do not retain the memory-only design or 50-item cap. |
| NOTIF-F002 Detail | No backend notification detail endpoint was reported. | Target detail read must recheck recipient/role/scope. Recipient-only; opening marks read (NOTIF-D05/D09/D10). |
| NOTIF-F003 Read state | Legacy client used `read` in RAM, mark-one/all-read and cleared the list; no persisted read API. | Target field is `isRead`; default false, auto-read on open, recipient may mark unread, readAt stored (NOTIF-D10/D19). Do not map client-only `read` directly into a new schema field. |
| NOTIF-F004 Create | No Notification REST create endpoint/table was reported. WebSocket frames could be pushed by backend producers; email jobs were separate. | Target RBAC grants C to Super Admin/Finance/HOD/Manager ; adopted meaning: event-generated rows plus scoped in-app announcements by HOD/Manager (NOTIF-D04/D07; OWN-10.10); no unrestricted broadcast (NOTIF-D20). |
| NOTIF-F005 Update | No persisted Notification update API was reported; client read changes were transient only. | Adopted: only own unsent drafts editable; delivered rows immutable (NOTIF-D04); recipientId and createdAt are not client-authoritative. |
| NOTIF-F006 Delete | Client `clearAll` removed items from Zustand memory; no backend delete endpoint or retention mechanism was reported. | Client clear is not equivalent to Super Admin D permission or target deletion. Adopted: recipient dismiss; retention 365 days inbox / 90 days delivery detail (NOTIF-D06/D17). |
| NOTIF-F007 Link | Old transient payload used optional `link`; target schema uses `linkUrl`. | These fields are not interchangeable contracts. Validate scheme/host and require destination module to reauthorize access. |
| NOTIF-F008 Dashboard | Old UI report describes a header Bell popover, unread badge, 320px popover, empty state and Sonner toasts; not a target Dashboard API. | Target Student Dashboard Notification entity mapping exists in v2 but not original Page–DB Mapping. Adopted: five latest unread plus inbox link; REST polling (NOTIF-D14/D22). |
| NOTIF-F009 Event/Email/WebSocket | Legacy event labels included `UserCreated`, `UserInvitationAccepted`, `PasswordResetRequested`, `SubmissionGraded`, `CertificateIssued`, Event reminder, and dunning. Socket frames included `notification`, `certificate:issued`, `submission:graded`, `event:started/ended/extended/reminder`. | Use current owner-module event contracts only. Do not import legacy schedules, event payloads, severity, channels or source modules as the target catalogue. |

### Historical email delivery details reported

**Target design (not legacy):** email jobs use the PostgreSQL outbox and the platform worker (OWN-1.4, OWN-1.7) — no BullMQ or SQS — and deliver through Amazon SES ap-south-1 via the SES API or SMTP endpoint with sender `no-reply@dezprox.com` (OWN-10.8; OWN-12.3; OWN-12.3a). The bullets below are legacy evidence only.

- BullMQ queue `email`, job name `send`, worker `EmailConsumer`, and AWS SES delivery were reported. The worker supported managed SES templates when `SES_USE_TEMPLATES === 'true'` and inline text fallback otherwise; non-production mock mode logged job payload variables.
- Reported inline template keys included `welcome`, `password-reset`, `invitation`, `submission-graded`, `certificate-issued`, plus event reminder and `payment_recovery` templates in source-specific paths. These names/content are not approved target template identifiers.
- The report states an outbox `PasswordResetRequested` event had no consumer, so the reset email was not enqueued. It reports `notification-fanout` queue registration without worker processors/jobs.
- The report describes a dunning defect where `sub.tenantId` (UUID) was passed as the email `to` address. It also reports the in-app Notification object was capped to 50 items in browser RAM and disappeared on refresh/device change.
- The report identifies live socket rooms including `user:${userId}` and event rooms. It reports user-room authorization, but the target channel handshake, event scope, payload schema and reconnect guarantees are not specified here.

## NOTIF-F001 — List/view notifications

**Requirement status:** Notifications page/entity source-confirmed; list behavior adopted (NOTIF-D05/D08/D22)  
**Specification status:** Detailed draft; governing decisions adopted  
**Actors:** All five roles, each for their **own** inbox only (NOTIF-D05)  
**Entry:** Notifications page/API

### Purpose
Display the authenticated user's own notifications.

### Preconditions
- Authenticated account allowed by Module 1; active User and membership (NOTIF-D23).
- Notification view permission.

### Inputs
| Input | Source/type | Required | Validation |
|---|---|---|---|
| actor identity | Session | System | Server-derived; recipient = authenticated user |
| recipientId | Query/context | Not accepted | Never used for authorization (NOTIF-D05) |
| cursor / page size | Query | Optional | Cursor ("load more") pagination, default 20, max 100, backend-enforced; approved exception to OWN-7.14 (NOTIF-D08; OWN-15.9) (amended by OWN-15.9, 2026-11-23) |
| filters | Query | Optional | unread, type (NOTIF-D08) |
| notificationId | Route for detail | Required for detail | Exists and belongs to the recipient |

### Main flow
1. Actor opens Notifications.
2. Server resolves identity.
3. Server checks view permission.
4. Server queries only the actor's own Notification rows, newest first with stable ordering (NOTIF-D08).
5. Server returns permitted fields.
6. UI displays the list with explicit loading/empty/error states; inbox and unread count refresh by REST polling every 30 seconds while active; no WebSocket (NOTIF-D22; OWN-1.8).
7. Server returns up to the page size (default 20, max 100) plus an opaque next cursor; the UI shows a "load more" control that requests the next page with that cursor and appends it without duplicates or gaps; no page-number navigation. API and UI use the same 20/100 values (NOTIF-D08; approved exception to OWN-7.14 by OWN-15.9) (added by OWN-15.9, 2026-11-23).

### Data
Read: id, recipientId, title, message, type, linkUrl, isRead, readAt, senderId (announcements), createdAt (NOTIF-D19).

### Rules
- Every role's inbox is recipient-owned; staff never get cross-user inbox access from Department/Section authority (NOTIF-D05).
- Client recipientId cannot broaden access.
- No standalone Super Admin notification page (NOTIF-D20).

### Failure/alternate
- Expired session: Module 1.
- Foreign recipient/resource: safe not-found (ERR-D02).
- Empty list: empty state.
- Invalid query: HTTP 400.
- Backend error: Module 18.

### Acceptance
- No user can list another user's notifications.
- Forged recipient/scope input does not reveal data.
- Empty, forbidden and failure responses are distinguishable.
- "Load more" returns 20 per page by default, never more than 100, without duplicates or gaps (OWN-15.9) (added by OWN-15.9, 2026-11-23).

### QA
NOTIF-QA-001–009; NOTIF-QA-100–101 (OWN-15.9).

## NOTIF-F002 — View notification detail

**Status:** Adopted (NOTIF-D05, D09, D10)  
**Actor:** Recipient only  
**Entry:** Select notification or direct API request

### Purpose
Show notification details to the recipient.

### Preconditions and inputs
Authenticated recipient; notificationId required; recipientId cannot serve as authorization proof.

### Flow
1. Recipient selects notification.
2. Server retrieves record and checks ownership.
3. Server sets isRead=true and readAt (opening marks read — NOTIF-D09/D10).
4. Server returns detail fields.
5. UI displays title, message, type, creation time, read state, sender (announcements) and link.

### Rules
- Recipient-only (NOTIF-D05). Opening/detail marks read; list display or hover does not (NOTIF-D10).

### Failure
Missing or foreign record: safe not-found. Expired session: Module 1. Backend failure: Module 18.

### Acceptance
Direct/guessed IDs cannot bypass ownership; opening detail marks read; list does not.

### QA
NOTIF-QA-010–014.

## NOTIF-F003 — Mark notification read/unread

**Status:** Adopted (NOTIF-D06, D10)  
**Actor:** Recipient only  
**Entry:** Read/unread action; automatic read on open (F002)

### Purpose
Change a Notification's read state.

### Inputs
- notificationId: required.
- isRead: boolean, required for explicit update.
- actor identity: server-derived.

### Flow
1. Recipient requests read/unread change.
2. Server loads notification and checks ownership.
3. Server validates boolean.
4. Server updates isRead and readAt (cleared on unread).
5. Server returns persisted state.
6. UI reflects server result.

### Rules / validation
- isRead defaults to false (NOTIF-D10). Only the recipient may mark read/unread/dismiss; admins cannot change another user's read state (NOTIF-D06). Recipient may mark unread (NOTIF-D10).
- Routine read/unread is not audited by default (NOTIF-D21).

### Failure
Non-owner: safe not-found, state unchanged. Invalid boolean: reject. Repeated same-state request: idempotent no-op. Concurrent update: last persisted state returned (Module 18).

### Acceptance
Only the recipient changes state; failed requests do not change the record; UI never shows unpersisted state as success.

### QA
NOTIF-QA-015–022.

## NOTIF-F004 — Create notification record

**Status:** Adopted (NOTIF-D01–D04, D07, D19, D24, D25; OWN-7.12, OWN-10.9, OWN-10.10)  
**Actors:** System (event-generated) and, for scoped in-app announcements, HOD and MANAGER (OWN-10.10). No anonymous creation (NOTIF-D07); no unrestricted broadcast UI (NOTIF-D20).  
**Entry:** Committed source-module outbox event (F009) or staff "Announcement" form

### Purpose
Create Notification rows for resolved recipients.

### Preconditions
Event-generated: approved catalogue event committed by the owning module (NOTIF-D01/D25). Announcement: authenticated HOD/Manager, audience within scope (OWN-10.10).

### Inputs (announcement)
| Field | Type | Required | Validation |
|---|---|---|---|
| audience | individuals / Groups / Sections / Department | Required | HOD: individuals, Groups, Sections or whole Department. MANAGER: individuals, assigned Sections and permitted Groups only (OWN-10.10). Recipients validated and resolved from active memberships (NOTIF-D02, D23) |
| title | varchar(255) | Required | Length cap per versioned template rules (NOTIF-D12) |
| message | text | Required | Plain text; length cap; escaped (NOTIF-D12) |
| type | NotificationType | System | Mapped to existing values (NOTIF-D03) |
| linkUrl | varchar(1024) | Optional | Relative same-origin path only (NOTIF-D18) |
| senderId | System | System | Authenticated actor (NOTIF-D19; OWN-10.10) |
| isRead / createdAt | System | System | false / server time (NOTIF-D10) |

### Flow
1. Staff submits an announcement, or a source module's committed outbox event arrives.
2. Server checks permission and scope (announcement) or event validity (event).
3. Server resolves recipients from the authoritative target and active memberships (NOTIF-D02); no College-wide broadcast by default.
4. Server builds content from the versioned template (events) or validated text (announcement).
5. Server creates one Notification per recipient and NotificationDelivery rows per channel in one transaction (NOTIF-D19/D25); dedupe on eventId+recipientId+channel (NOTIF-D16).
6. Content, sender, audience, time and delivery are stored and the announcement is audited (OWN-10.10; NOTIF-D21).

### Rules
- Staff announcements are **in-app only** in v1 (OWN-10.10). One targeted scoped message per Create; drafts may be edited only before sending (NOTIF-D04).
- FINANCE_TEAM cannot create, draft or send announcements; a Finance request is denied (OWN-13.17, 2026-11-23). Billing notices to Finance remain event-generated (NOTIF-D24).
- HOD/Manager assignment changes create **in-app** notices only, never email; delivery failure does not roll back the assignment (OWN-7.12).
- Optional announcements may be muted by recipient preference; essential security/account/billing/assignment messages cannot be disabled (NOTIF-D15).

### Failure
Out-of-scope audience: reject. Invalid input/type: reject. Duplicate event: existing rows replayed; changed payload conflicts/alerts (NOTIF-D16). Persist failure: no false success.

### Acceptance
Only permitted recipient targeting; Manager cannot reach outside assigned Sections/permitted Groups; row creation distinguished from delivery.

### QA
NOTIF-QA-023–032.

## NOTIF-F005 — Update notification

**Status:** Adopted (NOTIF-D04)  
**Actors:** Sender of an unsent announcement draft  
**Entry:** Announcement draft edit

### Inputs
Draft announcement id; title, message, audience, linkUrl. id, recipientId and createdAt of delivered rows are immutable.

### Flow
1. Sender opens own unsent draft.
2. Server checks ownership, scope and unsent state.
3. Server validates and saves.
4. Server returns updated draft.

### Rules
- Only the sender's own unsent draft is editable; a delivered inbox row is never edited (NOTIF-D04). Read state changes belong to the recipient only (NOTIF-D06).

### Failure
Not own draft or already sent: reject. Invalid field: reject. Stale update: HTTP 409. Missing record: safe not-found.

### Acceptance
Delivered rows unchanged; only own unsent drafts editable.

### QA
NOTIF-QA-033–039.

## NOTIF-F006 — Delete notification

**Status:** Adopted (NOTIF-D06, D17, D20)  
**Actor:** Recipient (dismiss own); SUPER_ADMIN support only through audited operations  
**Entry:** Dismiss action

### Flow
1. Recipient dismisses a notification (NOTIF-D06).
2. Server verifies ownership and records the dismissal.
3. Result returned.

### Rules
- No hard delete as a user action; inbox rows are retained 365 days and delivery attempt detail 90 days, extendable by legal hold or source policy (NOTIF-D17; OWN-11.2).
- No standalone Super Admin notification page (NOTIF-D20).

### Failure
Other users denied (safe not-found); missing target safe not-found.

### Acceptance
Dismiss affects only the recipient's view; retention rules applied; no cascade to delivery history.

### QA
NOTIF-QA-040–044.

## NOTIF-F007 — Open notification link

**Status:** Adopted (NOTIF-D09, D18)  
**Actor:** Recipient  
**Entry:** linkUrl action

### Flow
1. Recipient selects link.
2. linkUrl is a server-generated relative same-origin route (NOTIF-D09/D18).
3. App navigates; the notification is marked read.
4. Destination module rechecks its own authorization.

### Security
Notification link is not an access token. javascript/data schemes, untrusted hosts and open redirects are rejected at creation (NOTIF-D18).

### Failure
Missing/invalid link: no navigation, controlled message. Destination denied/unavailable: destination policy.

### Acceptance
No unsafe URL; destination permission enforced; linkUrl cannot bypass auth.

### QA
NOTIF-QA-045–050.

## NOTIF-F008 — Student Dashboard notification area

**Status:** Adopted (NOTIF-D14, D22)  
**Actor:** STUDENT  
**Entry:** Student Dashboard

### Flow
1. Student opens Dashboard.
2. Dashboard queries the Student's own five latest unread notifications.
3. Display them with a link to the inbox (NOTIF-D14).
4. Refresh by REST polling (30 seconds while active); no WebSocket (NOTIF-D22; OWN-1.8).

### Acceptance
Dashboard data is Student-own only; five latest unread plus inbox link.

### QA
NOTIF-QA-051–055.

## NOTIF-F009 — Event-driven notification creation/delivery

**Status:** Adopted (NOTIF-D01–D03, D11–D13, D16, D24–D28; OWN-1.4, OWN-1.8, OWN-2.1, OWN-10.8, OWN-10.9, OWN-12.3)  
**Actor:** System / owning source module  
**Entry:** Committed outbox event

### Source facts
NotificationType enum contains SYSTEM, ASSIGNMENT, GRADE, CONTEST, BILLING, TICKET. Business Flow documents do not define notification events.

### Flow
1. Owning module commits its change and a versioned outbox event in one transaction (NOTIF-D25; PostgreSQL outbox, OWN-1.4/OWN-2.6). No BullMQ or SQS queue is used.
2. Module 13 (platform worker, OWN-1.7) consumes the event idempotently.
3. The approved catalogue resolves type, recipients and channels (NOTIF-D01–D03, D24).
4. Versioned template produces title/message/link with escaped variables (NOTIF-D12).
5. Notification and NotificationDelivery rows are created in one transaction (NOTIF-D19/D25).
6. Email, where the channel matrix requires it, is sent through **Amazon SES (ap-south-1)** via the SES API or SES SMTP endpoint, sender `no-reply@dezprox.com` (OWN-10.8; OWN-12.3; OWN-12.3a). Status PENDING → SENT only after provider acceptance; RETRYING/FAILED with bounded retries; bounce and complaint handling (NOTIF-D13).
7. Delivery failure never alters the source domain result (NOTIF-D25; OWN-7.12).

### Catalogue
The notification catalogue (event, trigger, recipient, channel, English title/message, variables, priority, retry/failure) is **to be drafted by the agent for Product Owner approval before implementation** (OWN-10.9). It is not defined in this document. Initial reminders already decided: **contest starts in 1 hour**; **assessment due in 24 hours**; no reminders for cancelled or inapplicable events; no duplicates (OWN-10.9).

### Acceptance
No trigger or recipient outside the approved catalogue; row creation is not treated as delivery success; SENT only after SES acceptance; no production email before SES domain DNS verification (OWN-10.8).

### QA
NOTIF-QA-056–065.

## Adopted target handling and cross-module event contracts

**Status:** The former "recommendation only" proposals are superseded by the adopted decisions above (Baseline 2026-11-11; OWN addendum 2026-11-16).

| Target function | Adopted direction | Decisions |
|---|---|---|
| NOTIF-F001 / F002 | Recipient-owned inbox; newest first; cursor ("load more") pagination 20/100, approved exception to OWN-7.14; REST polling 30 s | D05/D08/D22; OWN-15.9 (amended by OWN-15.9, 2026-11-23) |
| NOTIF-F003 | Recipient-only read/unread; default unread; opening marks read; readAt stored | D06/D10 |
| NOTIF-F004 | Event-generated rows plus scoped in-app announcements by HOD/Manager with sender/audience | D01–D04/D07/D19; OWN-10.10 |
| NOTIF-F005 | Only own unsent drafts editable; delivered rows immutable | D04 |
| NOTIF-F006 | Recipient dismiss; retention 365/90 days | D06/D17 |
| NOTIF-F007 | Relative same-origin links only; destination reauthorizes | D09/D18 |
| NOTIF-F008 | Five latest unread plus inbox link on Student Dashboard | D14/D22 |
| NOTIF-F009 | PostgreSQL outbox → idempotent Notification/Delivery → SES email where required | D11–D13/D16/D24–D28; OWN-1.4; OWN-10.8; OWN-12.3 |

### Owner-module trigger domains (catalogue pending Product Owner approval — OWN-10.9)

| Producer / module | Adopted trigger position | Notification treatment |
|---|---|---|
| Module 1 — Identity | Security emails approved by Module 1; invitation/activation emails permitted (OWN-2.1); accepting the invitation counts as email verification (OWN-12.4). General role/permission change notices remain prohibited (AUTH-D22). | Tokens stay in the secure email workflow and never appear in inbox rows or logs. |
| Module 2 — Organisation | HOD assigned/replaced/removed for a Department; Manager for a Section (OWN-7.12). | In-app only; no email; failure does not roll back the assignment. |
| Module 3 — Billing | Renewal reminders, invoice/payment events (SUB-D12, Module 3 owner). | In-app + email to Finance/authorised contact (NOTIF-D24). |
| Module 4 — Course & Enrollment | Committed enrollment/completion events. | In-app (NOTIF-D24). |
| Modules 6–7 — Submission/Evaluation | Final result persisted. | In-app; no code, token or hidden-test data. |
| Module 8 — Labs / Module 9 — Assessments | Assigned academic work events; reminder "assessment due in 24 hours" (OWN-10.9). | In-app. |
| Module 10 — Groups | Group domain events; scoped Group announcements (GRP-D14; OWN-10.10). | In-app. |
| Module 11 — Contests | Registration/start/cancellation/finalisation/correction events (CON-D22); reminder "contest starts in 1 hour" (OWN-10.9). | In-app; REST polling, no WebSocket (CON-D28). |
| Module 12 — Certificates | Issue and revoke (CERT-D21). | In-app. |
| Module 14 — Support Tickets | Created/assigned/public-reply/more-info/resolved/reopened/SLA-breached/closed events (TICKET-D16) and manual escalation (OWN-10.12). | In-app; no comment body or internal note in payload. |

### Type mapping

| NotificationType enum | Event family | Status |
|---|---|---|
| SYSTEM | Identity/security, platform and assignment-change notices | Adopted (NOTIF-D03) |
| ASSIGNMENT | Lab/Assessment/assigned academic work and reminders | Adopted (NOTIF-D03) |
| GRADE | Committed final results | Adopted (NOTIF-D03) |
| CONTEST | Contest events and reminders | Adopted (NOTIF-D03; CON-D22) |
| BILLING | Invoice, renewal, payment events | Adopted (NOTIF-D03) |
| TICKET | Ticket events | Adopted (NOTIF-D03; TICKET-D16) |

Announcements and certificate notices use an existing value per the catalogue (OWN-10.9); a new enum value needs a migration (NOTIF-D03).

### Channel and delivery boundary

- **In-app record:** `Notification` is the durable recipient record (NOTIF-D19).
- **Email:** Amazon SES ap-south-1 via API or SMTP endpoint; sender `no-reply@dezprox.com`; SPF/DKIM/DMARC; bounce/complaint handling; secrets-managed credentials; separate dev/prod (OWN-10.8; OWN-12.3; OWN-12.3a). Email timeout 10 s with async retry (ERR-D15).
- **Real-time:** none in v1; REST polling only (OWN-1.8; NOTIF-D22/D27).
- **Durability:** domain transaction → PostgreSQL outbox event → idempotent Notification/Delivery creation → independently retried channel delivery (NOTIF-D25; OWN-1.4; ERR-D13).
- **Privacy:** notification title/message/link and email variables must use allowlisted summary data; no reset tokens, access/refresh tokens, code submissions, Judge0 tokens, hidden testcase inputs/outputs, or unredacted billing/payment payloads.

## Decision log

| ID | Question / conflict | Impact | Status / adopted v1 decision |
|---|---|---|---|
| NOTIF-D01 | Which business events trigger notifications? | No event automation | **Adopted** — Notify approved security/account, billing/payment/seat, enrollment, assigned academic work, Contest, ticket and certificate events; source module owns trigger (Baseline 2026-11-11). Also in-app notices for HOD/Manager assignment changes (OWN-7.12) and invitation emails (OWN-2.1). The full catalogue is to be drafted by the agent for Product Owner approval before implementation (OWN-10.9); initial reminders: contest starts in 1 hour; assessment due in 24 hours. |
| NOTIF-D02 | Recipient rules by event/type (student, staff, group, section, College, etc.) | Privacy/targeting | **Adopted** — Recipients derive from authoritative target and active memberships; no broad College broadcast by default (Baseline 2026-11-11). Scoped announcements: HOD to individuals, Groups, Sections or the Department; Manager to individuals, assigned Sections and permitted Groups (OWN-10.10). |
| NOTIF-D03 | Event-to-NotificationType mapping | Inconsistent types | **Adopted** — Map events to existing NotificationType; new values require migration; human text comes from versioned templates (Baseline 2026-11-11). |
| NOTIF-D04 | Meaning of staff C/U: create/send, edit, manage own inbox, or other? | RBAC ambiguity | **Adopted** — Staff Create sends one targeted scoped in-app message; Update edits own unsent draft only; no editing delivered inbox row (Baseline 2026-11-11). Content, sender, audience, time and delivery stored; audited; recipients validated (OWN-10.10). Announcement senders are HOD and MANAGER only; **FINANCE_TEAM cannot send announcements** (amended by OWN-13.17, 2026-11-23) |
| NOTIF-D05 | Staff list/detail scope: own inbox, scoped users' notifications, or created items? | Visibility | **Adopted** — Inbox/detail recipient-owned only; staff do not get cross-user inbox access from Department/Section authority (Baseline 2026-11-11). |
| NOTIF-D06 | Who may mark read/unread? Can staff mutate recipient read state? | State permission | **Adopted** — Only recipient marks read/unread/dismiss; admins cannot mutate another user's read state (Baseline 2026-11-11). |
| NOTIF-D07 | Who creates notifications: user, event service, or both? | Workflow | **Adopted** — Event-generated notifications plus scoped targeted staff messages; no anonymous creation (Baseline 2026-11-11). |
| NOTIF-D08 | List/detail UX, filters, ordering, pagination, empty states | UX/API | **Adopted** — Newest-first stable ordering; cursor ("load more") pagination default 20/max 100; unread/type filters and explicit loading/empty/error states (Baseline 2026-11-11). Confirmed as an approved exception to OWN-7.14 (OWN-15.9); API and UI behaviour consistent (amended by OWN-15.9, 2026-11-23). |
| NOTIF-D09 | Row-click vs linkUrl navigation contract | Navigation | **Adopted** — Opening marks read; linkUrl is server-generated same-origin route and destination reauthorizes (Baseline 2026-11-11). |
| NOTIF-D10 | Auto-read on open, mark unread, and initial isRead default | Read state | **Adopted** — isRead false by default; opening/detail sets readAt; recipient may mark unread; list/hover do not mutate (Baseline 2026-11-11). |
| NOTIF-D11 | Delivery channels: in-app, email, SMS, push, etc. | Architecture | **Adopted** — In-app default; security/critical billing also email; no SMS/browser push in v1 (Baseline 2026-11-11). Invitation/activation emails permitted (OWN-2.1); HOD/Manager assignment changes in-app only (OWN-7.12); announcements in-app only (OWN-10.10). Email provider: Amazon SES ap-south-1 (OWN-10.8; OWN-12.3). |
| NOTIF-D12 | Templates, localization, content format, message/title rules | Content | **Adopted** — Versioned server templates, English v1, plain-text fallback, escaped variables and length caps (Baseline 2026-11-11). |
| NOTIF-D13 | Delivery status, retry, failure tracking, partial delivery | Operations | **Adopted** — Persist per-channel PENDING/SENT/RETRYING/FAILED and attempt history; bounded retries; SENT only after provider acceptance (Baseline 2026-11-11). SES bounce and complaint handling (OWN-10.8; OWN-12.3). |
| NOTIF-D14 | Student Dashboard notification widget; v2 mapping differs from original | Scope conflict | **Adopted** — Student Dashboard shows five latest unread plus inbox link per Page–DB v2; no standalone Super Admin notification page (Baseline 2026-11-11). |
| NOTIF-D15 | Preferences, opt-out, digest/channel settings | Product/data model | **Adopted** — Preferences can mute optional announcements only; essential security/account/billing/assignment messages cannot be disabled (Baseline 2026-11-11). |
| NOTIF-D16 | Duplicate events, idempotency, deduplication | Data/UX | **Adopted** — Dedupe on eventId+recipientId+channel; same payload replays existing, changed payload conflicts/alerts (Baseline 2026-11-11). No duplicate reminders; none for cancelled/inapplicable events (OWN-10.9). |
| NOTIF-D17 | Retention, archive, deletion, dismiss/read history | Lifecycle | **Adopted** — Inbox retention 365 days; delivery attempt detail 90 days; legal hold/source policy may extend (Baseline 2026-11-11; OWN-11.2 category rules and legal holds apply first). |
| NOTIF-D18 | URL allowlist, internal/external links, open redirect prevention | Security | **Adopted** — linkUrl permits relative same-origin paths only; reject javascript/data, untrusted hosts and open redirects (Baseline 2026-11-11). |
| NOTIF-D19 | Need sender/creator, delivery status, readAt, channel, deletedAt fields? | Schema | **Adopted** — Notification remains inbox row; add NotificationDelivery for channel/status/attempt/provider/safe error/times; add senderId/readAt as required (Baseline 2026-11-11). Announcement sender and audience stored (OWN-10.10). |
| NOTIF-D20 | Super Admin page vs API/resource permission | Navigation mismatch | **Adopted** — No standalone Super Admin page or unrestricted broadcast UI in v1 (Baseline 2026-11-11). |
| NOTIF-D21 | Audit events for create/update/delete/read/delivery | Module 15 | **Adopted** — Audit privileged sends, recipient/template/policy changes; routine read/unread is not audited by default (Baseline 2026-11-11). Announcements audited (OWN-10.10). |
| NOTIF-D22 | Real-time vs polling/manual refresh/unread count | UX/technical | **Adopted** — REST inbox/unread polling every 30 seconds while active; no WebSocket in v1 (Baseline 2026-11-11; OWN-1.8 2026-11-16). |
| NOTIF-D23 | Access after User/College/Section deactivation | Lifecycle | **Adopted** — Inactive users receive no new delivery; preserve history; restore only with active User and membership (Baseline 2026-11-11). |
| NOTIF-D24 | Does each approved source event create an in-app Notification, send email, emit realtime, or fan out to several channels? Define per-event channel policy and precedence when a recipient/channel is unavailable. | Channel architecture and duplicate/missing notices | **Adopted** — Channel matrix: academic/product in-app; security in-app+email; billing in-app+email to Finance/authorized contact; optional announcements in-app (Baseline 2026-11-11). HOD/Manager assignment notices in-app only (OWN-7.12). |
| NOTIF-D25 | What is the canonical event envelope and durability boundary between source-module transaction, outbox, Notification creation, and external delivery? Define event identity/version and producer ownership with Modules 15/18. | Lost/duplicate notices, cross-module coupling and recovery | **Adopted** — Source transaction commits versioned outbox event; Module 13 consumes idempotently and creates Notification/Delivery transactionally (Baseline 2026-11-11; PostgreSQL outbox OWN-1.4/OWN-2.6). Delivery failure never rolls back the source action (OWN-7.12). |
| NOTIF-D26 | Define the transactional email contract: trusted recipient address source, template identifier/version, variable allowlist, locale, sender/reply-to, secret handling, and security-email separation under Module 1. | Account security, deliverability, privacy and support | **Adopted** — Email recipient from verified User/contact; allowlisted versioned template, approved sender/reply-to and escaped variables; no arbitrary producer HTML/secrets (Baseline 2026-11-11). Provider Amazon SES ap-south-1 via the SES API or SES SMTP endpoint; sender `no-reply@dezprox.com`; SPF/DKIM/DMARC; credentials in secrets management; separate dev/prod; no production email before DNS verification (OWN-10.8; OWN-12.3; OWN-12.3a). |
| NOTIF-D27 | If realtime delivery is selected, define authenticated private-channel identity, tenant/group/event scope, payload minimization, reconnect/replay behavior and authoritative fallback to persisted inbox. | Cross-user data leakage and missed events | **Adopted** — No real-time channel in v1; future channel private/authenticated per recipient and recoverable from persisted inbox (Baseline 2026-11-11; OWN-1.8). |
| NOTIF-D28 | Should per-channel delivery attempts/status/retry history be stored in a separate model, embedded in Notification, or omitted? Define retention and correlation without overloading the recipient inbox record. | Schema, observability, partial delivery and retention | **Adopted** — NotificationDelivery stores channel/provider reference/status/attempt count/nextRetryAt/sentAt/safe error code (Baseline 2026-11-11). |

