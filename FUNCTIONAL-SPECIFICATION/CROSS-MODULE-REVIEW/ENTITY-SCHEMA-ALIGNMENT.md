# Entity and Schema Alignment Register

**Review ID:** DEZ-CMR-001 / Schema workstream  
**Baseline:** docs/source-text/scheema.md  
**Status:** Gap register only. This review does not approve schema migrations.

> The supplied schema is a transcription of the conceptual ER diagram. Gaps below are compared with adopted owner-module requirements. A gap does not authorize implementation by inference; the owner must approve field shape, cardinality, constraints and migration/backfill.

## 1. Identity and organization

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P0 | Role | Role enum omits FINANCE_TEAM | M1 makes FINANCE_TEAM first-class and requires it in the role model/schema | M1, M2 | Blocking |
| P0 | UserMembership | No membership entity; User carries direct collegeId, departmentId, sectionId | M1 adopts global User plus multiple organizational memberships; ORG-D32 makes membership the authorization source of truth | M1, M2 | Blocking |
| P0 | User lifecycle | User.status uses EntityStatus; EntityStatus lacks INVITED | M1 adopts INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED and separate membership status | M1, M17 | Blocking |
| P1 | RefreshSession | No explicit membership/workspace relation | M1 permits multiple memberships/workspace contexts and membership-scoped session revocation | M1, M2 | Required |
| P1 | Department | No status field or normalized uniqueness represented | ORG-D19/D23/D39 require Department lifecycle and uniqueness within College | M2, M17 | Required |
| P1 | Section | No status field or normalized uniqueness represented | ORG-D25/D28/D39 require Section lifecycle and uniqueness within Department | M2, M17 | Required |
| P1 | CollegeOnboarding | No workflow status or collegeId link; paymentStatus exists | ORG-D03 adds workflow states; ORG-D05 removes onboarding payment ownership; ORG-D06 adds nullable unique College link; ORG-D07 explicit idempotent conversion | M2, M3, M15, M17 | Required |
| P1 | Section RBAC | No canonical Section Management permission row | ORG-D24–D28/D42 require explicit Section actions by SUPER_ADMIN/HOD, Finance aggregate-only and Manager read-only assigned scope | M2 | Required |

## 2. Subscription and commercial control plane

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P0 | Plan | No stable code/version/default/publish or explicit supported entitlement configuration | SUB-D02/D07/D16 require editable versioned Plan catalogue and contracted snapshots | M3, M17 | Blocking |
| P0 | Subscription | SubscriptionStatus lacks PENDING; no contracted term/entitlement snapshot | SUB-D11 requires PENDING before trusted settlement; lifecycle/version rules need fields | M3, M17 | Blocking |
| P1 | PricingQuote | Status varchar; no explicit accepted version/immutable accepted terms | SUB-D04/D06/D16 require single-use acceptance and immutable accepted terms | M3, M17 | Required |
| P1 | Invoice | No explicit dueAt, line/tax snapshot or fiscal series fields | SUB-D17/D35/D36 require explicit due/numbering rules, immutable snapshots and secure PDF pipeline | M3 | Required |
| P0 | Payment webhook | No WebhookEvent/dedup entity or signature processing state | SUB-D30/D34 require configured-secret signature verification, unique provider event IDs and retryable reconciliation | M3, M18 | Blocking |
| P0 | PaymentRefund | No PaymentRefund entity | SUB-D32 requires separate immutable full/partial refund records | M3, M17 | Blocking |
| P1 | Seat ledger | Seat counters exist but no immutable assignment/event ledger | SUB-D19–D24/D40 require membership-driven seat counting, allocation constraints and idempotent seat events | M1, M2, M3 | Required |

## 3. Academic, submission and evaluation model

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P1 | CourseEnrollment | Only enrolledAt/completedAt; no status/withdrawal metadata | COURSE-D11–D18 require automated enrollment, ENROLLED/COMPLETED/WITHDRAWN and retained history | M1, M2, M4 | Required |
| P1 | Course audience | CourseSection exists; audience synchronization semantics are not represented | COURSE-D07/D09 require Section audience materialization and current/future Section handling | M2, M4 | Required |
| P0 | Problem lifecycle/audience | No Problem.status, ProblemSection or ProblemVersion | PROB-D02/D05/D17 require DRAFT/PUBLISHED/ARCHIVED, explicit audience and immutable published snapshots | M4–M7 | Blocking |
| P0 | TestCase version binding | TestCase belongs only to Problem | PROB-D12/D13/D17 and EVAL-D09/D20 require ordered TestCase snapshots pinned to ProblemVersion | M5–M7 | Blocking |
| P0 | CodeSubmission Option B | Existing CodeSubmission has judge0Token/verdict; no SubmissionRun/JudgeRun or ProcessingStatus | M6 adopts parent + SubmissionRun + JudgeRun, separate processing status, context and attempt data | M5–M9, M11 | Blocking |
| P0 | Submission idempotency/outbox | No canonical submission idempotency/attempt/outbox model | SUBMIT-D05/D10/D24/D28 and OWN-3.7 require atomic creation, Student/context key, durable events and replay without extra attempt | M6, M9, M18 | Blocking |
| P1 | Lab revision/history | LabAssignment/LabSubmission lack revision and score history | LAB-D25–D34 require LabAssignmentRevision, pinned ProblemVersion, accepted timestamps, score history and one-to-one CodeSubmission relationship | M4–M8, M10 | Required |
| P1 | Lab audience | No LabSection relation | LAB-D32 requires explicit Section targeting where SECTION_ONLY is used | M2, M4, M5, M8 | Required |
| P0 | Assessment revisions/attempts | Only Assessment and AssessmentProblem | ASMT-D11–D24/D33–D35 require revision, attempt, section, result/history and integrity models | M6, M7, M9, M10, M17 | Blocking |
| P1 | Assessment submission context | CodeSubmission lacks target context/contextId fields | ASMT-D34 requires context=ASSESSMENT and contextId=AssessmentAttempt.id | M6, M9 | Required |
| P0 | Contest scope/participation | Contest has collegeId/createdById; participant has joinedAt only | CON-D01/D04/D07–D13/D23/D26 adopted (audience relations, status enum, self-registration, no capacity, free-only); OWN-2.10 per-problem result; OWN-10.1 resultsFinalisedAt | M2, M6, M10, M11 | Schema blocked |
| P1 | Group Manager/member lifecycle | No Section/Manager Group relation; GroupMember has no status/history | GRP-D03/D06/D17 adopted (GroupManager assignment, multiple Groups per Student, ACTIVE/LEFT/REMOVED history); OWN-10.13 optional Section | M1, M2, M10 | Schema blocked |

## 4. Platform outputs and governance

| Priority | Entity / concept | Supplied schema | Target requirement / discrepancy | Owner(s) | Readiness |
|---|---|---|---|---|---|
| P1 | CertificateTemplate lifecycle | No status/active field | CERT-D27 adopts DRAFT/PUBLISHED/ARCHIVED; OWN-3.3 Department-scoped templates | M12, M17 | Schema blocked |
| P1 | Certificate lifecycle | No status/revocation/expiry lineage | OWN-3.2 adopts PENDING/ISSUED/REVOKED/EXPIRED/FAILED; CERT-D13/D15–D17/D26/D28 adopted | M12, M15, M17, M18 | Schema blocked |
| P1 | Notification delivery | Notification is recipient inbox only; no delivery channel/status/history | NOTIF-D13/D16/D19/D24–D28 adopt NotificationDelivery, dedupe and envelope; OWN-10.10 announcements with sender/audience | M3–M15, M18 | Schema blocked |
| P1 | Ticket history/operations | Current status/assignee/timestamps; no history, assignment history, SLA or attachment model | TICKET-D01/D06/D09/D12/D15/D18–D23 adopted; OWN-10.11/10.12 (resolution targets, escalation flag) | M1, M2, M13–M15, M17, M18 | Schema blocked |
| P0 | AuditLog contract | Canonical actor/target/action/metadata/time fields and target-resource visibility policy adopted; source schema has no tenantId, subjectId, eventId, outcome or correlation columns | AUD-D03–D06 and AUD-D07–D20 adopt failure coverage, actor/subject/target semantics, target-scope visibility, strict metadata allowlists, durability, dedupe, append-only/tamper evidence, retention, UI/filter, taxonomy, event envelope, outcome access, IP/user-agent, logging separation, impersonation linkage and sensitive-access auditing. AUD-D21 adds required outcome enum. Owner manifests and physical migration remain. | M1–M18, especially M15 | Blocking |
| P0 | Roadmap/progress/rating | Page map names Roadmap; schema has no Roadmap/Path/PathStep/PathProgress/RoomProgress/platform rating | ANA-D23 adds Roadmap/RoadmapStep/StudentRoadmap/RoadmapStepProgress; ANA-D13 no platform rating in v1; KPI formulas pending OWN-11.5 catalogue | M4, M8, M9, M12, M16–M18 | Schema blocked |
| P0 | Outbox/consumer/DLQ | No target OutboxEvent, ConsumedEvent, OutboxFailed or WebhookEvent | Transactional outbox adopted (Baseline platform rules; FSM-D14; ERR-D13/D14/D29); PostgreSQL storage (OWN-1.4) | M3, M6–M9, M13, M15, M17, M18 | Blocking |
| P0 | General idempotency/dedupe | Payment has idempotencyKey, but no shared operation/event dedupe contract | M3 payments, M6 submissions, M7 eventId/runId, M9 starts, M13 recipient/channel dedupe need coordinated rules | M3, M6, M7, M9, M13, M18 | Blocking |

## 5. LabSubmission cardinality discrepancy

The supplied ERD depicts CodeSubmission to LabSubmission as one-to-many. LAB-D25 adopts one-to-one for a single LAB-context CodeSubmission and its LabSubmission link, because each Module 6 CodeSubmission has one context/contextId and a LAB context points to one LabAssignment. The migration needs an explicit unique constraint or equivalently explicit relation design; neither source cardinality nor adopted decision alone is enough without a reviewed migration plan.

## 6. Schema governance rule

For every adopted gap, the owner module must provide an approved field/entity definition, relationship cardinality, unique/index policy, retention behavior and migration/backfill strategy. Do not add fields by inference or duplicate another module's canonical record.

**Clean start (OWN-13.18, 2026-11-23):** no data is migrated from the old application in v1, so the backfill items in this register (including §7.4 and the checklist) are not applicable for v1; only the target-schema definitions remain required. New Section 12 schema items (bulk import job, MFA fields, version columns, ProblemVersion audience, no cross-College Lab/Assessment scope) are in [TARGET-SCHEMA-BLUEPRINT](./TARGET-SCHEMA-BLUEPRINT.md) and [SCHEMA-MIGRATION-REGISTER](./SCHEMA-MIGRATION-REGISTER.md) MIG-29–MIG-33. Section 13 adds the DEMO/TRIAL Subscription end-date, read-only and extension fields (MIG-34, OWN-15.1), 10 hashed recovery codes and the re-enrolment state after an audited reset (OWN-15.4), the College-wide Lab/Assessment audience (OWN-15.5) and the import duplicate rule and 100 MiB limit (OWN-15.6/15.7) (amended by OWN-15.1/15.4–15.7, 2026-11-23).


## 7. Identity and membership target contract

**Status:** Product direction adopted in Module 1 AUTH-D09–D13/AUTH-D17 and Module 2 ORG-D31–D39. Exact relational shape, constraints, and migration remain engineering design; this section does not approve a migration.

### 7.1 Canonical identity rules

1. **One global User per person.** A User has one globally unique, normalized email identity and one credential identity for the demo. Duplicate per-College User records are not the target model.
2. **Global account status is separate from membership status.** User.status is the authoritative account lifecycle field: `INVITED`, `ACTIVE`, `SUSPENDED`, `DEACTIVATED`, `ARCHIVED`. Only `ACTIVE` Users may authenticate. The redundant `User.isActive` field is not authoritative and is to be removed from the target model.
3. **Membership owns tenant role and scope.** A conceptual `UserMembership` relation connects a global User to an organizational workspace and carries that membership's role, organizational scope, and membership status. A User may hold multiple memberships, including across Colleges, and activates one workspace context at a time. `SUPER_ADMIN` is platform-wide rather than tenant-scoped.
4. **Membership status is independently enforced.** A globally ACTIVE User does not gain access through a suspended or ended membership. OWN-7.4 adopts UserMembership.status PENDING/ACTIVE/SUSPENDED/ENDED; ENDED is terminal; transitions per OWN-7.10.
5. **Organizational status is a third layer.** Effective access requires the relevant College, Department, and Section ancestors to be ACTIVE. Their statuses are independent; a parent status does not rewrite child status. A non-ACTIVE College blocks protected requests and new logins for memberships in that College, without disabling the global User or unrelated memberships.

### 7.2 Scope and relationship rules

- The membership model must represent the authorized College and, where applicable, Department, Section, and permitted Group context. The exact table/column layout and whether Group scope is represented directly or through a separate membership relation remain schema-design questions.
- A Manager is created at College + Department level and the HOD assigns one or more Sections (OWN-7.11). Each active context remains bounded to that membership. A Student may have no Section at provisioning; once assigned, exactly one active Department + Section per College (OWN-7.7); without a Section, no Section-restricted resources.
- A Department has one HOD reference. The HOD candidate must be an ACTIVE User with an HOD membership for the same College and target Department. The adopted decision retains the `Department.hodId` concept; this review does not silently change its foreign-key target.
- `academicBatch` is dropped in v1 (OWN-7.5); no field or entity, and no eligibility rule depends on it.
- Parent-child organization writes require foreign-key integrity and transaction boundaries. Department/Section parent changes are controlled migrations, not ordinary edits; see ORG-D22, ORG-D27, and ORG-D38.

### 7.3 Session and membership lifecycle rules

- A session/workspace context must be attributable to the membership it is authorizing so a membership-only change can revoke the affected sessions without revoking unrelated memberships.
- Password change/reset, global account lifecycle changes, and email change revoke all sessions as specified by AUTH-D13. Role/Department/Section changes and membership suspension/removal revoke only affected membership sessions.
- On an affected membership change, require authentication/workspace selection again. Do not preserve a stale role/scope claim as authorization.
- The conceptual schema's `RefreshSession` currently has `userId` but no explicit membership/workspace reference. The target must support membership-scoped revocation; whether this is a foreign key or another server-validated session-context representation is not yet approved.

### 7.4 Supplied-schema delta

| Existing source shape | Adopted target direction | Engineering decision still required |
|---|---|---|
| `Role` enum omits `FINANCE_TEAM` | Add `FINANCE_TEAM` as a first-class role, with tenant role assignment held by membership | Exact enum migration and compatibility/backfill |
| `EntityStatus` omits `INVITED` | Global `User.status` supports `INVITED` and is authoritative | Enum migration and existing-record backfill |
| `User.role`, `collegeId`, `departmentId`, `sectionId` | Membership is the authorization source of truth; direct User fields must not authorize tenant access | Retain/remove/derive legacy fields and backfill strategy |
| `User.isActive` duplicates `User.status` | Remove redundant `isActive` from the target model | Migration order and compatibility window |
| No `UserMembership` entity | Introduce a membership relation sufficient for global identity, multiple workspaces, role and scope | Exact fields, cardinalities, membership status lifecycle, uniqueness, indexes and historical retention |
| `RefreshSession` has no membership context | Support session revocation by affected membership | FK versus equivalent secure representation; token/cache invalidation behavior |

### 7.5 Identity/membership exit checklist

- [ ] Finalize the `UserMembership` entity and its cardinalities without duplicating the canonical User.
- [x] Membership status values and transitions adopted (OWN-7.4, OWN-7.10; Finance has no Student membership management, OWN-12.5).
- [ ] Define the migration/backfill for legacy User role and organization columns, including conflict detection where one legacy User row implies multiple memberships.
- [ ] Define how the active membership is selected, switched, validated server-side, and bound to each session/request.
- [ ] Define membership-scoped session revocation and prove unrelated memberships remain usable.
- [ ] Add FK, unique, and lookup index definitions only after the above choices are approved.
- [ ] Reconcile Department.hodId with the membership model while preserving the adopted one-HOD-per-Department rule.

**Readiness:** Identity and membership product direction is adopted, but the target relational model and migration are still P0 engineering blockers. Do not mark this gate complete merely because the `UserMembership` concept appears in the specifications.
