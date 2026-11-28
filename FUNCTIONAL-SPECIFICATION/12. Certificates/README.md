# DEZOLVER — Module 12: Certificates

**Document ID:** CERT-FS-001 | **Version:** 0.3 | **Status:** Detailed draft — CERT-D01–D28 adopted (Baseline 2026-11-11); OWN-3.2, 3.3, 10.5, 10.6, 10.7, 11.2, 11.6 applied (2026-11-16)  
**Governing standard:** [Functional Specification Standard](../FUNCTIONAL-SPECIFICATION-STANDARD.md)

> Source facts, derived requirements, recommendations and **adopted** Product Owner decisions ([PRODUCT-DECISION-BASELINE-2026-11-11](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md); [PRODUCT-DECISION-BASELINE-2026-11-16](../CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)) remain separate. The [decision log](./FUNCTION-SPECIFICATIONS.md#decision-log) is canonical. Decision adoption is not implementation readiness.

## Sources
- [Business Flow v2](../../docs/source-text/Business%20Flow%20v2.md)
- [Business Flow original](../../docs/source-text/Business%20Flow.md)
- [Page–DB Mapping v2](../../docs/source-text/Page%20-%20DB%20Mapping%20v2.md)
- [Page–DB Mapping original](../../docs/source-text/Page%20-%20DB%20Mapping.md)
- [RBAC](../../docs/source-text/RBAC.md)
- [Schema](../../docs/source-text/scheema.md)
- Historical Module 12 forensic specification (archived at commit `3b73b7c`: `functional-spec-from-old code/module-12-certificates/SPECIFICATION.md`) and legacy summary (archived at commit `3b73b7c`: `functional-spec-from-old code/module-12-certificates/README.md`) — LEGACY-SPEC-REPORTED; raw application code not independently retrieved during this pass.

## Purpose
The source-mapped areas are HOD **Certificate Templates** and Student **My Certificates**. The schema defines CertificateTemplate and Certificate entities, with template content/configuration, certificate recipient/source references, verification code, QR URL, PDF URL, and issue timestamp.

Business Flow v2 and the original Business Flow do not describe certificate-specific issuance or verification workflows. This module therefore documents supported entity/page/permission facts and identifies unknown behavior rather than inventing it.

## Scope
- Certificate Template view/create/update/delete permissions from RBAC.
- Student My Certificates and ownership validation.
- Template and Certificate fields and relationships.
- Manual certificate issuance with preview and bulk issue from Course and Contest pages (CERT-D02; OWN-10.5).
- Certificate lifecycle PENDING → ISSUED → REVOKED/EXPIRED; FAILED (OWN-3.2).
- PDF/QR generation and the public verification page `/verify/{code}` (CERT-D15–D17; OWN-10.7).
- Department-scoped templates built from 2–3 built-in A4 landscape designs with form-based editing (OWN-3.3; OWN-10.6).
- QA, source traceability, dependencies, and decisions.

Out of scope: Course completion rules (Module 4) and Contest finalisation (Module 11); raw HTML/JavaScript template authoring (not in v1, OWN-10.6); automatic issuance (not in v1, CERT-D02); physical schema changes (Schema Migration Register).

## Evidence summary
| Source | Evidence | Limitation |
|---|---|---|
| Business Flow v2 / original | No Certificate-specific workflow | Trigger, eligibility, and automation not defined |
| Page–DB Mapping v2 | HOD Certificate Templates → CertificateTemplate, User, College. Student My Certificates → Certificate, CertificateTemplate, Course, Contest, User, College | Does not specify UI behavior or issuance criteria |
| Original Page–DB Mapping | HOD Certificate Templates → CertificateTemplate, User, College. Student My Certificates → Certificate, CertificateTemplate, Course, Contest, College | No full lifecycle/ownership workflow |
| RBAC page/API matrices | SUPER_ADMIN V/C/U/D; FINANCE_TEAM none; HOD V/C/U*; MANAGER V*; STUDENT V OWN | Does not distinguish template CRUD vs issue/revoke action |
| Schema | CertificateTemplate and Certificate entities/relations/fields | No state machine, nullable rules, issuance eligibility, revocation, or verification contract |
| Functional Specification Standard | Function-level specifications, evidence labels, QA, decisions, review status | Does not define Certificate behavior |

## Legacy evidence crosswalk — reported Credentials subsystem

**Evidence status: LEGACY-SPEC-REPORTED.** The historical Module 12 forensic report labels itself `COMPLETED & FORENSICALLY VERIFIED` and cites `src/credentials/`, `prisma/credentials/`, worker, S3/CDN and frontend files. This review inspected the report artifacts in the repository; it did not independently retrieve the raw application source files. The behavior below is attributed to that report and is not fresh code verification or target approval.

The historical implementation is described as a **Credentials** subsystem. Its schema and service flows differ materially from the current conceptual **Certificate / CertificateTemplate** model. Keep the two evidence sets separate:

| Area | Current target source | Historical Credentials behavior reported | Required treatment in this review |
|---|---|---|---|
| Template model | `CertificateTemplate`: id, collegeId, createdById, title, htmlTemplate, stylesConfig, createdAt, updatedAt. | `CertificateTemplate`: tenantId, name, kind, design JSON, status, active, createdByUserId, timestamps. | Do not import `tenantId`, `name`, `kind`, `design`, `status` or `active` into the target model without a schema/product decision (CERT-D27/28). |
| Certificate model | id, verificationCode, collegeId, templateId, studentId, courseId, contestId, qrCodeUrl, pdfUrl, issuedAt. | id, tenantId, userId, templateId, contextId/contextType, metadata, qrCode, pdfUrl, isPublic, status, issuedAt, revokedAt, revocationReason. | Target `verificationCode` is not proven to equal legacy `qrCode`; `qrCodeUrl` is not necessarily a file URL or verification URL. Legacy context/status/privacy/revocation fields are not target source fields (CERT-D16–D18, D28). |
| Template operations | HOD Certificate Templates page; RBAC V/C/U* for HOD, V* for Manager, Super Admin Full CRUD. No target publish status is shown. | GET/POST templates; preview and publish route reported. Old templates moved draft → published and automated issuance filtered published+active. | List/create/update/delete functions are specified from target page/RBAC/schema, but preview/publish/active lifecycle remain decision-dependent. Old route existence is historical only. |
| Issuance | Certificate entity has Course and Contest source fields. Business Flow contains no Certificate issuance flow. | Manual issue routes and event-driven handlers for `PathCompleted`, `EventCompleted`, `RoomCompleted`; report says issued for registered Event participants. | Do not assume manual/automatic issuance, milestone triggers, Path/Room contexts, Contest top-three eligibility, or a rules engine. Course/Contest source and criteria remain CERT-D01/02/12/20/28. |
| Issuance rules | No IssuanceRule entity/page is present in the target schema or page mapping supplied for this module. | `/issuance-rules` GET/POST/DELETE routes were reported, but the report says the `issuance_rules` model/table was absent and repository calls were stubs. | Treat issuance-rule UI/API as neither target-confirmed nor working legacy behavior; it remains outside the target function inventory pending decision. |
| Artifact generation | Target Certificate has `pdfUrl` and `qrCodeUrl` fields; no renderer, storage provider, queue or binary format is specified. | BullMQ `certificate` worker reportedly rendered HTML and uploaded `.html` to S3 as `text/html`, then wrote its URL into `pdfUrl`; no binary PDF compilation was reported. | A field named `pdfUrl` does not prove a PDF exists. Do not claim binary PDF generation or adopt S3/CDN/BullMQ without CERT-D15/26. |
| Worker handoff | No worker/job contract is specified in target sources. | Report says producer passed `{certificateId, templateId, userId, qrCode}` while consumer expected recipient/title/date values; worker failed on undefined `recipientName`. | This is a reported historical defect. Any future async pipeline must define a complete producer/consumer contract, but no queue implementation is prescribed here (CERT-D26; Module 18). |
| QR and verification | `verificationCode` plus `qrCodeUrl` fields exist; no format, uniqueness, endpoint, public access or disclosure contract is defined. | Report says a 16-byte random value was hex-encoded to 32 characters and unique; public routes verified by QR token or certificate UUID. | Do not import token length/encoding, uniqueness constraint, public routes or response fields as target behavior (CERT-D16/17). |
| Privacy and revocation | Target schema has no `isPublic`, status, revokedAt or revocationReason fields. | Student privacy toggle and issued → revoked lifecycle were reported; revocation reason/time recorded; reissue created a new record/QR. | Public directory visibility, revocation, expiry, reissue and irreversible lifecycle are not target-confirmed; keep decision-bound (CERT-D13/18/22/27/28; Module 17 FSM-D12). |
| Admin/real-time UI | Target Page Mapping confirms HOD Certificate Templates and Student My Certificates only. | Report describes public verification pages, Student detail/download/privacy toggle, admin issued-certificate console, rules UI and WebSocket `certificate:issued`. | Historical routes/screens and WebSocket event do not expand target page scope. HOD/Manager issued-certificate management and real-time delivery remain decision items (CERT-D21/25, Module 13). |

### Legacy function/route crosswalk

| Target function | Historical analogue reported | Boundary / adopted target position |
|---|---|---|
| CERT-F001 — List templates | `GET /certificate-templates` | Historical route only; target role/scope remains RBAC-driven. |
| CERT-F002 — Create template | `POST /certificate-templates` | Historical route; target fields follow conceptual schema, not legacy `name/kind/design`. |
| CERT-F003 — Update template | No update route identified in the report's listed route inventory. | Target RBAC grants HOD update; exact target endpoint/fields remain a technical contract. |
| CERT-F004 — Delete template | No template-delete route identified in the report's route inventory. | Referenced templates are archived, never hard-deleted (CERT-D19). |
| CERT-F005 — Preview/render | `POST /certificate-templates/:id/preview` | Adopted: synthetic-data preview (CERT-D11); built-in form-based templates (OWN-10.6). |
| CERT-F006 — Issue/generate | `POST /certificates`, `/certificates/manual`, `reissue`, `revoke`; milestone consumers | Adopted: manual bulk issue by HOD/SUPER_ADMIN from Course/Contest pages (CERT-D02; OWN-10.5); lifecycle per OWN-3.2; no milestone consumers. |
| CERT-F007 — View own Certificates | `GET /me/certificates`, `GET /me/certificates/:id` | Historical owner flow; target Student own-record access is supported by RBAC/page mapping. |
| CERT-F008 — Open/download PDF | `GET /me/certificates/:id/download` reportedly redirected to CDN | Adopted: private PDF, authenticated or short-lived signed access (CERT-D15). |
| CERT-F009 — Verify by code/QR | Public `/certificates/verify/:qrCode` and `/verify/c/:certificateId` | Adopted: public `/verify/{code}` page (OWN-10.7; CERT-D16/D17). |

**Historical routes/features without a mapped target function:** template publish; issuance-rule CRUD; Student public-visibility toggle; reissue/revoke endpoints as explicit state-changing operations; staff all-certificates console; public verification pages/routes; WebSocket notification. Do not create target functions from these report-only features without decisions and source/page/schema support.
## Evidence labels
- **Source-confirmed:** directly stated in source.
- **Derived:** necessary security/functional implication, not directly stated.
- **Recommendation:** proposed for review only.
- **TBD / Decision required:** unavailable in source.
- **LEGACY-SPEC-REPORTED:** a behavior stated in the historical Module 12 forensic report; it has not been independently verified against raw application code in this review.

## Actors and permissions
| Role | Certificate permission | Scope / interpretation |
|---|---|---|
| SUPER_ADMIN | V/C/U/D; API Full CRUD | Global scope per RBAC |
| FINANCE_TEAM | None | Deny Certificate access (CERT-D03) |
| HOD | V/C/U* | Assigned Department; manages all Department templates (OWN-3.3); issues/revokes in scope (CERT-D03/D04); archive instead of delete (CERT-D19) |
| MANAGER | V* (source) | Adopted: no Certificate admin/list page (CERT-D06) |
| STUDENT | V OWN | Own certificate records only; server ownership check required |

RBAC uses `*` to indicate scope restriction. Frontend visibility is not authorization. Certificate ownership is explicitly included in the RBAC security rules. Resource-level permissions do not separate template from issued-certificate actions; CERT-D03–D06 settle the mapping (see function specifications).

## Functional inventory
See [Function-level specifications](./FUNCTION-SPECIFICATIONS.md).
| ID | Function | Actor | Type | Status |
|---|---|---|---|---|
| CERT-F001 | List/view templates | HOD/Super Admin (Manager and Finance none, CERT-D06) | Read | Draft |
| CERT-F002 | Create template | HOD/Super Admin | Create | Draft |
| CERT-F003 | Update template | HOD/Super Admin | Update | Draft |
| CERT-F004 | Delete template (archive) | Super Admin; HOD archive in Department | Delete/archive | Adopted (CERT-D19/D27) |
| CERT-F005 | Preview/render template | HOD/Super Admin | Derived | Adopted (CERT-D11) |
| CERT-F006 | Issue/generate certificate (bulk; revoke/reissue lifecycle) | HOD/Super Admin | Workflow | Adopted (CERT-D01–D03/D13/D26; OWN-3.2, OWN-10.5) |
| CERT-F007 | View own certificates | Student | Read | Source-confirmed page + ownership |
| CERT-F008 | Open/download PDF | Student owner; HOD/Super Admin in scope | Read/download | Adopted (CERT-D15) |
| CERT-F009 | Verify certificate by code/QR | Public, no login | Verification | Adopted (CERT-D16/D17; OWN-10.7; OWN-11.6) |

## Data and schema
### CertificateTemplate
| Field | Type | Source meaning | Unknowns |
|---|---|---|---|
| id | varchar | Template identifier | ID generation/unique constraint |
| collegeId | varchar | College relation | Nullable/FK behavior |
| createdById | varchar | Creator User relation | Creator edit rights |
| title | varchar(255) | Template title | Requiredness, uniqueness, trim/case policy |
| htmlTemplate | text | HTML template | Allowed markup, sanitization, placeholders |
| stylesConfig | json | Style config | JSON schema, allowed styles |
| createdAt | timestamp | Created time | timezone/default |
| updatedAt | timestamp | Updated time | update semantics |

### Certificate
| Field | Type | Source meaning | Unknowns |
|---|---|---|---|
| id | varchar | Certificate identifier | ID format |
| verificationCode | varchar | Verification code | Unique? format? public or private? |
| collegeId | varchar | College relation | Nullability/FK behavior |
| templateId | varchar | Template relation | Snapshot/version behavior |
| studentId | varchar | Recipient Student | Owner check required |
| courseId | varchar | Course association | Nullable? mutual exclusion with contestId? |
| contestId | varchar | Contest association | Nullable? mutual exclusion with courseId? |
| qrCodeUrl | varchar(1024) | QR URL | Payload/target/expiry/privacy |
| pdfUrl | varchar(1024) | PDF URL | Storage/access/expiry/regeneration |
| issuedAt | timestamp | Issue time | Trigger, timezone, immutability |

Schema relations: College→CertificateTemplate; User→CertificateTemplate creator; CertificateTemplate→Certificate; College→Certificate; User→Certificate recipient.

Schema does not show Certificate status, revocation/expiry, issuer field, template version/snapshot, issuance history, verification-code uniqueness constraint, or PDF/QR processing state.

**Adopted target additions (conceptual; physical schema pending the Schema Migration Register):** CertificateTemplate Department scope (OWN-3.3), status DRAFT/PUBLISHED/ARCHIVED and immutable versions/history (CERT-D27; OWN-10.6), logo/signature image references in private storage (OWN-10.6); Certificate status PENDING/ISSUED/REVOKED/EXPIRED/FAILED with status history (OWN-3.2), issuer, revocation reason/actor/time (CERT-D18/D28), template version snapshot (CERT-D14), source XOR courseId/contestId (CERT-D12), unique 26-character Base32 verificationCode (CERT-D16), reissue lineage (CERT-D13), uniqueness per recipient and achievement (OWN-10.5).

## Business rules
| ID | Rule | Evidence |
|---|---|---|
| CERT-BR-001 | Template is College- and Department-scoped; creator recorded for audit only, not authority | Schema; OWN-3.3 |
| CERT-BR-002 | Certificate references College, template, Student, and Course/Contest fields | Schema |
| CERT-BR-003 | Student certificate records are owner-controlled | RBAC |
| CERT-BR-004 | Backend enforces role permission and scope | RBAC |
| CERT-BR-005 | Finance Team has no Certificate permission | RBAC |
| CERT-BR-006 | HOD templates and scoped issue/revoke; Manager no access; Student own; Super Admin global | RBAC as settled by CERT-D03–D06 |
| CERT-BR-007 | title max length 255; htmlTemplate text; stylesConfig JSON | Schema |
| CERT-BR-008 | verificationCode (26-char Base32, unique), qrCodeUrl (to `/verify/{code}`), pdfUrl (private) | Schema; CERT-D15/D16; OWN-10.7 |
| CERT-BR-009 | ISSUED only after the PDF is generated, stored and verified; FAILED after retries | OWN-3.2; CERT-D26 |
| CERT-BR-010 | Certificate retention: record and verification status per institutional policy, keeping only personal details needed for verification | OWN-11.2 |

## Dependencies
- Module 1: authentication, active user, Student identity/ownership.
- Module 2: College/Department/Section authorization scope.
- Module 4: CourseEnrollment/Course completion source. CourseEnrollment.completedAt exists, but Module 4's adopted v1 completion is HOD-verified; Course completion does not automatically issue a Certificate. Adopted: Course completion requirements make the Student eligible; issuance is a manual HOD/SUPER_ADMIN action (CERT-D01/D02; OWN-10.5).
- Module 11: Contest/ContestScoreRank; no automatic Contest certificate (CON-D25); issue only after finalisation (`resultsFinalisedAt`, OWN-10.1) for "all participants with a valid score" or "top N" (OWN-10.5). The legacy top-three rule is not adopted.
- Module 13: notifies the recipient on issue and revoke (CERT-D21); in-app delivery (NOTIF-D24); catalogue entry pending Product Owner approval (OWN-10.9).
- Module 15: audit template publish/archive, issue/reissue/revoke and revoked-code verification (CERT-D21) via the shared AuditLog; central audit event manifest drafted for approval (OWN-11.3).
- Module 17: shared transition mechanics; certificate states per OWN-3.2 (PENDING → ISSUED → REVOKED/EXPIRED; FAILED), which supersede FSM-D12's ISSUED/REVOKED/EXPIRED-only list; certificate template transitions go into the central catalogue (OWN-11.4).
- Module 18: outbox-based PDF/QR generation on the platform worker (OWN-1.7), up to 3 retries then FAILED (CERT-D26), idempotent issuance (CERT-D13); no BullMQ (OWN-1.4); do not transfer the reported payload defect.

## Source gaps
**Update:** the gaps below are now closed by adopted decisions (CERT-D01–D28; OWN-3.2, 3.3, 10.5–10.7, 11.2, 11.6). Original source position: no target source defines eligibility criteria, manual vs automatic issuance, achievement-source cardinality, template publication/active state, HTML placeholder syntax, rendering service, binary PDF/QR generation, verification endpoint/public access, duplicate issuance, revocation, expiration, reissue, template versioning, or notification/audit event names. The target schema contains Course and Contest source fields only; legacy Path/Room/Event triggers are not target evidence. The historical report also describes legacy-only fields/operations and implementation defects; see the LEGACY-SPEC-REPORTED crosswalk. The conceptual schema does not prove deployed constraints or artifact generation.

## Decisions
See [CERT decision log](./FUNCTION-SPECIFICATIONS.md#decision-log).

## QA and review
See [QA test cases](./QA-TEST-CASES.md). CERT-D01–D28 were adopted by the Product Decision Baseline of 11 November 2026 and refined by the 16 November 2026 addendum; version 0.3 applies them. The module remains a **Detailed draft** for implementation purposes (physical schema, API contract and QA execution pending).


## 16. Cross-module reconciliation after Modules 1–11 adoption

**Purpose:** Reuse established identity, academic, Contest, notification, audit and recovery ownership. **Update (version 0.3):** CERT-D01–D28 are now adopted; the "Still unresolved" column below records the pre-Baseline position, and the adopted answers are in the decision log.

### 16.1 Source- and owner-authoritative constraints

| Area | Existing source/owner contract | Certificate requirement | Still unresolved (pre-Baseline; now adopted — see decision log) |
|---|---|---|---|
| Recipient identity and College scope | AUTH-D01–D25; ORG-D31–D39; canonical membership/RBAC review | Derive Student and College identity from trusted authenticated membership and source relationships. Never trust client-supplied studentId, collegeId or issuer identity. | Whether inactive/deactivated recipients can use a special verification path; historical access policy. |
| Course achievement — CERT-D01/D20 | COURSE-D38 | Course completion is HOD-verified; no automatic activity/progress formula is approved. A finished Problem/Lab/Assessment/Contest does not itself prove Course completion. | Whether HOD-verified Course completion is sufficient certificate eligibility, plus grade/attendance/other criteria and whether issue is manual or automatic. |
| Contest achievement — CERT-D01/D20 | CON-D25 (adopted: no automatic Contest certificate); Module 11 owns Contest finalization/standings | Do not import the legacy top-three award rule. A Contest score/rank is not automatically a certificate entitlement. | Whether Contest participation, completion, rank or threshold qualifies; the eligible result version and release boundary. |
| Target source model — CERT-D28 | Supplied schema | Certificate has College, Template, Student, Course and Contest references, plus verificationCode, qrCodeUrl, pdfUrl and issuedAt. Legacy Path/Room/Event contextType values are not target source evidence. | Whether courseId and contestId are mutually exclusive, whether future contexts are supported, and any explicit source-context schema delta. |
| Template and certificate history — CERT-D14/D18/D19/D27 | Current target schema has CertificateTemplate fields title/htmlTemplate/stylesConfig and Certificate fields listed above; no status, version, snapshot, issuedBy, revoke/expiry or deletedAt fields | Do not copy legacy template publication, active flag, credential status, revoke, reissue or privacy fields into the target as if they exist. Preserve certificate references and issued history. | Template lifecycle, immutable template snapshot/version, certificate status/revocation/expiry, and deletion behavior require explicit product/schema decisions. |
| Certificate access — CERT-D03–D06/D22/D24/D25 | RBAC: Super Admin global template/resource administration; HOD scoped template V/C/U; Manager V*; Student V OWN; Finance no Certificate access. Page mapping identifies HOD Certificate Templates and Student My Certificates. | Student own-record check is mandatory; HOD and Manager access remains scoped. Do not infer a public page or all-certificates staff console from legacy routes. | Fine-grained issue/reissue/revoke rights, Manager's exact view surface, HOD template ownership, Super Admin page/endpoint, staff certificate list and access after deactivation. |
| Verification and QR — CERT-D15–D18 | Schema contains verificationCode and qrCodeUrl only | A field called verificationCode or qrCodeUrl does not make verification public, anonymous, unique, searchable or safe to enumerate. | Code generation/uniqueness, QR destination, public vs authenticated verification, anti-enumeration/rate limits and permitted response fields. |
| Rendering and artifacts — CERT-D08–D11/D15/D26 | Target has htmlTemplate, stylesConfig, pdfUrl and qrCodeUrl; no renderer, queue, storage provider or binary format is specified | Treat HTML as untrusted template content. Do not assume legacy HTML-in-S3 behavior produced a valid PDF. | HTML allowlist/sanitization, template placeholders, CSS schema, preview data, PDF/QR generation/storage/access, retention and retry. |
| Notifications — CERT-D21 | Module 13 owns recipients, channels, templates and delivery; no target certificate-issued trigger is approved | Module 12 must own approved issuance/revocation events; Module 13 decides whether those events create in-app, email or realtime notices. | Whether/when a certificate trigger exists and its recipients/channels; no legacy CertificateIssued event is adopted. |
| Audit — CERT-D21 | Module 15 owns canonical audit governance; AUD-D01–D06 adopted | Certificate/template issue, revoke, reissue and sensitive verification actions must be mapped to the M15 owner catalogue and AUD-D06 allowlist/default-deny policy. | Exact certificate event names, required failure coverage, metadata key manifest and retention coordination. |
| Lifecycle/recovery | Module 17 owns lifecycle transition framework; Module 18 owns idempotency, retry, DLQ and recovery | Certificate artifact generation or delivery failure must not be confused with eligibility or successful issuance. Duplicate event handling must not issue duplicates. | State graph, idempotency key, transaction boundary, orphan-artifact repair and replay authorization. |

### 16.2 Questions the existing sources already answer

- **Role baseline:** Finance has no Certificate access in the source RBAC. Student reads own records only. HOD has scoped template permissions; Manager has a restricted view grant. This does not grant Manager issue or template mutation rights.
- **Target achievement sources:** Course and Contest relationships exist. Path, Room and generic Event sources appear only in the historical Credentials system and are not target relations.
- **Course completion authority:** HOD confirmation under COURSE-D38 is the existing owner rule. There is no automatic completion formula to reuse for issuance.
- **Contest award rule:** no automatic award (CON-D25); manual issue after finalisation for "all participants with a valid score" or "top N" (OWN-10.5); legacy top-three issuance is excluded.
- **Audit/notification ownership:** Module 15 owns audit and Module 13 owns delivery. Module 12 remains the source owner for deciding its event triggers.
- **Data model:** the target conceptual schema does not contain a Certificate or CertificateTemplate state machine, version/snapshot, revocation or delivery state. Those are genuine schema/product decisions, not facts that can be supplied by the old implementation.

### 16.3 CERT decisions that required product/security/architecture review (now adopted)

The following were real decisions before the Baselines and are now adopted (see decision log): eligibility and manual/automatic trigger (CERT-D01/D02); issue/reissue/revoke authority and staff scope (D03–D06/D23–D25); template validation, HTML security, styles, placeholders and preview (D07–D11); source cardinality and duplicate policy (D12/D13); template snapshot/version (D14); artifact/QR generation and access (D15/D16); public verification/privacy (D17); certificate revocation/expiry state (D18); deletion of referenced templates (D19); notification/audit triggers (D21); deactivated User/College access (D22); rendering retry/recovery (D26); template lifecycle (D27); and any non-Course/Contest context or legacy-data migration (D28).

Do not convert legacy workflow fields, public verification pages, automatic event triggers, PDF storage or QR behavior into target requirements without approval.

### 16.4 Readiness boundary

Module 12 can reuse the source-backed identity, Course completion, Contest result, audit and notification owner boundaries. Eligibility/issuance, staff actions, template security/versioning, artifact and verification contract, lifecycle/retention and event/recovery policies are now adopted. It remains **not implementation-ready** until the physical schema, API contract and QA execution are complete.
