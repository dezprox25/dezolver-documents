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

**Resolved:** the legacy extracted schema Role enum omitted FINANCE_TEAM; the Baseline 2026-11-11 RBAC rules, the Target Schema Blueprint and the demo schema (`user_role`) adopt FINANCE_TEAM as a tenant role. FINANCE_TEAM sees aggregate counts, not Student academic detail. FINANCE_TEAM gets no Student-level membership management and no unrestricted Student detail; it may see permitted College-level seat allocation and utilisation (OWN-12.5).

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

Verify active membership, context selection, invitation/onboarding state, session invalidation, refresh rotation, suspension/deactivation, multi-college role mapping and least-privilege worker identities. INVITED is settled: FSM-D08 adopts User.status INVITED/ACTIVE/SUSPENDED/DEACTIVATED/ARCHIVED, and OWN-2.1 defines invitation-based activation with a single-use 7-day link. Accepting a valid invitation sent to the exact normalised address counts as email verification; a later email change uses the separate 24-hour link (OWN-12.4).

**Privileged-account MFA (OWN-13.20, amends AUTH-D07):** authenticator-app (TOTP) MFA is **mandatory for SUPER_ADMIN and FINANCE_TEAM before go-live**, with secure single-use recovery codes and **backend enforcement** (a session for these roles is not issued until the second factor succeeds; the client cannot skip it). TOTP secrets are encrypted at rest and never returned or logged; recovery codes are stored as hashes only; MFA enrolment, recovery-code use and reset are audited without secret material. **Recovery (OWN-15.4):** each user has **10 single-use recovery codes**, shown once and stored hashed; a user who has lost the authenticator and the codes is recovered only by **another active SUPER_ADMIN**, who resets the authenticator access through an audited recovery process, after which the user re-enrols; recovery, code use, reset and device replacement are audited (amended by OWN-15.4, 2026-11-23). "Go-live" means before any real College or real Student data. A demo with dummy data may run without MFA.

**No impersonation in v1 (OWN-13.20, narrows AUTH-D14):** no login-as-another-user function is built. The concept stays approved for a later version, so existing schema fields (`RefreshSession.isImpersonation`/`actorId`) grant nothing.

**Self-action and last-administrator safeguards (OWN-13.4, OWN-13.5):** nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated; only SUPER_ADMIN reactivates a DEACTIVATED User, and restoring an ARCHIVED User returns it to DEACTIVATED (reactivation is a separate step). These are backend-enforced.

## 7. Judge0 security

- Browser communicates with DEZOLVER, not directly with Judge0.
- Judge0 secrets remain server-side.
- Workers execute only authorized jobs.
- Network and resource limits are enforced server-side.
- Public Judge0 CE receives dummy, non-sensitive data only; real data only on the self-hosted EC2 instance in a private subnet, reachable only from the submission worker, with authentication on (OWN-1.5, OWN-2.8; see STARTER-INFRASTRUCTURE/06 §4).
- Callback/polling data is validated against the correct run.
- Hidden tests and private output remain protected.

## 8. Audit and privacy

M15 owns canonical audit records and visibility. Audit is distinct from application logs/metrics. Source decisions include actor/subject/target separation, target-resource visibility bounded by viewer membership, and strict per-event metadata allowlist/default-deny.

Do not place raw request bodies, secrets, payment payload dumps, private source code or hidden testcase content in generic audit metadata. Audit failure policy is **selective fail-closed** (OWN-3.1): privileged and security-sensitive events on a centrally managed list fail the action if the audit record cannot be stored; ordinary events go to durable, de-duplicated retry. M8 LAB-D35 is consistent with this. Audit metadata ≤ 8 KB and nesting depth ≤ 3; oversized payloads are rejected, never truncated (OWN-11.3). S3 Object Lock / dedicated KMS audit protection is off for the pilot behind a mandatory production-readiness gate (OWN-3.5); gate owner Dinesh (CTO, Security), deadline before the first paid (non-DEMO/TRIAL) College goes live (OWN-12.13).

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
| MFA | SUPER_ADMIN/FINANCE_TEAM cannot obtain a session without TOTP or a recovery code once enforced; used recovery codes cannot be reused (OWN-13.20); exactly 10 codes issued, shown once; a reset needs another active SUPER_ADMIN, is audited and forces re-enrolment before any session (OWN-15.4) (amended by OWN-15.4, 2026-11-23) |
| Self-action | Self-suspend/deactivate/archive/demote and deactivating the last active SUPER_ADMIN are rejected (OWN-13.5) |
| Worker | Forged/stale job references cannot bypass owner checks |
| Judge0 | Hidden test data and secrets cannot leak |
| Audit | Prohibited metadata is omitted/rejected; viewer scope is enforced |

Every protected route needs documented role, permission, scope, ownership, audit behavior and denial outcome.
