# Build Readiness

This folder tracks the work needed before DEZOLVER is built with AI agents (spec-driven, agentic development). Nothing here changes an adopted decision; it records the plan, the readiness review and proposals awaiting approval.

## Files

| File | Purpose | Status |
|---|---|---|
| [01-AGENTIC-BUILD-PLAN.md](01-AGENTIC-BUILD-PLAN.md) | The four-step build approach: documents ready → planner agent → build agent setup → daily build | Working plan |
| [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md) | Step 1 review: every open decision, contradiction and gap, with IDs (R-A01 … R-G09) and a working order | Open |
| [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) | What Judge0 returns, how contest ranking is calculated, and proposals S1–S9 | Proposal, awaiting decisions |
| [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md) | Open owner questions (Session 13) and the closed-sessions log | Sessions 1–12 closed; Session 13 open (non-blocking) |
| [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) | What changed when the decisions were applied (16–18 Nov 2026), with verification results | Complete |
| [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) | Original questions and options of Sessions 1–12 | Archive |

Plain-language overview of the whole project: [DEZOLVER-PROJECT-OVERVIEW.md](../DEZOLVER-PROJECT-OVERVIEW.md).

## Current position

**Step 1: Make the documents build-ready: substantially complete (18 Nov 2026).**
- All Session 1–12 decisions are recorded in the [16 Nov decision baseline](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) and applied across the repository ([update log](05-DOCUMENT-UPDATE-LOG.md)).
- Remaining before Step 2:
  1. Owner review of the changes, then a git commit.
  2. The six approved drafts: engineering standards, notification catalogue, audit manifest, state-transition catalogue, analytics definitions, test fixture plan.
- Session 13 (21 small follow-ups) does not block Step 2; the planner uses the ★ answers as working assumptions.
