# 04 — Backend Design

**Status:** Proposed target structure. Current application documentation describes Express 4 + TypeScript.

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
6. Processing is dispatched to a worker through the approved durable mechanism.
7. API returns an operation/submission reference and pending state.
8. Worker reloads the canonical record and continues via M6/M7 owner interfaces.
9. Owner modules persist evaluation and activity results.
10. Client reads authoritative state; realtime may be used as a notification hint.

## 4. Framework decision

| Option | Assessment |
|---|---|
| Keep Express + TypeScript | Lowest disruption to current app. Modularity can be built with explicit composition, interfaces and tests. |
| Migrate to NestJS | Strong built-in module/provider/guard conventions; useful if rebuilding substantial backend areas and team prefers its conventions. |
| Change ORM | Not required for modularity. Current application docs describe TypeORM; changing to Prisma requires separate migration and value assessment. |

**Recommendation:** Do not combine Express-to-NestJS, TypeORM-to-Prisma, schema redesign and service decomposition in one release. First enforce module boundaries. Evaluate framework/ORM choices separately using a proof of concept, migration effort and team skills.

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

Workers can have separate entry points while sharing module contracts:

```text
apps/
  api/
  worker-submissions/
  worker-notifications/
  worker-platform/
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
- Keep DTOs separate from ORM entities.
- Validate all request and provider callback payloads at runtime.
- Use stable error codes and a consistent response envelope.
- Use pagination and explicit maximum limits.
- Document role, permission, scope, ownership and audit requirements per endpoint.
- Use idempotency keys for retryable commands where the owner module defines them.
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
