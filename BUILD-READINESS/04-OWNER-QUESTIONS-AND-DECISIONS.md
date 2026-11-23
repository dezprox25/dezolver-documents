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
| 1–12 | All earlier questions | 105 | ✅ Closed |
| 13–14 | Follow-ups and gaps from the 22 Nov review | 24 | ✅ Closed 23 Nov 2026 |
| 15 | Small gaps found while applying Sessions 13–14 | 10 | **Open: none blocks Step 2** |

---

## Session 15: Small gaps found while applying Sessions 13–14 (added 23 November 2026)

None blocks Step 2 planning; the planner uses the ★ option as a working assumption until you answer. Reply "★ all" or list exceptions.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 15.1 | **When a DEMO/TRIAL ends (OWN-13.2):** does "30 days read-only, then SUSPENDED" apply to the College or to its entitlement/subscription? And what does "SUPER_ADMIN may extend" extend? | **A ★** It applies to the **entitlement/subscription**; College status is unchanged (keeps FSM-D03 / SUB-D15). "Extend" = SUPER_ADMIN moves the DEMO/TRIAL end date (audited, with a reason). **B** It applies to College status (needs new College states). | | Module 3 SUB-D41, Module 17, demo schema |
| 15.2 | **"Current usage" when lowering a seat limit (OWN-13.3, OWN-7.1):** active seats only, or active + pending-invitation reservations? Counting active seats only allows a limit below reserved invitations, and accepting an invitation is not re-checked. | **A ★** Usage = **active seats + pending-invitation reservations**, for both DEMO/TRIAL limits and Department allocations. **B** Active seats only, and re-check capacity when an invitation is accepted. | | Module 3 SUB-D19/D24/D43 |
| 15.3 | **Reactivating a DEACTIVATED Student when no seat is free (OWN-13.4).** | **A ★** Rejected with HTTP 409 (`SEAT_CAPACITY_EXCEEDED`) until a seat is free. **B** Allowed, over capacity. | | Module 1 AUTH-D34, Module 3 |
| 15.4 | **MFA recovery when a user has lost the authenticator and all recovery codes (OWN-13.20), and how many recovery codes.** | **A ★** Another active SUPER_ADMIN resets the user's MFA after verifying the request (same dual-control as OWN-7.13); audited; the user must re-enrol at next login. **10 single-use recovery codes**, shown once, stored hashed. **B** Your own rule. | | Module 1 AUTH-D07/F012, Module 15 |
| 15.5 | **"No GLOBAL" for Labs and Assessments (OWN-13.11).** The old Lab "GLOBAL" meant **College-wide**, not cross-College. Read literally, College-wide Labs and Assessments would disappear. | **A ★** Forbid only **cross-College** audiences. Keep a **College-wide** audience for Labs and Assessments (named `COLLEGE_WIDE`), plus Department and Section audiences. Course scope stays as COURSE-D07. **B** No College-wide audience: Department or Sections only. | | Modules 8 (LAB-D32), 9 (ASMT-D06), schema |
| 15.6 | **Bulk Problem import: scope and duplicates (OWN-14.1).** Who can view an import job and its error report? One target per job? What happens when the same file is uploaded again? | **A ★** One College + Department per job (SUPER_ADMIN picks the target in the request; others get it from their membership). Job and error report visible to the **uploader, the HOD of that Department, and SUPER_ADMIN**. Idempotency key valid **24 hours** (ERR-D25). The same file (same content hash) into the same Department after a **completed** import → HTTP 409 `DUPLICATE_IMPORT`, pointing to the existing job; allowed again if the earlier job **failed**. **B** Your own rule. | | Module 5 PROB-D26/F026, Demo Pack, error catalogue |
| 15.7 | **Bulk Problem import: file format details.** How are test cases marked visible/hidden and ordered? Maximum ZIP size? An `.xlsx` cell holds at most 32,767 characters, below the 64 KiB statement limit. | **A ★** Per Problem folder: test files `01.in`/`01.out`, `02.in`/`02.out`… (order = number); a manifest column `visible_cases` lists the visible numbers (at least one). Long statements go in an optional `statement.md` in the Problem folder (any manifest format). **Maximum ZIP size 100 MiB.** The planner writes the exact format into the OpenAPI contract. **B** Your own format. | | Module 5, OpenAPI contract |
| 15.8 | **Manager Problem authoring in the demo.** Managers may bulk-import SECTION_ONLY Problems (OWN-14.1), but the Demo Pack leaves manual Manager authoring out of the demo. | **A ★** Include manual Manager authoring of SECTION_ONLY Problems in the demo (already allowed by PROB-D01). **B** Neither manual nor bulk Manager authoring in the demo. | | Demo Pack |
| 15.9 | **Notification inbox pagination.** NOTIF-D08 uses cursor paging, 20 per page; that is not an approved exception to OWN-7.14. | **A ★** Approve it as an exception: cursor paging, 20 per page, maximum 100 (a feed, like the audit log). **B** Use page numbers like other lists. | | Module 13 NOTIF-D08 |
| 15.10 | **Stale RBAC line:** "Manager can bulk-import Students" contradicts OWN-2.1 (no bulk Student import in v1). | **A ★** Approve removing it (mechanical fix). **B** Keep it (would reopen OWN-2.1). | | RBAC-PAGE-DB-ALIGNMENT |

---

## Closed sessions log

| Session | Closed on | Decisions recorded in | Documents updated |
|---|---|---|---|
| 1–11 (89 items) | 16 Nov 2026 | OWN-1.1 … OWN-11.6 in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) | All folders, 16–18 Nov 2026; see [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) |
| 12 (16 items) | 16 Nov 2026 | OWN-12.1 … OWN-12.16 (Section 11 of the addendum) | Same |
| 13–14 (24 items) | 23 Nov 2026 | OWN-13.1 … OWN-14.3 (Section 12 of the addendum) | Applied 23 Nov 2026 |

The original questions and options are kept in [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) and [archive/04-ANSWERED-SESSIONS-13-14.md](archive/04-ANSWERED-SESSIONS-13-14.md).
