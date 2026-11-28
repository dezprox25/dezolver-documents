# DEZOLVER — Product Decision Baseline (11 November 2026)

**Status:** Product Owner v1 selections recorded in response to the 11 November review request.  
**Extended / superseded:** this baseline is extended and, where stated, superseded by [PRODUCT-DECISION-BASELINE-2026-11-16.md](PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN decisions). Where the two disagree, the 2026-11-16 addendum wins (OWN-1.12).  
**Coverage:** All **218 previously open/deferred decision IDs** in Modules 10–18, plus the newly identified **AUD-D21 outcome-field resolution** (219 decision rows addressed in this record).  
**Boundary:** These are selected product defaults, not evidence of implementation. Source extracts in `docs/source-text/` remain evidence and are not rewritten. Physical schema, migrations, runtime controls, legal/security review and QA execution remain gated.

## Platform-wide rules

- PostgreSQL is authoritative for business state, idempotency, durable outbox, audit and submission queue intent. Redis is cache/rate-limit/coordination only, never the sole durable store.
- A source mutation and its outbox record commit in one transaction. Consumers deduplicate by eventId and acknowledge after their transaction commits.
- Domain modules own business rules. M17 owns shared transition mechanics, M18 reliability/recovery, M13 notification delivery and M15 audit contracts.
- Authorization is derived server-side from global User, active Membership, role, resource scope and ownership. Client-supplied role/tenant/scope never grants access.
- Persist UTC timestamps; use College IANA timezone for local scheduling/display (default Asia/Kolkata).
- Preserve academic, financial, support, audit and credential history. Archive/revoke/supersede; no hard delete.
- Module 2 already has ORG-D01–ORG-D42 adopted in its owner file. Those decisions are retained, not reopened.

## Module 10 — Groups (17 decisions)

| ID | Selected v1 decision |
|---|---|
| GRP-D01 | SUPER_ADMIN global; HOD manages Groups in assigned Department; Manager only in explicit assigned Section/Group; Student own membership. |
| GRP-D02 | Group deletion is archive/deactivation; preserve history and block new joins/assignments. |
| GRP-D03 | Add GroupManager assignment linked to Group, Manager membership and Section with status/effective dates; never infer from creator/member records. |
| GRP-D04 | Student sees only active Groups they belong to; joining requires invite code; no public/College-wide directory. |
| GRP-D05 | Active Group name unique case-insensitively within Department after trim/normalization; archived name reusable. |
| GRP-D06 | Student may join multiple Groups within same College/Department; one active membership per Student/Group; no cross-College membership. |
| GRP-D07 | Student may leave; scoped HOD/Manager may remove; preserve submissions, scores and started attempts. |
| GRP-D08 | Random 20-character invitation code, 30-day expiry, hash-only storage, rotation invalidates prior code; join is rate-limited/idempotent. |
| GRP-D09 | Group-to-Lab/Contest/CourseProblem links unique; do not unlink after activity starts except audited SUPER_ADMIN correction preserving history. |
| GRP-D10 | GroupCourseProblem is association only; creates no CourseEnrollment and grants no extra Problem visibility. |
| GRP-D11 | Assessment.groupId targets eligible Students; Assessment attempts/scores remain individual; no team attempt in v1. |
| GRP-D12 | Finance gets College-scoped Group metadata/counts only; no member list, invite code, academic detail or writes. |
| GRP-D13 | No Group capacity limit in v1. |
| GRP-D14 | Group emits domain events; M13 owns recipients/channels/templates; no direct email/College-wide broadcast from Group APIs. |
| GRP-D15 | Audit Group changes, Manager assignments, invite lifecycle, membership join/leave/remove and activity-link changes. |
| GRP-D16 | Manager Group creation requires active explicit GroupManager/Section assignment and is limited to that Section. |
| GRP-D17 | GroupMember is historical ACTIVE/LEFT/REMOVED with joinedAt/endedAt and actor/reason; rejoin creates a new row; only one active row. |

## Module 11 — Contests (28 decisions)

| ID | Selected v1 decision |
|---|---|
| CON-D01 | College-owned Contest targets College, Department or explicit Sections; add explicit audience relations; no cross-College Contest. |
| CON-D02 | Manager may draft/create/update in assigned Section only; cannot publish/cancel/archive/reopen/delete. HOD manages within Department. **Superseded 28 Nov 2026 by OWN-16.40:** a Manager manages Contests for their own Sections like the HOD (publish, cancel, archive, reopen, finalise); no hard delete for anyone (CON-D20). |
| CON-D03 | Finance has no Contest API/page or participant/academic visibility; billing stays in M3. |
| CON-D04 | Canonical status DRAFT/UPCOMING/LIVE/ENDED/CANCELLED/ARCHIVED; remove redundant isActive; scheduler authoritative. |
| CON-D05 | Persist schedules UTC; start inclusive/end exclusive; College timezone for input/display; late jobs reconcile from timestamps. |
| CON-D06 | Eligible Students see rules/schedule before start; Problem statement appears at start; hidden testcases/private execution never exposed. |
| CON-D07 | Student self-registration only; no staff-created participants or bulk registration in v1. |
| CON-D08 | Eligibility requires ACTIVE Student, ACTIVE organizational ancestors, active audience membership, M3 entitlement and optional exact academicBatch match. |
| CON-D09 | Contest participation/scoring are individual; GroupContest is targeting only, not team submission/scoring. |
| CON-D10 | No capacity limit; unique Contest/Student participant; unregister only before start; immutable participation after start. |
| CON-D11 | Publish pins ordered ProblemVersion per ContestProblem; live Contest never silently adopts later Problem edits. |
| CON-D12 | Reuse CodeSubmission with context=CONTEST and contextId=Contest.id; no separate ContestSubmission. |
| CON-D13 | Use M6 limits: 10 accepted submissions/minute and 2 in-flight per Student; no extra attempt cap; reject at/after end. |
| CON-D14 | CPU/memory limits from pinned ProblemVersion/deployment ceiling; Contest wall-clock window is separate from Judge0 CPU time. |
| CON-D15 | Problem score = pointsWeight × evaluationPercent / 100, rounded to 2 decimals; incomplete operational runs are not wrong answers/zero. |
| CON-D16 | No ICPC wrong-attempt penalty in v1; penaltyTime unused; wrong attempts do not reduce score. |
| CON-D17 | Finalize after end and terminal evaluation of accepted in-window runs; rejudge recomputes; manual correction SUPER_ADMIN-only, reason/audit required. |
| CON-D18 | LIVE leaderboard is labelled provisional; final standings only after finalization; no global cross-Contest leaderboard. |
| CON-D19 | Rank by score descending, then time final score first achieved; exact ties share competition rank (1,1,3). |
| CON-D20 | HOD/SUPER_ADMIN may cancel before/during LIVE with reason; no hard delete, reopen or schedule change after LIVE. |
| CON-D21 | Snapshot eligible membership at registration; later Group/assignment changes do not rewrite participant snapshot or results. |
| CON-D22 | Emit registration/start/cancellation/finalization/correction events; M13 notices, M15 audits, M18 recovers. |
| CON-D23 | Enforce unique Contest/Problem association/order, Contest/Student participant, Contest/Group link and result keys; validate scope transactionally. |
| CON-D24 | Apply M7 hidden-case masking; expose only authorized aggregate score/rank and visible feedback. |
| CON-D25 | No automatic Contest certificate; M12 may issue after final standings and its own eligibility/manual authorization. |
| CON-D26 | Contest entry free-only; no fee/payment/refund/gateway coupling in v1. |
| CON-D27 | No platform ELO in v1; ContestScoreRank is per Contest; later rating needs a separate M16 decision. |
| CON-D28 | REST polling authoritative: 3-second initial refresh, backoff to 10 seconds; no WebSocket leaderboard in v1. |

## Module 12 — Certificates (28 decisions)

| ID | Selected v1 decision |
|---|---|
| CERT-D01 | Eligible sources Course and Contest only; Course requires HOD-verified completion, Contest finalized standings; Lab/Assessment/Roadmap alone do not qualify. |
| CERT-D02 | Manual issuance by authorized HOD/SUPER_ADMIN; no automatic issuance worker in v1. |
| CERT-D03 | SUPER_ADMIN global issue/revoke; HOD scoped issue/revoke; Student/Finance cannot issue/revoke. |
| CERT-D04 | HOD may manage templates and issue eligible certificates within scope; template management and issuance are separate audited actions. |
| CERT-D05 | Validate Student, source and template College ownership; HOD restricted to College+Department. |
| CERT-D06 | Manager has no Certificate admin/list page; Student sees own; HOD sees scoped templates/issuances. |
| CERT-D07 | Template title required, trimmed, 3–120 chars, case-insensitive unique among non-archived templates per College. |
| CERT-D08 | Strict HTML tag/attribute allowlist; reject scripts, handlers, iframe/object/embed, executable SVG, forms and remote loads. |
| CERT-D09 | stylesConfig uses versioned JSON schema for supported typography/spacing/borders/colors; reject arbitrary CSS/imports/URLs. |
| CERT-D10 | Allow only studentName, collegeName, courseTitle, contestTitle, issuedAt and certificateCode; resolve server-side and HTML-escape. |
| CERT-D11 | Preview uses synthetic fixture data only; never real Student data or real credential issuance. |
| CERT-D12 | Exactly one of courseId or contestId must be set (XOR). |
| CERT-D13 | Idempotent per Student/source/template version; duplicate returns existing; reissue creates new record and supersedes/revokes old with lineage. |
| CERT-D14 | Snapshot published template version, sanitized HTML and styles at issuance; later edits do not affect existing credentials. |
| CERT-D15 | Generate PDF server-side/private storage; download authenticated or short-lived signed URL; QR points to verification route, not object URL. |
| CERT-D16 | Cryptographically random 26-character Base32 verification code with DB uniqueness; never expose Student IDs. |
| CERT-D17 | Rate-limited public verification returns validity, title, masked recipient, institution, source title and issue date only; no directory/search. |
| CERT-D18 | Status ISSUED/REVOKED/EXPIRED; revocation reason/actor/time required; no automatic expiry absent source policy. |
| CERT-D19 | Referenced templates cannot hard-delete; archive and preserve template versions/artifact lineage. |
| CERT-D20 | Course/Contest owner decides completion/finalization; no Path/Room/legacy Event inference. |
| CERT-D21 | Audit template publish/archive, issue/reissue/revoke and revoked-code verification; M13 notifies recipient on issue/revoke. |
| CERT-D22 | User/College deactivation blocks login/new issue but does not erase issued credential or verification history. |
| CERT-D23 | HOD edits own/created templates in assigned Department; another HOD's template requires SUPER_ADMIN. |
| CERT-D24 | SUPER_ADMIN has global support access; raw credential changes audited. |
| CERT-D25 | Pages limited to HOD Certificate Templates and Student My Certificates; verification is a narrow public endpoint, no public directory. |
| CERT-D26 | PDF/QR async via outbox; retry transient failures up to 3 times; status stays PENDING/FAILED until artifact stored; scoped HOD/SUPER_ADMIN may retry. |
| CERT-D27 | CertificateTemplate status DRAFT/PUBLISHED/ARCHIVED; only PUBLISHED issues; publish creates immutable version; no active Boolean alias. |
| CERT-D28 | Target sources Course/Contest only; add status, issuer/revocation and template snapshot; no legacy Path/Room/Event/privacy fields. |

## Module 13 — Notifications (28 decisions)

| ID | Selected v1 decision |
|---|---|
| NOTIF-D01 | Notify approved security/account, billing/payment/seat, enrollment, assigned academic work, Contest, ticket and certificate events; source module owns trigger. |
| NOTIF-D02 | Recipients derive from authoritative target and active memberships; no broad College broadcast by default. |
| NOTIF-D03 | Map events to existing NotificationType; new values require migration; human text comes from versioned templates. |
| NOTIF-D04 | Staff Create sends one targeted scoped in-app message; Update edits own unsent draft only; no editing delivered inbox row. |
| NOTIF-D05 | Inbox/detail recipient-owned only; staff do not get cross-user inbox access from Department/Section authority. |
| NOTIF-D06 | Only recipient marks read/unread/dismiss; admins cannot mutate another user's read state. |
| NOTIF-D07 | Event-generated notifications plus scoped targeted staff messages; no anonymous creation. |
| NOTIF-D08 | Newest-first stable ordering; cursor pagination default 20/max 100; unread/type filters and explicit loading/empty/error states. |
| NOTIF-D09 | Opening marks read; linkUrl is server-generated same-origin route and destination reauthorizes. |
| NOTIF-D10 | isRead false by default; opening/detail sets readAt; recipient may mark unread; list/hover do not mutate. |
| NOTIF-D11 | In-app default; security/critical billing also email; no SMS/browser push in v1. |
| NOTIF-D12 | Versioned server templates, English v1, plain-text fallback, escaped variables and length caps. |
| NOTIF-D13 | Persist per-channel PENDING/SENT/RETRYING/FAILED and attempt history; bounded retries; SENT only after provider acceptance. |
| NOTIF-D14 | Student Dashboard shows five latest unread plus inbox link per Page–DB v2; no standalone Super Admin notification page. |
| NOTIF-D15 | Preferences can mute optional announcements only; essential security/account/billing/assignment messages cannot be disabled. |
| NOTIF-D16 | Dedupe on eventId+recipientId+channel; same payload replays existing, changed payload conflicts/alerts. |
| NOTIF-D17 | Inbox retention 365 days; delivery attempt detail 90 days; legal hold/source policy may extend. |
| NOTIF-D18 | linkUrl permits relative same-origin paths only; reject javascript/data, untrusted hosts and open redirects. |
| NOTIF-D19 | Notification remains inbox row; add NotificationDelivery for channel/status/attempt/provider/safe error/times; add senderId/readAt as required. |
| NOTIF-D20 | No standalone Super Admin page or unrestricted broadcast UI in v1. |
| NOTIF-D21 | Audit privileged sends, recipient/template/policy changes; routine read/unread is not audited by default. |
| NOTIF-D22 | REST inbox/unread polling every 30 seconds while active; no WebSocket in v1. |
| NOTIF-D23 | Inactive users receive no new delivery; preserve history; restore only with active User and membership. |
| NOTIF-D24 | Channel matrix: academic/product in-app; security in-app+email; billing in-app+email to Finance/authorized contact; optional announcements in-app. |
| NOTIF-D25 | Source transaction commits versioned outbox event; M13 consumes idempotently and creates Notification/Delivery transactionally. |
| NOTIF-D26 | Email recipient from verified User/contact; allowlisted versioned template, approved sender/reply-to and escaped variables; no arbitrary producer HTML/secrets. |
| NOTIF-D27 | No real-time channel in v1; future channel private/authenticated per recipient and recoverable from persisted inbox. |
| NOTIF-D28 | NotificationDelivery stores channel/provider reference/status/attempt count/nextRetryAt/sentAt/safe error code. |

## Module 14 — Support Tickets (23 decisions)

| ID | Selected v1 decision |
|---|---|
| TICKET-D01 | OPEN → IN_PROGRESS ↔ WAITING_FOR_REQUESTER → RESOLVED → CLOSED; requester may reopen within 7 calendar days, otherwise new linked ticket. |
| TICKET-D02 | Subject 5–160 chars, description 20–10,000 chars, category/priority required; default NORMAL/OPEN; requester/College from active membership. |
| TICKET-D03 | Active user may create own ticket; staff may create for another user only within scope and with requester identity. |
| TICKET-D04 | Requester may reply/close/reopen; cannot change category/priority/assignee/resolve; description edit only before first staff reply and within 15 minutes. |
| TICKET-D05 | Requester own tickets; SUPER_ADMIN global; Finance billing tickets in College; HOD Department; Manager Section. |
| TICKET-D06 | SUPER_ADMIN assigns globally; HOD within Department; Finance billing tickets within College; Manager cannot assign/transfer. |
| TICKET-D07 | PUBLIC/INTERNAL comments; requester sees PUBLIC only; internal notes never appear in public API/email/notifications. |
| TICKET-D08 | Categories GENERAL/ACCOUNT/BILLING/ACADEMIC/BUG/FEATURE_REQUEST; priority LOW/NORMAL/HIGH/URGENT; requester chooses LOW/NORMAL. |
| TICKET-D09 | More-info sets WAITING_FOR_REQUESTER; requester reply returns to IN_PROGRESS if assigned else OPEN; SLA pauses. |
| TICKET-D10 | RESOLVED means staff work complete; CLOSED means requester confirms or 7-day auto-close; separate resolvedAt/closedAt. |
| TICKET-D11 | One reopen within 7 days; later/second reopen creates linked ticket; history retained. |
| TICKET-D12 | Support calendar Asia/Kolkata Mon–Fri 09:00–18:00; first response URGENT 1h, HIGH 4h, NORMAL 1 business day, LOW 2 business days; overdue escalates HOD/SUPER_ADMIN. |
| TICKET-D13 | HOD Ticket Verification is scoped verification of resolved Department ACADEMIC tickets; record verifier/time/outcome; does not close for requester. |
| TICKET-D14 | Help & Support scoped list/create; My Tickets requester-only; staff queues are scoped; PUBLIC/INTERNAL comment projection. |
| TICKET-D15 | Max 5 attachments/comment, 10 MiB each, PDF/PNG/JPEG/TXT only; private storage, malware scan, short-lived access URL. |
| TICKET-D16 | Emit created/assigned/public-reply/more-info/resolved/reopened/SLA-breached/closed events; M13 handles recipient/channel; no comment body in payload. |
| TICKET-D17 | Audit create/assignment/priority/category/internal-note/transition/verification/attachment-access; use M15 retention. |
| TICKET-D18 | Measure first response and resolution separately; pause only in WAITING_FOR_REQUESTER or outside support hours. |
| TICKET-D19 | No hard delete; closed tickets archive after 3 years unless legal hold/owner policy extends. |
| TICKET-D20 | Comments immutable after 5 minutes; corrections are new linked comments; changes append actor/time history; no hard delete. |
| TICKET-D21 | Finance billing in College; HOD Department; Manager Section; Student own; mask internal content by role. |
| TICKET-D22 | Add ticketNumber, Department/Section scope, status/change history, assignment history, SLA timestamps, comment.updatedAt and private attachment entity. |
| TICKET-D23 | Idempotency for create/reply/assignment with request fingerprint, unique reservation and optimistic version; 409 conflicts; replay creates no duplicate. |

## Module 15 — Audit Logging (AUD-D07–D21)

| ID | Selected v1 decision |
|---|---|
| AUD-D07 | AuditOutbox commits in same PostgreSQL transaction as each audit-required mutation; failure to persist required outbox fails the business transaction closed. |
| AUD-D08 | UUID eventId unique; same ID/same canonical payload hash is idempotent; same ID/different payload is rejected, quarantined and alerted. |
| AUD-D09 | AuditLog append-only; app roles INSERT/SELECT only; DB grants/trigger deny UPDATE/DELETE; SHA-256 canonical event hash and daily signed Object-Lock manifest; KMS keys. |
| AUD-D10 | Default retention 3 years; legal hold suspends purge; owner/legal rules may extend; purge privileged, dual-approved and audited; signed checkpoints 7 years. |
| AUD-D11 | No self-service export; optional SUPER_ADMIN forensic export is audited, redacted and scope/date-limited with immutable export record. |
| AUD-D12 | Filters time, actor, action/eventType, target type/ID, outcome; cursor pagination default 50/max 100; scope before pagination. |
| AUD-D13 | Action namespaces auth/identity/org/billing/course/problem/submission/evaluation/lab/assessment/contest/group/ticket/certificate/notification; owners maintain catalogue/version. |
| AUD-D14 | Dashboard shows 10 newest scoped rows; SUPER_ADMIN global, staff target-resource scoped; manual refresh and 60-second freshness. |
| AUD-D15 | IP only from trusted proxy chain, normalized/encrypted; user-agent max 500 chars; restricted access and AUD-D10 retention. |
| AUD-D16 | SUPER_ADMIN sees full allowlisted DTO; Finance/HOD/Manager see actor/action/target/time/outcome plus safe approved metadata; Student no Audit Logs permission. |
| AUD-D17 | Event envelope eventId/eventType/schemaVersion/occurredAt/actor/optional subject/target/target-scope/outcome/correlationId/allowlisted metadata; persist eventId/type/version/outcome/correlationId; no subjectId/tenantId column. |
| AUD-D18 | Audit stores attributable business/security actions; logs/metrics/traces store diagnostics; never log secrets, source code, raw requests or hidden tests. |
| AUD-D19 | Impersonation retains actual admin as actor and impersonated person as subject context; correlationId/session reference links start/action/end; session ref is allowlisted metadata. |
| AUD-D20 | Audit sensitive raw-detail reads, forensic export, audit-policy changes and immutable checkpoint access; do not recursively log routine list/filter views in v1. |
| AUD-D21 | Add required dedicated AuditLog.outcome enum SUCCESS/FAILURE/DENIED/ERROR. It resolves RBAC Result/Status; it is not free text/metadata and supersedes the earlier no-outcome-column assumption in AUD-D01. |

## Module 16 — Student Analytics (23 decisions)

| ID | Selected v1 decision |
|---|---|
| ANA-D01 | Analytics scopes personal/Section/Department/College; no public global analytics; every metric has source/formula. |
| ANA-D02 | Student own; Manager assigned Section; HOD assigned Department; Finance billing metrics only; SUPER_ADMIN platform aggregates with personal detail protected. |
| ANA-D03 | No Faculty/Instructor role; use HOD/Manager. |
| ANA-D04 | Progress states NOT_STARTED/IN_PROGRESS/COMPLETED/SKIPPED; only required COMPLETED counts; SKIPPED never counts; enforce prerequisites. |
| ANA-D05 | Roadmap progress does not grant Certificate; M12 eligible sources remain Course/Contest. |
| ANA-D06 | Roadmap cannot publish with zero required steps; draft zero-step shows Not configured, never 100%. |
| ANA-D07 | Step writes synchronous/authoritative in PostgreSQL; aggregate recompute idempotently via outbox; UI freshness target 5 minutes. |
| ANA-D08 | Dashboard KPIs active Students/Sections, published Problems, accepted submissions, completed Labs, finalized Assessment results; define scope/period/source/formula/updatedAt; no mocks. |
| ANA-D09 | Assessment analytics use finalized AssessmentAttempt/SubmissionRun only; incomplete operational failures excluded from score/pass-rate. |
| ANA-D10 | Contest analytics show registration/participation/final standings only after M11 release; no attendance without source. |
| ANA-D11 | Cohort = College+Department+Section+academicBatch; HOD Department, Manager Section; no Faculty cohort. |
| ANA-D12 | Leaderboard is ContestScoreRank per Contest, visibility per M11; no global Student leaderboard. |
| ANA-D13 | No ELO/platform rating v1; do not import legacy 1200/K=32/floor. |
| ANA-D14 | Aggregate recompute by idempotent eventId+source version; no rating consumer v1; corrected Contest results trigger recompute. |
| ANA-D15 | PostgreSQL aggregates/materialized summaries first; no OLAP; cache never source of truth; enforce limits/pagination. |
| ANA-D16 | Suppress cohort comparisons below 10 Students; Student detail self-only; staff views scope-limited. |
| ANA-D17 | No CSV/XLSX export v1 until permission/audit/rate-limit/redaction design. |
| ANA-D18 | Follow source academic-record retention; derived aggregates rebuild/remove with source corrections; no independent raw PII copy. |
| ANA-D19 | Monitor freshness/outbox lag/recompute failures/source completeness/query latency; alert freshness over 5 minutes. |
| ANA-D20 | Version metric formulas; preserve formula version for historical outputs; no silent rewrite of published reports. |
| ANA-D21 | Dashboard states loading/empty/stale/unavailable/forbidden/error; server values only, no mock fallback. |
| ANA-D22 | Consume shared versioned envelope/outbox with eventId dedupe/checkpoint; domain owner remains source of truth. |
| ANA-D23 | Add target Roadmap/RoadmapStep/StudentRoadmap/RoadmapStepProgress; new models, not legacy Path/Room aliases; HOD/SUPER_ADMIN scoped authoring. |

## Module 17 — Functional State Machines (25 decisions)

| ID | Selected v1 decision |
|---|---|
| FSM-D01 | Domain status enums canonical; legacy aliases only through explicit versioned migration. |
| FSM-D02 | Every transition declares role/permission/membership scope/preconditions/side effects; backend validates transactionally. |
| FSM-D03 | College and Subscription statuses independent; SUSPENDED reversible, DEACTIVATED blocked until SUPER_ADMIN reactivates, ARCHIVED read-only/restorable; child states unchanged; access requires active ancestors. |
| FSM-D04 | Contest schedule UTC/server-authoritative; UPCOMING→LIVE at startsAt, LIVE→ENDED at endsAt; cancel/archive explicit. |
| FSM-D05 | Registration only inside configured window while eligible; no payment transition v1. |
| FSM-D06 | ProcessingStatus separate from JudgeVerdict; only complete evaluation yields final score/verdict; operational failure never WA/zero; rejudge creates immutable run, no new attempt. |
| FSM-D07 | Roadmap rules follow ANA-D04–D06; skipped is not completed, zero-required-step Roadmap cannot publish, no auto-certificate. |
| FSM-D08 | User status INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; invite single-use/7-day expiry; only ACTIVE authenticates; Membership separate. |
| FSM-D09 | Subscription/payment follows M3/provider authority; PENDING not ACTIVE; webhook duplicates/out-of-order idempotent; refund compensating record. |
| FSM-D10 | Owner controls draft/publish/archive; publish immutable revision; edits create new draft; archive blocks new assignments, retains history. |
| FSM-D11 | Problem/Assessment publish freezes immutable revision; attempts pin it; active attempts unaffected by later edits. |
| FSM-D12 | Certificate ISSUED/REVOKED/EXPIRED; revoke actor/reason/time; reissue links superseded; no hard delete. |
| FSM-D13 | No date-coded platform launch phase; emergency disable/rollback audited with separation of duties. |
| FSM-D14 | Outbox PENDING/PROCESSING/RETRY/DELIVERED/DEAD_LETTER with lease/bounded retry; replay authorized, reasoned and audited. |
| FSM-D15 | Same-DB mutation+outbox atomic; external side effects post-commit/idempotent; domain owns compensation; no distributed 2PC. |
| FSM-D16 | Transactions/FK/unique/optimistic version; stale write 409; no last-write-wins for lifecycle. |
| FSM-D17 | Transitions map owner events/audit/notification; required audit durable before success; notification async. |
| FSM-D18 | Parent status affects effective access, not child state; restore only active descendants. |
| FSM-D19 | Store UTC; schedule by College IANA timezone/DST; default Asia/Kolkata; late jobs reconcile. |
| FSM-D20 | Append-only state history entity/prior/new/actor/reason/time/correlationId/eventId; correction is new transition. |
| FSM-D21 | UI reflects persisted state; no optimistic terminal display; stale conflict refreshes and explains. |
| FSM-D22 | Domain owns semantics/permissions; M17 transition mechanics; M18 recovery; M13 notices; M15 audit. |
| FSM-D23 | One canonical lifecycle status; remove redundant isActive; processing status remains distinct from verdict. |
| FSM-D24 | v1 state machines limited to documented identity/org/billing/enrollment/problem/submission/lab/assessment/contest/group/certificate/ticket/notification/outbox entities; no undocumented LaunchPhase/legacy Path state. |
| FSM-D25 | Legacy state migration specifies old/new/transform/backfill/quarantine; unknown values quarantined/read-only, never coerced ACTIVE/COMPLETED. |

## Module 18 — Edge Cases & Failure Handling (32 decisions)

| ID | Selected v1 decision |
|---|---|
| ERR-D01 | Safe error envelope code/message/requestId/allowlisted details; no stack/SQL/provider payload/secrets. |
| ERR-D02 | HTTP: 400 malformed, 401 unauthenticated, 403 in-scope denied, 404 unknown/out-of-scope, 409 conflict/idempotency/stale, 413 size, 422 domain, 429 quota, 502 provider, 503 dependency, 504 timeout. |
| ERR-D03 | Stable safe client errors; diagnostic cause server-only/redacted/correlated; never disclose user existence/hidden data. |
| ERR-D04 | Validate or generate UUID X-Request-Id; propagate request/correlation IDs through HTTP/outbox/worker/Judge0/callback; eventId/runId separate. |
| ERR-D05 | Idempotency-Key required for side-effecting create/submit/payment/issue/reply; 16–128 printable ASCII; scope principal+membership+route+context. |
| ERR-D06 | General idempotency 24h; submission follows SUBMIT-D10; replay excludes secrets/tokens/passwords. |
| ERR-D07 | Same key/fingerprint replays committed response; changed payload 409; pre-commit transient failure releases; post-commit timeout retains. |
| ERR-D08 | Redis outage feature-specific; auth/submission controls fail closed if no safe DB fallback; cache falls back to DB; durable queue/audit/idempotency use PostgreSQL. |
| ERR-D09 | Redis reconnect exponential+jitter 1–30 sec, bounded and observable; liveness up, readiness gates required dependencies. |
| ERR-D10 | Layered token-bucket/fixed-window by IP/principal/membership/tenant/route; AUTH/SUBMIT own exact limits. |
| ERR-D11 | Quotas from M3 entitlement snapshot; login M1, submission M6; 429+Retry-After; unknown/expired paid entitlement denied. |
| ERR-D12 | Weighted fair queue per College, equal baseline; plan weight may raise quota but cannot starve; missing tenant rejected. |
| ERR-D13 | Retry transient outbox errors max 8, exponential+jitter max 15 minutes; ack after consumer commit; permanent/unknown quarantine/DLQ. |
| ERR-D14 | Durable DLQ stores eventId/hash/attempts/safe error/timestamps for 90 days; replay authorized/reasoned/audited; preserve event identity. |
| ERR-D15 | Judge0 uses SUBMIT-D11/12; email timeout 10 sec async retry; payment timeout 15 sec/webhook reconcile; circuit opens after 5 failures/30 sec, 30 sec hold, one probe. |
| ERR-D16 | DB pool budgeted against PostgreSQL max connections/worker count; explicit pool/timeouts; no unlimited client pools. |
| ERR-D17 | /health/live and /health/ready; public status only; dependency detail internal; optional outage may be DEGRADED. |
| ERR-D18 | Frontend refresh single-flight; queue/settle waiters; retry once after refresh; never retry non-idempotent write without same key. |
| ERR-D19 | Logs/metrics/traces carry request/correlation/actor scope/safe error; exclude passwords/tokens/source/hidden tests/payment payload/internal notes. |
| ERR-D20 | Same-DB effects transaction+outbox; external provider saga/reconciliation/idempotent command/compensation; no distributed 2PC. |
| ERR-D21 | Delivered outbox archives after 30 days; DLQ 90 days unless held; source records follow own retention. |
| ERR-D22 | Unknown route 404; known disabled/not built capability 501; UI cannot represent unavailable actions as working. |
| ERR-D23 | API prefix /api/v1; additive fields backward-compatible; breaking change /v2/migration; never repurpose field semantics. |
| ERR-D24 | Maintenance controls SUPER_ADMIN/Ops, reason-required, auto-expire/audited; read-only preferred; never bypass auth/scope/audit/billing. |
| ERR-D25 | Reserve idempotency atomically with unique DB key over principal/membership/route/context/key; fingerprint/status; duplicates wait/replay; changed payload 409. |
| ERR-D26 | DB outage blocks writes 503; Redis bypass only cache; Judge0 outage leaves committed runs queued/accepted; email retries; payment awaits provider/webhook. |
| ERR-D27 | M3 entitlement is canonical; null/unknown subscription denies paid features; explicit free/demo entitlement required. |
| ERR-D28 | Worker fairness renewable 30-sec lease and College weight; over-cap jobs released; expired lease recovers; missing College quarantined. |
| ERR-D29 | Dispatcher FOR UPDATE SKIP LOCKED + lease; per-consumer dedupe; unknown event quarantine; ack post-commit; ordering per aggregate only if declared. |
| ERR-D30 | DLQ original payload/hash/provenance immutable; replay is audited command referencing original eventId; dedupe prevents duplicate effects. |
| ERR-D31 | Primary DB/schema migration failure blocks readiness/startup; migrations before traffic; no swallowed initialization errors. |
| ERR-D32 | Refresh queue preserves requestId/Idempotency-Key for one logical retry; all waiters settle; no infinite retry/duplicate submission. |

## Cross-module issue resolutions

### RBAC and data scope

- SUPER_ADMIN: global platform scope.
- FINANCE_TEAM: assigned College subscription/billing/seat and authorized HOD/Manager provisioning; read-only hierarchy and aggregate counts; no Student academic detail, Problem/Submission/Evaluation/Assessment/Contest/Group member/Certificate access absent an explicit narrow grant.
- HOD: assigned College+Department; departmental academic resources and permitted Student/Problem/activity operations; College access is parent identity context only, not College administration.
- MANAGER: explicit College+Department+Section/Group memberships; all operations scope-bound; no global/cross-Department authority or hard delete/publish unless owner module explicitly permits.
- STUDENT: own account/memberships/submissions and academic resources only through active membership, enrollment, assignment, participation and publication.
- Page visibility is not permission. Backend checks action, scope and ownership for list/detail/search/download/export/background jobs.

### Result/Status field, Roadmap and Assessments

- RBAC §9.2 “Result / Status” is implemented in the target schema as dedicated AuditLog.outcome = SUCCESS/FAILURE/DENIED/ERROR (AUD-D21), not free text or metadata.
- Add target Roadmap, RoadmapStep, StudentRoadmap and RoadmapStepProgress. These are new target entities because Page–DB Mapping v2 names Roadmap pages but source schema does not define the model.
- Target Assessment flow: draft → select published ProblemVersions/audience → immutable AssessmentRevision publish → Student AssessmentAttempt → CodeSubmission (context=ASSESSMENT, contextId=attempt ID) → M6 queue/Judge0 → M7 evaluation → per-attempt result → owner-controlled finalize/release.

### Production gate

Decision closure is not production readiness. Before release, reconcile owner function specs/QA/API contracts, approve physical schema and migrations, finish event/audit producer manifests and security review, implement role/scope checks, run security/concurrency/recovery/load/backup-restore tests, and attach executed QA evidence.

**Change control:** A future decision change must update this record, owner decision log, function/API specs, DB mapping, QA expected results and migration register together. No silent source-extract edits.
