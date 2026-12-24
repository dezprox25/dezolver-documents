# 03 — Module Boundaries and Ownership

**Status:** Owner map derived from the cross-module review. Code-level enforcement is proposed.

## 1. Why boundaries are essential

A modular monolith is not created merely by placing files in folders. Each module must own its authoritative business state, business rules, transitions, persistence writes, public interfaces, event production and required authorization/audit policy. Other modules may collaborate only through public application interfaces or governed events.

## 2. Ownership matrix

| Module | Authoritative responsibility | Main dependencies / consumers | Open gate |
|---|---|---|---|
| M1 Authentication & User Lifecycle | Global User, membership, session and account status | M2, M3, M13, M15, M17 | Membership schema and lifecycle |
| M2 College / Department / Section | College, Department, Section and onboarding | M1, M3, M13, M15 | Organization and onboarding decisions |
| M3 Subscription & Seat Management | Plans, quotes, subscriptions, financial state, payment-provider authority, seat ledger and reconciliation | M1, M2, M13, M15, M17, M18 | Refund/webhook/seat schema |
| M4 Course & Enrollment | Course, audience, enrollment and course completion | M1, M2, M5, M8, M9, M13, M16 | Enrollment status and integration contract |
| M5 Problem Management | Problem, TestCase and immutable ProblemVersion | M4, M6, M7, M8, M9, M11, M15 | Version pinning and target schema |
| M6 Code Submission & Judge0 | CodeSubmission parent, SubmissionRun, JudgeRun, attempt and submission lifecycle | M5, M7, M8, M9, M11, M13, M15, M16 | Adopted schema, outbox and ID namespace |
| M7 Test Case Evaluation | Testcase execution, deterministic aggregation, processing/verdict separation and SubmissionGraded | M6, M8, M9, M11, M13, M16 | Result schema and event dedupe |
| M8 Labs & Lab Scoring | Lab assignment revision, LabSubmission, deadline and score projection (no Course link, OWN-16.25) | M2, M5, M6, M7, M10, M13, M15, M16, M18 | Revision, score history and audit |
| M9 Assessments | Assessment revision/attempt, finish/finalization, score aggregation and result release | M4, M5, M6, M7, M10, M13, M15, M16, M17, M18 | Attempt/revision and concurrency |
| M10 Groups | Group, GroupMember and GroupLab/GroupContest/GroupCourseProblem relationships | M4, M8, M9, M11, M13, M15 | Membership history and scope decisions |
| M11 Contests | Contest, participation, submission linkage, scoring, penalties, ranking and tie rules | M6, M7, M10, M12, M13, M16, M17 | Registration/scoring decisions |
| M12 Certificates | Eligibility, issue/reissue, templates, artifacts and verification | M4, M11, M13, M15, M16, M17, M18 | Certificate lifecycle |
| M13 Notifications | Recipient resolution, inbox, channels, templates and delivery | Owner-module events | Envelope, dedupe and delivery history |
| M14 Support Tickets | Requester/staff workflow, comments, assignment, escalation and SLA | M13, M15, M18 | Ticket decisions and status history |
| M15 Audit Logging | Canonical audit record, event taxonomy, actor/subject/target, access and retention | All modules | AUD-D07/D08/D17 and global durability |
| M16 Student Analytics | Metric definitions, progress/rating aggregation, privacy and projections | M4, M8, M9, M11, M12 | Source model and metric definitions |
| M17 Functional State Machines | Shared transition framework and lifecycle invariants; domain owner remains authority | M1–M16, M18 | State transition decisions and fields |
| M18 Edge Cases & Failure Handling | Shared errors, idempotency, retry, outbox/DLQ, degraded dependency, health and recovery | M1–M17 | Recovery and outbox decisions |

## 3. Domain interaction map

```mermaid
flowchart TB
 M5[M5 Problem + version] --> M6[M6 Submission]
 M6 --> M7[M7 Evaluation]
 M4[M4 Course + enrollment]
 M8[M8 Labs]
 M9[M9 Assessments]
 M7 --> M8
 M7 --> M9
 M7 --> M11[M11 Contests]
 M10[M10 Groups] --> M8
 M10 --> M9
 M10 --> M11
 M11 --> M12[M12 Certificates]
 M4 --> M12
 M13[M13 Notifications] -. approved owner events .-> M6
 M15[M15 Audit] -. governed audit records .-> M6
 M16[M16 Analytics] -. approved read projections .-> M7
 M18[M18 Recovery] -. retry and delivery mechanics .-> M6
```

Labs and Assessments are never linked to Courses (OWN-16.25, ASMT-D07); M4 feeds only Certificates. Dashed links represent cross-cutting integration; they do not grant write access to another module's records.

## 4. Dependency and data rules

1. A module calls another module's public application interface for immediate decisions.
2. Events are used only after envelope, payload and delivery contracts are approved.
3. A module never writes another module's authoritative tables.
4. A module never imports another module's private repository, ORM entity or internal service.
5. Read projections may serve dashboards but do not replace owner state.
6. A worker reloads the owner record and revalidates lifecycle/authorization; a queue payload is not authority.
7. Every cross-module action identifies initiating actor, tenant context, target resource and audit requirements.
8. Technical shared code may be reused; shared business rules must remain with their domain owner.
9. Production code outside the owning module does not write its tables either. Each exception needs the owner's approval and is listed in `PLATFORM_TABLES` in `tests/architecture/table-ownership.ts` (OWN-18.6).

## 5. Recommended internal structure

```text
src/modules/<domain>/
  presentation/       # routes/controllers, request DTOs
  application/        # commands, queries, use cases, ports
  domain/             # entities, policies, value objects, transitions
  infrastructure/     # ORM adapters, provider/queue adapters
  contracts/          # public types and integration contracts
  tests/              # unit, integration and contract tests
  module.ts            # composition/export boundary
```

Another module imports only `contracts/`. `module.ts` (`<domain>.module.ts`) is imported only by the application-level composition, which connects the modules (OWN-18.5).

NestJS is the selected framework (OWN-1.2): NestJS modules/providers enforce the boundary, with restricted imports checked in CI. "ORM adapters" here means the typed query layer over SQL-migration-defined tables (Kysely; OWN-1.3, OWN-12.1).

## 6. Data ownership map

| Domain data | Write owner |
|---|---|
| User, Membership, Session | M1 |
| College, Department, Section, Onboarding | M2 |
| Plan, Quote, Subscription, Invoice, Payment, Refund, Seat ledger | M3 |
| Course, CourseSection, Enrollment | M4 |
| Problem, TestCase, ProblemVersion | M5 |
| CodeSubmission, SubmissionRun, JudgeRun | M6 |
| Testcase execution and evaluation aggregate | M7 |
| Lab revisions, LabSubmission and score projection | M8 |
| Assessment revision, attempt and result | M9 |
| Group and membership links | M10 |
| Contest, participant, score and ranking | M11 |
| Certificate template, issue and verification | M12 |
| Notification and delivery state | M13 |
| Support ticket and comments | M14 |
| Audit records | M15 |
| Analytics projections | M16 |
| Shared transition framework metadata | M17; domain state stays with owner |
| Retry/outbox/recovery metadata | M18; domain state stays with owner |

Physical table names and fields must come from an approved target schema, not this logical matrix.

## 7. How to enforce boundaries

- Add import/dependency rules that expose only module contracts.
- Detect circular dependencies in CI.
- Prevent modules from using private persistence adapters of other modules.
- Add architecture tests for table ownership and contract usage.
- Require module owner, schema impact, event impact, tenant scope, audit and QA notes in pull requests.
- Test public application interfaces instead of reaching into internal services.

## 8. Logical groupings are not microservices

The six domain groups are planning and ownership conveniences. Keep them inside the core backend initially. Extract a service only through a separate ADR with stable API/data contracts, dedicated operational ownership and measurable scaling or release need.
