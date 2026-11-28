# DEZOLVER — Module 10 Groups & Membership QA Test Cases

**Version:** 0.4 — Product Decision Baselines applied  
**Status:** Detailed QA draft; expected results updated to GRP-D01–D17 (Baseline 2026-11-11) and OWN-10.13, OWN-10.14, OWN-11.6, OWN-12.6 (2026-11-16)  
**Related:** [Module 10 README](./README.md) · [Function-Level Specifications](./FUNCTION-SPECIFICATIONS.md)

> QA cases define verification coverage. Expected results follow the adopted decisions in the [Module 10 decision log](./README.md#14-decision-log). Remaining "TBD" wording refers only to UI copy or limits that no Baseline sets.

## Test actors and fixtures
- SUPER_ADMIN: global.
- FINANCE-A: College A.
- HOD-A: College A / Department A.
- HOD-B: College A / Department B.
- Manager-A: assigned Section A; Group access only through an explicit GroupManager assignment made by HOD-A (GRP-D03; OWN-10.13).
- Manager-B: different Section/Group scope.
- Student-A: eligible Student in College A / Department A.
- Student-B: another Student in Department A.
- Student-C: Student from another Department/College.
- Group-A: active, College A / Department A.
- Group-B: active, Department B or foreign College.
- Group-Inactive: archived/deactivated (GRP-D02).
- Group-SecA: Group belonging to Section A (OWN-10.13).
- Lab-A / Contest-A: activity within Group-A scope.
- Lab-B / Contest-B: activity outside Group-A scope.
- Course-A / Problem-A: permitted relation.
- Problem-B: unrelated/out-of-scope Problem.

## QA cases

| Test ID | Function | Scenario / steps | Expected result | Trace/status |
|---|---|---|---|---|
| GRP-QA-001 | F001 | HOD-A lists Groups | Only College A / Department A records | RBAC/source |
| GRP-QA-002 | F001 | HOD-A submits Department B filter | Foreign Groups not returned | RBAC/source |
| GRP-QA-003 | F001 | Manager-A without Group authorization mapping lists Groups | No guessed/inferred Group access | GRP-D03 |
| GRP-QA-004 | F001 | Student-A opens My Groups | Own/permitted membership only | Mapping/RBAC |
| GRP-QA-005 | F001 | Client sends foreign collegeId/departmentId | Cannot widen results | RBAC |
| GRP-QA-006 | F002 | HOD-A opens Group-A | Permitted detail returned | RBAC |
| GRP-QA-007 | F002 | Manager-A opens unassigned Group-B | Denied/safe not-found | GRP-D03 |
| GRP-QA-008 | F002 | Student-A opens own Group-A | Student-safe detail | Membership |
| GRP-QA-009 | F002 | Group detail payload includes inviteCode | Code never appears in generic detail; only a hash is stored (GRP-D08) | GRP-D08 |
| GRP-QA-010 | F003 | HOD-A creates valid Group in Department A | Group created in authorized scope | RBAC/schema |
| GRP-QA-011 | F003 | Student-A attempts create | Denied | RBAC |
| GRP-QA-012 | F003 | HOD-A submits Department B ID | Denied; no Group created | RBAC |
| GRP-QA-013 | F003 | Name blank or >255 chars | Over 255 rejected; blank name rejected as recommended (requiredness not set by the Baselines); no record | Schema/recommendation |
| GRP-QA-014 | F003 | Create duplicate Group name in same Department | Rejected: active name unique case-insensitively in Department after trim/normalisation (GRP-D05) | GRP-D05 |
| GRP-QA-015 | F004 | HOD-A updates Group-A name/description | Approved fields persist | CRUD |
| GRP-QA-016 | F004 | Manager-A edits Group-B outside permitted scope | Denied | RBAC |
| GRP-QA-017 | F004 | Client attempts to update collegeId/createdById | Reject/ignore; scope and creator remain server-controlled | Security |
| GRP-QA-018 | F004 | Concurrent metadata update | Stale write returns HTTP 409; no silent overwrite (FSM-D16) | FSM-D16 |
| GRP-QA-019 | F005 | HOD-A deactivates Group-A | Group archived/deactivated; history preserved; new joins/assignments blocked (GRP-D02) | GRP-D02 |
| GRP-QA-020 | F005 | Student joins inactive Group | Rejected; archived/deactivated Group accepts no joins (GRP-D02) | GRP-D02/D08 |
| GRP-QA-021 | F005 | Deactivate already inactive Group | Idempotent no-op (FSM-D16) | FSM-D16 |
| GRP-QA-022 | F005 | Deactivate Group during active Contest/Assessment | Archive allowed; started attempts, submissions and scores preserved; Contest snapshot unchanged (GRP-D02/D07; CON-D21; ASMT-D08) | GRP-D02/D07; CON-D21 |
| GRP-QA-023 | F006 | HOD-A regenerates Group invite code | New code shown once to authorised staff; prior code invalid immediately (GRP-D08) | GRP-D08 |
| GRP-QA-024 | F006 | Student requests Group invite code | Denied/no code disclosure | Security |
| GRP-QA-025 | F006 | Generated invite code length checked | ≤20 characters | Schema |
| GRP-QA-026 | F006 | Code collision occurs | Backend regenerates until unique; codes are random 20 characters, stored as hashes (GRP-D08; OWN-10.14 unique) | GRP-D08; OWN-10.14 |
| GRP-QA-027 | F007 | Student-A joins Group-A using valid code | One GroupMember created | Join workflow proposal |
| GRP-QA-028 | F007 | Student submits invalid invite code | No membership; no Group detail leakage | Security |
| GRP-QA-029 | F007 | Student-A sends Student-B ID with valid code | Authenticated Student-A identity used; no impersonation | RBAC |
| GRP-QA-030 | F007 | Student-A joins Group-A twice | No duplicate membership | GRP-D06 |
| GRP-QA-031 | F007 | Student submits old code after regeneration | Reject if rotation invalidates old code | GRP-D08 |
| GRP-QA-032 | F008 | HOD-A adds eligible Student-A to Group-A | Membership created | Scope |
| GRP-QA-033 | F008 | Manager-A removes member from unassigned Group | Denied | GRP-D03 |
| GRP-QA-034 | F008 | Student-A attempts to remove Student-B | Denied | RBAC |
| GRP-QA-035 | F008 | Student-A leaves own Group | Membership becomes LEFT with endedAt; history, submissions and scores preserved (GRP-D07/D17) | GRP-D07/D17 |
| GRP-QA-036 | F008 | Member removed with historical submission/results | Student-owned history preserved under owning-module rules | Cross-module |
| GRP-QA-037 | F008 | Staff adds same member concurrently twice | Only one ACTIVE membership; second request idempotent (GRP-D17; ERR-D07) | GRP-D17 |
| GRP-QA-038 | F009 | HOD-A links Lab-A to Group-A | GroupLab relation created | Schema |
| GRP-QA-039 | F009 | Manager-A links foreign Contest-B | Denied | RBAC |
| GRP-QA-040 | F009 | Duplicate Lab association | Rejected; links unique (GRP-D09) | GRP-D09 |
| GRP-QA-041 | F009 | Group–Contest link is created | Must not automatically create ContestParticipant, score, or rank | Schema/behavior boundary |
| GRP-QA-042 | F010 | HOD-A associates permitted Problem-A/Course-A with Group-A | GroupCourseProblem created | Schema |
| GRP-QA-043 | F010 | Manager-A associates foreign Problem-B | Denied | RBAC |
| GRP-QA-044 | F010 | Problem not attached/available to Course | Rejected; GroupCourseProblem must reference an existing CourseProblem and grants no extra visibility (GRP-D10) | GRP-D10 |
| GRP-QA-045 | F010 | Duplicate GroupCourseProblem relation | Rejected; links unique (GRP-D09) | GRP-D09 |
| GRP-QA-046 | F011 | Student-A opens permitted Group-linked Lab | Show only if Lab module permits access | Module 8 |
| GRP-QA-047 | F011 | Student-A requests hidden Contest/Problem resource | Owning module denies/filters | RBAC |
| GRP-QA-048 | F011 | Assessment linked to Group-A (and possibly other Groups, OWN-16.30) | Display/eligibility follows Module 9; no inferred group attempts | GRP-D11 |
| GRP-QA-049 | F011 | Student-A requests Student-B attempt/result from Group context | Denied | Ownership |
| GRP-QA-050 | F001 | Finance-A requests Group list | College A Group metadata and counts only; no member list, invite code or academic detail (GRP-D12) | GRP-D12 |
| GRP-QA-051 | F001 | Student-A searches all Group names | No directory: only own active Groups returned (GRP-D04) | GRP-D04 |
| GRP-QA-052 | F001 | Student-A has no memberships | Empty state without exposing Group counts | Privacy |
| GRP-QA-053 | F001 | Client supplies Manager role/scope in request body | Authenticated role/scope is authoritative | RBAC |
| GRP-QA-054 | F001 | HOD-A submits invalid status/sort/page filter | HTTP 400 (ERR-D02); page size above 100 rejected (OWN-7.14) | ERR-D02; OWN-7.14 |
| GRP-QA-055 | F001 | Group membership changes after list fetch | Subsequent detail/action rechecks authorization | Security |
| GRP-QA-056 | F001 | Search term matches both local and foreign Group | Only local authorized results returned | Tenant isolation |
| GRP-QA-057 | F002 | Group has no members | Empty member section | UX TBD |
| GRP-QA-058 | F002 | Group has no activities | Empty activities section | UX TBD |
| GRP-QA-059 | F002 | Group inactive | Staff in scope see archived Group history; Students do not see it in My Groups (GRP-D02/D04) | GRP-D02/D04 |
| GRP-QA-060 | F002 | Linked activity is archived | Follow owning module access | Cross-module |
| GRP-QA-061 | F002 | Student is former member | Former member does not see the Group in My Groups; own submissions and results remain accessible through owning modules (GRP-D04/D07) | GRP-D04/D07 |
| GRP-QA-062 | F003 | HOD has no Department assignment | Create denied until scope is valid | Module 2 |
| GRP-QA-063 | F003 | Manager has section but no Group assignment | Do not infer create scope | GRP-D03/D16 |
| GRP-QA-064 | F003 | Description exceeds proposed limit | No length limit set by the Baselines; do not enforce an unapproved limit | Decision |
| GRP-QA-065 | F003 | Client supplies custom inviteCode | Server-generated code used; reject/ignore override | Security |
| GRP-QA-066 | F003 | Group create retry after network timeout | Idempotency-Key replay returns the original Group; no duplicate (ERR-D05/D07) | ERR-D05/D07 |
| GRP-QA-067 | F003 | Department deactivated while form open | Revalidate on submit; deny if no longer eligible | Module 2 |
| GRP-QA-068 | F003 | Concurrent same-name Group create | One succeeds; the other is rejected by the unique active normalised name (GRP-D05) | GRP-D05 |
| GRP-QA-069 | F004 | Attempt Department transfer via edit form | Not allowed through general metadata edit (Department transfer not decided by the Baselines) | Recommendation |
| GRP-QA-070 | F004 | Update inactive Group metadata | Archived Group is read-only history (GRP-D02) | GRP-D02 |
| GRP-QA-071 | F004 | No-op update | No unintended side effects; timestamp policy TBD | Module 18 |
| GRP-QA-072 | F004 | Description contains HTML/script-like text | Safe handling/rendering; exact policy TBD | Security |
| GRP-QA-073 | F004 | Update fails after validation | No partial metadata change | Reliability |
| GRP-QA-074 | F005 | Activate inactive Group | isActive=true if authorized and permitted | Lifecycle |
| GRP-QA-075 | F005 | Deactivate Group with members | Membership rows preserved (GRP-D02/D17) | GRP-D02 |
| GRP-QA-076 | F005 | Deactivate Group with linked Lab/Contest | Links and history preserved; new links blocked; each activity owner applies its own eligibility (GRP-D02/D09) | GRP-D02/D09 |
| GRP-QA-077 | F005 | Join and deactivate race | Final state must not permit unauthorized join after inactive transition | Concurrency |
| GRP-QA-078 | F005 | Two staff change state concurrently | One transition succeeds; stale request HTTP 409; repeat idempotent (FSM-D16) | FSM-D16 |
| GRP-QA-079 | F005 | Unauthorized Student activates Group | Denied | RBAC |
| GRP-QA-080 | F006 | Generic Group list/detail queried for inviteCode | Code omitted | Security |
| GRP-QA-081 | F006 | Finance requests code | Denied | GRP-D12 |
| GRP-QA-082 | F006 | Manager requests code without Group mapping | Denied | GRP-D03 |
| GRP-QA-083 | F006 | Code generation returns >20 chars | Reject/regenerate before persist | Schema |
| GRP-QA-084 | F006 | Concurrent regenerate requests | One current code; the later rotation invalidates the earlier; stale request HTTP 409 (GRP-D08; FSM-D16) | GRP-D08 |
| GRP-QA-085 | F006 | Audit event emitted for regeneration | Raw code must not appear in logs/metadata | Privacy |
| GRP-QA-086 | F007 | Student submits blank/whitespace code | Reject | Validation |
| GRP-QA-087 | F007 | Student submits code >20 chars | Reject | Schema |
| GRP-QA-088 | F007 | Group inactive at join commit | Rejected; no membership (GRP-D02) | GRP-D02 |
| GRP-QA-089 | F007 | Student account suspended/deactivated | Deny per Module 1 policy | Auth |
| GRP-QA-090 | F007 | Student from foreign College attempts code join | Denied; no cross-College membership (GRP-D06) | GRP-D06 |
| GRP-QA-091 | F007 | Student from another Department attempts join | Denied; membership only within the Group's College/Department (GRP-D06) | GRP-D06 |
| GRP-QA-092 | F007 | Code expires/revokes | Expired (30 days) or revoked code rejected; no membership (GRP-D08; OWN-10.14) | GRP-D08; OWN-10.14 |
| GRP-QA-093 | F007 | Student submits code while rate limit threshold reached | HTTP 429 with Retry-After after 10 joins/hour per Student; no membership (OWN-11.6) | OWN-11.6 |
| GRP-QA-094 | F007 | Group is deactivated/regenerated between lookup and membership write | Recheck state/code atomically; no stale join | Concurrency |
| GRP-QA-095 | F008 | HOD adds Student from another Department | Denied (GRP-D06) | GRP-D06 |
| GRP-QA-096 | F008 | HOD removes non-member | No mutation; safe feedback | Membership |
| GRP-QA-097 | F008 | Manager adds Student outside Group scope | Deny | RBAC |
| GRP-QA-098 | F008 | Staff removes member during active Contest | Membership REMOVED; Contest participation snapshot, submissions and scores unchanged (CON-D21; GRP-D07) | CON-D21; GRP-D07 |
| GRP-QA-099 | F008 | Staff removes member during Assessment attempt | Membership REMOVED; started attempt not invalidated; new starts blocked (ASMT-D08; GRP-D07) | ASMT-D08; GRP-D07 |
| GRP-QA-100 | F008 | Student leaves while active submission/attempt exists | Membership LEFT; history and started attempts preserved; each activity owner applies its eligibility rule (GRP-D07) | GRP-D07 |
| GRP-QA-101 | F008 | Student leaves then rejoins | First row LEFT with endedAt; rejoin creates a new ACTIVE row (GRP-D17) | GRP-D17 |
| GRP-QA-102 | F008 | Student requests another student's leave action | Deny | Ownership |
| GRP-QA-103 | F008 | GroupMember record missing during removal | Safe no-op/not-found; no unrelated deletion | Reliability |
| GRP-QA-104 | F008 | Removal persistence succeeds but audit write fails | Selective fail-closed (OWN-3.1): if the event is on the central fail-closed list the removal fails; otherwise it completes and the audit record goes to durable de-duplicated retry, never discarded (GRP-D15) | OWN-3.1; GRP-D15 |
| GRP-QA-105 | F008 | Removed member's previous Lab/Contest result requested | Access follows owning module and historical record policy | Cross-module |
| GRP-QA-106 | F009 | HOD assigns Lab from foreign Department | Deny | RBAC |
| GRP-QA-107 | F009 | HOD assigns Contest from foreign College | Deny | Tenant scope |
| GRP-QA-108 | F009 | Group inactive at assignment | Rejected; archived Group accepts no new links (GRP-D02) | GRP-D02 |
| GRP-QA-109 | F009 | Lab due date has passed | Follows Module 8 Lab lifecycle; once the Lab has started, link changes only by audited SUPER_ADMIN correction (GRP-D09) | GRP-D09; Module 8 |
| GRP-QA-110 | F009 | Contest already live | No new link after Contest start except audited SUPER_ADMIN correction; no participant changes (GRP-D09; CON-D09/D21) | GRP-D09; Module 11 |
| GRP-QA-111 | F009 | Contest ended | Rejected except audited SUPER_ADMIN correction (GRP-D09) | GRP-D09 |
| GRP-QA-112 | F009 | Unassign Lab after Student submission exists | Unassign rejected after start except audited SUPER_ADMIN correction; submission preserved (GRP-D09) | GRP-D09 |
| GRP-QA-113 | F009 | Unassign Contest after participation exists | Unassign rejected after start except audited SUPER_ADMIN correction; participant/score/rank preserved (GRP-D09; CON-D21) | GRP-D09 |
| GRP-QA-114 | F009 | Activity assigned to multiple Groups | Supported; each link unique per Group/activity (GRP-D09) | GRP-D09 |
| GRP-QA-115 | F009 | Concurrent assign/unassign request | Prevent inconsistent association state | Module 18 |
| GRP-QA-116 | F009 | Association creation request retried | No duplicate relation (GRP-D09; ERR-D07) | GRP-D09 |
| GRP-QA-117 | F010 | Course and Problem in different scopes | Denied (GRP-D10; RBAC scope) | GRP-D10 |
| GRP-QA-118 | F010 | CourseProblem association does not exist | Rejected; association only over an existing CourseProblem (GRP-D10) | GRP-D10 |
| GRP-QA-119 | F010 | Problem hidden/private | Do not expose through Group association alone | Module 5 |
| GRP-QA-120 | F010 | Group inactive | Rejected; archived Group accepts no new links (GRP-D02) | GRP-D02 |
| GRP-QA-121 | F010 | Student not enrolled in Course | Group link must not bypass Course enrollment rules | Module 4 |
| GRP-QA-122 | F010 | Duplicate GroupCourseProblem relation | Rejected; links unique (GRP-D09) | GRP-D09 |
| GRP-QA-123 | F010 | Problem removed from Course after Group link | Visibility/cleanup follows Module 4 decision | Cross-module |
| GRP-QA-124 | F010 | Unassociate Course Problem after submission | Preserve submission/result; unlink after start only by audited SUPER_ADMIN correction (GRP-D09) | GRP-D09 |
| GRP-QA-125 | F010 | Client supplies foreign courseId/problemId | Backend scope and relationship checks deny | Security |
| GRP-QA-126 | F011 | Group is linked to an Assessment | Assessment visibility/eligibility follows Module 9 | GRP-D11 |
| GRP-QA-127 | F011 | Student joins after Assessment start | Eligibility timing follows Module 9 | GRP-D11 |
| GRP-QA-128 | F011 | Student removed during Assessment attempt | Active attempt behavior follows Module 9 | GRP-D07 |
| GRP-QA-129 | F011 | Group-linked activity includes hidden testcases | Hidden data not returned | Module 7 |
| GRP-QA-130 | F011 | Student views another member's source code | Deny absent explicit source-code permission | RBAC |
| GRP-QA-131 | F011 | Group membership used to request another Student's score | Deny unless staff permission/owner module allows | Ownership |
| GRP-QA-132 | F011 | Owning module unavailable | Apply shared partial-load/error behavior; TBD | Module 18 |

| GRP-QA-133 | F001 | Compare historical `GET /tenants/:id/cohorts` route with target Group list | Cohort route/data is not accepted as a Group API; Group list reads target Group records with role/scope filters | LEGACY-SPEC-REPORTED / target boundary |
| GRP-QA-134 | F003 | Compare target Group create payload with legacy `CreateCohortDto` | Do not require `academicYear` or silently impose the Cohort 2–80 name rule; use target Group schema and approved Group validation only | Legacy distinction / Group schema |
| GRP-QA-135 | F006/F007 | Student attempts target inviteCode join using legacy email-invitation token/cohortId path | Invitation token/cohortId is not a Group invite code; only the target Group inviteCode workflow may initiate Group join | Legacy distinction / GRP-D08 |
| GRP-QA-136 | F007/F008 | Invitation is marked accepted but no GroupMember is written | Do not report successful Group join; target membership succeeds only when the authorized GroupMember operation is persisted | Legacy defect avoidance / recommendation |
| GRP-QA-137 | F008 | Membership implementation attempts to replace GroupMember with scalar `User.cohortId` | Reject Cohort scalar mapping; use target GroupMember with multiple Groups and ACTIVE/LEFT/REMOVED history (GRP-D06/D17) | Legacy distinction / GRP-D06/D17 |
| GRP-QA-138 | F009 | Group is linked to Lab/Contest using Cohort or syllabus-overlay record | Use target GroupLab/GroupContest relations; do not infer participation, submissions, scores, or ranks from the Group link | Target schema / Module 8 / Module 11 |
| GRP-QA-139 | F010 | Group Course Problem is persisted as legacy Cohort SyllabusOverlay | Use target GroupCourseProblem; do not mutate SyllabusOverlay, CourseProblem, or CourseEnrollment as a side effect | Target schema / Module 4 |
| GRP-QA-140 | F011 | Group access is granted solely because JWT contains `cohort_id` or socket joins `cohort:<id>` | Group access must use authenticated role, current Group scope/membership, and owning activity authorization; legacy cohort claims/rooms are not proof of Group membership | Legacy defect avoidance / RBAC / Module 9 |
| GRP-QA-141 | F003/F008 | HOD-A assigns Manager-A to Group-A; Manager-A and Manager-B then edit Group-A | GroupManager assignment recorded with status/effective dates and audited; Manager-A allowed; Manager-B denied | GRP-D03; OWN-10.13 |
| GRP-QA-142 | F003/F008 | Manager-A creates a Group in Section A, then adds a Student from Section B | Group created with Section A; adding the Section B Student rejected | GRP-D16; OWN-10.13 |
| GRP-QA-143 | F003 | Manager-A attempts to assign another Manager to a Group | Denied; only HOD (Department) or SUPER_ADMIN assign Group Managers | OWN-10.13 |
| GRP-QA-144 | F008 | HOD-A bulk-assigns all Students of authorised Section A, some already members | New ACTIVE memberships with source BULK, actor and time; no duplicates for existing members; audited | OWN-10.14; GRP-D17 |
| GRP-QA-145 | F007 | Student makes an 11th join attempt within one hour | HTTP 429 with Retry-After; no membership; rate-limit event recorded without the code | OWN-11.6 |
| GRP-QA-146 | F006 | Staff reopens the invite-code view after generation | Code cannot be shown again (hash-only storage); staff must rotate to obtain a new code | GRP-D08 |
| GRP-QA-147 | F006/F007 | Staff revokes the current code; Student then joins with it | Join rejected; revocation audited | OWN-10.14; GRP-D15 |
| GRP-QA-148 | F003 | Create a Group with the same name as an archived Group in the Department | Allowed; archived name reusable | GRP-D05 |
| GRP-QA-149 | F010 | Staff tries to target a Problem directly at a Group (Problem audience = Group) | Not supported in v1; only Department-wide or selected Sections; GroupCourseProblem remains association only | OWN-12.6; GRP-D10 |

## QA coverage summary
- 149 cases cover GRP-F001–GRP-F011 (GRP-QA-001–132 existing target scenarios; GRP-QA-133–140 distinguish historical Cohort behavior from target Group requirements; GRP-QA-141–149, added in version 0.4, cover OWN-10.13, OWN-10.14, OWN-11.6, OWN-12.6, GRP-D05 and GRP-D08).
- Coverage includes role/scope, CRUD, membership, invite code, activity associations, privacy, cross-module access, concurrency, retries, schema gaps, and regression boundaries against the historical Cohort specification. These cases are defined only and have not been executed.
- Expected results reflect the adopted decisions; previously decision-blocked cases have been updated.
