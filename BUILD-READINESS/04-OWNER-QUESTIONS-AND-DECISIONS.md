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
| 15 | Small gaps found while applying Sessions 13–14 | 10 | ✅ Closed 23 Nov 2026 |
| 16 | Small gaps from Session 15, and **confirming the demo scope** | 13 open (16.6 decided) | **Open: none blocks Step 2** |

---

## Session 16: Small gaps found while applying Session 15 (added 24 November 2026)

None blocks Step 2; the planner uses ★ as a working assumption. Reply "★ all" or list exceptions.

**16.6 decided 24 November 2026 (OWN-16.6):** Labs, Assessments, Groups, Contests, Certificates and Student Analytics are main features and are **in the demo**. Items 16.7–16.14 confirm the rest of the demo scope.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 16.1 | **MFA recovery when no other active SUPER_ADMIN exists** (OWN-15.4 needs a second SUPER_ADMIN). Unlikely with four SUPER_ADMINs, but undefined. | **A ★** A documented break-glass procedure: the CTO and CPO jointly verify identity offline; MFA is reset with direct database access under audit; incident recorded. **B** Not handled in v1. | | Module 1 AUTH-F012, Module 17 FSM-F017 |
| 16.2 | **College-wide Labs/Assessments vs Department-only Problems.** A College-wide Lab or Assessment can only use Problems that are at most Department-wide (OWN-12.6), so it cannot effectively reach other Departments. | **A ★** Keep the rule. A College-wide Lab/Assessment may only include Problems whose audience covers every Department reached; in practice College-wide activities are SUPER_ADMIN-run and use Problems they own per Department. The planner validates this. **B** Allow College-wide Problems for activity use only. | | Modules 5, 8, 9 |
| 16.3 | **Who may set a College-wide audience on an Assessment** (ASMT-D06 currently has no College-wide form)? | **A ★** SUPER_ADMIN only, same as Labs (LAB-D32). **B** HOD as well. | | Module 9 ASMT-D06 |
| 16.4 | **SUPER_ADMIN seat override and reactivation.** SUB-D24 lets SUPER_ADMIN override capacity for invitations; does that override also apply to reactivating a Student when no seat is free? | **A ★** Yes, SUPER_ADMIN only, with a mandatory reason, audited. **B** No override for reactivation. | | Module 1 AUTH-D34, Module 3 SUB-D24 |
| 16.5 | **Bulk import duplicate details assumed in the Demo Pack:** duplicate check per College + Department; the same file is also rejected while a job for it is queued or running; "failed job" includes both rejected (validation) and failed (processing) jobs. | **A ★** Confirm all three. **B** Change one: say which. | | Module 5 PROB-D26, Demo Pack |
| 16.7 | **Course & Enrollment (Module 4) in the demo?** The demo features use it: Labs can be assigned to a Course (LAB-F017), Certificates are issued from Course completion or a Contest (CERT-D01), and Groups link Course Problems (GRP-F010). | **A ★** Include Module 4 in the demo, so these work fully. **B** Leave Courses out: Labs reach Students by College, Department, Section or Group only; Certificates come from Contests only; GRP-F010 is not shown. | | Module 4, Demo Pack, overview, roadmap §2a, build plan |
| 16.8 | **Support Tickets (Module 14) in the demo?** None of the main features depends on it. | **A ★** Build it right after the demo. **B** Include it in the demo. | | Module 14, Demo Pack, overview, roadmap §2a |
| 16.9 | **Who uses the demo: dummy data only, or a real pilot College?** This decides which go-live gates apply before the demo. Real people's data needs MFA on, SES sending verified (SPF/DKIM/DMARC), self-hosted Judge0 on EC2, and the DPDP privacy rules in force (OWN-1.5, OWN-10.8, OWN-13.20). | **A ★** First demo on synthetic data with internal testers; a real pilot College only after those gates pass. **B** The demo is run with a real pilot College from the start, so all gates come before the demo. | | Demo Pack §9/§11, roadmap §2a, Starter Infrastructure |
| 16.10 | **Judge0 for the demo load test.** Public Judge0 CE is for development with dummy data only; it cannot be used to prove 500 active users and 150 simultaneous submissions (OWN-14.2). | **A ★** Self-host Judge0 CE on EC2 before milestone D7 (load test and demo acceptance); development stays on public CE until then. **B** Self-host from the start of development. | | Roadmap §2a, Starter Infrastructure, Demo Pack §4 |
| 16.11 | **Paid billing in the demo?** DEMO and TRIAL entitlements work without payment (OWN-2.2). Plans, invoices and payments (Module 3 PAID path, and a payment provider) are outside the demo. | **A ★** Keep PAID billing after the demo. **B** Include invoices and payments in the demo (needs a payment provider choice). | | Module 3, Demo Pack §8, roadmap §2a |
| 16.12 | **Audit log viewer screen in the demo?** Every demo feature writes audit records, but no screen shows them in the demo. | **A ★** After the demo (records are still written). **B** Include a read-only SUPER_ADMIN audit viewer (cursor paging, 50 per page, max 100, OWN-13.7). | | Module 15, Demo Pack §8 |
| 16.13 | **Manager Student management in the demo?** In the demo, Managers see their Section's Students read-only; the Module 1 Manager actions (AUTH-D12: invite/suspend within assigned Sections, no reactivation) are not in the demo. | **A ★** Keep read-only for the demo. **B** Include the AUTH-D12 Manager Student actions. | | Module 1, Demo Pack §2/§8 |
| 16.14 | **Confirm what is not in v1 at all** (no screen, no API): impersonation (OWN-13.20); contest wrong-attempt penalty; platform rating/ELO; analytics CSV/XLSX export; Lab manual score override; bulk Student CSV import (OWN-2.1); SSO and passwordless login; WebSocket live updates (polling instead, OWN-1.8); academic batch (OWN-7.5); paid contest entry. | **A ★** Confirm the list. **B** Move one into the demo: say which. | | Overview §4/§8, Demo Pack §8 |

---

## Closed sessions log

| Session | Closed on | Decisions recorded in | Documents updated |
|---|---|---|---|
| 1–11 (89 items) | 16 Nov 2026 | OWN-1.1 … OWN-11.6 in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) | All folders, 16–18 Nov 2026; see [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) |
| 12 (16 items) | 16 Nov 2026 | OWN-12.1 … OWN-12.16 (Section 11 of the addendum) | Same |
| 13–14 (24 items) | 23 Nov 2026 | OWN-13.1 … OWN-14.3 (Section 12 of the addendum) | Applied 23 Nov 2026 |
| 15 (10 items) | 23 Nov 2026 | OWN-15.1 … OWN-15.10 (Section 13 of the addendum) | Applied 23 Nov 2026 |

The original questions and options are kept in [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) , [archive/04-ANSWERED-SESSIONS-13-14.md](archive/04-ANSWERED-SESSIONS-13-14.md) and [archive/04-ANSWERED-SESSION-15.md](archive/04-ANSWERED-SESSION-15.md).
