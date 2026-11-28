# DEZOLVER — Module 13: Notifications

**Document ID:** NOTIF-FS-001  
**Version:** 0.3 — Product Decision Baselines applied  
**Status:** Detailed draft — NOTIF-D01–D28 adopted (Baseline 2026-11-11); OWN-1.8, 2.1, 7.12, 10.8, 10.9, 10.10, 12.3/12.3a applied (2026-11-16). The notification catalogue is to be drafted for Product Owner approval (OWN-10.9)  

> **Demo scope (OWN-16.16, 24 Nov 2026):** Notifications are not in the demo; they are built in v1 after it (catalogue OWN-10.9, in-app notices, inbox OWN-15.9, reminders). Account emails in the demo: only the invitation link, password reset and email-change link, via Amazon SES (OWN-16.23, 28 Nov 2026).
**Governing standard:** [Functional Specification Standard v1.0](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Repository inclusion:** Draft only; not approval of target behavior.

## 1. Purpose and outcome

Module 13 specifies notification records and the Notifications pages identified in the supplied Page–DB Mapping documents. It documents source-confirmed role permissions and the Notification schema, then separates known behavior from missing rules.

The intended functional area is notification access and handling. The supplied sources do **not** define notification event triggers, delivery channels, message templates, preferences, real-time delivery, retry policies, or detailed page interactions. These are now set by the adopted decisions in the [decision log](./FUNCTION-SPECIFICATIONS.md#decision-log) ([PRODUCT-DECISION-BASELINE-2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md); [PRODUCT-DECISION-BASELINE-2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)), except the event catalogue itself, which is drafted for Product Owner approval before implementation (OWN-10.9).

## 2. Scope

### In scope
- Notification list/inbox and detail access.
- Recipient ownership and role/scope authorization.
- Read/unread state based on isRead.
- Notification create/update/delete operations reflected in RBAC, while recording missing action semantics.
- linkUrl behavior as a possible notification destination.
- Student Dashboard notification data reference.
- Notification types in the schema enum.
- Scoped in-app announcements by HOD and Manager (OWN-10.10).
- Email channel through Amazon SES for security, critical billing and invitation emails (NOTIF-D11/D24; OWN-2.1; OWN-10.8; OWN-12.3).
- Per-channel delivery status/retry (NotificationDelivery), dedupe, retention 365/90 days, preferences for optional announcements (NOTIF-D13/D15–D17/D19/D28).
- QA, cross-module dependencies, privacy, and decisions.

### Out of scope in v1
- SMS, mobile push, browser push, WebSocket or any real-time channel (NOTIF-D11/D27; OWN-1.8).
- The final event catalogue content (drafted separately for approval, OWN-10.9).
- Localisation beyond English (NOTIF-D12); digest scheduling.
- Standalone Super Admin notification page or unrestricted broadcast UI (NOTIF-D20).
- Exact UI labels and notification sound (UI design per the Figma reference, OWN-12.14).

## 3. Source documents and evidence

| Source | Evidence used | Limitations |
|---|---|---|
| [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md) | Reviewed for notification-related business flow | No notification-specific workflow or trigger definitions found |
| [Business Flow original](../../docs/source-text/Business%20Flow.md) | Reviewed for notification-related business flow | No notification-specific workflow or trigger definitions found |
| [Page–DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md) | Notifications pages for Finance Team, HOD, Manager, Student; Student Dashboard references Notification | Page/entity mapping only; does not specify interactions |
| [Page–DB Mapping original](../../docs/source-text/Page%20-%20DB%20Mapping.md) | Notifications pages for Finance Team, HOD, Manager, Student | Older page mapping; Student Dashboard entity mapping differs from v2 |
| [RBAC](../../docs/source-text/RBAC.md) | Notification V/C/U/D permission matrix and role scope rules | Does not define exact CRUD semantics or whether permissions apply to own/issued/recipient notifications |
| [Schema](../../docs/source-text/scheema.md) | Notification fields, User recipient relationship, NotificationType enum | No delivery state, sender, read timestamp, channel, or trigger model |
| [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md) | Required function-level detail, evidence labels, decision log, QA/review structure | Governs authoring; does not define product behavior |
| Historical Module 13 forensic specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-13-notifications/SPECIFICATION.md`) and legacy summary (archived at commit `3b73b7c`: `functional-spec-from-old code/module-13-notifications/README.md`) | Legacy email/SES pipeline, WebSocket frames, in-memory Zustand NotificationCenter, missing persistence/API, reported outbox/queue/email defects | LEGACY-SPEC-REPORTED only; this pass reviewed the report artifacts, not the raw application source files |

### Evidence labels
- **Source-confirmed:** explicitly present in the supplied source.
- **Derived:** security/functional consequence logically derived from source, not directly stated as UI behavior.
- **Recommendation:** proposal for review only; not approved.
- **TBD / Decision Required:** missing or conflicting behavior.
- **LEGACY-SPEC-REPORTED:** a behavior stated in the old-code Module 13 forensic specification; this update inspected that report, not the raw application source files, and does not claim fresh code verification.

### Historical Module 13 cross-check — legacy email, WebSocket, and ephemeral inbox

**Evidence status: LEGACY-SPEC-REPORTED.** The old-code Module 13 forensic report labels itself `COMPLETED & FORENSICALLY VERIFIED` and cites backend, worker, WebSocket and frontend files. This pass reviewed the report artifacts in the repository; raw application source files were not independently retrieved. Findings below are attributed to the report, not freshly code-verified, and do not establish target requirements.

| Area | Current target evidence | Historical behavior/defect reported | Target interpretation |
|---|---|---|---|
| In-app persistence | Target conceptual schema defines `Notification` with id, recipientId, title, message, type, linkUrl, isRead, createdAt; Page–DB Mapping associates Notification with role notification pages and Student Dashboard v2. | Old report says none of the legacy Prisma schemas had Notification/UserNotification models; the browser used a Zustand memory store only. | Target is a persisted per-recipient Notification record. Do not copy the old ephemeral-only architecture or infer that a UI frame equals a saved inbox record. |
| Ingress/API | Target Page mapping and schema imply notification access, but the supplied sources do not define route names or API behavior. | Old report says no backend list/detail/read/delete REST endpoints existed. | No legacy endpoints are available as target contracts. API behavior follows the adopted functions NOTIF-F001–F009. |
| Client behavior | Target source defines `isRead` but not readAt, delivery status, unread count, ordering, mark-all, dismiss or clear semantics. | Old NotificationCenter displayed a bell/popover, 50-item newest-first memory buffer, unread counter, mark-all-read and clear-all actions; refresh erased all items. | UI actions are historical only. A target UI reads persisted state; retention, unread and dismissal are adopted (NOTIF-D06/D10/D17). |
| Email | Main target sources define no EmailJob or delivery entity and no fixed channel. Module 1 separately approves security-sensitive password/email-change notifications; Module 3 owns billing reminder terms. | Old report describes BullMQ `email` queue, `EmailConsumer`, AWS SES, managed SES templates or inline fallback, with legacy templates `welcome`, `password-reset`, `invitation`, `submission-graded`, `certificate-issued`, event reminders and payment recovery. | Email is a separate delivery channel from the in-app Notification row. Adopted target: Amazon SES ap-south-1 via the SES API or SMTP endpoint, sender `no-reply@dezprox.com` (OWN-10.8; OWN-12.3; OWN-12.3a); jobs via the PostgreSQL outbox and platform worker, no BullMQ (OWN-1.4; OWN-1.7); invitation/activation emails permitted (OWN-2.1; Module 1 AUTH-D26/D28); verified recipient address and versioned templates (NOTIF-D26). Old templates are not copied. |
| Real-time | Main target sources do not specify WebSocket channels, push frames, unread counter synchronization or reconnect behavior. | Old report describes user/event WebSocket rooms, socket frames including `notification`, `certificate:issued`, `submission:graded`, `event:started/ended/extended/reminder`, and client toast/store integration. | No WebSocket in v1: REST polling only (OWN-1.8; NOTIF-D22/D27). Any future real-time channel must be private, authenticated per recipient and recoverable from the persisted inbox (NOTIF-D27). |
| Identity/security email | Module 1 target decisions require email verification for appropriate roles, email password recovery, 15-minute single-use reset token and security emails for password changed/reset and email changed. | Old report says `PasswordResetRequested` was emitted to outbox but had no consumer, so no reset email was queued. | Treat this as a legacy defect warning. Module 13 delivers approved security emails and invitation emails (OWN-2.1; AUTH-D26/D28); HOD/Manager assignment changes produce in-app notices only, never email (OWN-7.12; AUTH-D22/D33). Module 1 remains authority for reset-token and security-event semantics. Never log or place reset tokens in Notification content. |
| Billing email | Module 3 owns renewal reminders, invoice/payment-failure triggers and configurable reminder settings; Module 13 owns delivery. | Old report says dunning sent `sub.tenantId` (UUID) as the SES recipient address, causing email send failure. | Resolve a verified recipient email from Module 3's approved College/contact source; never treat tenant/College IDs as email addresses. Legacy dunning cron intervals are not target policy. |
| Notification fanout | Target Notification entity is a recipient record; no fanout queue/worker is documented by target sources. | Old report says `notification-fanout` queue was registered but had no processors and no jobs enqueued. | Do not assume that queue is implemented. Adopted: recipients resolved from authoritative targets and active memberships; Notification/Delivery created transactionally from the PostgreSQL outbox; dedupe on eventId+recipientId+channel (NOTIF-D02/D16/D25). |
| Event routing / triggers | Target NotificationType enum is SYSTEM, ASSIGNMENT, GRADE, CONTEST, BILLING, TICKET; it contains categories only. | Old report maps user creation/invitation, password reset request, contest reminders, grading, certificate issue and dunning to email/WS events. | Enum values do not establish triggers, recipients, channels, timings or content. Use each owning module's committed outbox event and the catalogue drafted for Product Owner approval (OWN-10.9). |

**Historical notification findings/defects retained only as regression warnings:** no legacy Notification table/API; loss on refresh/device change; no channel preferences; no notification-fanout worker; unhandled password-reset outbox event; dunning recipient UUID defect; 50-item client-memory cap; and notification delivery not audited in the old report. These are not copied as target architecture or requirements.
## 4. Terminology

| Term | Meaning / status |
|---|---|
| Notification | Schema record with recipient, title, message, type, link, read flag, and creation timestamp |
| Recipient | recipientId identifies the User who receives a Notification (schema relationship) |
| Read / unread | isRead boolean (default false) plus readAt; opening marks read; recipient may mark unread (NOTIF-D10) |
| Notification type | Enum value: SYSTEM, ASSIGNMENT, GRADE, CONTEST, BILLING, or TICKET |
| Link destination | linkUrl: server-generated relative same-origin route; destination reauthorizes (NOTIF-D09/D18) |
| Delivery | Per-channel NotificationDelivery with PENDING/SENT/RETRYING/FAILED (NOTIF-D13/D19/D28); in-app default, email via SES where the channel matrix requires (NOTIF-D24) |
| Announcement | Scoped in-app message by HOD or Manager with stored sender and audience (OWN-10.10) |

## 5. Actors, permissions, and scope

### 5.1 RBAC source matrix

| Role | Notification permissions | Source scope |
|---|---|---|
| SUPER_ADMIN | V/C/U/D | Global |
| FINANCE_TEAM | V/C/U* | Assigned College |
| HOD | V/C/U* | Assigned College + Department |
| MANAGER | V/C/U* | Assigned College + Department + permitted Section/Group |
| STUDENT | V OWN | Own records + permitted academic data |

* means the operation is further restricted by authorized data scope in RBAC.

**Important:** The matrix is source-confirmed at the Notification resource level. It does not say whether Finance/HOD/Manager C/U applies to creating announcements, modifying a notification addressed to another user, managing their own inbox, or some other resource-level action. **Adopted (NOTIF-D04–D07; OWN-10.10):** every role reads only its own inbox; HOD and MANAGER create scoped in-app announcements and edit only their own unsent drafts; only recipients change read state; no unrestricted broadcast; Finance creates no announcements under OWN-10.10, confirmed by OWN-13.17 (2026-11-23): FINANCE_TEAM cannot send announcements.

### 5.2 Scope and security rules
- **Source-confirmed:** Super Admin is global; Finance Team is restricted to its assigned College; HOD to assigned College + Department; Manager to College + Department + assigned Section/permitted Group; Student to own records and permitted academic resources.
- **Derived:** For recipient-owned notifications, server-side access must be based on authenticated recipient identity; client-supplied recipientId must not grant access to another user's inbox.
- **Derived:** Every API must independently check role, permission, scope, and recipient ownership. Hiding controls in the UI is not sufficient.
- **Adopted:** senderId and readAt are added where required; announcements store sender and audience (NOTIF-D19; OWN-10.10).
- **Legacy distinction:** The old client `Notification` object (`severity`, `read`, `link`) is not the target schema entity (`type`, `isRead`, `linkUrl`). The old `EmailJobData` and WebSocket frames are not target Notification records.

### 5.3 Page / entry point inventory

| Role | Page or location | Source evidence |
|---|---|---|
| FINANCE_TEAM | Notifications | Page–DB Mapping v2 and original |
| HOD | Notifications | Page–DB Mapping v2 and original |
| MANAGER | Notifications | Page–DB Mapping v2 and original |
| STUDENT | Notifications | Page–DB Mapping v2 and original |
| STUDENT | Student Dashboard references Notification | Page–DB Mapping v2 |
| SUPER_ADMIN | Notification resource/API permission | RBAC; no dedicated Super Admin Notifications page is listed in Page–DB Mapping |

No exact route, page layout, notification drawer, unread badge, or dashboard widget interaction is source-defined.

## 6. Module functional inventory

| Function ID | Function | Primary actor | Entry point | Type | Status |
|---|---|---|---|---|---|
| NOTIF-F001 | List/view recipient notifications | Finance/HOD/Manager/Student; Super Admin per RBAC | Notifications page/API | Read | Detailed draft |
| NOTIF-F002 | View notification detail | Recipient | Notification item | Read | Adopted (NOTIF-D05/D09/D10) |
| NOTIF-F003 | Mark notification read/unread | Recipient only | Notification action | Update | Adopted (NOTIF-D06/D10) |
| NOTIF-F004 | Create notification record / scoped announcement | System; HOD/Manager announcements | Outbox event; Announcement form | Create | Adopted (NOTIF-D01–D04/D07; OWN-10.10) |
| NOTIF-F005 | Update own unsent announcement draft | Sender | Draft edit | Update | Adopted (NOTIF-D04) |
| NOTIF-F006 | Dismiss notification (no hard delete) | Recipient | Dismiss action | Update | Adopted (NOTIF-D06/D17) |
| NOTIF-F007 | Open linked destination | Notification recipient | linkUrl | Navigation | Adopted (NOTIF-D09/D18) |
| NOTIF-F008 | Show notifications on Student Dashboard | Student | Dashboard | Read / summary | Adopted: five latest unread plus inbox link (NOTIF-D14) |
| NOTIF-F009 | Generate/distribute event-driven notifications | System / event source | Committed outbox event | Workflow | Adopted (NOTIF-D24–D28); catalogue pending approval (OWN-10.9) |

## 7. Data and state reference

### 7.1 Notification entity (schema source)

| Field | Type | Source meaning | Known constraints | Unknowns |
|---|---|---|---|---|
| id | varchar | Notification identifier | Type only | ID generation/format |
| recipientId | varchar | User recipient relation | References recipient User in schema relationship | Requiredness/FK constraints/recipient rules |
| title | varchar(255) | Notification title | Maximum storage type length indicated | Requiredness, blank handling, uniqueness |
| message | text | Notification message | Text field | Requiredness, format, HTML/plain text, size policy |
| type | NotificationType | Category | Enum: SYSTEM, ASSIGNMENT, GRADE, CONTEST, BILLING, TICKET | Requiredness, type-to-role/event mapping |
| linkUrl | varchar(1024) | Link associated with notification | Maximum storage type length indicated | Optionality, URL allowlist, internal/external, access checks |
| isRead | boolean | Read-state flag | Boolean | Default value, transition permissions, unread reset rules |
| createdAt | timestamp | Creation timestamp | Timestamp type | Timezone, immutable/default semantics |

### 7.2 NotificationType enum
Source-confirmed values:
- SYSTEM
- ASSIGNMENT
- GRADE
- CONTEST
- BILLING
- TICKET

The enum does not define which event produces each type, which roles may receive each type, or what text/link should be included.

### 7.3 Relationship
Schema relationship: **User receives Notification** (user_receives_notifications). recipientId is the recipient reference.

### 7.4 State reference
The schema provides only isRead boolean, not a formal lifecycle/status enum.

| Current value | Candidate action | Next value | Evidence/status |
|---|---|---|---|
| false | Mark as read (or open detail) | true | Adopted (NOTIF-D10); readAt set |
| true | Mark as unread | false | Adopted: recipient may mark unread (NOTIF-D10) |
| Either | Recipient dismisses | Dismissed (retained) | Adopted: no hard delete; retention 365 days (NOTIF-D06/D17) |

The supplied schema has no delivery state. **Adopted target additions (physical schema pending the Schema Migration Register):** readAt and senderId on Notification; announcement audience; dismissal; NotificationDelivery with channel, provider reference, status PENDING/SENT/RETRYING/FAILED, attempt count, nextRetryAt, sentAt and safe error code (NOTIF-D06/D13/D19/D28; OWN-10.10).

## 8. Business rules and validations

| Rule ID | Rule | Evidence |
|---|---|---|
| NOTIF-BR-001 | Notification is associated with a recipient User | Schema |
| NOTIF-BR-002 | Notification title is stored as varchar(255) | Schema |
| NOTIF-BR-003 | Notification message is stored as text | Schema |
| NOTIF-BR-004 | Type must use the schema NotificationType enum if persisted as that enum | Schema |
| NOTIF-BR-005 | isRead is boolean | Schema |
| NOTIF-BR-006 | RBAC permissions are restricted by role and scope | RBAC |
| NOTIF-BR-007 | Student notification read access is own-only | RBAC |
| NOTIF-BR-008 | Finance Team, HOD, and Manager notification access is scope-limited | RBAC |
| NOTIF-BR-009 | Frontend page visibility does not replace server-side authorization | RBAC security principle |
| NOTIF-BR-010 | Event triggers, recipients and channels follow the adopted channel matrix and the catalogue drafted for Product Owner approval | NOTIF-D01/D24; OWN-10.9 |
| NOTIF-BR-011 | Target Notification is a per-recipient record with only the supplied schema fields; the legacy client object is a distinct transient shape | Target schema vs LEGACY-SPEC-REPORTED |
| NOTIF-BR-012 | Recipient identity and organizational scope must be validated server-side; client recipientId cannot grant access | RBAC / derived |
| NOTIF-BR-013 | A persistent Notification row, email delivery attempt and realtime frame are distinct outcomes; one does not prove the others succeeded | Derived from target schema and Module 18 ownership |
| NOTIF-BR-014 | Password reset tokens, access/refresh tokens, source code, hidden testcase data, and raw provider credentials must not be placed in notification content or logs | AUTH target decisions / Modules 6–7 security |
| NOTIF-BR-015 | A NotificationType enum value is a category only; it does not define event trigger, recipient, timing or channel | Target schema / source review finding |
| NOTIF-BR-016 | HOD/Manager assignment notices are in-app only; delivery failure does not roll back the assignment | OWN-7.12 |
| NOTIF-BR-017 | No WebSocket or other real-time channel in v1; inbox and unread count refresh by REST polling every 30 seconds | NOTIF-D22; OWN-1.8 |
| NOTIF-BR-018 | Production email only through Amazon SES ap-south-1 (API or SMTP endpoint), sender `no-reply@dezprox.com`, after DNS verification | OWN-10.8; OWN-12.3; OWN-12.3a |
| NOTIF-BR-019 | The inbox uses cursor ("load more") pagination: 20 per page by default, maximum 100, newest first; the UI appends the next page from the returned cursor. This is an approved exception to the platform page-number rule (OWN-7.14) (added by OWN-15.9, 2026-11-23) | NOTIF-D08; OWN-15.9 |

### Validation table

| Validation ID | Condition | Validation point | Expected behavior | User feedback |
|---|---|---|---|---|
| NOTIF-VAL-001 | Notification ID does not exist | Server on detail/update/delete | Not-found/safe response under shared policy | Exact message TBD |
| NOTIF-VAL-002 | Actor lacks Notification action permission | Server/API | Deny; no unauthorized data mutation | Generic authorization feedback per shared policy |
| NOTIF-VAL-003 | Notification belongs to another Student | Server/API | Deny/safe not-found; do not disclose details | Exact message TBD |
| NOTIF-VAL-004 | recipientId supplied by client conflicts with authenticated identity | Server/API | Do not allow scope escalation; derive/check identity | Message TBD |
| NOTIF-VAL-005 | Title exceeds 255 characters | Create/update validation | Reject; no invalid data saved | Message intent: title too long; exact copy TBD |
| NOTIF-VAL-006 | Type is outside enum | Server validation | Reject invalid type | Exact message TBD |
| NOTIF-VAL-007 | linkUrl exceeds 1024 characters | Server validation | Reject if field is submitted; exact URL validation TBD | Message TBD |
| NOTIF-VAL-008 | isRead is not a boolean | Server validation | Reject malformed state update | Message TBD |
| NOTIF-VAL-009 | URL uses unsupported/unsafe destination | Server on create | Reject: only relative same-origin paths; no javascript/data, untrusted hosts or open redirects (NOTIF-D18) | Message TBD |

## 9. Dependencies

- **Module 1 — Authentication & User Lifecycle:** authenticated user identity, active/suspended account behavior and session expiry. Approved security-email events are password changed/reset and email changed; password reset tokens are single-use and expire after 15 minutes. Invitation/activation emails are permitted (OWN-2.1; AUTH-D26/D28). Do not add notifications for MFA toggles, general role/permission changes (AUTH-D22), suspension/deactivation or new-device login.
- **Module 2 — College / Department / Section Management:** role scope and organizational context; HOD/Manager assignment changes produce in-app notices only (OWN-7.12; AUTH-D22/D33).
- **Module 3 — Subscription & Seat Management:** owns renewal reminders, invoices, payment failures and their configurable billing terms; Module 13 owns notification recipients/channels/content/delivery. Never use College/tenant IDs as email destinations.
- **Module 4 — Course & Enrollment:** adopted enrollment/withdrawal/HOD-verified completion events may produce notices; Course completion is not inferred from Lab/Assessment/Contest work.
- **Modules 6–8 — Submission/Evaluation/Labs:** Module 6/7 emit safe committed SubmissionGraded events after result persistence; Module 8 emits safe committed Lab events. Module 13 resolves recipients/channels; payloads must not include source code, Judge0 tokens, hidden testcase data or privileged diagnostics.
- **Module 9 — Assessments:** assigned academic work events; initial reminder "assessment due in 24 hours" (OWN-10.9); catalogue entry pending approval.
- **Module 10 — Groups:** Group emits domain events; Module 13 owns recipients/channels/templates; no College-wide broadcast from Group APIs (GRP-D14); scoped Group announcements (OWN-10.10).
- **Module 11 — Contests:** registration/start/cancellation/finalisation/correction events (CON-D22); initial reminder "contest starts in 1 hour" (OWN-10.9); legacy 24h reminder not adopted.
- **Module 12 — Certificates:** recipient notified on issue and revoke (CERT-D21).
- **Module 14 — Support Tickets:** created/assigned/public-reply/more-info/resolved/reopened/SLA-breached/closed events (TICKET-D16) and manual escalation notice to the higher-level owner (OWN-10.12); no comment body or internal note in payload.
- **Module 15 — Audit Logging:** owns canonical audit event names, fields, metadata allowlists, PII redaction and retention. Notification delivery logs are not a substitute for audit events. AUD-D06's strict per-event allowlist/default-deny policy is adopted and applies to every producer; the emitting module owns its exact metadata manifest. Remaining coordination concerns AUD-D07 durability, AUD-D17 event contract, AUD-D18 logging separation and notification-specific event dependencies.
- **Module 17 — Functional State Machines:** owns state transitions for identity, course, submission, contest, certificate, ticket and outbox; Module 13 consumes only committed events and does not redefine source state.
- **Module 18 — Edge Cases & Failure Handling:** owns outbox durability/replay, retries, idempotency, duplicate delivery, provider outage, dead-letter/recovery and partial failure. A Notification row and an email delivery attempt are separate outcomes; outbox is PostgreSQL-backed (OWN-1.4).

## 10. Source gaps and known conflicts

**Update (version 0.3):** the gaps below record the source position; each is resolved by the adopted NOTIF-D01–D28 decisions and OWN-1.8, 2.1, 7.12, 10.8–10.10, 12.3/12.3a, except the event catalogue content (OWN-10.9).

1. RBAC permits V/C/U for Finance/HOD/Manager within scope, but Student is V OWN and Super Admin is V/C/U/D. It does not define whether C/U refers to sending, editing, or recipient-owned records.
2. The Notification schema has recipientId, but no sender/creator field. The source does not explain whether administrative users create notifications for other users, groups, sections, or whole Colleges.
3. Page mappings list Notifications for Finance, HOD, Manager, Student, but not Super Admin. RBAC nevertheless grants Super Admin full CRUD.
4. Student Dashboard uses Notification in Page–DB Mapping v2; original Page–DB Mapping does not list Notification on Student Dashboard. This discrepancy is preserved.
5. Business Flow documents do not identify notification events or triggers.
6. No external delivery channels, preferences, delivery status, templates, retry behavior, or notification retention are documented.
7. No default isRead value or read/unread UI actions are documented.
8. No notification-to-resource URL contract or security rules are documented.
9. Historical email and WebSocket transport are not current target API/channel contracts; raw old source has not been independently inspected here.
10. Main target schema has no senderId, channel, deliveryStatus, attemptCount, deliveredAt, readAt, dismissedAt, or archivedAt fields. Do not invent them without a schema decision.
11. The NotificationType enum does not map event → type, recipient, channel or template.
12. Module 13 must reconcile durable in-app persistence with external email and realtime channels without making an external send result authoritative for the saved inbox.

## 11. Decision log

See [NOTIF decision log](./FUNCTION-SPECIFICATIONS.md#decision-log). NOTIF-D01–D28 are adopted (Baseline 2026-11-11), refined by the 16 November 2026 addendum. NOTIF-D08 inbox pagination (cursor "load more", 20 per page, maximum 100) is an approved exception to OWN-7.14 (OWN-15.9, 2026-11-23).

## 12. QA coverage and review

- [Function-level specifications](./FUNCTION-SPECIFICATIONS.md)
- [QA test cases](./QA-TEST-CASES.md)

**Readiness:** Source-first detailed draft. The target Notification fields and RBAC/page evidence are documented; historical email/WebSocket/memory-store behavior is separately labeled LEGACY-SPEC-REPORTED. NOTIF-D01–D28 are adopted and applied in version 0.3. No legacy queue, route, template, trigger, schedule, payload, persistence limitation or bug is adopted as target behavior. Remaining before implementation: Product Owner approval of the drafted notification catalogue (OWN-10.9), physical schema, API contract and QA execution.

### Review checklist
- [x] Source docs identified and reviewed.
- [x] Source facts separated from derived behavior and decisions.
- [x] RBAC and scope matrix included.
- [x] Schema fields and enum values documented.
- [x] Function inventory and function-level drafts included.
- [x] QA cases with expected outcomes included.
- [x] Source discrepancies preserved.
- [x] Product decisions resolved (NOTIF-D01–D28; OWN addendum 2026-11-16).
- [ ] Notification catalogue approved (OWN-10.9).
- [ ] Target behavior approved.


## 13. Cross-module reconciliation after Modules 1–12 adoption

**Purpose:** Establish what notification infrastructure is already constrained by the target schema and owner decisions. **Update (version 0.3):** NOTIF-D01–D28 are now adopted; open-wording below records the pre-Baseline position, and the adopted answers are in the decision log and function specifications.

### 13.1 Target schema contract already established

The target Notification is a **per-recipient inbox record** with the supplied fields only:

| Field | Source meaning | Contract boundary |
|---|---|---|
| id | Notification record identity | Server-generated |
| recipientId | User who receives this record | Derived from trusted owner-event recipient resolution; client must not select arbitrary recipients |
| title | varchar(255) | Required; length cap per versioned template rules (NOTIF-D12) |
| message | text | Safe minimal text projection; exact format/size policy open |
| type | NotificationType enum | Category: SYSTEM, ASSIGNMENT, GRADE, CONTEST, BILLING, TICKET; enum does not define trigger, recipient, template or channel |
| linkUrl | varchar(1024) | Not an authorization token; destination must reauthorize. Scheme/host allowlist remains NOTIF-D18 |
| isRead | boolean | Inbox read state only; not email/realtime delivery state |
| createdAt | timestamp | Server-generated; newest-first stable ordering (NOTIF-D08) |

The source schema does **not** contain sender/creator, channel, deliveryStatus, attemptCount, deliveredAt, readAt, dismissedAt, archivedAt, preference, template version or per-channel delivery history. The adopted target adds senderId/readAt and NotificationDelivery (NOTIF-D19/D28); physical schema belongs to the Schema Migration Register.

### 13.2 Owner-authoritative producer and consumer boundaries

| Producer / owner | Existing target contract | Notification implication | Decision boundary (pre-Baseline; now adopted — channel matrix NOTIF-D24, catalogue for approval OWN-10.9) |
|---|---|---|---|
| Module 1 — Authentication | AUTH decisions select security email events for password changed/reset and email changed; reset token is single-use and 15-minute. MFA toggle, role/scope change, suspension/deactivation and new-device email are not selected under current decisions. | Keep secure account emails separate from inbox content; never place reset tokens or credentials in a Notification record. | Adopted: security events in-app + email (NOTIF-D24); invitation emails permitted (OWN-2.1; AUTH-D26/D28); assignment notices in-app only (OWN-7.12; AUTH-D22/D33). |
| Module 3 — Billing | SUB-D12 allows configurable renewal reminders; Modules 3 owns invoice/payment/subscription facts and financial recipients. | Billing facts originate in Module 3. Resolve recipient from approved College billing contacts; do not use a College ID as an email address. | Exact reminder events, recipient/contact precedence, email/in-app policy and templates are set in the notification catalogue drafted for Product Owner approval (OWN-10.9). |
| Module 4 — Course & Enrollment | COURSE-D11–D16 define automatic eligible enrollment, idempotency and withdrawal; COURSE-D38 makes completion HOD-verified. | Do not infer Course completion from solving Problems/Labs/Assessments/Contests. Any enrollment/completion notice must be tied to the actual owner event. | Which Course events create a notification and the corresponding recipients/channels remain NOTIF choices. |
| Modules 6–7 — Submission/Evaluation | Module 7 emits SubmissionGraded after aggregate commit; Module 6/7 owns safe result data and hidden-case privacy. | A grading notification, if approved, must use only a safe committed result projection; no code, Judge0 tokens or hidden-test details. | Emitting a domain event does not by itself approve an inbox, email or realtime notice. |
| Module 8 — Labs | LAB-D28 permits Module 13 notification according to notification configuration; Module 8 owns Lab event facts. | Lab is a candidate producer; recipient is Student/authorized staff only under a named trigger. | Exact Lab triggers, recipients and channels are set in the notification catalogue drafted for Product Owner approval (OWN-10.9). |
| Module 9 — Assessments | ASMT-D31 describes safe committed lifecycle/assignment/result events, but cross-module review treats its notification integration as pending reconciliation. | Do not treat its event descriptions as a final notification catalogue without confirming Module 9/13 owner agreement. | Event-by-event triggers and result-release conditions are set in the notification catalogue drafted for Product Owner approval (OWN-10.9). |
| Module 10 — Groups | Group membership and associations are source entities; no Group notification trigger is adopted. | No broadcast on join, leave, assignment or Group edit by inference. | Group producer events/recipients require Group and NOTIF decisions. |
| Module 11 — Contests | CON-D22 (adopted: registration/start/cancellation/finalisation/correction events); legacy 24h/1h reminders are excluded from target defaults. | Do not notify for Contest state, registration, results or reminders until approved. | Contest event/recipient/channel schedule are set in the notification catalogue drafted for Product Owner approval (OWN-10.9). |
| Module 12 — Certificates | CERT-D21 (adopted: recipient notified on issue/revoke). | Do not import legacy CertificateIssued/CertificateRevoked email/socket behavior. | Certificate trigger and audience depend on approved eligibility/issuance plus NOTIF channel policy. |
| Module 14 — Support Tickets | NotificationType.TICKET exists; TICKET-D16 (adopted) lists the ticket events. | Enum presence alone does not create ticket notifications. | Ticket create/comment/assignment/escalation/status notices are set in the notification catalogue drafted for Product Owner approval (OWN-10.9). |
| Module 15 — Audit | AUD-D01–D06 establish audit governance and D06 strict per-event allowlist/default-deny metadata. AuditLog and Notification are different records. | Notification delivery success/failure must not be used as a substitute for an audit event. No secrets, tokens, raw payment payloads, source code or hidden testcase material. | Exact notification/audit event linkage and audit coverage belongs to Module 15 and the emitting owner. |
| Module 18 — Recovery | Module 18 owns shared retry, idempotency, partial failure, DLQ and replay; Module 18 decisions ERR-D01–D32 are adopted (Baseline 2026-11-11). | Persisted Notification, email attempt and realtime frame are separate outcomes. A successful frame does not prove durable inbox creation or delivery. | Queue/outbox/dedupe/ack and per-channel retry policies require architecture decisions. |

### 13.3 Page and RBAC facts vs permissions

- The source Page–DB Mapping lists Notifications for Finance Team, HOD, Manager and Student; Student Dashboard also lists Notification in v2 but not the original mapping. This page mapping is not an API permission grant.
- Source RBAC provides Super Admin V/C/U/D, Finance/HOD/Manager scoped V/C/U and Student V OWN. It does not specify whether staff C/U means compose, send, edit content, mark another recipient read or administer the inbox.
- The source mapping has no Super Admin Notifications page despite Super Admin resource CRUD in RBAC. This mismatch remains NOTIF-D20.
- Student own-record scope is source-confirmed. Staff multi-recipient access, broadcast and recipient-admin behavior are not implied by page availability.
- NOTIF-F003 read-state behavior is recipient-only (NOTIF-D06).

### 13.4 Questions existing documents could not decide (now adopted)

Before the Baselines, the main sources did not settle the following; all are now adopted (see decision log): event-to-notification triggers (D01); recipient rules (D02); enum mapping for each event (D03); meaning of staff create/update (D04); staff list/detail scope (D05); read-state permissions (D06); producer vs user-created notification model (D07); list/detail UX (D08); click/link navigation (D09); initial isRead/auto-read (D10); channels (D11); templates/localization/content (D12); delivery state/retry/failure (D13); Dashboard widget mismatch (D14); preferences/opt-out (D15); dedupe policy (D16); retention/dismiss/delete (D17); URL allowlist (D18); sender/channel/readAt/delivery schema (D19); Super Admin page/API mapping (D20); audit event linkage (D21); realtime/polling (D22); lifecycle after deactivation (D23); per-event channel policy (D24); final event envelope/durability (D25); transactional email security contract (D26); private WebSocket scope/reconnect (D27); and per-channel delivery history model (D28).

### 13.5 Readiness boundary

The target Notification row, recipient ownership, NotificationType categories, role/page source evidence and separation of inbox persistence from delivery are now reconciled. NOTIF-D01–D28 are adopted. Module 13 remains **not implementation-ready** until the notification catalogue drafted under OWN-10.9 is approved, and the physical schema, API contract and QA execution are complete.
