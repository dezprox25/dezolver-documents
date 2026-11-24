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
| 16 | Small gaps from Session 15, and **confirming the demo scope** | 17 open (16.6–16.9, 16.13, 16.24, 16.25 decided; see note) | **Open: none blocks Step 2** |

---

## Session 16: Small gaps found while applying Session 15 (added 24 November 2026)

None blocks Step 2; the planner uses ★ as a working assumption. Reply "★ all" or list exceptions.

**16.6 decided 24 November 2026 (OWN-16.6):** Labs, Assessments, Groups, Contests, Certificates and Student Analytics are main features and are **in the demo**. Items 16.7–16.14 confirm the rest of the demo scope.

**Answered 24 November 2026** and recorded as OWN-16.7 (Courses in the demo; **reversed the same day by OWN-16.24: Courses are not in the demo**), OWN-16.8 (Support Tickets after the demo), OWN-16.9 (dummy data first), OWN-16.13 (Manager Student actions), OWN-16.15 (simple analytics definitions), OWN-16.16 (no notifications in the demo), OWN-16.17 (main audit events only), OWN-16.18 (write the demo SQL), OWN-16.19 (OpenAPI yes), OWN-16.20 (Figma given at build time) and OWN-16.25 (Labs are never linked to Courses; Labs and Assessments are separate features with their own descriptions; follow-ups 16.26–16.30).

**Held by the owner (not yet confirmed):** 16.10 Judge0 self-hosting timing; the state-transition catalogue draft; engineering standards and the test data plan.

| # | Clarification needed from you | Options (★ = recommended) | Your answer | Will be updated after your answer |
|---|---|---|---|---|
| 16.1 | **MFA recovery when no other active SUPER_ADMIN exists** (OWN-15.4 needs a second SUPER_ADMIN). Unlikely with four SUPER_ADMINs, but undefined. | **A ★** A documented break-glass procedure: the CTO and CPO jointly verify identity offline; MFA is reset with direct database access under audit; incident recorded. **B** Not handled in v1. | | Module 1 AUTH-F012, Module 17 FSM-F017 |
| 16.2 | **College-wide Labs/Assessments vs Department-only Problems.** A College-wide Lab or Assessment can only use Problems that are at most Department-wide (OWN-12.6), so it cannot effectively reach other Departments. | **A ★** Keep the rule. A College-wide Lab/Assessment may only include Problems whose audience covers every Department reached; in practice College-wide activities are SUPER_ADMIN-run and use Problems they own per Department. The planner validates this. **B** Allow College-wide Problems for activity use only. | | Modules 5, 8, 9 |
| 16.3 | **Who may set a College-wide audience on an Assessment** (ASMT-D06 currently has no College-wide form)? | **A ★** SUPER_ADMIN only, same as Labs (LAB-D32). **B** HOD as well. | | Module 9 ASMT-D06 |
| 16.4 | **SUPER_ADMIN seat override and reactivation.** SUB-D24 lets SUPER_ADMIN override capacity for invitations; does that override also apply to reactivating a Student when no seat is free? | **A ★** Yes, SUPER_ADMIN only, with a mandatory reason, audited. **B** No override for reactivation. | | Module 1 AUTH-D34, Module 3 SUB-D24 |
| 16.5 | **Bulk import duplicate details assumed in the Demo Pack:** duplicate check per College + Department; the same file is also rejected while a job for it is queued or running; "failed job" includes both rejected (validation) and failed (processing) jobs. | **A ★** Confirm all three. **B** Change one: say which. | | Module 5 PROB-D26, Demo Pack |
| 16.10 | **Judge0 for the demo load test.** Public Judge0 CE is for development with dummy data only; it cannot be used to prove 500 active users and 150 simultaneous submissions (OWN-14.2). | **A ★** Self-host Judge0 CE on EC2 before milestone D7 (load test and demo acceptance); development stays on public CE until then. **B** Self-host from the start of development. | Owner: not yet confirmed (24 Nov) | Roadmap §2a, Starter Infrastructure, Demo Pack §4 |
| 16.11 | **Paid billing in the demo?** DEMO and TRIAL entitlements work without payment (OWN-2.2). Plans, invoices and payments (Module 3 PAID path, and a payment provider) are outside the demo. | **A ★** Keep PAID billing after the demo. **B** Include invoices and payments in the demo (needs a payment provider choice). | | Module 3, Demo Pack §8, roadmap §2a |
| 16.12 | **Audit log viewer screen in the demo?** Every demo feature writes audit records, but no screen shows them in the demo. | **A ★** After the demo (records are still written). **B** Include a read-only SUPER_ADMIN audit viewer (cursor paging, 50 per page, max 100, OWN-13.7). | | Module 15, Demo Pack §8 |
| 16.14 | **Please confirm: these ten things are NOT built at all in version 1 (not in the demo, not in the first release).** You or earlier answers already decided each one; this only checks the full list is right before the planner starts. (1) **Impersonation**: an admin logging in "as" another user. (2) **Contest penalty**: losing points or time for wrong attempts. (3) **ELO / platform rating**: one global rating score across all contests. (4) **CSV/Excel export** of analytics. (5) **Lab manual score change**: staff typing a different Lab score by hand (rejudge is still possible). (6) **Bulk Student import from a CSV file** (Students are invited one by one). (7) **SSO login** (Google/Microsoft) or passwordless login: email + password only. (8) **Live push updates** (WebSocket): screens refresh by polling every few seconds instead. (9) **Academic batch** (e.g. 2024–2028) as a field: College → Department → Section and Groups are used instead. (10) **Paid contest entry**: all contests are free. | **A ★** Yes, none of these ten in v1. **B** I want one of them: say which number. | | Overview §4/§8, Demo Pack §8 |
| 16.21 | **Manager "add" and "remove" Students (OWN-16.13): what exactly?** (a) **Add**: you wrote "after they import the students". Bulk import of Students from a file is not in v1 (OWN-2.1). Does "add" mean inviting Students one by one, or should Managers be allowed a bulk Student import file? (b) **Remove**: take the Student out of the Manager's Section only (the Student stays in the College, the seat stays used, the HOD places them again), or end the Student's membership in the College (seat freed)? | **A ★** Add = invite one Student at a time into an assigned Section; Remove = take the Student out of the Section only (reversible; history kept; audited). **B** Add = bulk Student import file for Managers (reverses OWN-2.1). **C** Remove = end the Student's College membership. Combine as needed, e.g. "A, but C for remove". | | Module 1 AUTH-D12, Module 2, Demo Pack §2/§8, RBAC |
| 16.22 | **Does the Manager rule (add, remove, view only, no editing) also apply after the demo, in v1?** | **A ★** Yes, it replaces AUTH-D12 for v1 too (one rule everywhere). **B** Demo only; v1 keeps AUTH-D12 (Managers can also edit Student details, suspend and deactivate). | | Module 1 AUTH-D12, RBAC |
| 16.23 | **Account emails in the demo.** Notifications are out of the demo (OWN-16.16), but invitations work by email: the user clicks a 7-day link to set a password (OWN-2.1). Without the email, nobody can activate an account. | **A ★** Keep these account emails only: invitation link, password reset, email-change link (via SES, OWN-10.8); everything else waits for v1. **B** No emails: the admin copies the invitation link from the screen and sends it manually. | | Module 1, Module 13, Demo Pack |
| 16.26 | **Labs and Assessments: same rules, or different rules?** You said they are "the same, only the name changes". Today the specification gives them different rules: a **Lab** has **one** Problem, a due date, a max score (≤ 1,000), no timer and unlimited attempts by default; an **Assessment** has **one or more** Problems, a timer per attempt (5–480 min), a pass mark (default 50 %) and 1 attempt by default. | **A ★** Keep the different rules; only the purpose and description differ in the app. **B** Make Labs work exactly like Assessments (same settings), only the name and description differ. **C** Allow several Problems in one Lab, but keep the rest of the Lab rules. | | Module 8 LAB-D03, Module 9 ASMT-D03/D15/D19/D22 |
| 16.27 | **"Lab problems are not used in Contests": is this a rule the system enforces?** Today there is no "Lab problem" type: any Problem a teacher can see can be used in a Lab. The existing rule works the other way: a **Contest** Problem stays hidden from Practice, Labs and Assessments until the Contest is complete and the HOD releases it (OWN-12.7). | **A ★** No new Problem type; keep only the existing Contest rule (staff simply choose suitable Problems). **B** Add a "Lab" marking on Problems: a marked Problem can be used in Labs (and Assessments) but can never be added to a Contest. | | Module 5, Module 11, OWN-12.7 |
| 16.28 | **Assessments using Contest Problems.** You wrote that an Assessment can use class Problems, test Problems, or the Problems from a Contest. Contest Problems are hidden until the Contest is complete and released (OWN-12.7). Also: an Assessment cannot be "joined" to a Contest; it can only be given to a Department, Sections and optionally one Group. | **A ★** An Assessment may use any Problem the creator can see, including Contest Problems **after** the Contest is complete and released by the HOD. **B** Assessments may also use a Contest's Problems before release (they stay hidden from Practice and Labs). **C** Assessments may be linked to a Contest (please describe how). | | Module 9, Module 11, OWN-12.7 |
| 16.29 | **Can a Manager publish?** You wrote "the HOD or a Manager can create an Assessment". Today a Manager creates and edits **drafts** of Labs and Assessments in their Sections, and the HOD (or SUPER_ADMIN) publishes them. | **A ★** Keep it: Manager drafts, HOD publishes. **B** Managers may also publish Labs and Assessments for their own Sections. | | Module 8 LAB-D01, Module 9 ASMT-D01/D10 |
| 16.30 | **Several Groups on one Assessment?** You wrote an Assessment can be given to "the group of students". Today a Lab may use **several** Groups, but an Assessment only **one** Group (ASMT-D06). | **A ★** Keep it: one Group per Assessment. **B** Allow several Groups, like Labs. | | Module 9 ASMT-D06/D32 |

---

## Closed sessions log

| Session | Closed on | Decisions recorded in | Documents updated |
|---|---|---|---|
| 1–11 (89 items) | 16 Nov 2026 | OWN-1.1 … OWN-11.6 in [PRODUCT-DECISION-BASELINE-2026-11-16.md](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/PRODUCT-DECISION-BASELINE-2026-11-16.md) | All folders, 16–18 Nov 2026; see [05-DOCUMENT-UPDATE-LOG.md](05-DOCUMENT-UPDATE-LOG.md) |
| 12 (16 items) | 16 Nov 2026 | OWN-12.1 … OWN-12.16 (Section 11 of the addendum) | Same |
| 13–14 (24 items) | 23 Nov 2026 | OWN-13.1 … OWN-14.3 (Section 12 of the addendum) | Applied 23 Nov 2026 |
| 15 (10 items) | 23 Nov 2026 | OWN-15.1 … OWN-15.10 (Section 13 of the addendum) | Applied 23 Nov 2026 |

The original questions and options are kept in [archive/04-ANSWERED-SESSIONS-1-12.md](archive/04-ANSWERED-SESSIONS-1-12.md) , [archive/04-ANSWERED-SESSIONS-13-14.md](archive/04-ANSWERED-SESSIONS-13-14.md) and [archive/04-ANSWERED-SESSION-15.md](archive/04-ANSWERED-SESSION-15.md).
