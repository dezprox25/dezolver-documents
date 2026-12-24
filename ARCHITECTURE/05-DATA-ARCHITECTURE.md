# 05 — Data Architecture

**Status:** Planning guidance only. This document does not authorize schema migrations; OWN-18.4 authorises them for local Docker and CI.

## 1. Database strategy

Use one authoritative relational database initially: **PostgreSQL 17, latest minor release** (OWN-1.10). PostgreSQL also holds the transactional outbox and the submission/job queue (OWN-1.4) and the atomic rate-limit and OTP/request-tracking state while Redis is deferred (OWN-1.9); it is the only durable store. Relational integrity and transactions are useful for organization, membership, billing, enrollment and assessment workflows.

Do not create a database per module at the start. Physical splitting would introduce cross-service consistency and distributed transaction problems before module ownership and target schema are finalized.

## 2. One database does not mean shared write access

Each domain module owns its authoritative tables and state. Other modules use public application interfaces or approved read projections. They do not write the owner's tables. Admin/reporting access must be explicit and governed, not used as a shortcut around ownership.

## 3. Logical domains

```mermaid
flowchart TB
 subgraph DB[One relational database initially]
  IAM[Identity / membership / sessions]
  ORG[College / department / section]
  COM[Plan / quote / subscription / invoice / payment]
  ACAD[Course / enrollment / problem / versions]
  EXEC[Submission / runs / evaluation]
  ACT[Lab / assessment / group / contest]
  PLAT[Certificate / notification / support / audit]
  READ[Analytics projections]
 end
 IAM --> ORG
 ORG --> COM
 ACAD --> EXEC
 EXEC --> ACT
 ACT --> PLAT
 ACAD --> READ
 EXEC --> READ
 ACT --> READ
```

Arrows indicate logical dependency, not permission to write another domain's records.

## 4. Target schema reconciliation gates

The source schema includes organization, billing, academic content, code submissions, labs, assessments, contests, groups, certificates, tickets and notifications. The cross-module review identifies target concepts requiring owner reconciliation, including:

- M1 membership/session/invitation state;
- M2 onboarding and organization lifecycle;
- M3 refund, webhook and seat ledger;
- M5 immutable ProblemVersion and TestCase version binding;
- M6 SubmissionRun/JudgeRun/attempt;
- M7 evaluation aggregate and processing/verdict distinction;
- M8 lab revision, submission linkage and score history;
- M9 assessment revision, attempt and finalization;
- M10 group scope and membership history;
- M11 participation, scoring, penalties and ranking;
- M12 certificate lifecycle and artifacts;
- M13 notification delivery state/history;
- M15 audit metadata, scope and durability;
- M16 metrics and projection source;
- M18 outbox, consumer, retry, DLQ and replay model.

This is a reconciliation checklist, not an approved list of physical columns or tables.

## 5. Migration governance

Migrations are authorised for local Docker and CI from build card E02-T01 (OWN-18.4). Every other environment keeps its own approval. `schema_migrations`, the migration runner's register, is a platform table that no domain module owns.

For each schema change:
1. Confirm an adopted decision from the owning module.
2. Update target schema blueprint and migration register.
3. Specify defaults, nullability, backfill and compatibility.
4. Define constraints, uniqueness and indexes.
5. Design rollback/recovery and backup requirements.
6. Test on representative data.
7. Verify data integrity and query plans.
8. Approve release window and recovery plan.
9. Use expand-migrate-contract for compatibility where needed.
10. Record evidence and update documentation.

## 6. Expand-migrate-contract

```mermaid
flowchart LR
 A[Expand: add compatible fields/tables] --> B[Deploy code compatible with old/new]
 B --> C[Backfill and validate]
 C --> D[Switch reads and writes]
 D --> E[Observe and reconcile]
 E --> F[Contract: remove old structure later]
```

Avoid adding and immediately dropping columns in one breaking deployment while code and data are in transition.

## 7. Transaction and concurrency rules

- Transactions are short and owned by one module.
- Provider network calls happen outside database transactions.
- Unique constraints back approved idempotency keys. Idempotency is mandatory for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations (OWN-13.10).
- Use optimistic concurrency/version checks for race-prone state transitions and for ordinary updates of mutable records: a `version` column incremented on every update; a stale version returns HTTP 409 (OWN-13.10, ERR-D02).
- Avoid broad read-modify-write patterns that can lose updates.
- Define consistency expectations for projections and analytics.
- Do not use analytics projections as authoritative academic state.

## 8. Performance, privacy and operations

Index based on observed SQL, query plans and cardinality, not guesses. Record expected growth, tenant filters, query patterns, pagination key, idempotency key, retention and sensitivity for high-volume tables.

Protect private source code, hidden testcases, payment records, audit data and personal data. Define retention and access policies. Encrypt traffic and backups, use least-privilege database credentials and prove backup restoration.

## 9. Data access approach

**Decided:** hand-written SQL migration files are the single source of truth for the schema, with the **Kysely** typed query layer in the NestJS backend; TypeORM and Prisma are not used (OWN-1.3, OWN-12.1). The legacy application's TypeORM setup is not carried over (OWN-1.1).

## 10. Data readiness checklist

- [ ] Target schema decisions adopted by owners.
- [ ] Blueprint and migration register reconciled.
- [x] RBAC/schema FINANCE_TEAM discrepancy resolved: FINANCE_TEAM is an adopted tenant role (Baseline 2026-11-11 RBAC, Target Schema Blueprint, demo schema `user_role`); only the enum migration remains.
- [ ] Module table ownership enforced.
- [ ] Cross-module writes removed or documented exceptions approved by the owner and listed in `PLATFORM_TABLES` in `tests/architecture/table-ownership.ts` (OWN-18.6).
- [ ] Backfills and migration recovery tested.
- [ ] Retention, privacy, backup and restore controls approved.
- [ ] Critical query performance measured.
