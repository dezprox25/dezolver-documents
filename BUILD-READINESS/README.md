# Build Readiness

This folder tracks the work needed before DEZOLVER is built with AI agents (spec-driven, agentic development). Nothing here changes an adopted decision; it records the plan, the readiness review and proposals awaiting approval.

## Files

| File | Purpose | Status |
|---|---|---|
| [01-AGENTIC-BUILD-PLAN.md](01-AGENTIC-BUILD-PLAN.md) | The four-step build approach: documents ready → planner agent → build agent setup → daily build | Working plan |
| [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md) | Step 1 review: every open decision, contradiction and gap, with IDs (R-A01 … R-G09) and a working order | Open |
| [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) | What Judge0 returns, how contest ranking is calculated, and proposals S1–S9 | Proposal, awaiting decisions |
| [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md) | Owner questions and the closed-sessions log | Sessions 1–16 closed |
| [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) | What changed when the decisions were applied (16–18 Nov 2026), with verification results | Complete |
| [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) | Original questions and options of Sessions 1–12 | Archive |
| [archive/04-ANSWERED-SESSIONS-13-14.md](archive/04-ANSWERED-SESSIONS-13-14.md) | Original questions and options of Sessions 13–14 | Archive |
| [archive/04-ANSWERED-SESSION-15.md](archive/04-ANSWERED-SESSION-15.md) | Original questions and options of Session 15 | Archive |
| [archive/04-ANSWERED-SESSION-16.md](archive/04-ANSWERED-SESSION-16.md) | Original questions and options of Session 16 | Archive |

Plain-language overview of the whole project: [DEZOLVER-PROJECT-OVERVIEW.md](../DEZOLVER-PROJECT-OVERVIEW.md).

## Current position

**Step 1: Make the documents build-ready: substantially complete (18 Nov 2026).**
- All Session 1–12 decisions are recorded in the [16 Nov decision baseline](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) and applied across the repository ([update log](05-DOCUMENT-UPDATE-LOG.md)).
- Before Step 2 (updated 28 Nov 2026):
  1. Owner review of the changes and the git commit: **done** (review confirmed by the owner, 28 Nov 2026).
  2. Drafts: the demo audit event list ([list](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md), OWN-16.17) was **approved 28 Nov 2026** (OWN-17.16). Analytics definitions are decided directly (OWN-16.15). The notification catalogue moves to v1 (OWN-16.16). State-transition catalogue, engineering standards and test fixture plan: **approved 28 Nov 2026** (OWN-17.9, 17.11, 17.12).
  3. **Demo SQL for the main features** (OWN-16.18): drafted in `IMPLEMENTATION/demo/003_demo_main_features.sql`; must be executed and tested on PostgreSQL 17. **Still to do.**
- **Demo scope (OWN-16.6, 24 Nov 2026):** the demo includes all main features: Labs, Assessments, Groups, Contests, Certificates and Student Analytics (OWN-16.6); Courses after the demo (OWN-16.24); on dummy data (OWN-16.9); Notifications in v1 (OWN-16.16). Demo plan: [roadmap §2a](../ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md#2a-demo-plan-own-166-24-november-2026).
- **Session 16 closed 28 Nov 2026** (OWN-16.1–16.41; the last 21 items took the ★ answer). Module documents for those 21 items were updated the same day (update log §16).
- **Build setup decided 28 Nov 2026** (OWN-17.1–17.8): code repository `dezprox25/Final-dezolver-development`, pnpm, Node.js 26 LTS, test and CI tools, Material Design 3 on shadcn/ui, agent process, architecture sign-off. The agent drafted the three held documents for owner review (OWN-16.39): [state-transition catalogue](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md) (17 OPEN questions), [test fixture plan](../IMPLEMENTATION/TEST-FIXTURE-PLAN.md), and engineering standards (kept with the build agents' instructions, outside this repository). **All three approved 28 Nov 2026** (OWN-17.9, 17.11, 17.12), with the M3 token spec (OWN-17.10), the sessions-page rule (OWN-17.13) and the agent operating rules (OWN-17.14).

## Planner (Step 2) deliverables

These are not gaps in the decisions; they are work the planner produces for owner approval (raised again by the 25 Nov outside review):

1. **OpenAPI contract** for every demo screen (OWN-16.19), with one **error-code catalogue** built from the codes already named in the modules (e.g. `SEAT_CAPACITY_EXCEEDED`, `DUPLICATE_IMPORT`, 409 stale version).
2. **Event contracts** for the outbox: payload and version of each event, starting with `SubmissionGraded` (shared versioned envelope, ANA-D22).
3. A full **Target Schema Blueprint ↔ demo SQL comparison**, then running the SQL on PostgreSQL 17 once you approve.
4. **QA sweep**: confirm negative, boundary, tenant-isolation, operational-failure and duplicate/invalid-ID coverage per function, and check the Module 17 state-machine cases one by one.
5. After the demo: notification recipient rules and catalogue (Notifications are v1, OWN-16.16); Course integration (Labs and Assessments never link to Courses, OWN-16.25 / ASMT-D07; Course certificates per CERT-D01).
