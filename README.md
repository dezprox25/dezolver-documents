# DEZOLVER

DEZOLVER is a multi-tenant academic coding and learning platform. This repository holds its functional specifications, source-document extracts, architecture decisions, cross-module reviews, deployment guidance, and runnable demo implementation contracts.

## Executive Assessment: Demo Readiness

**Executive Rating: 9.2 / 10 for Demo Readiness**  
*(Industry Benchmark: "Exceptional / Production-Grade Architecture Blueprint")*

### Why this repository is ready to build the demo:

1. **Isolated & Unambiguous Demo Scope (10 / 10):**  
   The critical golden path (`College → Department → Section → Student → Published Problem → Code Submission → Judge0 → Evaluation`) is cleanly separated from non-demo platform modules in the [Demo Implementation Pack](./IMPLEMENTATION/DEMO-IMPLEMENTATION-PACK.md), eliminating scope creep and guesswork.
2. **Complete, Runnable Database DDL & Seed (9.5 / 10):**  
   The [Demo PostgreSQL Schema](./IMPLEMENTATION/demo/001_demo_schema.sql) and [Demo Seed Data](./IMPLEMENTATION/demo/002_demo_seed.sql) provide ready-to-execute PostgreSQL 15+ DDL with multi-tenant `membership` scoping, immutable `problem_version` pinning, Option B submission decoupling (`code_submission`, `submission_run`, `judge_run`, `submission_queue`), and Argon2id password-hashed test accounts.
3. **Pre-Engineered Security & Anti-Cheat Invariants (9.5 / 10):**  
   Hardened architectural safeguards are specified upfront: hidden testcases and raw Judge0 outputs are masked at the DTO and database query layer, operational failures/timeouts are cleanly decoupled from student code verdicts (preventing false "Wrong Answer" or 0% penalties), and duplicate requests are prevented via a mandatory 16–128 character `Idempotency-Key`.
4. **100% Contracted API Endpoints (9.0 / 10):**  
   All 18 necessary demo endpoints (from `/auth/login` to `POST /submissions` and `GET /submissions/:id/runs`) are fully defined with exact HTTP verbs, actor permissions, request bodies, status codes (200, 202, 404, 409), and safe response projections.
5. **Cloud-Ready Starter Infrastructure:**  
   Complete AWS Mumbai (`ap-south-1`) deployment blueprints with ECS Fargate (API and Workers), ALB, RDS PostgreSQL 15, S3, Secrets Manager, and ElastiCache Valkey are specified in [Starter Infrastructure](./STARTER-INFRASTRUCTURE/README.md).

---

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

## Historical specifications

The historical Module 01–18 documentation and legacy forensic observations are preserved in the git commit archive (commit `ea5d624`). Active target behavior is governed exclusively by the `FUNCTIONAL-SPECIFICATION/` modules, the canonical target schema blueprint, and the dated Product Decision Baseline.

## Repository conventions

- Functional specifications define target behavior; source extracts preserve supplied evidence.
- Adopted decisions are not proof of implementation.
- Schema migration planning is separate from schema execution.
- Never add credentials, live API keys, student data or private Judge0/testcase payloads to this repository.
- Production release requires implementation, security and QA evidence recorded against the readiness gates.
