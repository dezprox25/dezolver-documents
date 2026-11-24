# Module 13 — Notifications QA Test Cases

**Version:** 0.3 | **Status:** Detailed QA draft; expected results updated to NOTIF-D01–D28 (Baseline 2026-11-11) and OWN-1.8, 2.1, 7.12, 10.8–10.10, 12.3/12.3a (2026-11-16)  
**Related:** [Overview](./README.md) · [Function specifications](./FUNCTION-SPECIFICATIONS.md)

> Expected results follow the adopted decisions in the [decision log](./FUNCTION-SPECIFICATIONS.md#decision-log). Event-catalogue-specific cases use the catalogue drafted for Product Owner approval (OWN-10.9).

## Test fixtures
- SUPER_ADMIN global.
- Finance-A assigned College A.
- HOD-A College A / Department A; HOD-B Department B.
- Manager-A Section A; Manager-B Section B.
- Student-A, Student-B, and Student-C in separate user/scope contexts.
- Notification-A addressed to Student-A; Notification-B addressed to Student-B; Notification-Staff addressed to a staff recipient if supported; notification records with each NotificationType.
- Test records with read/unread state and safe/unsafe/missing linkUrl.

## QA test cases

| Test ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| NOTIF-QA-001 | F001 | Student-A opens Notifications | Only recipientId=Student-A records returned | RBAC own |
| NOTIF-QA-002 | F001 | Student-A submits Student-B recipientId | Server ignores/rejects forged identity; no B records | RBAC |
| NOTIF-QA-003 | F001 | HOD-A lists notifications under authorized department | Only HOD-A's own inbox; no access to Department users' notifications (NOTIF-D05) | NOTIF-D05 |
| NOTIF-QA-004 | F001 | HOD-A requests record from Department B | Deny/safe not-found; no data leak | RBAC scope |
| NOTIF-QA-005 | F001 | Manager-A requests Section B notification | Deny/safe not-found | RBAC scope |
| NOTIF-QA-006 | F001 | Finance-A requests notification outside College A | Deny/safe not-found; staff see only their own inbox (NOTIF-D05) | NOTIF-D05 |
| NOTIF-QA-007 | F001 | Super Admin accesses authorized global notification records | Super Admin sees only own inbox; no cross-user inbox page (NOTIF-D05/D20) | NOTIF-D05/D20 |
| NOTIF-QA-008 | F001 | Unauthorized role/API requests notification list | Deny; no records returned | RBAC |
| NOTIF-QA-009 | F001 | No notifications exist for recipient | Empty state; no unrelated records | NOTIF-D08 |
| NOTIF-QA-010 | F002 | Student-A opens Notification-A | Own notification details returned | Ownership |
| NOTIF-QA-011 | F002 | Student-A opens Notification-B by guessed ID | Deny/safe not-found | Ownership |
| NOTIF-QA-012 | F002 | Staff user opens detail outside permitted scope | Safe not-found; inbox is recipient-owned (NOTIF-D05) | NOTIF-D05 |
| NOTIF-QA-013 | F002 | Notification opens while read state false | Opening detail sets isRead=true and readAt (NOTIF-D09/D10) | NOTIF-D10 |
| NOTIF-QA-014 | F002 | Notification does not exist | Safe not-found | Shared error |
| NOTIF-QA-015 | F003 | Student-A marks own notification read | Allowed; persisted isRead=true with readAt (NOTIF-D06/D10) | NOTIF-D06 |
| NOTIF-QA-016 | F003 | Student-A marks Student-B notification read | Denied; B record unchanged | Ownership |
| NOTIF-QA-017 | F003 | Student-A marks own notification unread | Allowed; isRead=false, readAt cleared (NOTIF-D10) | NOTIF-D10 |
| NOTIF-QA-018 | F003 | Staff marks recipient's read state | Denied; only the recipient changes read state (NOTIF-D06) | NOTIF-D06 |
| NOTIF-QA-019 | F003 | Client sends isRead as string or null | Reject malformed value | Schema validation |
| NOTIF-QA-020 | F003 | Request repeats same isRead value | Idempotent no-op | NOTIF-D06 |
| NOTIF-QA-021 | F003 | Notification deleted before read update | Safe not-found or dismissed state preserved; no mutation (NOTIF-D17) | Concurrency |
| NOTIF-QA-022 | F003 | Two read-state updates concurrently | Final persisted state consistent and returned (FSM-D16) | FSM-D16 |
| NOTIF-QA-023 | F004 | Super Admin creates valid notification for permitted target | No Super Admin compose page or unrestricted broadcast in v1; Super Admin-originated notices are event-generated (NOTIF-D07/D20) | NOTIF-D07/D20 |
| NOTIF-QA-024 | F004 | Finance Team creates notification for College-A recipient | Denied: FINANCE_TEAM cannot send announcements (OWN-13.17); scoped announcements are for HOD and MANAGER only (OWN-10.10); billing notices are event-generated from Module 3 | OWN-10.10; OWN-13.17 (amended by OWN-13.17, 2026-11-23) |
| NOTIF-QA-025 | F004 | HOD creates notification for Department-A target | Allowed: one scoped in-app announcement to individuals, Groups, Sections or the Department; sender/audience stored; audited (OWN-10.10; NOTIF-D04) | OWN-10.10 |
| NOTIF-QA-026 | F004 | Manager targets a Student outside permitted Section/Group | Denied; Manager may target only individuals, assigned Sections and permitted Groups (OWN-10.10) | OWN-10.10 |
| NOTIF-QA-027 | F004 | Student attempts to create notification | Deny under supplied RBAC | RBAC |
| NOTIF-QA-028 | F004 | Client forges recipientId outside actor scope | Deny; no notification row | Security |
| NOTIF-QA-029 | F004 | title exceeds 255 characters | Reject; no record | Schema |
| NOTIF-QA-030 | F004 | type not in NotificationType enum | Reject | Schema |
| NOTIF-QA-031 | F004 | linkUrl exceeds 1024 chars | Reject if URL submitted | Schema |
| NOTIF-QA-032 | F004 | Event creation retries after timeout | Dedupe on eventId+recipientId+channel; replay returns existing rows (NOTIF-D16) | NOTIF-D16 |
| NOTIF-QA-033 | F005 | Super Admin updates allowed notification fields | No editing of delivered rows; only own unsent drafts editable (NOTIF-D04) | NOTIF-D04 |
| NOTIF-QA-034 | F005 | Finance/HOD/Manager update out-of-scope notification | Deny | RBAC |
| NOTIF-QA-035 | F005 | Student attempts content update | Deny under source RBAC (V OWN only) | RBAC |
| NOTIF-QA-036 | F005 | Staff attempts to change recipientId | Rejected; recipientId immutable (NOTIF-D04/D19) | NOTIF-D04 |
| NOTIF-QA-037 | F005 | Update title/message with invalid data | Reject; record unchanged | Validation |
| NOTIF-QA-038 | F005 | Notification already read by recipient then content updated | Rejected; delivered inbox rows are never edited (NOTIF-D04) | NOTIF-D04 |
| NOTIF-QA-039 | F005 | Concurrent update | Stale update HTTP 409 on draft (FSM-D16) | FSM-D16 |
| NOTIF-QA-040 | F006 | Super Admin deletes a notification | No hard delete; Super Admin has no notification page; retention 365 days inbox / 90 days delivery detail (NOTIF-D17/D20) | NOTIF-D17/D20 |
| NOTIF-QA-041 | F006 | HOD attempts delete | Deny; RBAC does not grant HOD D | RBAC |
| NOTIF-QA-042 | F006 | Finance/Manager/Student attempts delete | Deny | RBAC |
| NOTIF-QA-043 | F006 | Delete request repeats | Repeated dismiss is idempotent (NOTIF-D06) | NOTIF-D06 |
| NOTIF-QA-044 | F006 | Delete conflicts with concurrent read/update | Dismissal recorded; read state consistent; retention unaffected (NOTIF-D17) | NOTIF-D17 |
| NOTIF-QA-045 | F007 | Notification has safe internal link | Relative same-origin link navigates; destination reauthorizes (NOTIF-D09/D18) | NOTIF-D18 |
| NOTIF-QA-046 | F007 | linkUrl is javascript/data scheme or unsafe URL | Block; do not execute | Security/D18 |
| NOTIF-QA-047 | F007 | Link points to foreign tenant resource | Destination denies access | RBAC |
| NOTIF-QA-048 | F007 | linkUrl absent | No link action shown (NOTIF-D09) | NOTIF-D09 |
| NOTIF-QA-049 | F007 | External URL is supplied | Rejected at creation; only relative same-origin paths (NOTIF-D18) | NOTIF-D18 |
| NOTIF-QA-050 | F007 | Link points to expired/removed resource | Destination/shared failure behavior | Module 18 |
| NOTIF-QA-051 | F008 | Student-A opens Dashboard | Five latest unread own notifications plus inbox link (NOTIF-D14) | NOTIF-D14 |
| NOTIF-QA-052 | F008 | Student dashboard notification widget displays Student-B item | Must not occur | Ownership |
| NOTIF-QA-053 | F008 | Dashboard unread badge/count requested | Unread count of own notifications returned (NOTIF-D14) | NOTIF-D14 |
| NOTIF-QA-054 | F008 | Dashboard refreshed after notification changes | REST polling every 30 seconds while active; no WebSocket (NOTIF-D22; OWN-1.8) | NOTIF-D22 |
| NOTIF-QA-055 | F008 | Compare original and v2 page mapping for Dashboard | Conflict resolved by NOTIF-D14 (v2 mapping: Dashboard shows notifications) | NOTIF-D14 |
| NOTIF-QA-056 | F009 | Assignment event occurs | Created only for events in the approved catalogue (OWN-10.9) to recipients resolved from active memberships (NOTIF-D01/D02) | NOTIF-D01/D02; OWN-10.9 |
| NOTIF-QA-057 | F009 | Grade event occurs | Type GRADE; recipient the Student; in-app; safe summary only (NOTIF-D03/D24) | NOTIF-D01–D03 |
| NOTIF-QA-058 | F009 | Contest event occurs | Type CONTEST; recipients resolved from participants/audience; in-app (NOTIF-D03/D24; CON-D22) | NOTIF-D01–D03 |
| NOTIF-QA-059 | F009 | Billing event occurs | Type BILLING; in-app + email to Finance/authorised contact (NOTIF-D24) | NOTIF-D24 |
| NOTIF-QA-060 | F009 | Ticket event occurs | Type TICKET; recipients per TICKET-D16; in-app; no comment body (NOTIF-D24) | NOTIF-D24 |
| NOTIF-QA-061 | F009 | Event maps to invalid enum type | Rejected; new types require a migration (NOTIF-D03) | NOTIF-D03 |
| NOTIF-QA-062 | F009 | Notification row created but email/push delivery fails | Inbox row kept; NotificationDelivery RETRYING then FAILED after bounded retries; SES email only (NOTIF-D11/D13) | NOTIF-D11/D13 |
| NOTIF-QA-063 | F009 | External delivery retries | Bounded retries; dedupe prevents duplicates (NOTIF-D13/D16) | NOTIF-D13/D16 |
| NOTIF-QA-064 | F009 | User opted out of optional announcements | Optional announcements muted; essential security/account/billing/assignment messages still delivered (NOTIF-D15) | NOTIF-D15 |
| NOTIF-QA-065 | F009 | Delivery contains sensitive academic/financial information | Allowlisted summary only; escaped variables; no sensitive data (NOTIF-D12/D26) | NOTIF-D12/D26 |

| NOTIF-QA-066 | F001/F002 | Student receives a Notification, reloads the page and signs in on a second device | Target list/detail reads persisted recipient records; do not reproduce legacy RAM-only loss on reload/device change | Target schema / LEGACY-SPEC-REPORTED |
| NOTIF-QA-067 | F001/F003 | Recipient marks a record read on Device A and opens inbox on Device B | Both clients reflect persisted isRead after refresh/reconciliation; realtime is not the source of truth | D10/D22/D27 |
| NOTIF-QA-068 | F001 | Inbox contains more than 50 records | Cursor pagination default 20, max 100; retention 365 days, not a 50-item cap (NOTIF-D08/D17) | LEGACY-SPEC-REPORTED / D08/D17 |
| NOTIF-QA-069 | F001/F002 | Client assumes the old UI's absence of REST endpoints means target inbox is only socket-driven | Persistent REST inbox per NOTIF-F001; no WebSocket in v1 (OWN-1.8) | LEGACY-SPEC-REPORTED / target schema / D08 |
| NOTIF-QA-070 | F001/F004/F009 | Socket client subscribes to another user's `user:{userId}` channel or submits a forged recipientId | No WebSocket channel in v1 (OWN-1.8); forged recipientId rejected; inbox bound to the authenticated principal (NOTIF-D05) | RBAC / D02/D05/D27 |
| NOTIF-QA-071 | F004/F009 | Same durable source event is replayed or delivered twice to the same recipient/channel | Dedupe on eventId+recipientId+channel; no duplicate rows or external side effects (NOTIF-D16) | D16/D25/D28 / Module 18 |
| NOTIF-QA-072 | F009 | Submission grading event arrives before Module 7 final result transaction commits | No grade notification until canonical SubmissionGraded is committed; operational/incomplete evaluation produces no false grade notice | Module 6/7 / D01/D25 |
| NOTIF-QA-073 | F004/F009 | Notification or email payload is built from hidden testcase inputs/outputs, source code, Judge0 token or raw diagnostics | Remove sensitive content; deliver only approved safe result summary to authorized recipient | Module 6/7 / D12/D26 |
| NOTIF-QA-074 | F009 | Worker emits SubmissionGraded while an older consumer listens for SubmissionAccepted | Target consumers use one canonical owner-approved committed event contract; do not copy the legacy event-name mismatch | LEGACY-SPEC-REPORTED / Module 6/7 / D25 |
| NOTIF-QA-075 | F009 | Lab event is emitted before Lab/LabScore transaction is committed or is replayed | Consume only safe committed Lab events; deduplicate and use Module 8's authoritative Lab score/history | Module 8 LAB-D24/D35 / D25 |
| NOTIF-QA-076 | F009 | Course enrollment/completion notice is triggered by a Problem/Lab/Contest completion rather than HOD-confirmed Course completion | Respect Module 4's adopted Course completion rule; no automatic Course completion notice from activity completion alone | Module 4 / D01/D02 |
| NOTIF-QA-077 | F009 | Assessment notice is sent based on a Module 9 event before its decisions are reviewed in the all-modules pass | Assignment notices follow the approved catalogue (OWN-10.9); initial reminder "assessment due in 24 hours" | Module 9 workflow caveat / D01–D03 |
| NOTIF-QA-078 | F009 | Contest reminder is sent 24 hours or 1 hour before start solely because legacy cron did so | Only the approved reminder "contest starts in 1 hour" (OWN-10.9); no 24-hour legacy reminder; none for cancelled Contests | LEGACY-SPEC-REPORTED / CON-D22 / D01/D11 |
| NOTIF-QA-079 | F009 | Contest start/end/extend WebSocket event is delivered to a user without approved participation/scope check | No WebSocket in v1 (OWN-1.8); recipients resolved from Module 11 participants/audience (CON-D22) | LEGACY-SPEC-REPORTED / CON-D22 / D02/D27 |
| NOTIF-QA-080 | F009 | Dunning email destination is populated from College/tenant UUID | Resolve a verified email address from Module 3's approved College billing-contact source; reject UUID/non-email destination | LEGACY-SPEC-REPORTED / Module 3 / D26 |
| NOTIF-QA-081 | F009 | Password reset request emits outbox event but no email consumer processes it | Wire the approved Module 1 password-recovery event to delivery; reset token remains single-use/15-minute and is not stored in Notification or logs | AUTH decisions / LEGACY-SPEC-REPORTED / D25–D26 |
| NOTIF-QA-082 | F009 | Email notification is sent for MFA toggle, role/scope change, suspension/deactivation or new-device login | Do not send those email events under current Module 1 approved security-notification policy; send only password changed/reset and email changed where specified | Module 1 approved decisions / D01/D26 |
| NOTIF-QA-083 | F009 | Target email delivery is assumed to use SES managed templates or old inline fallback solely because legacy worker supported both | Email goes through Amazon SES ap-south-1 (API or SMTP endpoint) with versioned allowlisted templates and sender `no-reply@dezprox.com` (OWN-10.8; OWN-12.3; NOTIF-D26); legacy template modes not copied | LEGACY-SPEC-REPORTED / D11/D12/D26 |
| NOTIF-QA-084 | F009 | Unknown email template falls back to a raw JSON dump containing variables/secrets | Unknown template fails safely or uses an approved safe fallback; never log or email raw unfiltered job payload | LEGACY-SPEC-REPORTED / AUTH / D12/D26 |
| NOTIF-QA-085 | F009 | Producer enqueues work to legacy `notification-fanout` queue with no registered worker | Dispatch only through the PostgreSQL outbox and platform worker (OWN-1.4/OWN-1.7) | LEGACY-SPEC-REPORTED / D25/D28 / Module 18 |
| NOTIF-QA-086 | F009 | Certificate issuance is assumed to emit `CertificateIssued` email/socket notice from the old Credentials pipeline | Module 12 issue/revoke events notify the recipient in-app (CERT-D21); legacy CertificateIssued email/socket not copied | LEGACY-SPEC-REPORTED / Module 12 / D01/D24 |
| NOTIF-QA-087 | F009 | WebSocket delivery succeeds but the user reloads or misses the frame | No WebSocket in v1; the persisted inbox is the record (OWN-1.8; NOTIF-D19) | LEGACY-SPEC-REPORTED / target schema / D22/D24/D27 |
| NOTIF-QA-088 | F007 | linkUrl uses javascript/data scheme, an unapproved external host, or redirects outside allowlist | Block unsafe schemes/open redirects; destination rechecks its own authorization | D18 |
| NOTIF-QA-089 | F004/F009 | Staff producer broadcasts to an entire College/Department/Section/Group using client-supplied audience IDs | Recipients re-resolved from trusted membership/scope; HOD/Manager audiences per OWN-10.10; no College-wide broadcast (NOTIF-D02/D20) | RBAC / D02/D04/D05/D25 |
| NOTIF-QA-090 | F009 | Notification row is persisted but email provider fails (or email succeeds but inbox persistence fails) | Independent per-channel NotificationDelivery outcomes; source action never rolled back (NOTIF-D13/D25) | D13/D24/D25/D28 / Module 18 |
| NOTIF-QA-091 | F004 | HOD-A sends an announcement to Section A and Group-A | Recipients resolved from active memberships, one row each; sender, audience, content and time stored; audited; in-app only | OWN-10.10; NOTIF-D21 |
| NOTIF-QA-092 | F004 | Manager-A sends an announcement to Section B (not assigned) | Denied; no rows | OWN-10.10 |
| NOTIF-QA-093 | F004/F009 | HOD replaced for Department A; Manager assigned to Section A | In-app notices only, no email; a delivery failure does not roll back the assignment | OWN-7.12 |
| NOTIF-QA-094 | F009 | SES rejects an email, then retries are exhausted | Delivery PENDING → RETRYING → FAILED; SENT recorded only after SES acceptance; bounce/complaint processed | NOTIF-D13; OWN-10.8 |
| NOTIF-QA-095 | F009 | Invitation email for a new INVITED user | Sent through SES with sender `no-reply@dezprox.com`; activation link never logged or stored in an inbox row | OWN-2.1; OWN-12.3/12.3a |
| NOTIF-QA-096 | F009 | Email sending is attempted in production before SES domain DNS verification is complete | Blocked; no production email | OWN-10.8 |
| NOTIF-QA-097 | F009 | Contest scheduled; one hour before start; Contest then cancelled for a second run | One "contest starts in 1 hour" reminder per participant; none for the cancelled Contest; no duplicates | OWN-10.9 |
| NOTIF-QA-098 | F001/F008 | Client keeps the inbox open for 5 minutes | Inbox/unread refreshed by REST polling every 30 seconds; no WebSocket connection is opened | NOTIF-D22; OWN-1.8 |
| NOTIF-QA-099 | F004 | Student mutes optional announcements, then a security notice and an announcement are generated | Security notice delivered; announcement suppressed for that Student | NOTIF-D15 |
| NOTIF-QA-100 | F001 | Recipient with 45 notifications opens the inbox without a page size, then selects "load more" twice | First response returns the 20 newest and a next cursor; each "load more" appends the next page from the cursor (20, then 5) without duplicates or gaps; no page-number navigation; the cursor never exposes another recipient's rows | NOTIF-D08; OWN-15.9 (added by OWN-15.9, 2026-11-23) |
| NOTIF-QA-101 | F001 | Client requests an inbox page size of 101 or more, or a malformed cursor | HTTP 400 (ERR-D02); never more than 100 rows served; the inbox does not fall back to OWN-7.14 page numbers | NOTIF-D08; OWN-15.9 (added by OWN-15.9, 2026-11-23) |

## Coverage summary
101 tests cover:
- recipient/role/scope access;
- notification detail and read state;
- creation, update, delete permissions;
- schema validation;
- URL/link safety and destination authorization;
- Student Dashboard source discrepancy;
- event triggers, recipients, delivery channels, retry, and privacy decisions;
- target persistence vs legacy memory-only behavior, email/SES, WebSocket, outbox/fanout, event-owner alignment, identity security, billing recipient and cross-channel partial-failure regression.

NOTIF-QA-066–090 are target-vs-legacy and cross-module regression cases. NOTIF-QA-091–099 (added in version 0.3) cover OWN-1.8, OWN-2.1, OWN-7.12, OWN-10.8–10.10, OWN-12.3 and NOTIF-D15. NOTIF-QA-100–101 cover the approved inbox pagination exception (OWN-15.9, 2026-11-23). 101 cases in total. Test cases are defined only; they have not been executed.
