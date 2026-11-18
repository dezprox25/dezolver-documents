# DEZOLVER demo SQL

| File | Purpose |
|---|---|
| [001_demo_schema.sql](001_demo_schema.sql) | Demo schema for PostgreSQL 17 (OWN-1.10). Apply once to an empty database. |
| [002_demo_seed.sql](002_demo_seed.sql) | Synthetic fixtures. Safe to re-run. |

The contract these files implement is the [Demo Implementation Pack](../DEMO-IMPLEMENTATION-PACK.md).

## Apply

```sh
createdb dezolver_demo
psql -v ON_ERROR_STOP=1 -d dezolver_demo -f 001_demo_schema.sql
psql -v ON_ERROR_STOP=1 -d dezolver_demo -v password_hash='<Argon2id hash from the application>' -f 002_demo_seed.sql
```

- Generate the hash with the application's Argon2id service. Never commit a password or a hash.
- Production migrations are separate, hand-written SQL files used with the Kysely query layer (OWN-12.1).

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

Rules that span rows and depend on locking (seat capacity, allocation sums, attempt sequencing, round-robin claiming) are enforced by the application in one transaction; each one is described in a comment in the schema.

## Validation status

**Reviewed, not executed.** No PostgreSQL server or SQL parser was available, and none was installed. The review covered:

- statement order and forward references;
- that every foreign key targets a matching primary key or unique constraint (checked with a structural script, which was itself tested against deliberately broken copies);
- that every enum literal used in checks and index predicates exists;
- PostgreSQL 15+ syntax used: `UNIQUE NULLS NOT DISTINCT`, partial and expression indexes, `DEFERRABLE` constraints, `CREATE CONSTRAINT TRIGGER … DEFERRABLE INITIALLY DEFERRED`, `EXECUTE FUNCTION`;
- that the seed's columns exist and its values satisfy every check, foreign key and unique index, on first run and on re-run.

Run both files against a PostgreSQL 17 instance before relying on them.
