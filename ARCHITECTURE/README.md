# DEZOLVER Architecture Documentation

**Status:** Proposed target architecture; approval gates are explicit. Technology decisions realigned 16 November 2026 to the [Product Decision Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md), which takes precedence over this folder (OWN-1.12).

## Recommendation

Adopt a **modular monolith with separately deployable asynchronous workers and an isolated Judge0 execution boundary**. Keep the 18 functional modules as logical business modules, not 18 microservices. Start with one authoritative PostgreSQL 17 database and explicit table ownership.

**Decided stack (OWN-1.1–OWN-1.11):** new build; NestJS + TypeScript; hand-written SQL migrations + Kysely (OWN-12.1); PostgreSQL 17; PostgreSQL-backed queue; two workers (submission, platform); REST polling only; Redis deferred; React + Vite + TypeScript + Tailwind CSS + shadcn/ui static SPA; AWS `ap-south-1`; Judge0 CE public for dummy data, then self-hosted on AWS EC2 (OWN-12.2). The transactional outbox is adopted. The Session 12 follow-ups are resolved by OWN-12.1–OWN-12.16 and OWN-12.3a.

## Read in order

1. [Architecture Decision Record](./01-ARCHITECTURE-DECISION-RECORD.md)
2. [System Architecture](./02-SYSTEM-ARCHITECTURE.md)
3. [Module Boundaries](./03-MODULE-BOUNDARIES.md)
4. [Backend Design](./04-BACKEND-DESIGN.md)
5. [Data Architecture](./05-DATA-ARCHITECTURE.md)
6. [Events and Resilience](./06-EVENTS-AND-RESILIENCE.md)
7. [Code Execution Architecture](./07-CODE-EXECUTION-ARCHITECTURE.md)
8. [Security and Multi-tenancy](./08-SECURITY-AND-MULTITENANCY.md)
9. [Deployment and Operations](./09-DEPLOYMENT-AND-OPERATIONS.md)
10. [Implementation Roadmap](./10-IMPLEMENTATION-ROADMAP.md)
11. [Open Decisions and Approval Checklist](./11-OPEN-DECISIONS.md)

## Infrastructure deployment blueprint

For the practical AWS demo/first-college configuration, see [`STARTER-INFRASTRUCTURE/`](../STARTER-INFRASTRUCTURE/README.md). The infrastructure pack translates the logical architecture here into selected AWS services, starter settings, network, database and object-storage configuration, queue/cache setup, security, backups, provisioning steps and scaling controls.

## Source repositories

- [Functional specifications and architecture reviews](https://github.com/dezprox25/dezolver-documents)
- [Legacy application repository](https://github.com/dezprox25/Dezolver) — its `ARCHITECTURE.md` documents Express 4, TypeORM, PostgreSQL, Redis, Judge0, React/Vite, Socket.IO and Render. It is background evidence only; it is not evolved or reused (OWN-1.1).

## Important status distinction

This pack separates legacy application facts, adopted module decisions, proposed architecture and unresolved decisions. The target schema blueprint/migration register are planning artifacts; migrations are authorised for local Docker and CI only (OWN-18.4). The transactional outbox is adopted (FSM-D15, AUD-D07, NOTIF-D25; OWN-2.6) and audit failure policy is selective fail-closed (OWN-3.1). Module 10–18 decisions are adopted in the Product Decision Baselines and are being applied to module documents (OWN-4.1).

**Reviewed:** 10 November 2026; realigned 16 November 2026.