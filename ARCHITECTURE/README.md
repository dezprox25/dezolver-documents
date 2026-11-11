# DEZOLVER Architecture Documentation

**Status:** Proposed target architecture; approval gates are explicit.

## Recommendation

Adopt a **modular monolith with separately deployable asynchronous workers and an isolated Judge0 execution boundary**. Keep the 18 functional modules as logical business modules, not 18 microservices. Start with one authoritative relational database and explicit table ownership. Approve event/outbox, audit, queue and recovery contracts before implementation.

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
- [Application repository](https://github.com/dezprox25/Dezolver) — its current `ARCHITECTURE.md` documents Express 4, TypeORM, PostgreSQL, Redis, Judge0, React/Vite, Socket.IO and Render.

## Important status distinction

This pack separates current application facts, adopted module decisions, proposed architecture and unresolved decisions. The target schema blueprint/migration register are planning artifacts; no migration is approved here. Shared event/outbox policy remains proposed and M13/M15/M17/M18 owner decisions remain open. Module 10–18 decisions must be closed through their existing decision process.

**Reviewed:** 10 November 2026.