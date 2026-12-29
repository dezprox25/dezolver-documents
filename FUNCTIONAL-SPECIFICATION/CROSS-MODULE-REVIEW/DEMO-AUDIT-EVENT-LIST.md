# Demo Audit Event List

**Status:** **Approved by the Product Owner, 28 November 2026 (OWN-17.16)** (OWN-16.17, scoping OWN-11.3 for the demo). Drafted 24 November 2026; updated 28 November 2026 to match OWN-16.23, OWN-16.24 and the state-transition catalogue (OWN-17.11). Updated 24 December 2026: restoring a Problem must succeed (OWN-18.3).
**Rule from the owner:** record the **main events of each area**, enough to see what happened overall. Do not record every single action.
**Unchanged rules:**
- the shared Module 15 `audit_log` (AUD-D01–D21)
- selective fail-closed (OWN-3.1)
- metadata no larger than 8 KB and nested no more than 3 levels (OWN-11.3)
- audit never stores passwords, tokens, source code, hidden test data or secrets

## 1. What every audit record keeps

Every record keeps the same set of details:

| Detail | Example |
|---|---|
| When | 2026-12-01 10:15:02 UTC |
| Who acted | User ID, role and membership used (actor) |
| Where | College, Department, Section when relevant |
| What | Event name, e.g. `lab.lab.publish` |
| On what | Target type and ID, e.g. Lab 42 |
| Result | SUCCESS, FAILURE, DENIED or ERROR (AUD-D21) |
| Why | Reason, where the action requires one (rejudge, extra attempt, revoke, seat override) |
| Trace | Correlation ID, to link the API request, the job and the records |
| Small context | Only the allowed keys for that event, e.g. old and new status |

## 2. Main events by area

**Must-succeed** means the action is refused if its audit record cannot be saved (OWN-3.1). Other events are retried until they are saved, and are never dropped.

| Area | Main events recorded | Must-succeed? |
|---|---|---|
| **Accounts and security** | Login success, login failure, logout; password set or reset; MFA enrolled, reset or failed; account activated, suspended, deactivated, reactivated, archived, restored; role or membership changed | Yes, except login success and logout |
| **Organisation and people** | College onboarding reviewed, approved or rejected; College created or status changed; Department and Section created, changed or archived; HOD or Manager assigned or unassigned; invitation sent, cancelled or accepted; Student added, removed, moved to another Section, or register number changed | Yes |
| **Seats and entitlement** | DEMO/TRIAL activated or extended; seat limit changed; Department seat allocation changed; seat override used, with reason | Yes |
| **Problems and content** | Problem created, published, archived or restored; audience changed; new version published; bulk import started, completed or rejected | Publish, archive, restore and audience changes: yes. Drafts: no |
| **Submissions** | Submission accepted into the queue; final result stored; rejudge requested (with reason) and completed | Rejudge: yes. Others: no |
| **Groups** | Group created, archived (including automatically when its Section is deactivated) or restored (with any new name); Group Manager assigned or unassigned (including the automatic assignment of a creating Manager and the automatic end when a Manager is removed from the Section); invite code created or rotated; member added, joined, left or removed | Membership removal and manager assignment or unassignment: yes |
| **Labs** | Lab created, published, closed or archived; due date or late policy changed after publishing; score changed by rejudge | Publish, close, score change: yes |
| **Assessments** | Assessment published (including a new revision), archived or restored; attempt started and finished; deadline expiry; results released; extra attempt granted (with reason); score changed by rejudge (manual score change is disabled in v1, ASMT-D28) | Publish, archive, results release, extra attempt, score change: yes |
| **Contests** | Contest published, started, ended, cancelled or archived; Problems or weights changed; student registered or unregistered; results finalised (automatically or by the HOD) | Publish, cancel, finalise: yes |
| **Certificates** | Template created, published, archived or restored; certificate issued (single or bulk), failed or revoked (with reason) | Issue and revoke: yes |
| **Analytics and Roadmaps** | Roadmap archived. Nothing else routine (reading dashboards is not audited) | Roadmap archive: yes |
| **Major errors and denied actions** | Access denied to another College or Department, or to a hidden test case; rate limit blocks on login or submission; Judge0 or infrastructure failure that stops a result (operational failure); bulk import failed; certificate PDF generation failed; outbox event moved to the dead-letter queue | No (recorded with result DENIED or ERROR). Technical detail goes to CloudWatch logs, not the audit record |

**Courses:** OWN-16.17 names Courses as an audit area. Courses are not in the demo (OWN-16.24, decided later), so they have no row here; their events are added when Courses are built.

## 3. Not recorded in the demo

- Page views, list or search actions, and reading dashboards or results.
- Every autosave during an Assessment (only start, submit and expiry are recorded).
- Draft edits before publishing, except who created the draft.
- Notifications (not in the demo, OWN-16.16). The account emails for invitation, password reset and email change are in the demo (OWN-16.23); this list has no separate event for sending or delivering them.

## 4. After approval

- The build agents name events as `area.object.action` (AUD-D13), e.g. `contest.results.finalise`.
- Each module gets its own short list of allowed metadata keys.
- The full v1 manifest (OWN-11.3) extends this list later; nothing here prevents adding events.
