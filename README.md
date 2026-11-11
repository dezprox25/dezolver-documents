# DEZOLVER

DEZOLVER is a multi-tenant academic coding and learning platform. This repository holds its functional specifications, source-document extracts, architecture decisions, cross-module reviews and deployment guidance.

## Start here

1. [Functional Specification index](./FUNCTIONAL-SPECIFICATION/README.md) — module inventory, evidence status, function and QA coverage.
2. [Cross-Module Review](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/README.md) — schema, RBAC, event, QA and implementation-readiness registers.
3. [Architecture](./ARCHITECTURE/README.md) — system boundaries, data, Judge0, security and deployment decisions.
4. [Starter Infrastructure](./STARTER-INFRASTRUCTURE/README.md) — first-deployment infrastructure and provisioning.
5. [Source documentation](./docs/README.md) — source PDFs and extracted text.

## Demo implementation

- [Demo implementation contract](./IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md)
- [Demo PostgreSQL schema](./IMPLEMENTATION/demo/001_demo_schema.sql)
- [Demo seed data](./IMPLEMENTATION/demo/002_demo_seed.sql)
- [Product decision baseline, 11 November 2026](./FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-11.md)

## Legacy specification archive

The [legacy forensic archive index](./functional-spec-from-old%20code/INDEX.md) preserves prior Module 01–18 documentation and implementation observations. Treat it as historical evidence only; the current target behavior is governed by the active `FUNCTIONAL-SPECIFICATION/` modules and the dated Product Decision Baseline.

## Repository conventions

- Functional specifications define target behavior; source extracts preserve supplied evidence.
- Adopted decisions are not proof of implementation.
- Schema migration planning is separate from schema execution.
- Never add credentials, live API keys, student data or private Judge0/testcase payloads to this repository.
- Production release requires implementation, security and QA evidence recorded against the readiness gates.
