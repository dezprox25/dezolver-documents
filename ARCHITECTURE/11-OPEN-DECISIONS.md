# 11 — Open Decisions and Approval Checklist

**Status:** Living register. This page separates source facts, proposals and unresolved choices. Realigned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-x.y IDs), which wins where they differ (OWN-1.12). The Session 12 follow-ups (F-1…F-16) are resolved by OWN-12.1–OWN-12.16 and OWN-12.3a (Baseline §11).

## 1. Architecture decision register

| ID | Decision | Recommendation / decision | Owner | Status |
|---|---|---|---|---|
| ADR-001 | Core architecture | Modular monolith + isolated workers + Judge0 boundary; new build from these documents (OWN-1.1) | Product/Engineering | CLOSED — signed off 28 Nov 2026 (§7, OWN-17.8); new-build decided (OWN-1.1); HR/payroll out of scope (OWN-12.16) |
| ADR-002 | Backend framework | NestJS + TypeScript | Engineering | CLOSED (OWN-1.2) |
| ADR-003 | ORM / data access | Hand-written SQL migrations are the source of truth + Kysely typed query layer; not TypeORM, not Prisma | Engineering/DB | CLOSED (OWN-1.3, OWN-12.1) |
| ADR-004 | Database | PostgreSQL 17, latest minor release; one authoritative relational database | Engineering/DB | CLOSED (OWN-1.10) |
| ADR-005 | Queue | PostgreSQL-backed submission queue (`FOR UPDATE SKIP LOCKED`, renewable lease); round-robin per College when claiming, FIFO within a College (OWN-3.4); no SQS, no BullMQ for jobs | Platform | CLOSED (OWN-1.4, OWN-3.4) |
| ADR-006 | Workers | Two workers: submission worker; platform worker (notifications, files, certificates, Problem bulk import jobs) | Platform | CLOSED (OWN-1.7; bulk import OWN-14.1) |
| ADR-007 | Judge0 hosting | Public Judge0 CE for dummy, non-sensitive data only during early development; official upstream Judge0 CE, pinned tested release, Docker Compose on AWS EC2 before any real College data (OWN-1.5, OWN-2.8) | Platform/Security | CLOSED (OWN-1.5, OWN-2.8, OWN-12.2; no separate VPS path) |
| ADR-008 | Hosting | AWS `ap-south-1` (Mumbai). Render is the legacy app's host only, not a target | Platform | CLOSED (OWN-1.6) |
| ADR-009 | Event/outbox | Versioned event + transactional outbox in PostgreSQL + idempotent consumers | Owners/M18 | ADOPTED (FSM-D15, AUD-D07, NOTIF-D25; demo persistence OWN-2.6) |
| ADR-010 | Service extraction | Criteria-based gradual extraction only | Product/Engineering | PROPOSED |
| ADR-011 | Realtime | REST polling only in v1; no WebSocket or Socket.IO | Product/Engineering | CLOSED (OWN-1.8) |
| ADR-012 | Cache / rate limiting | Redis deferred; PostgreSQL-backed atomic rate limiting and OTP/request tracking; ElastiCache optional/later; architecture Redis-ready | Platform | CLOSED (OWN-1.9) |
| ADR-013 | Frontend | React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui, static hosting | Engineering | CLOSED (OWN-1.11) |

## 2. Source facts and discrepancies

| Topic | Source evidence | Action |
|---|---|---|
| Role model | Legacy extracted schema Role enum omitted FINANCE_TEAM | **Resolved:** FINANCE_TEAM is an adopted tenant role (Baseline 2026-11-11 RBAC; Target Schema Blueprint; demo schema `user_role`). Only the enum compatibility migration remains a schema task |
| User status | Legacy EntityStatus omitted INVITED | **Resolved:** FSM-D08 adopts INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED; invitation-based activation per OWN-2.1 |
| Product scope | Legacy app README describes competitive programming plus HR/payroll; documentation repo specifies 18-module college platform | New build from these documents (OWN-1.1); HR/payroll out of scope (OWN-12.16) |
| Backend | Legacy app documents Express 4 | Superseded: NestJS (OWN-1.2) |
| ORM | Legacy app documents TypeORM | Superseded: hand-written SQL migrations + Kysely (OWN-1.3, OWN-12.1) |
| Database | Legacy app and source schema document relational/PostgreSQL model | PostgreSQL 17 (OWN-1.10); approve target schema |
| Queue | Legacy app documents Redis/ioredis | Superseded: PostgreSQL-backed queue (OWN-1.4) |
| Judge0 | Legacy app uses the public endpoint | Public CE for dummy data only; self-hosted official Judge0 CE on EC2 before real data (OWN-1.5, OWN-12.2) |
| Events/outbox | Outbox adopted (FSM-D15, AUD-D07, NOTIF-D25) | Implement; remaining M13/M15/M17/M18 detail per module decisions and agent-drafted catalogues (OWN-11.3, OWN-11.4) |
| Modules 10–18 | Baseline 2026-11-11 and 2026-11-16 adopt the decisions | Apply to module documents (OWN-4.1) before readiness declaration |

## 3. Event, notification, audit and recovery gates

- [ ] Approve event envelope and version compatibility.
- [x] Owner transaction/outbox model adopted (FSM-D15, AUD-D07, NOTIF-D25; OWN-2.6).
- [ ] Approve dispatcher claim/lease and acknowledgment (renewable 30-second lease per ERR-D28; PostgreSQL queue per OWN-1.4).
- [ ] Approve consumer dedupe transaction and idempotency key.
- [ ] Approve partial multi-consumer success behavior.
- [ ] Approve retry classes/backoff/max attempts/max age.
- [ ] Approve ordering and concurrency rules.
- [ ] Approve DLQ retention/replay authorization/audit.
- [ ] Close M13 delivery state and recipient/channel dedupe.
- [x] M15 audit failure semantics decided: selective fail-closed for privileged and security-sensitive events; durable de-duplicated retry for ordinary events (OWN-3.1).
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
- [ ] No migration outside local Docker and CI until approved register and deployment plan (OWN-18.4).

## 5. Security and operations gates

- [ ] Confirm role/permission matrix and active membership.
- [ ] Mandatory TOTP MFA with recovery codes, backend-enforced, for SUPER_ADMIN and FINANCE_TEAM before go-live; no impersonation in v1 (OWN-13.20). 10 single-use hashed recovery codes; audited reset by another active SUPER_ADMIN with re-enrolment (OWN-15.4) (amended by OWN-15.4, 2026-11-23).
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

Answers recorded 16 November 2026 (Baseline 2026-11-16); updated 23 November 2026 (Baseline §12):

1. Is dezolver-documents the authoritative target specification repo and Dezolver the application repo? — **Answered:** new build from these documents; the legacy app is not evolved or reused (OWN-1.1).
2. Is the product exclusively the 18-module college platform, or do legacy HR/payroll capabilities remain in scope? — **Answered:** out of scope (OWN-1.1, OWN-12.16).
3. Should Express + TypeORM be preserved, or should NestJS/another ORM be assessed in a separate migration? — **Answered:** NestJS (OWN-1.2); hand-written SQL migrations + Kysely (OWN-1.3, OWN-12.1).
4. What are expected college count, concurrent students, peak submissions/minute and typical execution duration? — **Answered (pilot engineering targets, not SLAs):** 1–3 Colleges; up to 2,000 Students per College; up to 300 concurrent Students in one live contest; submission result within 15 s p95; API under 500 ms p95; 99.5% term-time uptime; RPO 24 h; RTO 8 h; load test before the first live College (OWN-5.4). Bounded execution concurrency, FIFO per College, round-robin across Colleges; p95 proven by load test (OWN-12.15). Demo load-test target 500 active users and 150 simultaneous submission requests, with provisional infrastructure sizes (OWN-14.2).
5. Will Judge0 be hosted by a provider or self-hosted in an isolated environment? — **Answered:** public CE for dummy data only, then official Judge0 CE self-hosted on AWS EC2 before real data (OWN-1.5, OWN-2.8, OWN-12.2).
6. Which hosting platform must run API, workers and PostgreSQL? — **Answered:** AWS `ap-south-1` (OWN-1.6); Redis deferred (OWN-1.9).
7. Which notification channels are in v1? — In-app and email (Amazon SES `ap-south-1` via API or SMTP endpoint, sender `no-reply@dezprox.com`; OWN-10.8, OWN-12.3, OWN-12.3a); no realtime push (OWN-1.8).
8. What are retention/privacy requirements for source code, submissions, audit records and generated artifacts? — **Answered:** OWN-11.1 (DPDP Act roles, erasure/anonymisation) and OWN-11.2 (retention defaults); legal review required before real students.

## 7. Approval record

| Role | Name | Decision | Date | Notes |
|---|---|---|---|---|
| Product owner (final approval) | Bharanidharan (CPO) | Approved | 28 Nov 2026 | OWN-5.5; recorded by the owner (OWN-17.8) |
| Backend lead | Dinesh (CTO) | Approved | 28 Nov 2026 | OWN-5.5; recorded by the owner (OWN-17.8) |
| Security owner | Dinesh (CTO) | Approved | 28 Nov 2026 | OWN-5.5; recorded by the owner (OWN-17.8) |
| Platform/DevOps owner | Dinesh (CTO) | Approved | 28 Nov 2026 | OWN-5.5; recorded by the owner (OWN-17.8) |
| QA owner | Mohan (COO) | Approved | 28 Nov 2026 | OWN-5.5; recorded by the owner (OWN-17.8) |

Platform SUPER_ADMIN accounts (Agnel (CEO), Bharanidharan (CPO), Mohan (COO), Dinesh (CTO)) do not by themselves grant approval authority (OWN-5.5).

## 8. Definition of architecture-ready

The system is architecture-ready only when the ADR and framework/infra choices are approved, ownership is reflected in code/database access, schema/migrations are approved, M6/M7 execution contracts are complete, event/audit/notification/recovery contracts are adopted, multi-tenant controls are testable and operational owners/runbooks exist.

A document's existence is not proof that the implementation has passed these gates.
