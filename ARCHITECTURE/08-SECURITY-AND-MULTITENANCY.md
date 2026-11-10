# 08 — Security and Multi-tenancy

**Status:** Baseline RBAC principles are source-documented. Detailed implementation conformance must be verified.

## 1. Authorization model

DEZOLVER is multi-college. A role check is not enough. Every protected operation must validate the authenticated actor, active membership/context, permission, tenant/data scope, resource ownership and current resource eligibility.

Documented sequence:

```
Authentication
  → Role Check
  → Permission Check
  → Tenant/Data Scope Check
  → Ownership/Resource Check
  → Database Operation
  → Audit Logging where required
```

## 2. Documented role scope

| Role | Maximum scope | Responsibility |
|---|---|---|
| SUPER_ADMIN | GLOBAL | Platform-wide administration |
| FINANCE_TEAM | Assigned college | Subscription, billing and finance |
| HOD | College + assigned department | Department academic administration |
| MANAGER | College + department + section/permitted group | Section/group operations |
| STUDENT | Own records + permitted academic resources | Student self-service and academic participation |

**Source discrepancy:** RBAC includes FINANCE_TEAM, while the extracted source schema Role enum lists SUPER_ADMIN, HOD, MANAGER and STUDENT. Reconcile before implementation/migration.

## 3. Scope hierarchy

```mermaid
flowchart TB
 G[GLOBAL] --> C[COLLEGE]
 C --> D[DEPARTMENT]
 D --> S[SECTION]
 S --> GR[GROUP]
 GR --> O[OWNERSHIP]
```

A role defines a maximum scope, not automatic access to every record at that level. The resource's own scope may be narrower.

## 4. Authorization flow

```mermaid
flowchart TD
 R[Protected request] --> A{Authenticated?}
 A -->|No| D1[401 / deny]
 A -->|Yes| M{Active membership/context?}
 M -->|No| D2[403 / deny]
 M -->|Yes| P{Permission granted?}
 P -->|No| D3[403 / deny]
 P -->|Yes| S{Tenant and hierarchy scope match?}
 S -->|No| D4[Deny]
 S -->|Yes| O{Ownership/resource state valid?}
 O -->|No| D5[Deny]
 O -->|Yes| X[Owner module operation]
 X --> AU[Audit if required]
 AU --> OK[Return result]
```

The exact HTTP status and resource-existence disclosure policy must be consistent. Avoid error messages that leak another tenant's resources.

## 5. Enforcement requirements

- Apply tenant/scope predicates in database queries wherever possible.
- Do not fetch global data and filter only in application memory.
- Validate College/Department/Section/Group through trusted persisted relations.
- Do not trust client-supplied role, owner or tenant identifiers.
- Workers reload canonical records and validate current lifecycle before action.
- Database constraints support integrity; application policy enforces business authorization.
- Consider database row-level security only after a proof of concept and connection-context design; do not assume it is configured.

## 6. Identity and membership

Separate global user identity from college membership where the adopted M1 design requires it. A single global role may not represent multiple college memberships or changing assignments.

Verify active membership, context selection, invitation/onboarding state, session invalidation, refresh rotation, suspension/deactivation, multi-college role mapping and least-privilege worker identities. The source review notes INVITED is not included in the supplied EntityStatus; resolve this in the target contract.

## 7. Judge0 security

- Browser communicates with DEZOLVER, not directly with Judge0.
- Judge0 secrets remain server-side.
- Workers execute only authorized jobs.
- Network and resource limits are enforced server-side.
- Callback/polling data is validated against the correct run.
- Hidden tests and private output remain protected.

## 8. Audit and privacy

M15 owns canonical audit records and visibility. Audit is distinct from application logs/metrics. Source decisions include actor/subject/target separation, target-resource visibility bounded by viewer membership, and strict per-event metadata allowlist/default-deny.

Do not place raw request bodies, secrets, payment payload dumps, private source code or hidden testcase content in generic audit metadata. Global audit durability/failure rules remain open. Preserve M8 LAB-D35 fail-closed behavior for required privileged Lab audit actions; do not generalize it to every module without owner approval.

## 9. Security QA matrix

| Dimension | Required test |
|---|---|
| Role | Wrong role cannot perform privileged action |
| Permission | Missing action permission is denied |
| Tenant | College A cannot read/change College B resources |
| Department | HOD cannot access unassigned department |
| Section/group | Manager cannot access out-of-scope activity |
| Ownership | Student cannot read/change another student's private record |
| Lifecycle | Suspended/inactive actors are blocked where required |
| Worker | Forged/stale job references cannot bypass owner checks |
| Judge0 | Hidden test data and secrets cannot leak |
| Audit | Prohibited metadata is omitted/rejected; viewer scope is enforced |

Every protected route needs documented role, permission, scope, ownership, audit behavior and denial outcome.
