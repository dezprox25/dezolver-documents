# Module 12 — Certificates QA Test Cases

**Version:** 0.3 | **Status:** Detailed QA draft; expected results updated to CERT-D01–D28 (Baseline 2026-11-11) and OWN-3.2, 3.3, 10.5–10.7, 11.2, 11.6 (2026-11-16)  
**Related:** [Overview](./README.md) · [Function-level specs](./FUNCTION-SPECIFICATIONS.md)

> Expected results follow the adopted decisions in the [decision log](./FUNCTION-SPECIFICATIONS.md#decision-log).

## Test fixtures
- SUPER_ADMIN global.
- HOD-A College A / Department A; HOD-B Department B in College A.
- Manager-A assigned Section A; Manager-B outside Section A.
- Finance-A assigned College A.
- Student-A College A; Student-B same College but distinct owner; Student-C outside College A.
- Template-A College A / Department A (PUBLISHED) created by HOD-A; Template-B Department B; Template-Referenced has at least one Certificate reference.
- HOD-A2: HOD newly assigned to Department A (OWN-3.3).
- Certificate-A belongs to Student-A / College A / Template-A; Certificate-B belongs to Student-B; Certificate-Foreign belongs to Student-C.
- Source achievement fixtures: Course-A with HOD-verified completions; Contest-A finalised (`resultsFinalisedAt` set) and Contest-B not finalised.
- PDF/QR artifacts: available, missing, expired/invalid, and renderer/storage failure variants as appropriate.

## QA cases

| ID | Function | Scenario / steps | Expected result | Trace |
|---|---|---|---|---|
| CERT-QA-001 | CERT-F001 | HOD-A lists templates in Department A | Only Department A templates returned (OWN-3.3) | RBAC; OWN-3.3 |
| CERT-QA-002 | CERT-F001 | HOD-A requests Template-B from Department B | Denied or safe not-found; no data leakage | RBAC/scope |
| CERT-QA-003 | CERT-F001 | Manager-A lists templates | Denied; Manager has no Certificate admin/list page | CERT-D06 |
| CERT-QA-004 | CERT-F001 | Manager-A attempts template mutation from UI/API | Denied | RBAC |
| CERT-QA-005 | CERT-F001 | Finance-A calls Certificate API | Denied | RBAC |
| CERT-QA-006 | CERT-F001 | Client changes College/Department filter to foreign scope | Cannot widen access | RBAC |
| CERT-QA-007 | CERT-F002 | HOD-A creates template in authorized College | Template created in DRAFT for Department A from a built-in design (CERT-D27; OWN-10.6) | RBAC; CERT-D27 |
| CERT-QA-008 | CERT-F002 | Student/Manager/Finance attempts create | Denied; no template row | RBAC |
| CERT-QA-009 | CERT-F002 | HOD-A submits foreign collegeId | Denied; College/Department derived from authorised scope (CERT-D05; OWN-3.3) | CERT-D05 |
| CERT-QA-010 | CERT-F002 | Client supplies another creatorId | Server records the authenticated actor; createdById grants no authority (OWN-3.3) | OWN-3.3 |
| CERT-QA-011 | CERT-F002 | title exceeds 255 chars | Rejected; title must be 3–120 characters (CERT-D07); no record | CERT-D07 |
| CERT-QA-012 | CERT-F002 | title empty/whitespace | Rejected; title required and trimmed, minimum 3 characters (CERT-D07) | CERT-D07 |
| CERT-QA-013 | CERT-F002 | Duplicate title within Department | Rejected when a non-archived template in the same Department has the same title, case-insensitive (CERT-D07; OWN-13.19) | CERT-D07 (amended by OWN-13.19, 2026-11-23) |
| CERT-QA-014 | CERT-F002 | malformed stylesConfig JSON | Rejected; stylesConfig must match the versioned JSON schema (CERT-D09) | CERT-D09 |
| CERT-QA-015 | CERT-F003 | HOD-A edits Template-A | Allowed fields update; a published template is changed through a new version; issued certificates unchanged (CERT-D14/D27) | RBAC; CERT-D14 |
| CERT-QA-016 | CERT-F003 | HOD-A edits Template-B | Denied | RBAC |
| CERT-QA-017 | CERT-F003 | Manager edits Template-A | Denied | RBAC |
| CERT-QA-018 | CERT-F003 | HOD-A edits template created by HOD-B | Allowed: templates are Department-scoped, so any HOD of Department A manages them (OWN-3.3); a template of another Department requires SUPER_ADMIN | CERT-D23; OWN-3.3 |
| CERT-QA-019 | CERT-F003 | HOD attempts to change collegeId/createdById | Rejected; College, Department and creator are not editable (OWN-3.3) | OWN-3.3 |
| CERT-QA-020 | CERT-F003 | Two actors update same template concurrently | Stale update HTTP 409; no lost update (FSM-D16) | FSM-D16 |
| CERT-QA-021 | CERT-F004 | Super Admin deletes unreferenced Template-A | Template archived (status ARCHIVED); history preserved; no hard delete (CERT-D19/D27) | CERT-D19 |
| CERT-QA-022 | CERT-F004 | HOD deletes Template-A | HOD may archive own-Department template as template management; hard delete denied (CERT-D04/D19/D27) | CERT-D19 |
| CERT-QA-023 | CERT-F004 | Manager/Student/Finance deletes template | Denied | RBAC |
| CERT-QA-024 | CERT-F004 | Super Admin deletes template referenced by issued Certificate | Hard delete rejected; template archived; versions and certificate lineage preserved (CERT-D19) | CERT-D19 |
| CERT-QA-025 | CERT-F004 | Delete request repeated or template already absent | Shared idempotency/not-found behavior; no collateral delete | Module 18 |
| CERT-QA-026 | CERT-F005 | Authorized actor previews valid template | Preview rendered with synthetic fixture data; no Certificate created (CERT-D11) | CERT-D11 |
| CERT-QA-027 | CERT-F005 | Preview includes untrusted HTML/script | Raw HTML/script not accepted in v1 (OWN-10.6); built-in content passes the allowlist; nothing executes (CERT-D08) | CERT-D08; OWN-10.6 |
| CERT-QA-028 | CERT-F005 | Preview contains unknown placeholder | Rejected: only studentName, collegeName, courseTitle, contestTitle, issuedAt, certificateCode allowed (CERT-D10) | CERT-D10 |
| CERT-QA-029 | CERT-F005 | Preview uses Student personal data | Real Student data never used; synthetic fixture only (CERT-D11) | CERT-D11 |
| CERT-QA-030 | CERT-F005 | Preview fails to render | Show controlled preview error; no Certificate issuance | Derived |
| CERT-QA-031 | CERT-F006 | Authorized issuer issues certificate for eligible Student/source | Certificate created as PENDING with template snapshot; becomes ISSUED only after PDF generated, stored and verified (CERT-D01–D04; OWN-3.2) | CERT-D01–D04; OWN-3.2 |
| CERT-QA-032 | CERT-F006 | Student/Manager/Finance attempts issuance | Denied (CERT-D03/D06) | CERT-D03 |
| CERT-QA-033 | CERT-F006 | HOD issues for Student outside College/Department scope | Denied | RBAC/scope |
| CERT-QA-034 | CERT-F006 | Actor selects unauthorized template | Denied | RBAC |
| CERT-QA-035 | CERT-F006 | Achievement source does not satisfy eligibility | Not issued; Course needs HOD-verified completion, Contest needs finalised standings and the chosen rule (CERT-D01; OWN-10.5) | CERT-D01; OWN-10.5 |
| CERT-QA-036 | CERT-F006 | Course and Contest IDs both supplied | Rejected; exactly one of courseId or contestId (CERT-D12) | CERT-D12 |
| CERT-QA-037 | CERT-F006 | Course/Contest source missing | Rejected; exactly one source required (CERT-D12) | CERT-D12 |
| CERT-QA-038 | CERT-F006 | Source achievement is incomplete/unfinalized | Rejected; Contest must be finalised (`resultsFinalisedAt`), Course completion HOD-verified (CERT-D20; OWN-10.1/10.5) | CERT-D20; OWN-10.5 |
| CERT-QA-039 | CERT-F006 | Same issue request retried after timeout | Idempotency-Key replay; existing certificate returned; no duplicate (CERT-D13) | CERT-D13 |
| CERT-QA-040 | CERT-F006 | Two concurrent issue requests for same Student/achievement | One certificate per recipient and achievement; second returns the existing record (CERT-D13; OWN-10.5) | CERT-D13; OWN-10.5 |
| CERT-QA-041 | CERT-F006 | Template edited between issue request and rendering | Certificate uses the published version snapshotted at issuance (CERT-D14) | CERT-D14 |
| CERT-QA-042 | CERT-F006 | Template HTML/style invalid | Only PUBLISHED, validated templates issue; issuance rejected safely (CERT-D08/D09/D27) | CERT-D27 |
| CERT-QA-043 | CERT-F006 | PDF generation fails after certificate data prepared | Status stays PENDING during up to 3 retries, then FAILED; never ISSUED without a stored, verified PDF (CERT-D26; OWN-3.2) | CERT-D26; OWN-3.2 |
| CERT-QA-044 | CERT-F006 | QR generation/storage fails | Same as PDF failure: PENDING then FAILED; scoped retry creates no duplicate (CERT-D26; OWN-3.2) | CERT-D26; OWN-3.2 |
| CERT-QA-045 | CERT-F007 | Student-A opens My Certificates | Only Certificate-A / own records returned | RBAC ownership |
| CERT-QA-046 | CERT-F007 | Student-A supplies Student-B studentId | Server derives auth Student; B data not returned | RBAC ownership |
| CERT-QA-047 | CERT-F007 | Student-A opens Certificate-B | Denied/safe not-found | RBAC ownership |
| CERT-QA-048 | CERT-F007 | Student-A opens Certificate-Foreign | Denied/safe not-found | RBAC/tenant |
| CERT-QA-049 | CERT-F007 | Student-A list has no certificates | Empty state; no unrelated records | RBAC ownership |
| CERT-QA-050 | CERT-F007 | Student account suspended/deactivated | Login blocked per Module 1; issued credentials and verification history kept (CERT-D22) | CERT-D22 |
| CERT-QA-051 | CERT-F007 | Certificate has missing Course/Contest relation | Certificate ownership still enforced; related display fallback is a UI detail | Schema |
| CERT-QA-052 | CERT-F007 | Client alters certificateId during detail request | Server rechecks ownership; no foreign data | RBAC ownership |
| CERT-QA-053 | CERT-F008 | Student-A opens/downloads Certificate-A PDF | Allowed for ISSUED certificate via authenticated endpoint or short-lived signed URL (CERT-D15; OWN-3.2) | CERT-D15 |
| CERT-QA-054 | CERT-F008 | Student-A requests Student-B PDF | Denied; no PDF URL/artifact leakage | RBAC ownership |
| CERT-QA-055 | CERT-F008 | User guesses PDF URL or certificate ID | Access cannot bypass authorization | Security |
| CERT-QA-056 | CERT-F008 | PDF artifact missing | Controlled unavailable state; no false success | CERT-D15 |
| CERT-QA-057 | CERT-F008 | PDF URL expired or storage access denied | Expired signed URL refused; a new short-lived URL is issued after a fresh authorisation check (CERT-D15) | CERT-D15 |
| CERT-QA-058 | CERT-F008 | PDF open/download retried | No reissue or regeneration; download only (CERT-D15/D26) | CERT-D15 |
| CERT-QA-059 | CERT-F009 | Verification page/code lookup is attempted before feature approval | Public `/verify/{code}` page available without login (OWN-10.7) | OWN-10.7 |
| CERT-QA-060 | CERT-F009 | Valid code supplied | Returns validity status, masked name, achievement, institution and issue date only (CERT-D17; OWN-10.7) | CERT-D17; OWN-10.7 |
| CERT-QA-061 | CERT-F009 | Invalid or unknown code | Generic not-found; no certificate data; rate limit applies (CERT-D16/D17; OWN-11.6) | CERT-D16/17 |
| CERT-QA-062 | CERT-F009 | Code is duplicated in data | Prevented by DB uniqueness of verificationCode (CERT-D16) | CERT-D16 |
| CERT-QA-063 | CERT-F009 | QR scanned | QR opens `/verify/{code}`, never the storage object (CERT-D15; OWN-10.7) | CERT-D15; OWN-10.7 |
| CERT-QA-064 | CERT-F009 | Student/private fields requested via public verify | Never disclose email, phone, IDs, register number, storage paths or private metadata (OWN-10.7) | CERT-D17; OWN-10.7 |
| CERT-QA-065 | CERT-F009 | Verification request rate/guessing attack | HTTP 429 with Retry-After above 20 requests/min per IP; codes are unguessable (OWN-11.6; CERT-D16) | OWN-11.6 |
| CERT-QA-066 | CERT-F009 | Certificate revoked/expired (if lifecycle added) | Shows REVOKED or EXPIRED status; revoked-code verification audited (OWN-3.2; CERT-D21) | CERT-D18; OWN-3.2 |
| CERT-QA-067 | CERT-F009 | Verification service logs request | Log only allowlisted metadata; no PII or full code (CERT-D21; OWN-11.3) | Module 15 |
| CERT-QA-068 | CERT-F009 | Foreign tenant certificate code queried | Public projection only; no cross-tenant private data (CERT-D17; OWN-10.7) | CERT-D17 |
| CERT-QA-069 | CERT-F002/F003 | Template fields are changed to legacy `name`, `kind`, or single `design` JSON payload | Keep target conceptual fields `title`, `htmlTemplate`, `stylesConfig`; do not silently substitute legacy schema | Target schema / legacy report / CERT-D28 |
| CERT-QA-070 | CERT-F006/F007/F009 | API assumes target Certificate has legacy `contextType`, `contextId`, `metadata`, `qrCode`, `isPublic`, `status`, `revokedAt`, or `revocationReason` | Legacy contextType/contextId/metadata/qrCode/isPublic are not used; target adds only the adopted status (OWN-3.2), revocation fields and snapshot (CERT-D18/D28); keep `verificationCode` distinct from legacy `qrCode` | Target schema / CERT-D16–18/D28 |
| CERT-QA-071 | CERT-F001–F004 | Template list/create/update/delete flow assumes legacy `draft`/`published` status or `active` field | Use adopted CertificateTemplate status DRAFT/PUBLISHED/ARCHIVED with immutable published versions; no active flag (CERT-D27) | Target schema / CERT-D27 |
| CERT-QA-072 | CERT-F005 | Preview endpoint is added solely because legacy `POST /certificate-templates/:id/preview` existed | Preview is adopted (CERT-D11) with synthetic data only; its route comes from the OpenAPI contract, not the legacy route | CERT-D11 |
| CERT-QA-073 | CERT-F006 | Issuance-rule API/table is treated as available because legacy routes existed | Do not assume IssuanceRule exists; historical report itself says repository calls were stubbed and table absent | LEGACY-SPEC-REPORTED / target schema / CERT-D02/D20/D28 |
| CERT-QA-074 | CERT-F006 | Course completion automatically issues a certificate on `completedAt` without checking Module 4 completion policy and CERT eligibility | No automatic issue (CERT-D02); HOD-verified completion makes the Student eligible for manual issue (CERT-D01; OWN-10.5) | Module 4 / CERT-D01/D02/D20 |
| CERT-QA-075 | CERT-F006 | Contest end automatically issues certificates to legacy top-three or all registered participants | No automatic Contest certificate (CON-D25; CERT-D02); manual bulk issue after finalisation for "all participants with a valid score" or "top N" (OWN-10.5) | Module 11 / CERT-D01/D12/D20 |
| CERT-QA-076 | CERT-F006 | Legacy `PathCompleted` event issues target Certificate without a target path/achievement relation and eligibility contract | No target path trigger is confirmed; align Modules 16/17 and CERT-D01/D20/D28 before enabling | LEGACY-SPEC-REPORTED / Modules 16–17 |
| CERT-QA-077 | CERT-F006 | Legacy `RoomCompleted` event issues target Certificate without target room relation or completion guard | No target room trigger is confirmed; do not assume Room is a target Certificate source | LEGACY-SPEC-REPORTED / FSM-D07 / CERT-D01/D28 |
| CERT-QA-078 | CERT-F006 | Legacy `EventCompleted` consumer iterates all registered participants and issues Certificates | No auto-issue from registration or EventCompleted (CERT-D02); Contest eligibility per OWN-10.5 | LEGACY-SPEC-REPORTED / CON-D25 / CERT-D01/D20 |
| CERT-QA-079 | CERT-F006 | Background issuer and renderer use incompatible payloads or missing recipient/title values | Outbox payload contract is explicit and contract-tested; PENDING until artifact stored and verified (CERT-D26; OWN-3.2) | LEGACY-SPEC-REPORTED / CERT-D26 / Module 18 |
| CERT-QA-080 | CERT-F008 | `.html` artifact with `text/html` is returned as though it were a binary PDF solely because field is named `pdfUrl` | Artifact is a binary PDF in private storage served per CERT-D15 | LEGACY-SPEC-REPORTED / CERT-D15 |
| CERT-QA-081 | CERT-F009 | `verificationCode` is assumed to be a 32-character hex token generated from 16 random bytes | Use cryptographically random 26-character Base32 code with DB uniqueness (CERT-D16); not the legacy 32-hex token | LEGACY-SPEC-REPORTED / CERT-D16 |
| CERT-QA-082 | CERT-F009 | Anonymous verification is enabled using legacy QR or UUID routes without target approval | Use only the adopted public `/verify/{code}` page (OWN-10.7); legacy QR/UUID routes are not enabled | LEGACY-SPEC-REPORTED / CERT-D17 |
| CERT-QA-083 | CERT-F009 | Public verification by predictable/guessable certificate UUID reveals recipient or award metadata | No lookup by certificate UUID; only the unguessable code; public fields per CERT-D17/OWN-10.7 | CERT-D17 / AUD decisions |
| CERT-QA-084 | CERT-F007/F008 | Legacy `isPublic` toggle or public certificate directory is assumed in target Student My Certificates | No isPublic toggle and no public directory (CERT-D17/D28); verification only by code | LEGACY-SPEC-REPORTED / target schema / CERT-D17/D28 |
| CERT-QA-085 | CERT-F006 | Legacy `issued` → `revoked` lifecycle, revoke reason/time, or irreversible revocation is added without target lifecycle approval | Adopted lifecycle PENDING → ISSUED → REVOKED/EXPIRED, FAILED; revocation requires reason, actor and time (OWN-3.2; CERT-D18) | LEGACY-SPEC-REPORTED / CERT-D18 / FSM-D12 |
| CERT-QA-086 | CERT-F006 | Reissue creates a new certificate/QR and preserves original based only on legacy endpoint behavior | Reissue creates a new record and supersedes/revokes the old one with lineage (CERT-D13) | LEGACY-SPEC-REPORTED / CERT-D13/D18 |
| CERT-QA-087 | CERT-F001/F006/F007 | Staff `GET /certificates` all-records console or `/platform/credentials` page is assumed from legacy frontend despite no target Page–DB mapping | No staff all-records console (CERT-D25); HOD sees scoped issuances from Course/Contest issue screens (CERT-D06; OWN-10.5) | LEGACY-SPEC-REPORTED / page mapping / CERT-D25 |
| CERT-QA-088 | CERT-F006/F007 | WebSocket `certificate:issued` event is assumed to notify Student and authorize a private user channel | No WebSocket in v1 (OWN-1.8); Module 13 sends the in-app issue/revoke notice (CERT-D21) | LEGACY-SPEC-REPORTED / Module 13 / CERT-D21 |
| CERT-QA-089 | CERT-F006 | HOD opens "Issue certificates" on a Contest whose `resultsFinalisedAt` is null | Action unavailable; API rejects issuance before finalisation | OWN-10.5; OWN-10.1 |
| CERT-QA-090 | CERT-F006 | HOD bulk-issues for a finalised Contest with rule "all participants with a valid score"; one recipient already has a certificate | Only participants with a valid score receive PENDING certificates; the existing one is returned, not duplicated; actor, recipient, date and source recorded | OWN-10.5; CERT-D13 |
| CERT-QA-091 | CERT-F009 | Code of a PENDING or FAILED certificate is verified | Not shown as valid | OWN-3.2 |
| CERT-QA-092 | CERT-F006 | Generation fails 3 times, then HOD retries and it succeeds | FAILED after third failure; retry produces exactly one ISSUED certificate; status history kept | OWN-3.2; CERT-D26 |
| CERT-QA-093 | CERT-F006 | HOD revokes a certificate without a reason, then with a reason | Without reason rejected; with reason REVOKED with actor/time, verification shows revoked, recipient notified, audited | OWN-3.2; CERT-D18/D21 |
| CERT-QA-094 | CERT-F003 | A newly assigned HOD of Department A edits a template created by the previous HOD | Allowed; templates are inherited by the new HOD; history preserved | OWN-3.3 |
| CERT-QA-095 | CERT-F009 | Valid code for recipient "Ravi Kumar" verified | Shows valid, "R*** K***", achievement, institution, issue date; no email, phone, IDs, register number or paths | OWN-10.7 |
| CERT-QA-096 | CERT-F009 | 21st verification request within one minute from one IP | HTTP 429 with Retry-After; event recorded without sensitive data | OWN-11.6 |
| CERT-QA-097 | CERT-F002 | HOD submits raw HTML/JavaScript as template content | Rejected; only built-in A4 landscape designs with form fields | OWN-10.6 |
| CERT-QA-098 | CERT-F002 | HOD uploads an invalid logo file, then a valid one | Invalid rejected; valid image stored in private storage and shown in preview | OWN-10.6 |
| CERT-QA-099 | CERT-F002 | HODs of Department A and Department B in the same College each create a template titled "Certificate of Merit" | Both accepted: title uniqueness is per Department, not per College; a second "certificate of merit" in Department A is rejected (CERT-QA-013) | CERT-D07; OWN-13.19 (added by OWN-13.19, 2026-11-23) |

## Coverage summary
98 test cases cover:
- template read/create/update/delete and role scope;
- template HTML/styles security and preview;
- issuance eligibility, duplicate/idempotency, source relations, renderer/PDF/QR failures;
- Student ownership and certificate detail;
- PDF access controls;
- verification privacy, enumeration, QR, and lifecycle decision dependencies;
- target-versus-legacy schema, lifecycle, milestone triggers, worker payload, HTML/PDF, public verification, privacy, revocation/reissue, and notification regressions.

CERT-QA-069–088 explicitly keep legacy Credentials fields, routes, triggers, bugs, and side effects from being silently imported. CERT-QA-089–098 (added in version 0.3) cover OWN-3.2, OWN-3.3, OWN-10.5, OWN-10.6, OWN-10.7 and OWN-11.6. CERT-QA-099 (added 2026-11-23) covers OWN-13.19; 99 cases in total. Cases are defined only; they have not been executed. Expected results follow the adopted decisions.
