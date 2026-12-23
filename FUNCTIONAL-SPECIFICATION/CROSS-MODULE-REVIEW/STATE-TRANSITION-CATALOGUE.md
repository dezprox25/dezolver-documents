# DEZOLVER — Central State-Transition Catalogue (OWN-11.4)

**Status:** **Approved by the Product Owner, 28 November 2026 (OWN-17.11).** The owner's answers to the 17 questions of the draft are applied below and listed in §11, with Q18, added the same day (OWN-17.15).
**History:** drafted 28 Nov 2026 by the build agent from commit `4007d3a`; added as a draft in `d2926f5`; approved the same day.

## 1. Purpose and rules

OWN-11.4 asks for **one central catalogue** for the lifecycles Module 17 left open: **Group, GroupManager, contest participant, roadmap, certificate template and notification delivery**. Module 17 also says the final state names of the **bulk Problem import job** (FSM-D26) and **MFA enrolment/reset** (FSM-D27) are set here, so they are included.

- Every row cites an adopted decision (OWN-, GRP-, CON-, CERT-, ANA-, NOTIF-, ERR-, FSM-), the demo SQL, or an owner answer of 28 Nov 2026 (**Q1–Q18**, §11).
- **State names** come from the demo SQL where it defines them (`IMPLEMENTATION/demo/001…003`), otherwise from the owning decision or answer.
- **Shared rules for every row (FSM-D02, D15–D20, Module 17 §11.3):** server-side authorisation first; the current state and `version` are reloaded and checked; a stale version returns HTTP 409 and nothing changes; the state change, its history row and its outbox event commit in one transaction; audit for privileged and security events is fail-closed (OWN-3.1); state history is append-only (FSM-D20) and kept in the owning module's own table (OWN-18.2); times are stored in UTC and scheduled in the College time zone (FSM-D19).
- **Columns:** *From → To* · *Trigger* (command, schedule or event) · *Actor* (who may do it) · *Guards* (must be true) · *Effects* (side effects, audit, events) · *Source*.

## 2. Group (Module 10)

**States:** `ACTIVE`, `ARCHIVED` (Q1). The demo SQL's `student_group.is_active` flag becomes a `status` column; schema change to record in the migration register.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Create Group | SUPER_ADMIN (any); HOD (own Department); Manager (own Section only, Group must belong to that Section) | Name trimmed, unique case-insensitively among active Groups in the Department; Section Group contains only that Section's Students | Audit `group created`; creator recorded; a creating Manager becomes its GroupManager (§3) | GRP-D01, D05, D16; OWN-10.13; OWN-16.41(c); Q4 |
| ACTIVE → ARCHIVED | Archive ("delete") | SUPER_ADMIN; HOD (own Department); Manager (Group in own Section) | — | Blocks new joins and new activity links; members, links and history kept; invite code stops working; audit | GRP-D02, D08; OWN-16.40 |
| ACTIVE → ARCHIVED | Section deactivated | System (cascade from Module 2) | Group belongs to that Section | Same as above | OWN-16.35(a) |
| ARCHIVED → ACTIVE | Restore | SUPER_ADMIN; HOD (own Department); Manager (Group in own Section) | Its Section (if any) and Department are active. If another ACTIVE Group in the Department now has the same name, the restore must supply a new name that passes the Group name rule | Members and links return as they were; a new invite code must be generated; a new name, if supplied, is saved in the same transaction; audit | Q2; Q18; GRP-D05 |

**Invalid:** restore under a name that an ACTIVE Group in the Department already has; move a Group to another Department (create a new Group instead, OWN-16.34(a)); hard delete (GRP-D02); any change by FINANCE_TEAM (GRP-D12); restore while its Section is deactivated.
**Effective access:** an inactive parent (College, Department, Section) blocks use but does not rewrite the Group's state (FSM-D18), except the Section rule of OWN-16.35(a).

### 2.1 Group membership (sub-lifecycle)

**Storage:** `group_member.status` = `ACTIVE`, `LEFT`, `REMOVED` (GRP-D17). One active row per Student and Group; rejoining creates a new row.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Direct add, or bulk add from a Section | SUPER_ADMIN; HOD; Manager (own Section Groups) | Group ACTIVE; Student in the same College and Department (and Section, for a Section Group); no existing ACTIVE row | `source` = DIRECT or BULK_FROM_SECTION; actor and time recorded; audit | GRP-D06, D17; OWN-10.13, 10.14 |
| (none) → ACTIVE | Join with invite code | Student | Group ACTIVE; code valid, not expired (30 days), not rotated; rate limit 10 joins/hour (HTTP 429); idempotent | `source` = INVITE_CODE; audit | GRP-D08; OWN-10.14; OWN-11.6 |
| ACTIVE → LEFT | Leave | Student (own membership) | — | `ended_at` set; history, submissions, scores and started attempts kept | GRP-D07, D17 |
| ACTIVE → REMOVED | Remove | SUPER_ADMIN; HOD; Manager (own Section Groups) | — | `ended_at`, `ended_by`, reason recorded; history kept; audit | GRP-D07, D17 |

**Terminal:** LEFT and REMOVED are terminal for that row. **Invalid:** a second ACTIVE row; cross-College membership (GRP-D06). **Visibility:** Students see only other members' names; staff in scope also see register number and email (OWN-16.34(b)).

## 3. GroupManager (Module 10)

**States (derived, Q3):** `ACTIVE` while `group_manager.ended_at` is empty, `ENDED` once it is set. No status column.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Assign a Manager to a Group | HOD (own Department); SUPER_ADMIN | The Manager has an ACTIVE membership with role MANAGER and is assigned to the Group's Section; Group ACTIVE | `assigned_by`, time recorded; audit `group manager assigned` | GRP-D03, D15; OWN-10.13 |
| (none) → ACTIVE | A Manager creates a Group in their own Section | System, on Group creation | As for Group creation (§2) | The creating Manager is assigned automatically; recorded and audited | Q4; OWN-16.41(c) |
| ACTIVE → ENDED | Unassign | HOD (own Department); SUPER_ADMIN | — | `ended_at`, `ended_by` recorded; audit | GRP-D03 |
| ACTIVE → ENDED | Manager removed from the Section | System (cascade) | Group belongs to that Section | Ends automatically; the HOD can assign someone else | OWN-16.35(b) |

**Terminal:** ENDED (a new assignment creates a new row). **Invalid:** assignment inferred from creator or member list, except the automatic assignment at creation (GRP-D03; Q4).

## 4. Contest participant (Module 11)

**Storage:** `contest_participant.registered_at` / `unregistered_at` (demo SQL 003). **States (derived):** `REGISTERED`, `UNREGISTERED`. Participation becomes fixed when the Contest goes LIVE. No payment states (CON-D26) and no waitlist or capacity (CON-D10).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → REGISTERED | Register | Student (self only) | Contest published (UPCOMING or LIVE) and not ENDED, CANCELLED or ARCHIVED; Student eligible for the audience; no existing row | `registered_at`; eligibility snapshot stored; late registrants get only the remaining time | CON-D07, D10; OWN-10.4; FSM-D05 |
| REGISTERED → UNREGISTERED | Unregister | Student (self) | Contest is UPCOMING (before start) | `unregistered_at` set | CON-D10 |
| UNREGISTERED → REGISTERED | Register again | Student (self) | Contest not yet ENDED, CANCELLED or ARCHIVED; still eligible | The same row is reused: `unregistered_at` cleared, `registered_at` updated; the earlier registration stays in state history; late registrants get only the remaining time | Q5; OWN-10.4 |

**After start:** participation is immutable (CON-D10). **Contest CANCELLED:** participant rows stay unchanged as history; no ranks or certificates; no new participant state (Q6; CON-D20). **Invalid:** staff-created or bulk registration (CON-D07); unregister after start; payment.
**Related, not a participant state:** results finalisation (`resultsFinalisedAt`, OWN-10.1) and the certificate "valid score" rule (finalised total > 0, OWN-16.32) belong to the Contest.

## 5. Roadmap (Module 16)

### 5.1 Roadmap

**Storage:** `roadmap.status` = `DRAFT`, `PUBLISHED`, `ARCHIVED` (`publish_status`, demo SQL 003).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → DRAFT | Create | HOD (own Department); SUPER_ADMIN | Audience: the owning Department or selected Sections | — | ANA-D23; OWN-16.38(c) |
| DRAFT → PUBLISHED | Publish | HOD; SUPER_ADMIN | At least one required step; every step is one Problem the audience can see | Students in the audience can start it | ANA-D06; OWN-16.38(a) |
| PUBLISHED → PUBLISHED | Additive edit | HOD; SUPER_ADMIN | Only adding steps or editing text | Student progress is never rewritten | Q8 |
| PUBLISHED → ARCHIVED | Archive | HOD (own Department); SUPER_ADMIN | — | No new starts; Student progress kept; audit | Q7 |
| ARCHIVED → DRAFT | Restore | HOD (own Department); SUPER_ADMIN | — | Must be published again; Student progress kept | Q7 |

**Structural changes** (removing or reordering steps, changing whether a step is required) are allowed only in DRAFT: archive → restore to DRAFT → edit → publish (Q8).
**Invalid:** publish with zero required steps (ANA-D06); a Roadmap granting a Certificate (ANA-D05; CERT-D20); a structural change while PUBLISHED. Roadmaps are in the demo (OWN-16.38(d)).

### 5.2 Roadmap step progress (per Student)

**Storage:** `roadmap_step_progress.status` = `NOT_STARTED`, `IN_PROGRESS`, `COMPLETED`, `SKIPPED` (ANA-D04, demo SQL 003). A `student_roadmap` row is created when the Student starts the Roadmap.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → NOT_STARTED | Student starts the Roadmap | Student (in the audience) | Roadmap PUBLISHED | One progress row per step | ANA-D23 |
| NOT_STARTED → IN_PROGRESS | First submission for the step's Problem that is not yet ACCEPTED | System (from submission data) | Step is open | — | Q9 |
| NOT_STARTED, IN_PROGRESS or SKIPPED → COMPLETED | The Student solves the step's Problem | System (from a finalised ACCEPTED submission, Module 7) | Step is open: every earlier required step is COMPLETED | Counts toward progress if the step is required | OWN-16.38(a)(b); OWN-16.15; Q10 |
| NOT_STARTED or IN_PROGRESS → SKIPPED | Skip | Student (self) | **Optional steps only** | Never counts as completed | ANA-D04; Q10 |

**Terminal:** COMPLETED. **Invalid:** skipping a required step (Q10); completing a required step before the previous required step is COMPLETED (OWN-16.38(b)); SKIPPED counting toward progress or completion (ANA-D04; FSM-DEF-02).

## 6. Certificate template (Module 12)

**Storage:** `certificate_template.status` = `DRAFT`, `PUBLISHED`, `ARCHIVED` (CERT-D27, demo SQL 003). Templates are Department-scoped, not creator-owned (OWN-3.3).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → DRAFT | Create | HOD (own Department); SUPER_ADMIN | Title trimmed, 3–120 characters, unique case-insensitively among non-archived templates in the Department | Audit | CERT-D07, D23; OWN-3.3, 13.19 |
| DRAFT → PUBLISHED | Publish | HOD (own Department); SUPER_ADMIN | — | Creates an immutable template version; only PUBLISHED templates can issue | CERT-D27 |
| PUBLISHED → PUBLISHED (new version) | Edit, then publish the edit | HOD (own Department); SUPER_ADMIN | — | Edits go into a working draft while the current version keeps issuing; publishing creates the next immutable version; issued certificates keep their own version | Q12; CERT-D27 |
| DRAFT or PUBLISHED → ARCHIVED | Archive | HOD (own Department); SUPER_ADMIN | — | No new issues; issued certificates keep their version and lineage; audit | CERT-D19, D27; Q11 |
| ARCHIVED → DRAFT | Restore | HOD (own Department); SUPER_ADMIN | Title still unique among non-archived templates | Must be published again; audit | Q11 |

**Invalid:** hard delete of a referenced template (CERT-D19); any template action by a Manager (CERT-D06, OWN-16.41(d)); a cross-Department change by an HOD (CERT-D23).

## 7. Notification delivery (Module 13)

**Storage:** `NotificationDelivery` per channel; states `PENDING`, `SENT`, `RETRYING`, `FAILED` (NOTIF-D13, D19, D28). Not yet in the demo SQL. **Demo scope:** notifications are v1 (OWN-16.16), but the demo's account emails (invitation, password reset, email change, OWN-16.23) **use this same lifecycle** (Q13).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → PENDING | A message needs this channel | System (platform worker) | Recipient and channel chosen by Module 13 rules (account emails: Module 1) | Attempt count 0 | NOTIF-D13, D28; Q13 |
| PENDING or RETRYING → SENT | Provider accepts the message (email: Amazon SES) | System | Address not suppressed | `sentAt`, provider reference stored | NOTIF-D13, D28; OWN-10.8 |
| PENDING or RETRYING → RETRYING | Transient provider error | System | Attempts below 8 | Attempt count +1; `nextRetryAt` by exponential back-off with jitter, capped at 15 minutes; safe error code stored | NOTIF-D13, D28; Q15 (ERR-D13 values) |
| RETRYING → FAILED | 8th attempt fails, or a permanent error | System | — | Safe error code stored; no further retries | NOTIF-D13; Q15 |
| PENDING → FAILED | Permanent error on the first attempt, or a suppressed address | System | — | Safe error code stored | NOTIF-D13; Q14, Q15 |

**SES bounce or complaint after SENT (Q14):** the delivery **stays SENT** (the provider accepted it). A bounce or complaint flag and its time are stored on the delivery, and the address is suppressed for future sends. This is the owner's answer to Q14; OWN-10.8 requires "bounce and complaint handling" without spelling out suppression.
**Terminal:** SENT and FAILED. **Separate state:** the inbox `isRead` flag is not a delivery state (Module 17 §6.1).

## 8. Bulk Problem import job (Module 5)

**Storage:** `problem_import_job.status` = `QUEUED`, `PROCESSING`, `COMPLETED`, `REJECTED`, `FAILED` (demo SQL 001, `import_job_status`). **These replace the illustrative PENDING/VALIDATING/COMPLETED/FAILED of FSM-D26.**

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → QUEUED | Upload a ZIP | SUPER_ADMIN; HOD; Manager (Section-only Problems in own Sections) | Idempotency key (replay returns the same job, 24 h); ZIP ≤ 100 MiB; same file not COMPLETED before (409 `DUPLICATE_IMPORT`) and not QUEUED or PROCESSING; one College + Department per job | File stored privately; hash recorded | OWN-14.1, 15.6, 15.7, 15.8, 16.5, 16.40 |
| QUEUED → PROCESSING | Platform worker claims the job | System | Renewable lease | `lease_owner`, `lease_expires_at`, `started_at`; `attempts` +1 | ERR-D28; OWN-14.1 |
| PROCESSING → QUEUED | Lease expired (worker crash) | System | `attempts` below 3 | Job reclaimable; nothing was created | ERR-D28; Q16 |
| PROCESSING → FAILED | Third lease expiry | System | `attempts` = 3 | Nothing created; `failure_code` = `WORKER_LOST`; the same file may be uploaded again | Q16; OWN-16.5 |
| PROCESSING → COMPLETED | All rows valid | System | 1–100 Problems | All Problems created as DRAFT in one transaction | OWN-14.1; demo SQL constraint |
| PROCESSING → REJECTED | Any row or structural error | System | — | Nothing created; row-by-row error report stored | OWN-14.1, 15.7 |
| PROCESSING → FAILED | Other operational failure | System | — | Nothing created; `failure_code` stored; the same file may be uploaded again | OWN-15.6, 16.5 |

**Terminal:** COMPLETED, REJECTED, FAILED. **Visible to:** the uploader, the Department's HOD and SUPER_ADMIN (OWN-15.7).

## 9. MFA enrolment and reset (Module 1)

**Applies to:** SUPER_ADMIN and FINANCE_TEAM, before go-live (OWN-13.20). **Not in the demo SQL.** **States (final names):** `NOT_ENROLLED`, `ENROLLED`, `RESET` (FSM-D27's illustrative names, adopted here).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| NOT_ENROLLED → ENROLLED | Enrol an authenticator app | The user | Valid TOTP code | 10 single-use recovery codes shown once, stored hashed; audit | OWN-13.20, 15.4 |
| ENROLLED → ENROLLED | Sign in with a recovery code | The user | Code unused | That code is consumed; audit | OWN-15.4 |
| ENROLLED → ENROLLED | Regenerate recovery codes | The user | A fresh, valid TOTP code | 10 new codes shown once; all earlier codes stop working; audit | Q17 |
| ENROLLED → RESET | Reset another administrator's MFA | Another **active SUPER_ADMIN** | Not the same person (no self-reset) | All sessions of the user end; audit with reason | OWN-15.4 |
| ENROLLED → RESET | Break-glass reset (no other active SUPER_ADMIN) | CTO and CPO together, offline identity check, direct database access under audit | — | Incident recorded | OWN-16.1 |
| RESET → ENROLLED | Re-enrol | The user | Before any session is granted | New recovery codes; audit | OWN-15.4 |

**Invalid:** a session for SUPER_ADMIN or FINANCE_TEAM without TOTP or an unused recovery code (after go-live); self-reset; reusing a recovery code; regenerating codes without a fresh TOTP check.

## 10. Summary

| Lifecycle | States |
|---|---|
| Group | ACTIVE, ARCHIVED |
| Group membership | ACTIVE, LEFT, REMOVED |
| GroupManager | ACTIVE, ENDED (derived) |
| Contest participant | REGISTERED, UNREGISTERED (derived) |
| Roadmap | DRAFT, PUBLISHED, ARCHIVED |
| Roadmap step progress | NOT_STARTED, IN_PROGRESS, COMPLETED, SKIPPED |
| Certificate template | DRAFT, PUBLISHED, ARCHIVED |
| Notification delivery | PENDING, SENT, RETRYING, FAILED (+ bounce/complaint flag) |
| Bulk import job | QUEUED, PROCESSING, COMPLETED, REJECTED, FAILED |
| MFA | NOT_ENROLLED, ENROLLED, RESET |

**Schema follow-ups** (for the migration register): Group `is_active` → `status` (Q1); NotificationDelivery table with a bounce/complaint flag (Q13, Q14); a template working-draft and version model (Q12); MFA enrolment fields (OWN-13.20).

## 11. Owner answers of 28 November 2026

| # | Question | Answer |
|---|---|---|
| Q1 | Name of the Group's non-active state | `ARCHIVED`; `is_active` becomes a status column |
| Q2 | Can an archived Group be restored, by whom | Yes: SUPER_ADMIN, the HOD of its Department, or a Manager for Groups of their own Sections; not while its Section is deactivated |
| Q3 | Explicit GroupManager status | No: derived from `ended_at` |
| Q4 | Does a Manager who creates a Group become its GroupManager | Yes, automatically |
| Q5 | Re-register after unregistering | Yes, before the Contest ends; same row reused |
| Q6 | Participants of a CANCELLED Contest | Kept unchanged as history; no new state |
| Q7 | Roadmap archive and restore | HOD (own Department) or SUPER_ADMIN; restore returns DRAFT |
| Q8 | Editing a published Roadmap | Additive edits only; structural changes need archive → DRAFT → republish |
| Q9 | When a step becomes IN_PROGRESS | At the first submission for its Problem that is not yet ACCEPTED |
| Q10 | Who skips, which steps | The Student; optional steps only; a skipped step can later be COMPLETED |
| Q11 | Archive a DRAFT template; restore an archived one | Both allowed; restore returns DRAFT |
| Q12 | Editing a PUBLISHED template | Edit a working draft while the current version keeps issuing; publishing creates the next version |
| Q13 | Demo account emails use the delivery lifecycle | Yes |
| Q14 | SES bounce or complaint after SENT | Stays SENT with a bounce/complaint flag; address suppressed for future sends |
| Q15 | Notification retry limit | ERR-D13 values: up to 8 attempts, exponential back-off with jitter, capped at 15 minutes |
| Q16 | Import job lease expiries before FAILED | 3 (`WORKER_LOST`) |
| Q17 | Users regenerate their own recovery codes | Yes, after a fresh TOTP check; old codes stop working |
| Q18 | Restoring an archived Group whose name an ACTIVE Group now has | The restore asks for a new name (OWN-17.15; the owner asked the agent to choose the best option) |
