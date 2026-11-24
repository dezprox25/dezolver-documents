# DEZOLVER

DEZOLVER is a multi-tenant academic coding and learning platform. This repository holds its functional specifications, source-document extracts, architecture decisions, cross-module reviews, deployment guidance, and draft demo implementation contracts. It contains no application code.

> **New here?** Start with the [DEZOLVER Project Overview](./DEZOLVER-PROJECT-OVERVIEW.md): what the platform is, all 325 functions in brief, the architecture and the infrastructure, in plain language.

## Current status (16 November 2026)

**Overall: NOT IMPLEMENTATION-READY.** Readiness is tracked per area in [BUILD-READINESS](./BUILD-READINESS/README.md) (OWN-6.2). No single score is given.

| Area | Status | Where to look |
|---|---|---|
| Documentation (functional specifications and product decisions) | All product decisions are recorded: Modules 1–9 in their `ADOPTED-DECISIONS.md`; Modules 10–18 in the [Product Decision Baseline 2026-11-11](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md); platform choices and follow-ups in the [addendum of 2026-11-16](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) (OWN-1.1 … OWN-12.16). Applying them to every module document is in progress. | [Document Readiness Review](./BUILD-READINESS/02-DOCUMENT-READINESS-REVIEW.md) |
| Architecture / specification | Technology stack chosen (below). `ARCHITECTURE/` and `STARTER-INFRASTRUCTURE/` are being aligned to it. Still to be drafted for approval: OpenAPI contract (OWN-5.2), engineering standards (OWN-5.3), test fixture plan (OWN-5.6), notification catalogue (OWN-10.9), audit event manifest (OWN-11.3), state-transition catalogue (OWN-11.4), analytics definitions (OWN-11.5). | [Cross-Module Review](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/README.md), [Implementation Readiness](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md) |
| Implementation | Not started. The demo schema and seed are drafts that need the corrections listed in the readiness review (e.g. R-B05–R-B07). | [Demo implementation](#demo-implementation) |
| Testing / deployment | No QA case has been executed; nothing is deployed. | [BUILD-READINESS](./BUILD-READINESS/README.md) |

### Document precedence (OWN-1.12)

When documents disagree, the higher one wins: (1) Product Decision Baselines, newest first; (2) module `ADOPTED-DECISIONS.md`; (3) `TARGET-SCHEMA-BLUEPRINT.md`; (4) module README / function specifications / QA cases; (5) Demo Implementation Pack and demo SQL; (6) `ARCHITECTURE/`; (7) `STARTER-INFRASTRUCTURE/`; (8) `docs/source-text/` (read-only evidence).

### Chosen stack (OWN-1.x, OWN-12.x)

- **New build** from these documents; the old application is not reused. HR/payroll features of the old app are out of scope (OWN-1.1, OWN-12.16).
- **Backend:** NestJS + TypeScript (OWN-1.2). **Database:** PostgreSQL 17 (OWN-1.10); hand-written SQL migrations are the schema source of truth, with the **Kysely** typed query layer (OWN-1.3, OWN-12.1).
- **Queue:** PostgreSQL-backed submission queue (`FOR UPDATE SKIP LOCKED`, renewable lease); no SQS, no BullMQ (OWN-1.4). Round-robin across Colleges, FIFO within a College, bounded execution concurrency (OWN-3.4, OWN-12.15). Transactional outbox in PostgreSQL (OWN-2.6).
- **Redis:** deferred for the demo phase; rate limiting and OTP tracking are PostgreSQL-backed (OWN-1.9).
- **Realtime:** REST polling only; no WebSocket or Socket.IO in v1 (OWN-1.8).
- **Workers:** two — submission worker and platform worker (OWN-1.7).
- **Judge0:** official Judge0 CE. Public Judge0 CE with dummy, non-sensitive data only in early development; self-hosted Judge0 CE (Docker Compose) on AWS EC2 before any real College or Student data (OWN-1.5, OWN-2.8, OWN-12.2). Languages: C++, Java, JavaScript, Python (OWN-2.3).
- **Hosting:** AWS ap-south-1 (Mumbai) (OWN-1.6) with PostgreSQL 17; ElastiCache is optional/deferred (OWN-1.9); Judge0 on EC2 (OWN-12.2). **Email:** Amazon SES, sender `no-reply@dezprox.com` (OWN-10.8, OWN-12.3, OWN-12.3a).
- **Frontend:** React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui (OWN-1.11); UI reference: the Figma prototype at https://dezolver.figma.site/ (OWN-12.14). Package manager npm (OWN-5.3).

## Start here

1. [Build Readiness](./BUILD-READINESS/README.md) — plan, readiness review and owner decisions.
2. [Functional Specification index](./FUNCTIONAL-SPECIFICATION/README.md) — module inventory, evidence status, function and QA coverage.
3. [Cross-Module Review](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/README.md) — schema, RBAC, event, QA and implementation-readiness registers, and the Product Decision Baselines.
4. [Architecture](./ARCHITECTURE/README.md) — system boundaries, data, Judge0, security and deployment decisions.
5. [Starter Infrastructure](./STARTER-INFRASTRUCTURE/README.md) — first-deployment infrastructure and provisioning.
6. [Source documentation](./docs/README.md) — source PDFs and extracted text.

## Demo implementation

- [Demo folder README](./IMPLEMENTATION/demo/README.md) — what the demo schema and seed contain and how they map to the decisions.
- [Demo implementation contract](./IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md) — golden path `College → Department → Section → Student → Published Problem → Code Submission → Judge0 → Evaluation`. **Since OWN-16.6/16.7 (24 Nov 2026) the demo also includes the main features: Courses, Labs, Assessments, Groups, Contests, Certificates and Student Analytics** (pack §8a; SQL drafted in `003_demo_main_features.sql`, not executed). It lists 19 demo endpoints; only `POST /submissions` has a fully specified request and response. The demo also includes organisation management (OWN-2.4), whose endpoints are not yet in the pack. The full API contract will be drafted as OpenAPI for approval (OWN-5.2).
- [Demo PostgreSQL schema](./IMPLEMENTATION/demo/001_demo_schema.sql) and [demo seed data](./IMPLEMENTATION/demo/002_demo_seed.sql) — drafts, not yet executed against PostgreSQL.
- [Product Decision Baseline, 11 November 2026](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md)
- [Product Decision Baseline addendum, 16 November 2026](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)

## Historical specifications

The historical Module 01–18 documentation and legacy forensic observations (`functional-spec-from-old code/`) are preserved in git history at commit `3b73b7c` (the parent of `ea5d624`, which deleted the folder). They are evidence only. Active target behavior follows the precedence rule above.

## Repository conventions

- Functional specifications define target behavior; source extracts preserve supplied evidence.
- Adopted decisions are not proof of implementation.
- Schema migration planning is separate from schema execution.
- Never add credentials, live API keys, student data or private Judge0/testcase payloads to this repository.
- Production release requires implementation, security and QA evidence recorded against the readiness gates.
