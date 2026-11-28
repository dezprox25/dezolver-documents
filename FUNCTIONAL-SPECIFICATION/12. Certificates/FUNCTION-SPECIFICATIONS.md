# Module 12 — Certificates: Function-Level Specifications

**Document ID:** CERT-FS-FUNCTIONS-001 | **Version:** 0.3 | **Status:** Detailed draft; CERT-D01–D28 adopted (Baseline 2026-11-11) with OWN-3.2, 3.3, 10.5, 10.6, 10.7, 11.2 and 11.6 (2026-11-16) applied  
**Standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent:** [Module overview](./README.md) · [QA companion](./QA-TEST-CASES.md)

> Source facts, derived requirements and adopted Product Owner decisions are separated. Adopted decisions are cited by ID; the [Decision log](#decision-log) is canonical. Implementation readiness still needs approved physical schema, API contract and executed QA.

## Permissions summary

| Role | View | Create | Update | Delete | Scope |
|---|---|---|---|---|---|
| SUPER_ADMIN | Allow | Allow | Allow | Allow | Global per RBAC |
| FINANCE_TEAM | Deny | Deny | Deny | Deny | No Certificate permission |
| HOD | Allow | Allow | Allow | Archive only (CERT-D19/D27) | Assigned Department; templates are Department-scoped (OWN-3.3) |
| MANAGER | Deny — no Certificate admin/list page (CERT-D06) | Deny | Deny | Deny | — |
| STUDENT | Allow own | Deny | Deny | Deny | Own certificates only |

RBAC resource-level Certificate permissions do not separate template CRUD from issuance/revocation; the adopted mapping is: SUPER_ADMIN global issue/revoke; HOD scoped issue/revoke and template management as separate audited actions; Student own records; Finance and Manager none (CERT-D03–D06).

## Historical function and route crosswalk

**Evidence status: LEGACY-SPEC-REPORTED.** The old-code Module 12 specification reports these endpoints, consumers and defects from a prior Credentials implementation. This pass reviewed the forensic report artifact only; raw application files were not independently fetched. No item below is a target approval.

| Target function ID | Historical route/behavior reported | Target specification treatment |
|---|---|---|
| CERT-F001 | `GET /certificate-templates`; legacy tenant-scoped list. | Target page is HOD Certificate Templates; apply target College/Department scope and roles. Legacy tenant field and route are not target contract. |
| CERT-F002 | `POST /certificate-templates`; legacy template fields name/kind/design and reported initial draft status. | Target fields are title/htmlTemplate/stylesConfig. Legacy status/default/design format is not imported. |
| CERT-F003 | The report's listed route inventory did not identify a template update route. | Target RBAC permits HOD/SUPER_ADMIN update; editable fields per CERT-F003; authority is Department-scoped, not creator-owned (OWN-3.3). |
| CERT-F004 | The report's listed route inventory did not identify template deletion; it did include DELETE issuance-rule route. | Target Super Admin Delete permission is source-confirmed; referenced templates are archived, never hard-deleted (CERT-D19). |
| CERT-F005 | `POST /certificate-templates/:id/preview` was reported; renderer allegedly generated a preview payload. | Target preview adopted with synthetic data only (CERT-D11); content rules CERT-D08–D10; form-based built-in templates (OWN-10.6). |
| CERT-F006 | Manual `/certificates` and `/certificates/manual`; background `PathCompleted`, `EventCompleted`, `RoomCompleted` consumers; report says templates had to be published/active. | Target Course/Contest source fields exist, but Business Flow defines no issuance workflow. Adopted: manual issuance only, bulk issue from Course/Contest pages (CERT-D02; OWN-10.5). Do not import event triggers, active flag, rules table, top-three awards or automatic issue. |
| CERT-F007 | `GET /me/certificates`, `GET /me/certificates/:id`; report says server checked owner. | Target Student My Certificates page and RBAC V OWN support owner-scoped access; projection includes the OWN-3.2 status. |
| CERT-F008 | `GET /me/certificates/:id/download` reportedly redirected to CloudFront `pdfUrl`; report says stored object was HTML, not PDF. | Target `pdfUrl` field alone does not establish binary PDF, direct URL, redirect or public access. CERT-D15 controls artifact/access contract. |
| CERT-F009 | Public `GET /certificates/verify/:qrCode` and `/verify/c/:certificateId` were reported. | Target `verificationCode`/`qrCodeUrl` fields do not prove public verification is required or public. Adopted: public `/verify/{code}` page (OWN-10.7), fields per CERT-D17, rate limit 20/min per IP (OWN-11.6). |

### Historical operations without a target function ID

| Historical operation | Reported legacy behavior | Why not promoted to target function |
|---|---|---|
| Template publish | `POST /certificate-templates/:id/publish`; legacy template status draft → published, plus active flag. | Adopted: CertificateTemplate status DRAFT/PUBLISHED/ARCHIVED; publish creates an immutable version; no active flag (CERT-D27). |
| Issuance rules | GET/POST/DELETE `/issuance-rules`; report states IssuanceRule model/table was absent and repository methods returned empty/mock results. | Not target schema/page-supported; keep outside inventory pending target need and schema (CERT-D02/20/28). |
| Student privacy toggle | `PATCH /me/certificates/:id` changed `isPublic`. | No isPublic field and no public directory (CERT-D17/D28). |
| Reissue/revoke | POST `/certificates/:id/reissue` and `/revoke`; old record preserved, new record got a new QR; revoke stored reason/time and changed status. | Adopted target adds status, revocation and history: PENDING → ISSUED → REVOKED/EXPIRED, FAILED (OWN-3.2); reissue lineage (CERT-D13). |
| Public and staff pages | Public verification pages, staff all-certificates console, issuance-rule page and private WebSocket event were reported. | Target Page–DB Mapping includes HOD Certificate Templates and Student My Certificates only. Adopted additions: public verification page (OWN-10.7) and the "Issue certificates" action on Course/Contest pages (OWN-10.5); no staff all-certificates console or WebSocket (CERT-D25; OWN-1.8). |

### Target schema versus legacy schema — do not conflate

| Target conceptual field | Historical counterpart | Evidence note |
|---|---|---|
| CertificateTemplate.title | `name` | Not same source field; target title length 255. |
| CertificateTemplate.htmlTemplate | `design` JSON | Target has HTML text; old report says design JSON. v1 uses built-in templates with form-based editing, no raw HTML (OWN-10.6); allowlist CERT-D08. |
| CertificateTemplate.stylesConfig | `design` JSON | Target separate JSON config; old model had a single design field. |
| Certificate.verificationCode | `qrCode` | No evidence they share format, entropy, uniqueness constraint or public exposure. |
| Certificate.qrCodeUrl | QR code token/URL behavior | Field exists; target payload/destination semantics not defined. |
| Certificate.courseId / contestId | `contextType` / `contextId` (`course`, `event`, `path`, `room`, etc.) | Target explicitly maps Course and Contest; legacy path/room/event identifiers are not target entity relations. |
| Certificate.studentId | legacy `userId` | Target uses Student semantics; identity/ownership must be resolved via Module 1. |
| Certificate.pdfUrl | legacy URL to S3-hosted `.html` | Do not infer PDF MIME or binary content from field name. |
| No target field | legacy `isPublic`, `status`, `revokedAt`, `revocationReason`, `metadata` | These need separate product/schema decisions; do not write them as current target facts. |

## CERT-F001 — List and view Certificate Templates

**Requirement status:** Source-confirmed page/entity; detailed UI derived  
**Specification status:** Governing decisions adopted (CERT-D04–D07, D25, D27; OWN-3.3)  
**Actors:** HOD, SUPER_ADMIN. MANAGER has no Certificate admin/list page (CERT-D06); FINANCE_TEAM none.  
**Entry:** HOD Certificate Templates page

**Purpose:** Display templates of the actor's Department (HOD) or all (SUPER_ADMIN).

**Preconditions:** Authenticated active user; Certificate view permission; College/Department scope resolved through Module 2.

**Inputs**

| Input | Source/type | Required | Validation |
|---|---|---|---|
| page/filter/sort | Query | Optional | Default 20, 20/50/100, max 100, newest first (OWN-7.14); status filter DRAFT/PUBLISHED/ARCHIVED (CERT-D27) |
| collegeId / departmentId | Scope context | System | Server-authorized only; templates are Department-scoped (OWN-3.3) |
| templateId | Route | Detail request | Must exist and be in scope |

**Main flow**
1. Actor opens Certificate Templates.
2. Server resolves role, scope, and permissions.
3. Server queries only templates of the actor's Department (HOD) or any (SUPER_ADMIN).
4. UI renders summary fields (title, status, last published version, updatedAt); layout per the Figma reference (OWN-12.14).
5. On detail request, server rechecks scope and returns permitted fields and template history (OWN-10.6).

**Rules/data:** Source template entity includes id, collegeId, createdById, title, htmlTemplate, stylesConfig, createdAt, updatedAt. Adopted additions: Department scope (OWN-3.3), status DRAFT/PUBLISHED/ARCHIVED with immutable published versions (CERT-D27), template history (OWN-10.6). Authority comes from the Department, never from createdById (OWN-3.3). Student My Certificates is a separate owner-based page.

**Failure/alternate:** Deny unauthorized role (Manager, Finance, Student); deny/safe-not-found for foreign template; empty state if no records; invalid filters HTTP 400; suspended/deactivated actor follows Module 1.

**Acceptance:** HOD sees only own-Department templates; Manager and Finance denied (CERT-D06); client-supplied scope cannot widen access; server checks authorization.

**QA:** CERT-QA-001–006.

## CERT-F002 — Create Certificate Template

**Requirement status:** RBAC create permission source-confirmed for SUPER_ADMIN/HOD; template design adopted (OWN-10.6)  
**Specification status:** Governing decisions adopted (CERT-D04, D07–D10, D27; OWN-3.3, OWN-10.6)  
**Actors:** SUPER_ADMIN, HOD (own Department)  
**Entry:** Certificate Templates → Create

**Purpose:** Create a Department-scoped template from one of the built-in designs.

**Preconditions:** Active authenticated actor; create permission; authorized College and Department.

**Inputs**

| Field | Source | Type | Required | Validation |
|---|---|---|---|---|
| collegeId / departmentId | Context | varchar | System/context | Server scope; never trust client (OWN-3.3) |
| createdById | Auth context | varchar | System | Recorded for audit only; grants no authority (OWN-3.3) |
| title | Form | varchar(255) | Yes | Trimmed, 3–120 characters, case-insensitive unique among non-archived templates **per Department** (CERT-D07; OWN-13.19) (amended by OWN-13.19, 2026-11-23) |
| built-in design | Selection | enum | Yes | One of 2–3 built-in A4 landscape designs (OWN-10.6) |
| form fields | Form | text/structured | As designed | Title, body, name format, signatories, institution/Department details (OWN-10.6); placeholders limited to studentName, collegeName, courseTitle, contestTitle, issuedAt, certificateCode, resolved server-side and HTML-escaped (CERT-D10) |
| logo / signature images | Upload | image | Optional | Private storage; type/size validation (OWN-10.6) |
| stylesConfig | Form | JSON | System-built | Versioned JSON schema of supported typography/spacing/borders/colors; no arbitrary CSS, imports or URLs (CERT-D09) |
| htmlTemplate | System | text | System | Not user-authored in v1: no raw HTML/JavaScript (OWN-10.6); built-in content passes the CERT-D08 allowlist |

**Main flow**
1. Authorized actor opens create action and picks a built-in design.
2. UI displays the form fields of that design.
3. Actor enters template content and uploads optional images.
4. Client may perform basic feedback; server performs all security/business validation.
5. Server derives College and Department from authorized context.
6. Server validates title, form fields, placeholders, images and stylesConfig schema.
7. Server creates the CertificateTemplate in DRAFT (CERT-D27) and records history.
8. UI shows success; the actor may preview (CERT-F005) and publish.

**Rules:** Only PUBLISHED templates can issue; publish creates an immutable version (CERT-D27). Template management and issuance are separate audited actions (CERT-D04, CERT-D21).

**Failure:** Permission/scope denial creates no row; invalid input rejected; duplicate active title within the same Department rejected (CERT-D07; OWN-13.19); retry follows ERR-D05/D07 idempotency; DB failure must not show false success.

**Acceptance:** Only authorized HOD (own Department) / Super Admin can create; no raw HTML/JS accepted; invalid stylesConfig rejected; unauthorized attempts create no record.

**QA:** CERT-QA-007–014, CERT-QA-099.

## CERT-F003 — Update Certificate Template

**Requirement status:** RBAC update permission source-confirmed for SUPER_ADMIN/HOD  
**Specification status:** Governing decisions adopted (CERT-D14, D23, D27; OWN-3.3, OWN-10.6)  
**Actors:** SUPER_ADMIN, HOD of the template's Department  
**Entry:** Template detail/edit

**Purpose:** Update a template in scope without changing issued certificates.

**Inputs:** templateId; editable form fields, images and stylesConfig (CERT-F002). collegeId, departmentId and createdById are not editable.

**Main flow**
1. Actor opens authorized template.
2. UI loads current values.
3. Actor edits allowed fields (a published template is edited as a new draft version).
4. Server rechecks permission and scope.
5. Server validates fields and saves; publishing creates a new immutable version (CERT-D27).
6. UI shows updated template and history.

**Rules:** Templates are Department-scoped: any HOD of the Department manages all its templates, and a new HOD inherits them; another Department's template requires SUPER_ADMIN (CERT-D23 as amended by OWN-3.3). Issued certificates keep the snapshot taken at issuance (CERT-D14; OWN-10.6). Manager has no access (CERT-D06).

**Failure/edge:** foreign template denied; invalid fields/JSON rejected; stale edit HTTP 409 (FSM-D16).

**Acceptance:** Only allowed fields update; server authorization enforced; issued certificates unchanged; stale update not silently lost.

**QA:** CERT-QA-015–020.

## CERT-F004 — Delete Certificate Template

**Requirement status:** SUPER_ADMIN delete permission source-confirmed; hard delete replaced by archive (CERT-D19)  
**Specification status:** Governing decisions adopted (CERT-D19, D27)  
**Actor:** SUPER_ADMIN; HOD may archive own-Department templates as template management (CERT-D04, D27)  
**Entry:** Template row/action

**Preconditions:** Actor authenticated and in scope; template exists.

**Main flow**
1. Actor selects archive.
2. Confirmation dialog.
3. Server rechecks permission and target.
4. Server sets status ARCHIVED; versions and issued-certificate lineage preserved.
5. UI reports outcome.

**Rules:** No hard delete of a referenced template; archive preserves template versions and artifact lineage (CERT-D19). ARCHIVED templates cannot issue (CERT-D27); the archived title becomes reusable (CERT-D07). Deleting or archiving a template never deletes certificates.

**Failure/edge:** other roles denied; concurrent issue/archive: an issue that committed first keeps its snapshot; missing template safe-not-found.

**Acceptance:** no hard delete of referenced templates; issued certificates unaffected; archive audited (CERT-D21).

**QA:** CERT-QA-021–025.

## CERT-F005 — Preview/render Certificate Template

**Requirement status:** Adopted (CERT-D11; OWN-10.5, OWN-10.6)  
**Specification status:** Governing decisions adopted  
**Actors:** HOD (own Department), SUPER_ADMIN  
**Entry:** Template editor preview; bulk-issue preview (CERT-F006)

**Purpose:** Preview a rendered template without issuing a certificate.

**Inputs:** template draft or version; synthetic fixture data only (CERT-D11).

**Flow**
1. Actor requests preview.
2. System validates form fields and stylesConfig.
3. Renderer substitutes the allowed placeholders with synthetic data, HTML-escaped (CERT-D10).
4. UI displays an A4 landscape preview without issuing a certificate.
5. Actor returns to editing or exits.

**Rules:** Preview uses synthetic fixture data only; never real Student data and never a real issuance (CERT-D11). No raw HTML/JS (OWN-10.6).

**Acceptance:** preview executes no scripts and exposes no real data; creates no Certificate/issuedAt/PDF; render error distinct from issue error.

**QA:** CERT-QA-026–030.

## CERT-F006 — Issue/generate Certificate

> **Decided 28 Nov 2026:** for Contest certificates, a "valid score" means a registered participant whose finalised total score is greater than 0 (OWN-16.32). Managers do not issue Certificates; they stay with the HOD (OWN-16.41(d), CERT-D06).

**Requirement status:** Adopted (CERT-D01–D03, D12–D15, D18, D26; OWN-3.2, OWN-10.5)  
**Specification status:** Governing decisions adopted  
**Actors:** HOD (Department scope), SUPER_ADMIN (global). Students, Finance and Managers cannot issue or revoke (CERT-D03, CERT-D06).  
**Entry:** **"Issue certificates" action on Course and Contest pages** with preview and bulk issue (OWN-10.5)

**Purpose:** Manually issue Certificates to eligible Students of one Course or Contest using a PUBLISHED template.

**Preconditions:** issue permission; Student, College, template and source in scope (CERT-D05); template PUBLISHED (CERT-D27); eligibility met: Course — Course completion requirements, HOD-verified (CERT-D01; COURSE-D38); Contest — finalised standings (`resultsFinalisedAt` set, OWN-10.1) and the chosen rule "all participants with a valid score" or "top N" (OWN-10.5). Never before Contest finalisation.

**Inputs**

| Field | Source/type | Required | Notes |
|---|---|---|---|
| source | Course or Contest page context | Yes | Exactly one of courseId/contestId (XOR, CERT-D12) |
| eligibility rule (Contest) | Selection | Yes for Contest | "All participants with a valid score" or "top N" with N (OWN-10.5) |
| recipients | Server-computed eligible list; actor may deselect | Yes | Server validates each recipient's scope and eligibility |
| templateId | Selection, PUBLISHED template of the Department | Yes | Snapshot of version, content and styles taken at issuance (CERT-D14) |
| collegeId | Context | System | Must match source and template College (CERT-D05) |
| verificationCode | System | System | Cryptographically random 26-character Base32, unique (CERT-D16; OWN-10.7) |
| qrCodeUrl | System | System | Points to `/verify/{code}`, never to the storage object (CERT-D15; OWN-10.7) |
| pdfUrl | System | System | Private storage; authenticated or short-lived signed access (CERT-D15) |
| issuedAt | System timestamp | System | Set when status becomes ISSUED (OWN-3.2) |
| issuer, source, date | System | System | Actor, recipient, date and source recorded (OWN-10.5) |

**Flow**
1. Actor opens "Issue certificates" on a Course or Contest page.
2. Server checks permission/scope, finalisation (Contest) and computes the eligible list under the chosen rule.
3. Actor selects template, previews (CERT-F005 synthetic data) and confirms bulk issue (Idempotency-Key, ERR-D05).
4. For each recipient, server applies duplicate protection: one certificate per recipient and achievement; a duplicate returns the existing record (CERT-D13; OWN-10.5).
5. Server creates each Certificate as **PENDING** with the template snapshot and enqueues PDF/QR generation through the outbox (CERT-D26).
6. Platform worker generates the PDF and QR, stores them privately and verifies the stored artifact; only then the status becomes **ISSUED** and issuedAt is set (OWN-3.2).
7. Transient failures retry up to 3 times; then status **FAILED**; scoped HOD/SUPER_ADMIN may retry without creating a duplicate issued certificate (CERT-D26; OWN-3.2).
8. Module 13 notifies the recipient on issue (CERT-D21); audit records issue actions (CERT-D21).

**Related lifecycle actions (no separate function ID):** **Revoke** — HOD (scope)/SUPER_ADMIN; mandatory reason; actor and time recorded; status REVOKED; verification shows revoked; recipient notified (CERT-D03, D18, D21; OWN-3.2). **Reissue** — creates a new record that supersedes/revokes the old one with lineage (CERT-D13). **Expiry** — EXPIRED only where a source policy defines expiry; no automatic expiry otherwise (CERT-D18). Status history is kept for every transition (OWN-3.2).

**Failure:** Ineligible/foreign recipient skipped and reported; invalid or non-PUBLISHED template rejected; Contest not finalised → action unavailable; render/storage failure leaves PENDING/FAILED, never ISSUED; retries create no duplicates.

**Acceptance:** server validates scope and eligibility; client cannot forge recipient/College/issuer; issuedAt system-controlled and set only on ISSUED; one certificate per recipient and achievement; issue, artifact generation and notification outcomes distinguishable.

**QA:** CERT-QA-031–044.

## CERT-F007 — View Student’s own Certificates

**Requirement status:** Student My Certificates page and RBAC ownership source-confirmed  
**Specification status:** Detailed draft; governing decisions adopted (CERT-D06, D18, D22)  
**Actor:** STUDENT  
**Entry:** My Certificates

**Purpose:** List and open certificate records owned by authenticated Student.

**Preconditions:** authenticated active Student; Module 1 account gate; Certificate read-own permission.

**Inputs:** Student identity from session; pagination per OWN-7.14; certificateId for detail, validated against owner.

**Main flow**
1. Student opens My Certificates.
2. Server derives Student ID from authenticated principal.
3. Server queries Certificate records belonging to that Student and applies tenant checks.
4. Server returns summary projection with status (PENDING/ISSUED/REVOKED/EXPIRED/FAILED, OWN-3.2).
5. Student opens a certificate.
6. Server rechecks ownership and returns permitted detail.
7. UI displays certificate information.

**Rules:** Student sees own records only; related Course/Contest details require independent authorization; do not expose another Student's metadata/PDF/QR URL. Download only for ISSUED certificates (OWN-3.2).

**Failure/edge:** Forged studentId ignored/rejected; foreign certificate denied/safe-not-found; empty state copy per UI design; inactive account follows Module 1 (CERT-D22); missing source relation display fallback is a UI detail.

**Acceptance:** owner filter server-side; detail independently owner-checked; no private URL leakage; empty/error states distinguishable.

**QA:** CERT-QA-045–052.

## CERT-F008 — Open/download Certificate PDF

**Requirement status:** Adopted (CERT-D15)  
**Specification status:** Governing decisions adopted  
**Actor:** Student owner; HOD (scope) and SUPER_ADMIN for issuances they administer (CERT-D06, CERT-D24); Manager and Finance none  
**Entry:** My Certificates → Download

**Purpose:** Download the stored PDF of an ISSUED certificate.

**Inputs:** certificateId; PDF location retrieved server-side (client URL is not proof of authorization).

**Flow**
1. Student selects certificate.
2. Server checks owner/scope and that status is ISSUED (OWN-3.2).
3. System checks PDF artifact availability.
4. System streams the PDF through an authenticated endpoint or returns a short-lived signed URL (CERT-D15).
5. UI shows a controlled error if the artifact is unavailable.

**Security:** Do not accept arbitrary client URL; deny cross-owner downloads; public verification never makes the PDF public (CERT-D15/D17); storage object URLs are never exposed directly.

**Decisions:** CERT-D15 (access), CERT-D22 (deactivation keeps credential history), CERT-D25 (pages), OWN-11.2 (retention).

**Acceptance:** owner authorization; guessed IDs/URLs do not bypass access; missing PDF produces controlled error; no silent regeneration (retry is an explicit staff action, CERT-D26).

**QA:** CERT-QA-053–058.

## CERT-F009 — Verify Certificate by code/QR

**Requirement status:** Adopted (CERT-D15–D17; OWN-10.7, OWN-11.6)  
**Specification status:** Governing decisions adopted  
**Actor/entry:** Anyone, no login; public page **`/verify/{code}`** reached by QR or by entering the code (OWN-10.7)

**Purpose:** Confirm authenticity and current status of a certificate.

**Inputs:** verificationCode (26-character Base32, CERT-D16).

**Flow**
1. Verifier scans QR or enters code.
2. System applies the public verification rate limit: 20 requests/min per IP, HTTP 429 with Retry-After (OWN-11.6).
3. System looks up the unique code.
4. System returns the current status (OWN-3.2): valid (ISSUED), revoked, expired; unknown codes get a generic not-found.
5. Response fields only: validity status, partially masked recipient name (e.g. "R*** K***"), achievement/source title, issuing institution, issue date (CERT-D17; OWN-10.7).
6. Verification of a revoked code is audited (CERT-D21).

**Security:** never return email, phone, internal IDs, register number, storage paths or private metadata (OWN-10.7); no directory or search (CERT-D17); codes are unguessable (CERT-D16). PENDING/FAILED certificates are not shown as valid (OWN-3.2).

**Acceptance:** no login needed; only the allowed fields disclosed; status reflects the current lifecycle; rate limit enforced.

**QA:** CERT-QA-059–068.

## Cross-module contract reconciliation

- **Module 1 — Authentication & User Lifecycle:** derive Student identity and active-account state from authenticated principal. Never accept a client-supplied studentId, issuer identity or College scope as authority. Certificate owner and status/role changes require Module 1 rules.
- **Module 2 — College / Department / Section:** enforce SUPER_ADMIN global, HOD College+Department, Manager assigned Section and Student own-record boundaries. Certificate source relationships do not widen scope.
- **Module 4 — Course & Enrollment:** CourseEnrollment.completedAt exists, but adopted Module 4 v1 completion is HOD-verified. Completion of a Course does not automatically trigger issuance; Module 12 must approve eligibility and trigger. Course completion is not implied by finishing an individual Problem/Lab/Assessment/Contest.
- **Module 11 — Contests:** Contest results and certificate eligibility are not the same rule. No automatic Contest certificate (CON-D25); issue only after finalisation (`resultsFinalisedAt`, OWN-10.1) with "all participants with a valid score" or "top N" (OWN-10.5). The historical top-three certificate flag is not target policy.
- **Module 13 — Notifications:** Module 13 notifies the recipient on issue and revoke (CERT-D21), in-app by default (NOTIF-D24); no WebSocket in v1 (OWN-1.8).
- **Module 15 — Audit Logging:** audit template publish/archive, issue/reissue/revoke and revoked-code verification (CERT-D21) through the shared AuditLog and the central audit event manifest (OWN-3.1, OWN-11.3).
- **Module 16/17 — Learning progress and state machines:** historical PathCompleted/RoomCompleted triggers require a target milestone definition and guard; Roadmap progress never grants a certificate (ANA-D05, FSM-D07); certificate lifecycle per OWN-3.2 (supersedes the ISSUED/REVOKED/EXPIRED-only wording of FSM-D12/CERT-D18). Skip-to-completion fraud is reported as a critical legacy risk, not a target certificate rule.
- **Module 18 — Edge Cases & Failure Handling:** idempotent issuance (CERT-D13), outbox-based PDF/QR generation with up to 3 retries then FAILED (CERT-D26; OWN-3.2), platform worker (OWN-1.7), PostgreSQL outbox (OWN-1.4/2.6). The reported worker payload mismatch is historical evidence only; no BullMQ is used.

## Decision log
| ID | Question | Status / adopted v1 decision |
|---|---|---|
| CERT-D01 | Certificate eligibility and achievement source | **Adopted** — Eligible sources Course and Contest only; Course requires HOD-verified completion, Contest finalized standings; Lab/Assessment/Roadmap alone do not qualify (Baseline 2026-11-11). Contest eligibility: "all participants with a valid score" or "top N" of finalised standings, never before finalisation; Course eligibility: Course completion requirements (OWN-10.5 2026-11-16). |
| CERT-D02 | Manual vs automatic issue | **Adopted** — Manual issuance by authorized HOD/SUPER_ADMIN; no automatic issuance worker in v1 (Baseline 2026-11-11). "Issue certificates" action on Course and Contest pages with preview and bulk issue (OWN-10.5). |
| CERT-D03 | Issue permission by role | **Adopted** — SUPER_ADMIN global issue/revoke; HOD scoped issue/revoke; Student/Finance cannot issue/revoke (Baseline 2026-11-11). Revocation records reason and actor (OWN-3.2). |
| CERT-D04 | HOD create/update: template vs certificate | **Adopted** — HOD may manage templates and issue eligible certificates within scope; template management and issuance are separate audited actions (Baseline 2026-11-11). |
| CERT-D05 | College/Department/Student scope details | **Adopted** — Validate Student, source and template College ownership; HOD restricted to College+Department (Baseline 2026-11-11). Templates are Department-scoped (OWN-3.3). |
| CERT-D06 | Manager view access: template, certificate, or both | **Adopted** — Manager has no Certificate admin/list page; Student sees own; HOD sees scoped templates/issuances (Baseline 2026-11-11). |
| CERT-D07 | Title requiredness/uniqueness/normalization | **Adopted** — Template title required, trimmed, 3–120 chars, case-insensitive unique among non-archived templates (Baseline 2026-11-11). Uniqueness scope is the **Department**, not the College, matching Department-scoped templates (OWN-3.3) (amended by OWN-13.19, 2026-11-23) |
| CERT-D08 | HTML allowlist/sanitization/script policy | **Adopted** — Strict HTML tag/attribute allowlist; reject scripts, handlers, iframe/object/embed, executable SVG, forms and remote loads (Baseline 2026-11-11). In v1 no raw HTML/JavaScript is authored: 2–3 built-in A4 landscape templates with form-based editing (OWN-10.6 2026-11-16); the allowlist remains the safeguard for built-in template content. |
| CERT-D09 | stylesConfig schema | **Adopted** — stylesConfig uses versioned JSON schema for supported typography/spacing/borders/colors; reject arbitrary CSS/imports/URLs (Baseline 2026-11-11). Form-based editing of title, body, name format, signatories, institution/Department details; logo and signature uploads to private storage with validation (OWN-10.6). |
| CERT-D10 | Placeholders/value resolution/escaping | **Adopted** — Allow only studentName, collegeName, courseTitle, contestTitle, issuedAt and certificateCode; resolve server-side and HTML-escape (Baseline 2026-11-11). |
| CERT-D11 | Preview support and preview data | **Adopted** — Preview uses synthetic fixture data only; never real Student data or real credential issuance (Baseline 2026-11-11). Preview is also offered before bulk issue (OWN-10.5; preview content for the bulk screen follows CERT-D11). |
| CERT-D12 | Course/Contest source and mutual exclusion | **Adopted** — Exactly one of courseId or contestId must be set (XOR) (Baseline 2026-11-11). |
| CERT-D13 | Duplicate issue/reissue/idempotency | **Adopted** — Idempotent per Student/source/template version; duplicate returns existing; reissue creates new record and supersedes/revokes old with lineage (Baseline 2026-11-11). No duplicates per recipient and achievement; actor, recipient, date and source recorded (OWN-10.5); controlled retry without duplicate issued certificates (OWN-3.2). |
| CERT-D14 | Template snapshot/versioning | **Adopted** — Snapshot published template version, sanitized HTML and styles at issuance; later edits do not affect existing credentials (Baseline 2026-11-11). Template history kept so issued certificates keep their design (OWN-10.6). |
| CERT-D15 | PDF/QR generation, storage, access, expiry | **Adopted** — Generate PDF server-side/private storage; download authenticated or short-lived signed URL; QR points to verification route, not object URL (Baseline 2026-11-11). Verification route `/verify/{code}` (OWN-10.7). |
| CERT-D16 | Verification code format/uniqueness/visibility | **Adopted** — Cryptographically random 26-character Base32 verification code with DB uniqueness; never expose Student IDs (Baseline 2026-11-11; OWN-10.7 unique, unguessable). |
| CERT-D17 | Public vs authenticated verification and response fields | **Adopted** — Rate-limited public verification returns validity, title, masked recipient, institution, source title and issue date only; no directory/search (Baseline 2026-11-11). Public page `/verify/{code}` without login; partially masked name (e.g. "R*** K***"); never email, phone, IDs, register number, storage paths or private metadata (OWN-10.7); 20 requests/min per IP, HTTP 429 with Retry-After (OWN-11.6). |
| CERT-D18 | Revocation/expiry/cancellation/status model | **Adopted (amended by OWN-3.2 2026-11-16)** — Lifecycle PENDING → ISSUED (only after the PDF is generated, stored and verified) → REVOKED / EXPIRED; FAILED if generation or storage fails. Status history kept; verification reflects current status; revocation reason/actor/time required; no automatic expiry absent source policy (Baseline 2026-11-11). |
| CERT-D19 | Delete template with issued certificate references | **Adopted** — Referenced templates cannot hard-delete; archive and preserve template versions/artifact lineage (Baseline 2026-11-11). |
| CERT-D20 | Course/Contest eligibility integration | **Adopted** — Course/Contest owner decides completion/finalization; no Path/Room/legacy Event inference (Baseline 2026-11-11). Contest finalisation per OWN-10.1 (`resultsFinalisedAt`). |
| CERT-D21 | Audit and notification requirements | **Adopted** — Audit template publish/archive, issue/reissue/revoke and revoked-code verification; Module 13 notifies recipient on issue/revoke (Baseline 2026-11-11). |
| CERT-D22 | Access after Student/College deactivation | **Adopted** — User/College deactivation blocks login/new issue but does not erase issued credential or verification history (Baseline 2026-11-11). Retention: certificate record and verification status per institutional policy, keeping only the personal details needed for verification (OWN-11.2). |
| CERT-D23 | HOD editing own vs other HOD template | **Adopted (superseded wording by OWN-3.3 2026-11-16)** — Templates are Department-scoped, not creator-owned: an HOD manages all templates of the assigned Department, and a new HOD inherits them; template history preserved. Cross-Department changes require SUPER_ADMIN. (Baseline 2026-11-11 text "own/created templates" withdrawn.) |
| CERT-D24 | Super Admin cross-College operations | **Adopted** — SUPER_ADMIN has global support access; raw credential changes audited (Baseline 2026-11-11). |
| CERT-D25 | HOD/Manager issued-certificate pages | **Adopted** — Pages limited to HOD Certificate Templates and Student My Certificates; verification is a narrow public endpoint, no public directory (Baseline 2026-11-11). Added by OWN-10.5: "Issue certificates" action with preview and bulk issue on Course and Contest pages. |
| CERT-D26 | Rendering/PDF/QR failure and retry behavior | **Adopted (aligned with OWN-3.2)** — PDF/QR async via outbox; retry transient failures up to 3 times; status stays PENDING until the artifact is stored and verified, FAILED after retries are exhausted; scoped HOD/SUPER_ADMIN may retry (Baseline 2026-11-11; OWN-3.2). |
| CERT-D27 | Does the target CertificateTemplate have a draft/published/archived lifecycle or active flag, and what actions/roles can transition it? The target conceptual schema contains no status/active fields. | **Adopted** — CertificateTemplate status DRAFT/PUBLISHED/ARCHIVED; only PUBLISHED issues; publish creates immutable version; no active Boolean alias (Baseline 2026-11-11). |
| CERT-D28 | Reconcile target Certificate/Credential data model and supported achievement contexts: Course/Contest source fields vs legacy contextType/contextId, Path/Room/Event triggers, QR/privacy/revocation metadata. Define any schema delta/migration explicitly. | **Adopted** — Target sources Course/Contest only; add status, issuer/revocation and template snapshot; no legacy Path/Room/Event/privacy fields (Baseline 2026-11-11). Add Department scope on templates (OWN-3.3) and status history (OWN-3.2). |
