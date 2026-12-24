# DEZOLVER demo SQL

| File | Purpose |
|---|---|
| [001_demo_schema.sql](001_demo_schema.sql) | Demo schema for PostgreSQL 17 (OWN-1.10). Apply once to an empty database. |
| [002_demo_seed.sql](002_demo_seed.sql) | Synthetic fixtures. Safe to re-run. |
| [003_demo_main_features.sql](003_demo_main_features.sql) | Main features: Groups, Labs, Assessments, Contests, Certificates, Analytics (OWN-16.18). Apply after 001. Draft, not executed. |

**Updated 23 November 2026** for the Product Decision Baseline §12: `college_onboarding` (OWN-13.6), `problem_import_job` (OWN-14.1), MFA fields and `mfa_recovery_code` (OWN-13.20), `version` columns (OWN-13.10), `subscription.read_only_until` (OWN-13.2), `judge_run.judge0_deleted_at` (OWN-13.8).

**Updated again 23 November 2026** for §13: Subscription `read_only_until` fixed at `ends_at` + 30 days and `suspended_at` (OWN-15.1); allocation and seat-limit floors count live reservations (OWN-15.2, comments); reactivation capacity rule (OWN-15.3, comment); `app_user.mfa_reset_at` / `mfa_reset_by_user_id` and 10-code recovery sets (OWN-15.4); `problem_import_idempotency` (24-hour key), 100 MiB upload limit and job-access rule (OWN-15.6/15.7); Manager SECTION_ONLY authoring rule (OWN-15.8, comment). These approvals do not authorise executing the SQL.

**Scope note, 24 November 2026 (OWN-16.6):** the demo now also includes Labs, Assessments, Groups, Contests, Certificates and Student Analytics (OWN-16.6); Courses are not in the demo (OWN-16.24). Their tables are in [003_demo_main_features.sql](003_demo_main_features.sql) (draft, not executed; OWN-16.18).

The contract these files implement is the [Demo Implementation Pack](../DEMO-IMPLEMENTATION-PACK.md).

## Apply

```sh
createdb dezolver_demo
psql -v ON_ERROR_STOP=1 -d dezolver_demo -f 001_demo_schema.sql
psql -v ON_ERROR_STOP=1 -d dezolver_demo -v password_hash='<Argon2id hash from the application>' -f 002_demo_seed.sql
```

- Generate the hash with the application's Argon2id service. Never commit a password or a hash.
- Production migrations are separate, hand-written SQL files used with the Kysely query layer (OWN-12.1).
- The seeded SUPER_ADMIN and FINANCE_TEAM fixtures have `mfa_enforced = false`. This is allowed **only** for the dummy-data demo; before go-live (any real College or real Student data) TOTP MFA is mandatory and backend-enforced for both roles (OWN-13.20).
- The seed links the fixture College to an APPROVED `college_onboarding` row; the schema rejects any College without one (OWN-13.6).

## Enable languages (provisioning step)

The seed inserts the four languages **disabled and unverified**. Their Judge0 IDs and names are examples from the public catalogue (OWN-2.8, R-B08). For each language:

1. Call `GET /languages` on the connected Judge0 CE instance.
2. Update `judge0_language_id`, `judge0_language_name`, `judge0_ce_version` and `runtime_version` to the deployed values.
3. Set `verified_at = now()` and `enabled = true`. The database rejects `enabled` without `verified_at`.

Re-running the seed refreshes only time multipliers and starter templates. It never overwrites a verified Judge0 mapping.

## Database-enforced rules

| Rule | Mechanism | Decision |
|---|---|---|
| Published ProblemVersion, its test cases and audience are immutable | `BEFORE UPDATE OR DELETE` triggers | OWN-2.5 |
| Publish needs ≥ 1 visible case, ≤ 50 contiguous cases, ≤ 10 MiB, audience matching scope | Deferred constraint trigger, checked at commit | OWN-8.7, OWN-8.5, OWN-3.6 |
| 24-hour submission idempotency without a permanent key | `submission_idempotency` + `ON CONFLICT … WHERE expires_at <= now()` | OWN-3.7 |
| One active run per submission; one recovery per failed run | Partial unique indexes | OWN-8.3 |
| Operational failure is never a verdict or a score | `submission_run` checks | OWN-8.3, FSM-D06 |
| Audit log append-only; metadata ≤ 8 KB; outcome required | Triggers and checks | AUD-D09, OWN-11.3, AUD-D21 |
| Student Section implies Department; Manager Sections inside the Manager's Department | Check + composite foreign keys | OWN-7.7, OWN-7.11 |
| A College exists only with an APPROVED onboarding record; conversion is one-to-one | Deferred constraint trigger + unique `college_onboarding.college_id` | OWN-13.6, ORG-D06/D07/D11 |
| Bulk import: actor role/membership consistent; FINANCE_TEAM/STUDENT excluded; all-or-nothing counts; ≤ 100 Problems; ZIP ≤ 100 MiB; no live/imported duplicate file per target; 24-hour idempotency key | Composite FK, checks, partial unique index, `problem_import_idempotency` + `ON CONFLICT … WHERE expires_at <= now()` (the build uses the general idempotency record instead, OWN-18.11) | OWN-14.1, OWN-13.10, OWN-15.6, OWN-15.7 |
| DEMO/TRIAL carry a read-only window ending exactly 30 days (720 hours) after `ends_at`; PAID has none; `suspended_at` set exactly when SUSPENDED | `subscription` checks | OWN-13.2, OWN-15.1 |
| MFA secret reference and enrolment time set together; recovery codes single-use; an MFA reset is attributed and never self-performed | Checks | OWN-13.20, OWN-15.4 |
| Judge0 cleanup recorded only for a stored token | `judge_run` check | OWN-13.8 |

Rules that span rows and depend on locking (seat capacity including Student reactivation (OWN-15.3), allocation sums and floors (OWN-15.2), the 10-code recovery set (OWN-15.4), import job access (OWN-15.6), Manager SECTION_ONLY authoring scope (OWN-15.8), attempt sequencing, round-robin claiming, the self-action and last-SUPER_ADMIN safeguards of OWN-13.5, optimistic-concurrency `version` checks of OWN-13.10, Manager Section scope of an import) are enforced by the application in one transaction; each one is described in a comment in the schema.

## Validation status

**Reviewed, not executed.** No PostgreSQL server or SQL parser was available, and none was installed. The 23 November 2026 additions were checked again with a structural script (rewritten for this pass and tested against six deliberately broken copies: missing FK target, wrong enum literal, wrong index column, seed omitting a NOT NULL column, unknown seed column, forward reference); it reported no errors. The §13 changes (23 November 2026) were re-checked with the same script, which still detected all six broken copies and reported no errors on the real files. The review covered:

- statement order and forward references;
- that every foreign key targets a matching primary key or unique constraint (checked with a structural script, which was itself tested against deliberately broken copies);
- that every enum literal used in checks and index predicates exists;
- PostgreSQL 15+ syntax used: `UNIQUE NULLS NOT DISTINCT`, partial and expression indexes, `DEFERRABLE` constraints, `CREATE CONSTRAINT TRIGGER … DEFERRABLE INITIALLY DEFERRED`, `EXECUTE FUNCTION`;
- that the seed's columns exist and its values satisfy every check, foreign key and unique index, on first run and on re-run.

Run both files against a PostgreSQL 17 instance before relying on them.
