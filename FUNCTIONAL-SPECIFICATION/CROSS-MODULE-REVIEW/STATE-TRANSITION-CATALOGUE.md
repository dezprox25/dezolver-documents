# DEZOLVER — Central State-Transition Catalogue (OWN-11.4)

**Status:** **DRAFT for Product Owner approval (OWN-11.4, OWN-16.39). Nothing here is approved.**
**Drafted:** 28 November 2026, by the build agent, from branch `docs/build-readiness-owner-decisions-2026-11` at commit `4007d3a`.
**Intended location:** `FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/STATE-TRANSITION-CATALOGUE.md`. Links below are written for that location.

## 1. Purpose and rules of this draft

OWN-11.4 asks for **one central catalogue** for the lifecycles Module 17 left open: **Group, GroupManager, contest participant, roadmap, certificate template and notification delivery**. Module 17 also says the final state names of the **bulk Problem import job** (FSM-D26) and **MFA enrolment/reset** (FSM-D27) are set here, so they are included.

- **Nothing is invented.** Every row cites an adopted decision (OWN-, GRP-, CON-, CERT-, ANA-, NOTIF-, ERR-, FSM-) or the demo SQL.
- **Anything a decision does not settle is marked OPEN** with a numbered question (§11).
- **State names** come from the demo SQL where it defines them (`IMPLEMENTATION/demo/001…003`), otherwise from the owning decision.
- **Shared rules for every row (FSM-D02, D15–D20, §11.3 of Module 17):** server-side authorisation first; the current state and `version` are reloaded and checked; a stale version returns HTTP 409 and nothing changes; the state change, its history row and its outbox event commit in one transaction; audit for privileged and security events is fail-closed (OWN-3.1); state history is append-only (FSM-D20); times are stored in UTC and scheduled in the College time zone (FSM-D19).
- **Columns:** *From → To* · *Trigger* (command, schedule or event) · *Actor* (who may do it) · *Guards* (must be true) · *Effects* (side effects, audit, events) · *Source*.

## 2. Group (Module 10)

**Storage:** `student_group.is_active` (demo SQL 003). **States:** `ACTIVE`, `INACTIVE` (the documents call it "archive/deactivation", GRP-D02, or "inactive", OWN-16.35). Final name: **OPEN Q1**.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Create Group | SUPER_ADMIN (any); HOD (own Department); Manager (own Section only, Group must belong to that Section) | Name trimmed, unique case-insensitively among active Groups in the Department; Section Group contains only that Section's Students | Audit `group created`; creator recorded | GRP-D01, D05, D16; OWN-10.13; OWN-16.41(c) |
| ACTIVE → INACTIVE | Archive / deactivate ("delete") | SUPER_ADMIN; HOD (own Department); Manager (Group in own Section, OWN-16.40/16.41) | — | Blocks new joins and new activity links; members, links and history kept; invite code stops working | GRP-D02, D08 |
| ACTIVE → INACTIVE | Section deactivated | System (cascade from Module 2) | Group belongs to that Section | Same as above; no new joins or activities | OWN-16.35(a) |
| INACTIVE → ACTIVE | Restore | **OPEN Q2** | — | — | Not defined |

**Invalid:** move a Group to another Department (create a new Group instead, OWN-16.34(a)); hard delete (GRP-D02); any change by FINANCE_TEAM (GRP-D12).
**Effective access:** an INACTIVE parent (College, Department, Section) blocks use but does not rewrite the Group's state (FSM-D18), except the Section rule of OWN-16.35(a).

### 2.1 Group membership (sub-lifecycle)

**Storage:** `group_member.status` = `ACTIVE`, `LEFT`, `REMOVED` (GRP-D17). One active row per Student and Group; rejoining creates a new row.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Direct add, or bulk add from a Section | SUPER_ADMIN; HOD; Manager (own Section Groups) | Group ACTIVE; Student in the same College and Department (and Section, for a Section Group); no existing ACTIVE row | `source` = DIRECT or BULK_FROM_SECTION; actor and time recorded; audit | GRP-D06, D17; OWN-10.13, 10.14 |
| (none) → ACTIVE | Join with invite code | Student | Group ACTIVE; code valid, not expired (30 days), not rotated; rate limit 10 joins/hour (HTTP 429); idempotent | `source` = INVITE_CODE; audit | GRP-D08; OWN-10.14; OWN-11.6 |
| ACTIVE → LEFT | Leave | Student (own membership) | — | `ended_at` set; history, submissions, scores and started attempts kept | GRP-D07, D17 |
| ACTIVE → REMOVED | Remove | SUPER_ADMIN; HOD; Manager (own Section Groups) | — | `ended_at`, `ended_by`, reason recorded; history kept; audit | GRP-D07, D17 |

**Terminal:** LEFT and REMOVED are terminal for that row. **Invalid:** a second ACTIVE row; cross-College membership (GRP-D06).

## 3. GroupManager (Module 10)

**Storage:** `group_manager.assigned_at` / `ended_at` (demo SQL 003). **States (derived):** `ACTIVE` (`ended_at` is null), `ENDED`. Whether to store an explicit status column: **OPEN Q3**.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → ACTIVE | Assign a Manager to a Group | HOD (own Department); SUPER_ADMIN | The Manager has an ACTIVE membership with role MANAGER, is assigned to the Group's Section; Group ACTIVE | `assigned_by`, time recorded; audit `group manager assigned` | GRP-D03, D15; OWN-10.13 |
| ACTIVE → ENDED | Unassign | HOD (own Department); SUPER_ADMIN | — | `ended_at`, `ended_by` recorded; audit | GRP-D03 |
| ACTIVE → ENDED | Manager removed from the Section | System (cascade) | Group belongs to that Section | Ends automatically; the HOD can assign someone else | OWN-16.35(b) |

**OPEN Q4:** when a Manager creates a Group in their own Section (OWN-16.41(c)), do they become its GroupManager automatically?
**Terminal:** ENDED (a new assignment creates a new row). **Invalid:** assignment inferred from creator or member list (GRP-D03).

## 4. Contest participant (Module 11)

**Storage:** `contest_participant.registered_at` / `unregistered_at` (demo SQL 003). **States (derived):** `REGISTERED`, `UNREGISTERED`. Participation becomes fixed when the Contest goes LIVE. No payment states (CON-D26) and no waitlist or capacity (CON-D10).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → REGISTERED | Register | Student (self only) | Contest published (UPCOMING or LIVE) and not ENDED, CANCELLED or ARCHIVED; Student eligible for the audience; no existing row | `registered_at`; eligibility snapshot stored; late registrants get only the remaining time | CON-D07, D10; OWN-10.4; FSM-D05 |
| REGISTERED → UNREGISTERED | Unregister | Student (self) | Contest is UPCOMING (before start) | `unregistered_at` set | CON-D10 |
| UNREGISTERED → REGISTERED | Register again | Student | Before contest end | **OPEN Q5**: allowed? The unique (Contest, Student) row would be reused | — |

**After start:** participation is immutable (CON-D10); a REGISTERED participant at start stays REGISTERED. **Contest CANCELLED:** participant rows are kept (CON-D20); no state change defined, **OPEN Q6**. **Invalid:** staff-created or bulk registration (CON-D07); unregister after start; payment.
**Related, not a participant state:** results finalisation (`resultsFinalisedAt`, OWN-10.1) and the certificate "valid score" rule (finalised total > 0, OWN-16.32) belong to the Contest.

## 5. Roadmap (Module 16)

### 5.1 Roadmap

**Storage:** `roadmap.status` = `DRAFT`, `PUBLISHED`, `ARCHIVED` (`publish_status`, demo SQL 003).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → DRAFT | Create | HOD (own Department); SUPER_ADMIN | Audience: the owning Department or selected Sections | — | ANA-D23; OWN-16.38(c) |
| DRAFT → PUBLISHED | Publish | HOD; SUPER_ADMIN | At least one required step; every step is one Problem the audience can see | Students in the audience can start it | ANA-D06; OWN-16.38(a) |
| PUBLISHED → ARCHIVED | Archive | **OPEN Q7** (HOD and SUPER_ADMIN assumed by analogy, not stated) | — | — | Not defined |
| ARCHIVED → DRAFT or PUBLISHED | Restore | **OPEN Q7** | — | — | Not defined |
| PUBLISHED → DRAFT | Edit after publish | **OPEN Q8** (Problems and Assessments use immutable revisions; Roadmaps have none in the SQL) | — | — | Not defined |

**Invalid:** publish with zero required steps (ANA-D06); a Roadmap granting a Certificate (ANA-D05; CERT-D20). Roadmaps are in the demo (OWN-16.38(d)).

### 5.2 Roadmap step progress (per Student)

**Storage:** `roadmap_step_progress.status` = `NOT_STARTED`, `IN_PROGRESS`, `COMPLETED`, `SKIPPED` (ANA-D04, demo SQL 003). A `student_roadmap` row is created when the Student starts the Roadmap.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → NOT_STARTED | Student starts the Roadmap | Student (in the audience) | Roadmap PUBLISHED | One progress row per step | ANA-D23 |
| NOT_STARTED or IN_PROGRESS → COMPLETED | The Student solves the step's Problem | System (from a finalised ACCEPTED submission, Module 7) | Step is open: every earlier required step is COMPLETED | Counts toward progress if the step is required | OWN-16.38(a)(b); OWN-16.15 |
| NOT_STARTED → IN_PROGRESS | **OPEN Q9** (first submission? opening the step?) | — | — | — | Not defined |
| NOT_STARTED or IN_PROGRESS → SKIPPED | **OPEN Q10** (who skips, and are only optional steps skippable?) | — | — | Never counts as completed | ANA-D04 |

**Terminal:** COMPLETED. **Invalid:** completing a required step before the previous required step is COMPLETED (OWN-16.38(b)); SKIPPED counting toward progress or completion (ANA-D04; FSM-DEF-02).

## 6. Certificate template (Module 12)

**Storage:** `certificate_template.status` = `DRAFT`, `PUBLISHED`, `ARCHIVED` (CERT-D27, demo SQL 003). Templates are Department-scoped, not creator-owned (OWN-3.3).

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → DRAFT | Create | HOD (own Department); SUPER_ADMIN | Title trimmed, 3–120 characters, unique case-insensitively among non-archived templates in the Department | Audit | CERT-D07, D23; OWN-3.3, 13.19 |
| DRAFT → PUBLISHED | Publish | HOD (own Department); SUPER_ADMIN | — | Creates an immutable template version; only PUBLISHED templates can issue | CERT-D27 |
| PUBLISHED → ARCHIVED | Archive | HOD (own Department); SUPER_ADMIN | — | No new issues; issued certificates keep their version and lineage | CERT-D19, D27 |
| DRAFT → ARCHIVED | Archive a draft | **OPEN Q11** | — | — | Not defined |
| ARCHIVED → DRAFT or PUBLISHED | Restore | **OPEN Q11** | — | — | Not defined |
| PUBLISHED → PUBLISHED (new version) | Edit a published template | **OPEN Q12** (edit in place creating a new version, or back to DRAFT?) | — | — | CERT-D27 says publish creates an immutable version |

**Invalid:** hard delete of a referenced template (CERT-D19); any template action by a Manager (CERT-D06, OWN-16.41(d)); a cross-Department change by an HOD (CERT-D23).

## 7. Notification delivery (Module 13)

**Storage:** `NotificationDelivery` per channel; states `PENDING`, `SENT`, `RETRYING`, `FAILED` (NOTIF-D13, D19, D28). Not in the demo SQL. **Demo scope:** notifications are v1 (OWN-16.16); only account emails go out in the demo (OWN-16.23). Whether those emails use this lifecycle: **OPEN Q13**.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → PENDING | A notification needs this channel | System (platform worker) | Recipient and channel chosen by Module 13 rules | Attempt count 0 | NOTIF-D13, D28 |
| PENDING or RETRYING → SENT | Provider accepts the message (for email: Amazon SES) | System | — | `sentAt`, provider reference stored | NOTIF-D13, D28; OWN-10.8 |
| PENDING or RETRYING → RETRYING | Transient provider error | System | Attempts below the limit | Attempt count +1; `nextRetryAt` set; safe error code stored | NOTIF-D13, D28 |
| RETRYING → FAILED | Attempt limit reached, or a permanent error | System | — | Safe error code stored; no further retries | NOTIF-D13 |
| SENT → FAILED | Bounce or complaint reported by SES | **OPEN Q14** (state change, or a separate flag?) | — | — | OWN-10.8, OWN-12.3 |

**Retry limit and backoff:** NOTIF-D13 says "bounded retries" without a number, **OPEN Q15** (ERR-D13's outbox limit of 8 tries, exponential back-off up to 15 minutes, is a candidate, not a decision). **Terminal:** SENT and FAILED. **Separate state:** the inbox `isRead` flag is not a delivery state (Module 17 §6.1).

## 8. Bulk Problem import job (Module 5)

**Storage:** `problem_import_job.status` = `QUEUED`, `PROCESSING`, `COMPLETED`, `REJECTED`, `FAILED` (demo SQL 001, `import_job_status`). **These replace the illustrative PENDING/VALIDATING/COMPLETED/FAILED of FSM-D26.**

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| (none) → QUEUED | Upload a ZIP | SUPER_ADMIN; HOD; Manager (Section-only Problems in own Sections) | Idempotency key (replay returns the same job, 24 h); ZIP ≤ 100 MiB; same file not COMPLETED before (409 `DUPLICATE_IMPORT`) and not QUEUED or PROCESSING; one College + Department per job | File stored privately; hash recorded | OWN-14.1, 15.6, 15.7, 15.8, 16.5, 16.40 |
| QUEUED → PROCESSING | Platform worker claims the job | System | Renewable lease | `lease_owner`, `lease_expires_at`, `started_at` | ERR-D28; OWN-14.1 |
| PROCESSING → QUEUED | Lease expired (worker crash) | System | — | Job reclaimable; nothing was created | ERR-D28 |
| PROCESSING → COMPLETED | All rows valid | System | 1–100 Problems | All Problems created as DRAFT in one transaction | OWN-14.1; demo SQL constraint |
| PROCESSING → REJECTED | Any row or structural error | System | — | Nothing created; row-by-row error report stored | OWN-14.1, 15.7 |
| PROCESSING → FAILED | Operational failure | System | — | Nothing created; `failure_code` stored; the same file may be uploaded again | OWN-15.6, 16.5 |

**Terminal:** COMPLETED, REJECTED, FAILED. **Visible to:** the uploader, the Department's HOD and SUPER_ADMIN (OWN-15.7). **OPEN Q16:** how many times a job is reclaimed after lease expiry before it is FAILED (the `attempts` column exists; no limit is set).

## 9. MFA enrolment and reset (Module 1)

**Applies to:** SUPER_ADMIN and FINANCE_TEAM, before go-live (OWN-13.20). **Not in the demo SQL.** **States** (illustrative names in FSM-D27, proposed here as final): `NOT_ENROLLED`, `ENROLLED`, `RESET`.

| From → To | Trigger | Actor | Guards | Effects | Source |
|---|---|---|---|---|---|
| NOT_ENROLLED → ENROLLED | Enrol an authenticator app | The user | Valid TOTP code | 10 single-use recovery codes shown once, stored hashed; audit | OWN-13.20, 15.4 |
| ENROLLED → ENROLLED | Sign in with a recovery code | The user | Code unused | That code is consumed; audit | OWN-15.4 |
| ENROLLED → RESET | Reset another administrator's MFA | Another **active SUPER_ADMIN** | Not the same person (no self-reset) | All sessions of the user end; audit with reason | OWN-15.4 |
| ENROLLED → RESET | Break-glass reset (no other active SUPER_ADMIN) | CTO and CPO together, offline identity check, direct database access under audit | — | Incident recorded | OWN-16.1 |
| RESET → ENROLLED | Re-enrol | The user | Before any session is granted | New recovery codes; audit | OWN-15.4 |

**Invalid:** a session for SUPER_ADMIN or FINANCE_TEAM without TOTP or an unused recovery code (after go-live); self-reset; reusing a recovery code. **OPEN Q17:** whether a user can regenerate their own recovery codes, and whether that is a state change.

## 10. Summary

| Lifecycle | States | Open questions |
|---|---|---|
| Group | ACTIVE, INACTIVE | Q1, Q2 |
| Group membership | ACTIVE, LEFT, REMOVED | — |
| GroupManager | ACTIVE, ENDED | Q3, Q4 |
| Contest participant | REGISTERED, UNREGISTERED | Q5, Q6 |
| Roadmap | DRAFT, PUBLISHED, ARCHIVED | Q7, Q8 |
| Roadmap step progress | NOT_STARTED, IN_PROGRESS, COMPLETED, SKIPPED | Q9, Q10 |
| Certificate template | DRAFT, PUBLISHED, ARCHIVED | Q11, Q12 |
| Notification delivery | PENDING, SENT, RETRYING, FAILED | Q13, Q14, Q15 |
| Bulk import job | QUEUED, PROCESSING, COMPLETED, REJECTED, FAILED | Q16 |
| MFA | NOT_ENROLLED, ENROLLED, RESET | Q17 |

## 11. Open questions for the owner

| # | Question |
|---|---|
| Q1 | Name of the Group's non-active state: `INACTIVE` or `ARCHIVED`? (Demo SQL stores a boolean `is_active`.) |
| Q2 | Can an inactive Group be restored, and by whom? |
| Q3 | Store an explicit GroupManager status, or derive it from `ended_at`? |
| Q4 | Does a Manager who creates a Group in their own Section become its GroupManager automatically? |
| Q5 | Can a Student register again after unregistering before the start? |
| Q6 | What happens to participant rows when a Contest is CANCELLED (kept as they are, or a new state)? |
| Q7 | Who archives and restores a Roadmap, and what does restore return to? |
| Q8 | How is a published Roadmap edited (in place, new draft, or versioned like Problems)? |
| Q9 | When does a Roadmap step become IN_PROGRESS? |
| Q10 | Who can mark a step SKIPPED, and can required steps be skipped? |
| Q11 | Can a DRAFT template be archived, and can an ARCHIVED template be restored? |
| Q12 | How is a PUBLISHED template edited: new immutable version in place, or back to DRAFT? |
| Q13 | Do the demo's account emails (OWN-16.23) use the NotificationDelivery lifecycle? |
| Q14 | Does an SES bounce or complaint after SENT change the delivery state? |
| Q15 | Retry limit and back-off for notification delivery (ERR-D13 values, or others)? |
| Q16 | How many lease expiries before an import job becomes FAILED? |
| Q17 | Can users regenerate their own recovery codes? |
