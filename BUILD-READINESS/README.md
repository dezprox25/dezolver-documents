# Build Readiness

This folder tracks the work needed before DEZOLVER is built with AI agents (spec-driven, agentic development). Nothing here changes an adopted decision; it records the plan, the readiness review and proposals awaiting approval.

## Files

| File | Purpose | Status |
|---|---|---|
| [01-AGENTIC-BUILD-PLAN.md](01-AGENTIC-BUILD-PLAN.md) | The four-step build approach: documents ready → planner agent → build agent setup → daily build | Working plan |
| [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md) | Step 1 review: every open decision, contradiction and gap, with IDs (R-A01 … R-G09) and a working order | Open |
| [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) | What Judge0 returns, how contest ranking is calculated, and proposals S1–S9 | Proposal, awaiting decisions |
| [04-OWNER-QUESTIONS-AND-DECISIONS.md](04-OWNER-QUESTIONS-AND-DECISIONS.md) | Open owner questions (Session 16) and the closed-sessions log | Sessions 1–15 closed; Session 16 open (non-blocking) |
| [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) | What changed when the decisions were applied (16–18 Nov 2026), with verification results | Complete |
| [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) | Original questions and options of Sessions 1–12 | Archive |
| [archive/04-ANSWERED-SESSIONS-13-14.md](archive/04-ANSWERED-SESSIONS-13-14.md) | Original questions and options of Sessions 13–14 | Archive |
| [archive/04-ANSWERED-SESSION-15.md](archive/04-ANSWERED-SESSION-15.md) | Original questions and options of Session 15 | Archive |

Plain-language overview of the whole project: [DEZOLVER-PROJECT-OVERVIEW.md](../DEZOLVER-PROJECT-OVERVIEW.md).

## Current position

**Step 1: Make the documents build-ready: substantially complete (18 Nov 2026).**
- All Session 1–12 decisions are recorded in the [16 Nov decision baseline](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) and applied across the repository ([update log](05-DOCUMENT-UPDATE-LOG.md)).
- Remaining before Step 2:
  1. Owner review of the changes, then a git commit.
  2. Drafts for approval: the demo audit event list ([drafted](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/DEMO-AUDIT-EVENT-LIST.md), OWN-16.17). Analytics definitions are decided directly (OWN-16.15). The notification catalogue moves to v1 (OWN-16.16). **Held by the owner:** state-transition catalogue, engineering standards, test fixture plan.
  3. **Demo SQL for the main features** (OWN-16.18): drafted in `IMPLEMENTATION/demo/003_demo_main_features.sql`; must be executed and tested on PostgreSQL 17.
- **Demo scope (OWN-16.6, 24 Nov 2026):** the demo includes all main features: Labs, Assessments, Groups, Contests, Certificates and Student Analytics (OWN-16.6); Courses after the demo (OWN-16.24); on dummy data (OWN-16.9); Notifications in v1 (OWN-16.16). Demo plan: [roadmap §2a](../ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md#2a-demo-plan-own-166-24-november-2026).
- Session 16 (small follow-ups, including Manager add/remove detail 16.21–16.22 and account emails 16.23) does not block Step 2; the planner uses the ★ answers as working assumptions.
