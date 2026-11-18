# Owner Questions and Decisions

**Purpose:** every question, clarification and approval needed from the project owner to finish Step 1 (make the documents build-ready). Each item shows **what is needed from you** side by side with **what will be updated** once you answer.
**Source:** [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md) (issue IDs R-xxx) and [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md) (IDs S1–S9).

## How this file works

1. Work one session at a time, in order.
2. For each item, write your answer in the **Your answer** column (a letter, "★" to accept the recommendation, or your own text).
3. When a session is fully answered:
   - the decisions are recorded in the Product Decision Baseline first
   - the affected documents listed in **Will be updated** are edited
   - the session is **removed from this file**, and a one-line entry is added to the [Closed sessions log](#closed-sessions-log)
4. ★ marks the recommended option.

## Attention needed: summary

| Session | Topic | Items | Status |
|---|---|---|---|
| 1–12 | All earlier questions | 105 | ✅ Closed (see log below) |
| 13 | Small follow-ups found while applying your decisions | 21 | **Open: none blocks Step 2** |

---

## Session 13: Small follow-ups found while applying your decisions (added 18 November 2026)

While updating the documents, the agents found details your decisions don't cover yet. None blocks Step 2 planning: the planner uses the ★ option as a working assumption until you answer. Answer in your answers file under 13.x.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 13.1 | **"Remember me" length.** The old AUTH-D08 said 30 days; your 7.8 answer says 7 days for Students. The documents now say **7 days**. | **A ★** 7 days (as you answered). **B** 30 days. | | Module 1 AUTH-D08 |
| 13.2 | **What a DEMO/TRIAL includes, and what happens when it ends without converting to paid.** | **A ★** All v1 features. When it ends: the College becomes **read-only for 30 days** (users can log in and view; no new submissions or content), then **SUSPENDED**; all data preserved; SUPER_ADMIN can extend. **B** Suspend immediately at the end date. | | Module 3 SUB-D41, Module 17 |
| 13.3 | **Lowering a DEMO/TRIAL seat limit below current usage.** | **A ★** Rejected (HTTP 409), same rule as Department allocations (OWN-7.1). **B** Allowed; no new activations until usage drops. | | Module 3, Demo Pack |
| 13.4 | **Reactivating a DEACTIVATED user, and restoring an ARCHIVED user.** OWN-7.10 covers memberships but not these User statuses. | **A ★** Only SUPER_ADMIN reactivates a DEACTIVATED user (→ ACTIVE). Restoring ARCHIVED returns the user to DEACTIVATED, then a separate, explicit reactivation. **B** HOD may also reactivate DEACTIVATED Students of their Department. | | Module 1 §12.1, Module 17 |
| 13.5 | **Safeguards against self-removal and losing the last admin.** | **A ★** Nobody can suspend, deactivate, archive or demote themselves; the last active SUPER_ADMIN cannot be deactivated. **B** No special safeguards. | | Module 1 |
| 13.6 | **How a College is created.** ORG-D11 says through an onboarding flow; your 2.4 answer says SUPER_ADMIN creates Colleges directly. | **A ★** SUPER_ADMIN creates a College directly in v1; the onboarding record is created and completed in the same step; ORG-D11 amended. **B** Keep a separate multi-step onboarding flow. | | Module 2 ORG-D11, Demo Pack |
| 13.7 | **Audit log pagination.** AUD-D12 uses cursor paging (50 per page); your 7.14 rule is page numbers (20 per page, maximum 100). | **A ★** Approved exception: the audit log uses cursor paging, 50 by default, 100 maximum (large, append-only data). **B** Use the 7.14 rule for audit too. | | Module 15 AUD-D12 |
| 13.8 | **Delete Judge0 submissions after DEZOLVER stores the result** (`ENABLE_SUBMISSION_DELETE`), so hidden test data does not stay on the Judge0 server. | **A ★** Yes: enable, and delete after results are stored. **B** No; keep them on the Judge0 server. | | `STARTER-INFRASTRUCTURE/06`, Module 6 |
| 13.9 | **Does each published Problem version freeze its Section audience?** The demo schema does this. | **A ★** Yes. An audience-only change creates a new version automatically, with no content change. **B** No; the audience lives on the Problem and changes immediately. | | Module 5, demo schema |
| 13.10 | **Duplicate-request protection for actions other than code submission** (ERR-D05/D25). | **A ★** `Idempotency-Key` required for code submission and billing/payment operations; optional (honoured for 24 hours if sent) on other create requests. **B** Required on every create request. | | Module 18, Demo Pack, schema |
| 13.11 | **GLOBAL audience for Labs and Assessments.** Your 3.6 answer removed GLOBAL for Problems; LAB-D32 and Assessments still allow it. | **A ★** Remove GLOBAL for Labs and Assessments too in v1 (same reasoning). **B** Keep it for Labs and Assessments. | | Modules 8, 9 |
| 13.12 | **"Max score ≤ 1,000" (9.6)** fits Labs; Assessments are scored as percentages. | **A ★** The limit applies to Labs only; Assessments stay percentage-based. **B** Add a maximum score to Assessments. | | Modules 8, 9 |
| 13.13 | **Rounding direction for 2-decimal values.** | **A ★** Round half up everywhere (already used in LAB-D08 and ASMT-D21). **B** Round half to even. | | Modules 7, 8, 9, 11 |
| 13.14 | **Duplicate IDs in Module 6:** `SUBMIT-V01–V15` are defined twice with different meanings (§8 and §19). | **A ★** Approve renumbering the §19 set to the next free numbers. **B** Leave as is. | | Module 6 |
| 13.15 | **Which status a reopened support ticket returns to.** | **A ★** IN_PROGRESS if it still has an assignee, otherwise OPEN. **B** Always OPEN. | | Module 14 |
| 13.16 | **Does missing a ticket resolution target set the escalation flag automatically?** | **A ★** No: the ticket shows "beyond target"; escalation stays a manual action (OWN-10.12). **B** Yes, automatically. | | Module 14 |
| 13.17 | **Can FINANCE_TEAM send announcements?** OWN-10.10 names only HOD and Manager. | **A ★** No. **B** Yes, College-wide billing notices only. | | Module 13 |
| 13.18 | **Will any data be migrated from the old application?** (Affects e.g. mapping the old ticket category TECHNICAL.) | **A ★** No; new build with no data migration in v1. **B** Yes: list which data. | | Module 14, migration register |
| 13.19 | **Certificate template title uniqueness:** per College (CERT-D07), but templates are now Department-scoped (OWN-3.3). | **A ★** Unique per Department. **B** Unique per College. | | Module 12 CERT-D07 |
| 13.20 | **Impersonation and multi-factor login** (AUTH-D14 and AUTH-D07 are still open). | **A ★** No impersonation in v1; authenticator-app (TOTP) MFA required for SUPER_ADMIN and FINANCE_TEAM before production. **B** Your own rule. | | Module 1 |
| 13.21 | **Small field-level details** (contest title required, Group Department transfer, member-field visibility, ticket resolution notes required, name validation, SUPER_ADMIN profile page, session visibility). | **A ★** The planner proposes defaults for these in the Step 2 plan, and you approve them with the plan. **B** Decide each now. | | Relevant modules during Step 2 |

---

## Closed sessions log

| Session | Closed on | Decisions recorded in | Documents updated |
|---|---|---|---|
| 1–11 (89 items) | 16 Nov 2026 | OWN-1.1 … OWN-11.6 in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) | All folders, 16–18 Nov 2026; see [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) |
| 12 (16 items) | 16 Nov 2026 | OWN-12.1 … OWN-12.16 (Section 11 of the addendum) | Same |

The original questions and options of Sessions 1–12 are kept in [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md).
