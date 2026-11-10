# 11 — Open Decisions and Approval Checklist

**Status:** Living register. This page separates source facts, proposals and unresolved choices.

## 1. Architecture decision register

| ID | Decision | Recommendation | Owner | Status |
|---|---|---|---|---|
| ADR-001 | Core architecture | Modular monolith + isolated workers + Judge0 boundary | Product/Engineering | PROPOSED |
| ADR-002 | Backend framework | Keep Express initially or separately evaluate NestJS | Engineering | OPEN |
| ADR-003 | ORM | Retain TypeORM initially; assess migration separately | Engineering/DB | PROPOSED |
| ADR-004 | Database | Retain PostgreSQL relational model initially | Engineering/DB | SOURCE DOCUMENTED; target confirm |
| ADR-005 | Queue | Validate Redis usage; assess BullMQ/alternative | Platform | OPEN |
| ADR-006 | Workers | Separate submission, notification and platform workers | Platform | PROPOSED |
| ADR-007 | Judge0 hosting | Choose hosted endpoint or isolated self-hosted execution | Platform/Security | OPEN |
| ADR-008 | Hosting | Current app docs show Render; verify target worker capability | Platform | CURRENT DOCS / VERIFY |
| ADR-009 | Event/outbox | Versioned event + durable intent + idempotent consumers | Owners/M18 | PROPOSED |
| ADR-010 | Service extraction | Criteria-based gradual extraction only | Product/Engineering | PROPOSED |

## 2. Source facts and discrepancies

| Topic | Source evidence | Action |
|---|---|---|
| Role model | RBAC includes FINANCE_TEAM; extracted schema Role enum omits it | Reconcile |
| Product scope | App repo README describes competitive programming plus HR/payroll; documentation repo specifies 18-module college platform | Confirm retained product scope |
| Backend | App repo architecture documents Express 4 | Decide whether to retain or migrate separately |
| ORM | App repo documents TypeORM | Avoid assuming Prisma migration |
| Database | App repo and source schema document relational/PostgreSQL model | Approve target schema |
| Queue | Redis/ioredis documented; durable delivery contract not established by those docs | Inspect implementation and approve semantics |
| Judge0 | External endpoint documented; target isolation/capacity not verified | Approve execution infrastructure |
| Events/outbox | Cross-module proposal exists; global policy remains open | Close M13/M15/M17/M18 |
| Modules 10–18 | Owner decisions remain open/deferred in source reviews | Complete decisions before readiness declaration |

## 3. Event, notification, audit and recovery gates

- [ ] Approve event envelope and version compatibility.
- [ ] Approve owner transaction/outbox model.
- [ ] Approve dispatcher claim/lease and acknowledgment.
- [ ] Approve consumer dedupe transaction and idempotency key.
- [ ] Approve partial multi-consumer success behavior.
- [ ] Approve retry classes/backoff/max attempts/max age.
- [ ] Approve ordering and concurrency rules.
- [ ] Approve DLQ retention/replay authorization/audit.
- [ ] Close M13 delivery state and recipient/channel dedupe.
- [ ] Close M15 AUD-D07 durability/failure semantics.
- [ ] Close M15 AUD-D08 duplicate handling.
- [ ] Close M15 AUD-D17 subject/scope context encoding.
- [ ] Preserve M8 LAB-D35 without generalizing it.
- [ ] Close M17 lifecycle/transition decisions.
- [ ] Close M18 error/recovery/health/readiness decisions.

## 4. Data/schema gates

- [ ] Confirm target schema blueprint and module-owner approval.
- [ ] Reconcile blueprint and migration register.
- [ ] Confirm M1 membership, session and invitation state.
- [ ] Confirm M2 onboarding and active hierarchy behavior.
- [ ] Confirm M3 payment/refund/webhook/seat ledger.
- [ ] Confirm M5 ProblemVersion and TestCase version binding.
- [ ] Confirm M6 SubmissionRun/JudgeRun/attempt model and ID namespace migration.
- [ ] Confirm M7 aggregate result and processing/verdict separation.
- [ ] Confirm M8 revisions, LabSubmission and score history.
- [ ] Confirm M9 revisions, attempts, finalization and result release.
- [ ] Confirm M10 group membership history and scope.
- [ ] Confirm M11 participation, scoring, penalties and tie-break.
- [ ] Confirm M12 certificate lifecycle and artifacts.
- [ ] Confirm M13 delivery history/dedupe.
- [ ] Confirm M14 status transitions/SLA/history.
- [ ] Confirm M15 audit schema, allowlist and retention.
- [ ] Confirm M16 metric sources and projection rebuild.
- [ ] Confirm M18 outbox/consumer/retry/DLQ/replay/health model.
- [ ] No migration until approved register and deployment plan.

## 5. Security and operations gates

- [ ] Confirm role/permission matrix and active membership.
- [ ] Test query-level tenant isolation.
- [ ] Test department, section, group and ownership enforcement.
- [ ] Confirm Judge0 sandbox and network restrictions.
- [ ] Confirm browser cannot call Judge0 directly.
- [ ] Confirm secret storage and rotation.
- [ ] Confirm backup and restore.
- [ ] Confirm queue persistence and recovery.
- [ ] Confirm worker concurrency and graceful shutdown.
- [ ] Confirm observability, SLOs, alerts and incident owners.
- [ ] Confirm rollback and schema compatibility.
- [ ] Run tenant-isolation, duplicate-delivery and failure-injection QA.

## 6. Questions for design review

1. Is dezolver-documents the authoritative target specification repo and Dezolver the application repo?
2. Is the product exclusively the 18-module college platform, or do legacy HR/payroll capabilities remain in scope?
3. Should Express + TypeORM be preserved, or should NestJS/another ORM be assessed in a separate migration?
4. What are expected college count, concurrent students, peak submissions/minute and typical execution duration? These drive worker and Judge0 sizing.
5. Will Judge0 be hosted by a provider or self-hosted in an isolated environment?
6. Which hosting platform must run API, workers, Redis and PostgreSQL?
7. Which notification channels are in v1: in-app, email, SMS, WhatsApp, push or realtime?
8. What are retention/privacy requirements for source code, submissions, audit records and generated artifacts?

## 7. Approval record

| Role | Name | Decision | Date | Notes |
|---|---|---|---|---|
| Product owner | TBD | Pending | — | — |
| Backend lead | TBD | Pending | — | — |
| Security owner | TBD | Pending | — | — |
| Platform/DevOps owner | TBD | Pending | — | — |
| QA owner | TBD | Pending | — | — |

## 8. Definition of architecture-ready

The system is architecture-ready only when the ADR and framework/infra choices are approved, ownership is reflected in code/database access, schema/migrations are approved, M6/M7 execution contracts are complete, event/audit/notification/recovery contracts are adopted, multi-tenant controls are testable and operational owners/runbooks exist.

A document's existence is not proof that the implementation has passed these gates.
