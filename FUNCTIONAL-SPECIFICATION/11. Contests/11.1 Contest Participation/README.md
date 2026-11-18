# DEZOLVER — 11.1 Contest Participation

**Document ID:** CON-PART-FS-001 | **Version:** 0.3 | **Status:** Detailed draft; CON-D07–D10/D21/D23/D24 adopted (Baseline 2026-11-11); OWN-7.5 and OWN-10.4 applied (2026-11-16)  
**Governing standard:** [Functional Specification Standard v1.0](../../FUNCTIONAL-SPECIFICATION-STANDARD.md)  
**Parent module:** [Module 11 Contests](../README.md)  
**Core contest management:** [Function-Level Specifications](../FUNCTION-SPECIFICATIONS.md)

> Source facts, derived behavior, recommendations, and adopted decisions remain separate. Adopted decisions are cited by ID; see the [Module 11 decision log](../README.md#11-decision-log).

## Evidence
ContestParticipant(id, contestId, studentId, joinedAt, createdAt, updatedAt) is source-confirmed in schema. Page mappings show Student/HOD/Manager Contests pages. RBAC Student View/Participate. Registration/eligibility mechanics are not specified by Business Flow; they are now set by the adopted decisions below.

## Adopted participation rules
| Rule | Decision |
|---|---|
| Student self-registration only; no staff-created participants or bulk registration in v1 | CON-D07 |
| Eligibility: ACTIVE Student, ACTIVE organizational ancestors, active audience membership (College, Department or explicit Sections; Group targeting via GroupContest), Module 3 entitlement. No academic batch check (academic batch dropped in v1) | CON-D08 as amended by OWN-7.5 |
| Individual participation; GroupContest is targeting only, not team mode | CON-D09 |
| No capacity limit; one participant per Contest/Student; unregister only before start; participation immutable after start | CON-D10, CON-D23 |
| Registration opens at publish and stays open until the contest ends; late registrants get only the remaining time, no extension; registration timestamp kept | OWN-10.4 |
| Eligible membership snapshotted at registration; later Group/assignment changes do not rewrite the snapshot or results | CON-D21 |
| Free entry only | CON-D26 |

## Permissions and scope
Student identity must come from authenticated session. Staff roster visibility is within authorized College/Department/Section scope (CON-D01/D02); Finance has no access (CON-D03). Student may view own participation; other participants are visible to the authorised audience only through the leaderboard projection (name, rank, score — OWN-10.3, CON-D24); there is no separate public roster. GroupContest does not prove team mode or automatically enroll Group members (CON-D09).

### CPART-F001 — Discover contests
- **Purpose:** Show Student permitted Contests.
- **Entry:** Student Contests page.
- **Preconditions:** authenticated active Student.
- **Inputs:** optional search/status filter; student ID auth-derived; pagination per OWN-7.14.
- **Flow:** request list → server applies role/scope and approved visibility → return allowed Contest fields → render.
- **Rules:** discovery ≠ eligibility to join/submit. DRAFT Contests are never shown to Students (derived: only published Contests are visible, CON-D04/D06); rules/schedule visible before start, Problem statements only at start (CON-D06). Student visibility of CANCELLED/ARCHIVED Contests is not set by the Baselines (recommendation: read-only history).
- **Validation:** foreign tenant/forged ID must not broaden access.
- **Data:** read Contest and permitted participation state.
- **Success:** authorized list; no private score/code.
- **Failures/edge:** no results, CANCELLED Contest, stale schedule (server time authoritative, CON-D05), account status change.
- **Acceptance:** only permitted contests; server identity; no unauthorized disclosure.
- **QA:** CON-QA-039–043.

### CPART-F002 — Validate eligibility
- **Purpose:** Validate Student participation before join/start.
- **Inputs:** contestId; Student from auth.
- **Flow:** validate Contest existence/scope/state/time → Student account → adopted eligibility (CON-D08) → existing participant → return allow/deny.
- **Adopted checks:** ACTIVE Student; ACTIVE College/Department/Section ancestors; active audience membership; Module 3 entitlement; Contest UPCOMING or LIVE (registration window, OWN-10.4). No academic batch check (OWN-7.5). No Course enrollment requirement. No capacity check (CON-D10).
- **Validation:** account inactive follows Module 1; time boundary CON-D05; Group membership via GroupContest targeting, snapshotted at registration (CON-D09/D21).
- **Data:** read only.
- **Acceptance:** consistent server-side eligibility; safe denial without foreign-resource leakage.
- **QA:** CON-QA-044–048.

### CPART-F003 — Join/register
- **Status:** Adopted as Student self-registration (CON-D07).
- **Entry:** Contest detail → Register.
- **Inputs:** contestId; authenticated student identity; Idempotency-Key (ERR-D05).
- **Flow:** request join → revalidate eligibility/state → check duplicate → create ContestParticipant with joinedAt and eligibility snapshot → return participation.
- **Rules:** self-registration only (CON-D07); window from publish until contest end, late registrants get only the remaining time (OWN-10.4); one participant per Contest/Student — a repeat request returns the existing participation (CON-D10/D23, ERR-D07); unregister allowed only before start (CON-D10); no capacity (CON-D10); no fee (CON-D26). Do not auto-register Group members (CON-D07/D09).
- **Data:** create Participant only; no score/submission/certificate.
- **Failure:** no partial row; retry idempotency Module 18.
- **Audit/notification:** registration event emitted (CON-D22); Modules 13/15 own notification/audit.
- **Acceptance:** one participant per Student per Contest; Group link does not automatically join; registration rejected at/after endsAt.
- **QA:** CON-QA-049–054.

### CPART-F004 — View/manage roster
- **Entry:** Contest → Participants / My participation.
- **Inputs:** contestId, optional page/filter; identity auth-derived.
- **Flow:** authorize roster/own view → query participant records → return role-appropriate projection.
- **Rules:** Students see their own participation; other participants only through the leaderboard projection of name, rank and score, for Contests in their authorised audience (OWN-10.3, CON-D24). Staff (HOD Department, Manager assigned Section, SUPER_ADMIN) see the roster in scope; Finance none (CON-D03). Staff cannot add participants (CON-D07). Ranking owns score/rank.
- **Data:** read only.
- **Failure/edge:** foreign Contest, former participant (unregistered before start), removed Student, privacy.
- **Acceptance:** role/scope and own-data rules; no code/score leakage.
- **QA:** CON-QA-055–058.

### Historical cross-check — legacy Event evidence

**Evidence status: LEGACY-SPEC-REPORTED.** The old-code report describes a separate Registration entity with POST registration, DELETE self-unregister and organizer roster routes. Registration included optional teamName, registered/cancelled/pending_payment states, timestamps, reported unique (eventId,userId) and optional maxParticipants. Paid orders/refunds and a registration guard defect were also reported: service accepted only published while the watcher moved to registration_open. These are not target behavior. Target ContestParticipant has contestId/studentId/joinedAt/timestamps; capacity, withdrawal, team, payment, duplicate and eligibility rules are adopted under CON-D07–D10/D26 (see above). Do not copy the status lockout, payment path or teamName semantics. Raw source was not independently retrieved.

**Decision IDs:** CON-D07–D10, D21, D23–D24, D26; OWN-7.5, OWN-10.3, OWN-10.4.
