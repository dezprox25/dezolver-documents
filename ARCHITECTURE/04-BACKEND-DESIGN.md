# 04 — Backend Design

**Status:** Proposed target structure. Framework decided: NestJS + TypeScript (OWN-1.2, [Baseline 2026-11-16](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md)). The legacy application's Express 4 stack is not reused (OWN-1.1).

## 1. Purpose

The core API should authenticate, authorize, validate and coordinate commands/queries. Business rules belong in the owning module's domain/application layers, not in HTTP controllers. Long-running execution and provider tasks belong in workers.

## 2. Layered use-case flow

```mermaid
flowchart TB
 HTTP[Route / Controller] --> DTO[Input validation + mapping]
 DTO --> APP[Application command/query handler]
 APP --> DOMAIN[Domain policy + invariants]
 DOMAIN --> PORT[Repository / provider port]
 PORT --> INFRA[Persistence / queue / provider adapter]
 INFRA --> DB[(Database or external system)]
 DB --> INFRA --> PORT --> APP --> HTTP
```

| Layer | Owns | Must not own |
|---|---|---|
| Presentation | Routes, request/response mapping and validation | Business invariants and direct SQL/ORM writes |
| Application | Use-case orchestration, transaction boundary, ports | HTTP-specific concerns and unrelated domain rules |
| Domain | Entities, policies, value objects, transitions and domain events | ORM, network calls or framework decorators |
| Infrastructure | Database adapters, external providers, queue adapters and storage | Product policy that belongs in the domain |
| Contracts | Public module interfaces and message/API schemas | Private persistence implementation |

## 3. Example command: create code submission

1. HTTP controller validates request shape and payload size.
2. Authentication resolves the actor and active membership.
3. Authorization checks action permission, college/department/section/group scope and resource ownership.
4. M6 validates target problem, availability, version and attempt rules.
5. M6 persists submission/run state under its approved transaction contract.
6. In the same transaction, M6 writes the PostgreSQL queue row (OWN-1.4); the submission worker later claims it.
7. API returns an operation/submission reference and pending state.
8. Worker reloads the canonical record and continues via M6/M7 owner interfaces.
9. Owner modules persist evaluation and activity results.
10. Client polls the REST API for authoritative state; there is no realtime push in v1 (OWN-1.8).

## 4. Framework decision

**Decided (16 November 2026):**

| Concern | Decision |
|---|---|
| Build approach | New build from these documents; the legacy app is not evolved (OWN-1.1) |
| Framework | NestJS + TypeScript (OWN-1.2) |
| Data access | Hand-written SQL migration files are the source of truth; Kysely typed query layer; not TypeORM, not Prisma (OWN-1.3, OWN-12.1) |
| Frontend | React + Vite + TypeScript SPA, Tailwind CSS + shadcn/ui, static hosting (OWN-1.11) |
| Package manager / standards | pnpm and Node.js 26 LTS (OWN-17.2, replaces npm); engineering standards drafted by the agent for approval (OWN-5.3, OWN-16.39) |

Because this is a new build, there is no framework or ORM migration. Module boundaries are still enforced from the first commit; do not combine schema redesign and service decomposition in one release.

## 5. Suggested backend layout

```text
backend/
  src/
    bootstrap/
    config/
    shared/
      auth-context/
      errors/
      logging/
      telemetry/
      database/
      queue/
    modules/
      identity/
      organization/
      subscriptions/
      courses/
      problems/
      submissions/
      evaluation/
      labs/
      assessments/
      groups/
      contests/
      certificates/
      notifications/
      support/
      audit/
      analytics/
      state/
      resilience/
    composition/
    server.ts
  tests/
    architecture/
    integration/
    contract/
```

`composition/` connects the modules and is the only place that imports a module's `<domain>.module.ts`; modules import only each other's `contracts/` (OWN-18.5).

Workers can have separate entry points while sharing module contracts:

```text
apps/
  api/
  worker-submissions/
  worker-platform/        # also delivers notifications (OWN-1.7)
packages/
  contracts/
  observability/
  test-support/
```

## 6. Worker rules

- Receive minimal identifiers; never trust a client-supplied domain snapshot.
- Reload canonical records and revalidate the current state.
- Use the owning module's application interface.
- Enforce idempotency and bounded concurrency.
- Persist the result before acknowledging work.
- Apply timeouts, graceful shutdown and retry classification.
- Emit request/job/run/correlation identifiers.
- Expose health/readiness and queue-age/failure metrics.

## 7. API design baseline

- Use OpenAPI for HTTP contract documentation.
- Keep DTOs separate from persistence (query-layer) types.
- Use REST polling for long-running results; no WebSocket in v1 (OWN-1.8).
- Paginate lists: default 20, choices 20/50/100, maximum 100 (OWN-7.14). Approved cursor-based exceptions: the notification inbox ("load more", 20 per page, maximum 100; OWN-15.9) and the audit log (default 50, maximum 100; OWN-13.7) (amended by OWN-15.9, 2026-11-23).
- Validate all request and provider callback payloads at runtime.
- Use stable error codes and a consistent response envelope.
- Use pagination and explicit maximum limits.
- Document role, permission, scope, ownership and audit requirements per endpoint.
- **Idempotency is mandatory** for submissions, payments, refunds, bulk imports and other duplicate-sensitive operations (OWN-13.10, extends OWN-3.7); use idempotency keys for other retryable commands where the owner module defines them.
- **Optimistic concurrency** for ordinary updates of mutable records: the client sends the `version` it read; a stale version returns HTTP 409 and nothing is written (OWN-13.10, ERR-D02).
- The complete error-code catalogue (code, HTTP status, safe message, endpoints) is produced with the OpenAPI contract in Step 2 for Product Owner approval (OWN-14.3).
- Do not expose hidden testcase data, private source code, secrets or other-tenant identifiers.

Illustrative response (not a prescribed domain status):

```json
{
  "success": true,
  "data": { "operationId": "opaque-id", "status": "PENDING" },
  "requestId": "opaque-request-id"
}
```

## 8. Transactions and remote calls

- Keep database transactions short and local to the owner module.
- Do not hold transactions open while calling Judge0, email or other remote providers.
- Persist an operation state and continue through an asynchronous workflow for slow integrations.
- For multi-owner workflows, identify the orchestrating owner and define whether each next step is synchronous or event driven.
- Do not introduce distributed sagas for simple in-process operations.

## 9. Test strategy

| Test layer | Focus |
|---|---|
| Unit | Domain policies, value objects and state transitions |
| Application | Use-case orchestration and transaction behavior |
| Integration | Database constraints and queue/provider adapters |
| Contract | API and module-interface compatibility |
| Architecture | No circular imports, private imports or cross-module writes |
| Security | Role, tenant, scope and ownership denials |
| Failure | Timeout, duplicate delivery, worker restart, partial result and replay |
| End-to-end | Onboarding, course, submission, grading and results |

## 10. Backend foundation exit criteria

- [ ] Each module has an owner and public contract.
- [ ] No direct cross-module writes.
- [ ] Dependency rules run in CI.
- [ ] Auth context carries actor and active tenant/membership.
- [ ] API validation and errors are consistent.
- [ ] Transaction boundaries are documented.
- [ ] Workers are idempotent and reload canonical state.
- [ ] Logs/traces carry request and job correlation identifiers.
- [ ] Critical flows have security, integration and E2E tests.
