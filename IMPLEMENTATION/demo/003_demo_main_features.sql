-- DEZOLVER demo schema, part 3: the main features — PostgreSQL 17 (OWN-1.10)
-- Courses (M4), Groups (M10), Labs (M8), Assessments (M9), Contests (M11), Certificates (M12), Analytics (M16).
-- Apply after 001_demo_schema.sql (it reuses college, department, section, app_user, membership, manager_section,
-- problem, problem_version, code_submission, submission_run, audit_log, outbox_event and dz_forbid_mutation).
-- Decisions: OWN-16.6 / OWN-16.7 (main features and Courses in the demo), OWN-16.18 (write this SQL),
-- OWN-16.15 (analytics definitions), OWN-16.16 (no notification tables in the demo).
-- Source of the design: TARGET-SCHEMA-BLUEPRINT §4, §7, §8 and §10, and each module's adopted decisions.
-- Conventions (as 001): uuid keys; tenant integrity through composite foreign keys; `version` for optimistic
-- concurrency on mutable admin rows (OWN-13.10); UTC timestamptz; scores numeric(…,2) rounded half up once
-- (OWN-13.13); no hard delete in normal operation; published snapshots immutable by trigger.
-- Status: DRAFT. Reviewed by reading only; NOT executed against a PostgreSQL server. Field-level details marked
-- "provisional" follow the Blueprint note that exact types/states still need module + M17 review.

-- ---------------------------------------------------------------------------
-- Enumerations
-- ---------------------------------------------------------------------------
-- Audience of Courses and Labs. COURSE-D07 calls the College-wide value GLOBAL; in DEZOLVER it means all active
-- Sections of the owning College only, never cross-College (COURSE-D08, OWN-13.11/15.5). Only SUPER_ADMIN may set it.
CREATE TYPE activity_scope AS ENUM ('SECTION_ONLY','DEPT_WIDE','COLLEGE_WIDE');
CREATE TYPE course_enrollment_status AS ENUM ('ENROLLED','COMPLETED','WITHDRAWN');           -- COURSE-D16
CREATE TYPE course_enrollment_source AS ENUM ('AUTOMATIC','CORRECTION');                     -- COURSE-D11/D12/D18
CREATE TYPE group_member_status AS ENUM ('ACTIVE','LEFT','REMOVED');                         -- GRP-D17
CREATE TYPE group_member_source AS ENUM ('DIRECT','BULK_FROM_SECTION','INVITE_CODE');        -- OWN-10.14
CREATE TYPE lab_status AS ENUM ('DRAFT','PUBLISHED','CLOSED','ARCHIVED');                    -- LAB-D10
CREATE TYPE lab_late_policy AS ENUM ('HARD_CUTOFF','ACCEPT_NO_PENALTY');                     -- LAB-D09
CREATE TYPE result_release_policy AS ENUM ('AFTER_CLOSE','IMMEDIATE_SAFE','STAFF_RELEASE');   -- ASMT-D24
-- Provisional attempt states (ASMT-D16/D17/D18; full set pending M9/M17 field-level review).
CREATE TYPE assessment_attempt_status AS ENUM ('IN_PROGRESS','FINISHED','EXPIRED');
CREATE TYPE contest_status AS ENUM ('DRAFT','UPCOMING','LIVE','ENDED','CANCELLED','ARCHIVED'); -- CON-D04
CREATE TYPE contest_audience AS ENUM ('COLLEGE','DEPARTMENT','SECTIONS');                    -- CON-D01
CREATE TYPE certificate_template_status AS ENUM ('DRAFT','PUBLISHED','ARCHIVED');            -- CERT-D27
CREATE TYPE certificate_status AS ENUM ('PENDING','ISSUED','REVOKED','EXPIRED','FAILED');    -- OWN-3.2
CREATE TYPE roadmap_step_status AS ENUM ('NOT_STARTED','IN_PROGRESS','COMPLETED','SKIPPED'); -- ANA-D04/D23

-- FK targets used below already exist in 001: membership UNIQUE(id, college_id, role) (uq_membership_id_college_role)
-- and problem_version UNIQUE(id, problem_id).

-- ===========================================================================
-- Courses — Module 4 (COURSE-D01–D41, OWN-16.7)
-- ===========================================================================
-- Lifecycle (COURSE-D28): create -> DRAFT; DRAFT <-> PUBLISHED; DRAFT/PUBLISHED -> ARCHIVED; ARCHIVED -> DRAFT.
-- Manager: own SECTION_ONLY Courses in assigned Sections only; no publish/archive/restore (COURSE-D03).
CREATE TABLE course (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 department_id uuid NOT NULL,
 title varchar(255) NOT NULL CHECK (btrim(title) <> ''),                                   -- COURSE-D05
 code varchar(50) NOT NULL CHECK (code = upper(btrim(code)) AND code <> ''),               -- COURSE-D05
 description text,
 scope activity_scope NOT NULL,
 status publish_status NOT NULL DEFAULT 'DRAFT',                                          -- COURSE-D22/D28
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 published_at timestamptz, archived_at timestamptz,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id), UNIQUE (id, college_id, department_id)
);
-- COURSE-D06: code unique per College, archived codes stay reserved (so no status filter).
CREATE UNIQUE INDEX uq_course_code ON course(college_id, code);
CREATE INDEX ix_course_list ON course(college_id, department_id, status, created_at DESC);  -- COURSE-D24

-- SECTION_ONLY audience (COURSE-D09). DEPT_WIDE / COLLEGE_WIDE are resolved from active Sections, not stored.
CREATE TABLE course_section (
 course_id uuid NOT NULL, college_id uuid NOT NULL, department_id uuid NOT NULL, section_id uuid NOT NULL,
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (course_id, section_id),
 FOREIGN KEY (course_id, college_id) REFERENCES course(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (section_id, department_id) REFERENCES section(id, department_id) ON DELETE RESTRICT
);

-- COURSE-D19/D34: unordered, no weight/due date; same-College Problem; Students always see the latest published
-- version (no pinning in Courses). A never-published Problem may be linked but stays hidden from Students.
-- Contest-reserved Problems are never exposed through Courses (OWN-12.7; enforced by the API).
CREATE TABLE course_problem (
 course_id uuid NOT NULL, problem_id uuid NOT NULL, college_id uuid NOT NULL,
 added_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 added_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (course_id, problem_id),
 FOREIGN KEY (course_id, college_id) REFERENCES course(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (problem_id, college_id) REFERENCES problem(id, college_id) ON DELETE RESTRICT
);

-- COURSE-D11/D14/D16/D18/D38: automatic enrollment (outbox-driven, idempotent); one row per Course + Student;
-- staff withdrawal with reason; HOD-verified completion; SUPER_ADMIN correction with reason (audited).
-- Enrollment never changes seat usage (COURSE-D25).
CREATE TABLE course_enrollment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 course_id uuid NOT NULL, college_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 status course_enrollment_status NOT NULL DEFAULT 'ENROLLED',
 enrollment_source course_enrollment_source NOT NULL DEFAULT 'AUTOMATIC',
 created_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,            -- NULL = system automation
 enrolled_at timestamptz NOT NULL DEFAULT now(),
 completed_at timestamptz, completed_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 withdrawn_at timestamptz, withdrawn_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 withdrawal_reason text,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (course_id, college_id) REFERENCES course(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 UNIQUE (course_id, student_membership_id),                                       -- COURSE-D14
 UNIQUE (id, course_id),
 CHECK ((status = 'COMPLETED') = (completed_at IS NOT NULL AND completed_by_user_id IS NOT NULL)),
 CHECK ((status = 'WITHDRAWN') = (withdrawn_at IS NOT NULL AND withdrawn_by_user_id IS NOT NULL
                                   AND withdrawal_reason IS NOT NULL AND btrim(withdrawal_reason) <> ''))
);
CREATE INDEX ix_course_enrollment_student ON course_enrollment(student_membership_id, status);

-- ===========================================================================
-- Groups — Module 10 (GRP-D01–D17, OWN-10.13, OWN-10.14)
-- ===========================================================================
-- Deactivation instead of delete (GRP-D02). Optional Section; a Manager-created Group must have one of the
-- Manager's Sections and contain only that Section's Students (OWN-10.13, application-enforced under lock).
CREATE TABLE student_group (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL, section_id uuid,
 name varchar(120) NOT NULL CHECK (btrim(name) <> ''),
 description text,
 is_active boolean NOT NULL DEFAULT true,
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (section_id, department_id) REFERENCES section(id, department_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id), UNIQUE (id, college_id, department_id)
);
-- GRP-D05: active name unique per Department (case-insensitive, trimmed); archived names reusable.
CREATE UNIQUE INDEX uq_group_active_name ON student_group(department_id, lower(btrim(name))) WHERE is_active;

-- GRP-D03 / OWN-10.13: HOD assigns Group Managers; never inferred from creator or members.
CREATE TABLE group_manager (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 group_id uuid NOT NULL, college_id uuid NOT NULL,
 manager_membership_id uuid NOT NULL, manager_role user_role NOT NULL DEFAULT 'MANAGER' CHECK (manager_role = 'MANAGER'),
 assigned_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 assigned_at timestamptz NOT NULL DEFAULT now(),
 ended_at timestamptz, ended_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 FOREIGN KEY (group_id, college_id) REFERENCES student_group(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (manager_membership_id, college_id, manager_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 CHECK ((ended_at IS NULL) = (ended_by_user_id IS NULL))
);
CREATE UNIQUE INDEX uq_group_manager_active ON group_manager(group_id, manager_membership_id) WHERE ended_at IS NULL;

-- GRP-D17: history rows; rejoin creates a new row; one ACTIVE row per Student + Group.
CREATE TABLE group_member (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 group_id uuid NOT NULL, college_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 status group_member_status NOT NULL DEFAULT 'ACTIVE',
 source group_member_source NOT NULL,
 joined_at timestamptz NOT NULL DEFAULT now(),
 added_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,               -- NULL for invite-code self-join
 ended_at timestamptz, ended_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT, end_reason text,
 FOREIGN KEY (group_id, college_id) REFERENCES student_group(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 CHECK ((status = 'ACTIVE') = (ended_at IS NULL)),
 CHECK (status <> 'REMOVED' OR ended_by_user_id IS NOT NULL),
 CHECK ((source = 'INVITE_CODE') OR added_by_user_id IS NOT NULL)
);
CREATE UNIQUE INDEX uq_group_member_active ON group_member(group_id, student_membership_id) WHERE status = 'ACTIVE';
CREATE INDEX ix_group_member_student ON group_member(student_membership_id) WHERE status = 'ACTIVE';

-- GRP-D08 / OWN-10.14: random 20-character code, hash only, 30-day expiry, revocable; one live code per Group
-- (rotation revokes the previous one). Joins rate-limited to 10/hour per Student (rate_limit_counter, 001).
CREATE TABLE group_invite_code (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 group_id uuid NOT NULL REFERENCES student_group(id) ON DELETE RESTRICT,
 code_hash char(64) NOT NULL UNIQUE,                                              -- SHA-256 hex; code never stored
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NOT NULL DEFAULT now() + interval '30 days',
 revoked_at timestamptz, revoked_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 CHECK (expires_at > created_at AND expires_at <= created_at + interval '30 days'),
 CHECK ((revoked_at IS NULL) = (revoked_by_user_id IS NULL))
);
CREATE UNIQUE INDEX uq_group_invite_code_live ON group_invite_code(group_id) WHERE revoked_at IS NULL;

-- GRP-D10 / COURSE-D39: association only; creates no enrollment and grants no extra Problem visibility.
CREATE TABLE group_course_problem (
 group_id uuid NOT NULL, course_id uuid NOT NULL, problem_id uuid NOT NULL, college_id uuid NOT NULL,
 linked_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 linked_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (group_id, course_id, problem_id),
 FOREIGN KEY (group_id, college_id) REFERENCES student_group(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (course_id, problem_id) REFERENCES course_problem(course_id, problem_id) ON DELETE RESTRICT,
 FOREIGN KEY (course_id, college_id) REFERENCES course(id, college_id) ON DELETE RESTRICT
);

-- ===========================================================================
-- Labs — Module 8 (LAB-D01–D39)
-- ===========================================================================
-- One Problem per Lab (LAB-D03); Lab belongs to a Course (LAB-D14 eligibility needs ENROLLED in that Course).
-- Lifecycle (LAB-D11): create -> DRAFT -> PUBLISHED <-> CLOSED; DRAFT/PUBLISHED/CLOSED -> ARCHIVED -> DRAFT.
-- Editable draft fields live here; every publish snapshots them into lab_assignment_revision (LAB-D12/D27).
CREATE TABLE lab_assignment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL,
 course_id uuid NOT NULL, problem_id uuid NOT NULL,
 title varchar(255) NOT NULL CHECK (char_length(btrim(title)) BETWEEN 3 AND 255),        -- LAB-D02
 description text CHECK (description IS NULL OR char_length(description) <= 10000),
 scope activity_scope NOT NULL,                                                            -- LAB-D32
 max_score integer NOT NULL CHECK (max_score BETWEEN 1 AND 1000),                          -- LAB-D04
 due_at timestamptz,                                                                       -- LAB-D09/D29 inclusive
 late_policy lab_late_policy NOT NULL DEFAULT 'HARD_CUTOFF',
 max_attempts integer CHECK (max_attempts BETWEEN 1 AND 10),                               -- NULL = unlimited (LAB-D18)
 status lab_status NOT NULL DEFAULT 'DRAFT',
 current_revision_id uuid,
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (course_id, college_id, department_id) REFERENCES course(id, college_id, department_id) ON DELETE RESTRICT,
 FOREIGN KEY (problem_id, college_id) REFERENCES problem(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id),
 CHECK (status = 'DRAFT' OR current_revision_id IS NOT NULL)
);
CREATE INDEX ix_lab_list ON lab_assignment(college_id, department_id, course_id, status);

-- Immutable published snapshot (LAB-D12/D13/D27). Submissions stay pinned to the revision they used.
CREATE TABLE lab_assignment_revision (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 lab_assignment_id uuid NOT NULL REFERENCES lab_assignment(id) ON DELETE RESTRICT,
 revision_number integer NOT NULL CHECK (revision_number > 0),
 problem_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 scope activity_scope NOT NULL,
 max_score integer NOT NULL CHECK (max_score BETWEEN 1 AND 1000),
 due_at timestamptz, late_policy lab_late_policy NOT NULL,
 max_attempts integer CHECK (max_attempts BETWEEN 1 AND 10),
 published_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 published_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (problem_version_id, problem_id) REFERENCES problem_version(id, problem_id) ON DELETE RESTRICT,
 UNIQUE (lab_assignment_id, revision_number), UNIQUE (id, lab_assignment_id), UNIQUE (id, problem_version_id)
);
ALTER TABLE lab_assignment ADD CONSTRAINT fk_lab_current_revision
 FOREIGN KEY (current_revision_id, id) REFERENCES lab_assignment_revision(id, lab_assignment_id)
 DEFERRABLE INITIALLY DEFERRED;
CREATE TRIGGER trg_lab_revision_immutable BEFORE UPDATE OR DELETE ON lab_assignment_revision
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('LAB-D12');

-- SECTION_ONLY audience, frozen per revision (LAB-D32). The API checks each Section belongs to the Lab's
-- Department and to the Course audience (scope intersection, LAB-D14).
CREATE TABLE lab_revision_section (
 lab_revision_id uuid NOT NULL REFERENCES lab_assignment_revision(id) ON DELETE RESTRICT,
 section_id uuid NOT NULL REFERENCES section(id) ON DELETE RESTRICT,
 PRIMARY KEY (lab_revision_id, section_id)
);
CREATE TRIGGER trg_lab_revision_section_immutable BEFORE UPDATE OR DELETE ON lab_revision_section
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('LAB-D12');

-- GroupLab (LAB-D05, GRP-D09): optional; when present, membership in at least one linked active Group is required.
CREATE TABLE group_lab (
 group_id uuid NOT NULL, lab_assignment_id uuid NOT NULL, college_id uuid NOT NULL,
 linked_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 linked_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (group_id, lab_assignment_id),
 FOREIGN KEY (group_id, college_id) REFERENCES student_group(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (lab_assignment_id, college_id) REFERENCES lab_assignment(id, college_id) ON DELETE RESTRICT
);

-- One LAB-context code_submission per LabSubmission (LAB-D19/D25); code_submission.context_id = lab_assignment.id.
-- submitted_at copies the trusted Module 6 acceptance time (LAB-D31). score = round2(percent x max_score / 100),
-- NULL until the run is final; operational failures never count as attempts (LAB-D18, OWN-8.3).
CREATE TABLE lab_submission (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 lab_assignment_id uuid NOT NULL, lab_revision_id uuid NOT NULL,
 code_submission_id uuid NOT NULL UNIQUE, problem_version_id uuid NOT NULL,
 student_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 attempt_number integer NOT NULL CHECK (attempt_number > 0),
 submitted_at timestamptz NOT NULL,
 is_late boolean NOT NULL DEFAULT false,
 score numeric(12,2) CHECK (score >= 0),
 scored_run_id uuid,
 feedback text CHECK (feedback IS NULL OR char_length(feedback) <= 10000),                 -- LAB-D28
 feedback_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT, feedback_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (lab_revision_id, lab_assignment_id) REFERENCES lab_assignment_revision(id, lab_assignment_id) ON DELETE RESTRICT,
 FOREIGN KEY (lab_revision_id, problem_version_id) REFERENCES lab_assignment_revision(id, problem_version_id) ON DELETE RESTRICT,
 FOREIGN KEY (code_submission_id, problem_version_id) REFERENCES code_submission(id, problem_version_id) ON DELETE RESTRICT,
 FOREIGN KEY (scored_run_id, code_submission_id) REFERENCES submission_run(id, submission_id) ON DELETE RESTRICT,
 UNIQUE (lab_assignment_id, student_user_id, attempt_number),
 CHECK ((score IS NULL) = (scored_run_id IS NULL))
);
CREATE INDEX ix_lab_submission_student ON lab_submission(lab_assignment_id, student_user_id, score DESC);

-- LAB-D21/D26: append-only score changes (rejudge/reconciliation). No manual override in v1 (LAB-D22).
CREATE TABLE lab_score_history (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 lab_submission_id uuid NOT NULL REFERENCES lab_submission(id) ON DELETE RESTRICT,
 previous_score numeric(12,2), new_score numeric(12,2) NOT NULL,
 source_run_id uuid NOT NULL REFERENCES submission_run(id) ON DELETE RESTRICT,
 changed_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE (lab_submission_id, source_run_id)                                       -- dedupe by source run
);
CREATE TRIGGER trg_lab_score_history_append_only BEFORE UPDATE OR DELETE ON lab_score_history
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('LAB-D21');

-- ===========================================================================
-- Assessments — Module 9 (ASMT-D01–D37)
-- ===========================================================================
-- Lifecycle DRAFT/PUBLISHED/ARCHIVED only (ASMT-D09); archive is soft; restore returns DRAFT (ASMT-D10).
-- Audience: COLLEGE_WIDE (SUPER_ADMIN only, OWN-15.5), the owning Department, explicit Sections, and/or one Group.
CREATE TABLE assessment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL,
 title varchar(255) NOT NULL CHECK (btrim(title) <> ''),
 description text CHECK (description IS NULL OR char_length(description) <= 10000),       -- ASMT-D37
 status publish_status NOT NULL DEFAULT 'DRAFT',
 current_revision_id uuid,
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id), UNIQUE (id, college_id, department_id),
 CHECK (status = 'DRAFT' OR current_revision_id IS NOT NULL)
);

-- Immutable snapshot of settings + audience (ASMT-D11/D13).
CREATE TABLE assessment_revision (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 assessment_id uuid NOT NULL, college_id uuid NOT NULL, department_id uuid NOT NULL,
 revision_number integer NOT NULL CHECK (revision_number > 0),
 college_wide boolean NOT NULL DEFAULT false,
 group_id uuid,
 duration_minutes integer NOT NULL CHECK (duration_minutes BETWEEN 5 AND 480),            -- ASMT-D15
 starts_at timestamptz, ends_at timestamptz,                                               -- ASMT-D14
 max_attempts integer NOT NULL DEFAULT 1 CHECK (max_attempts BETWEEN 1 AND 10),           -- ASMT-D19
 passing_percentage numeric(5,2) NOT NULL DEFAULT 50.00 CHECK (passing_percentage BETWEEN 0 AND 100), -- ASMT-D22
 result_release_policy result_release_policy NOT NULL DEFAULT 'AFTER_CLOSE',               -- ASMT-D24
 integrity_signals_enabled boolean NOT NULL DEFAULT false,                                 -- ASMT-D29
 published_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 published_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (assessment_id, college_id, department_id) REFERENCES assessment(id, college_id, department_id) ON DELETE RESTRICT,
 FOREIGN KEY (group_id, college_id, department_id) REFERENCES student_group(id, college_id, department_id) ON DELETE RESTRICT,
 UNIQUE (assessment_id, revision_number), UNIQUE (id, assessment_id),
 CHECK (starts_at IS NULL OR ends_at IS NULL OR starts_at < ends_at)
);
ALTER TABLE assessment ADD CONSTRAINT fk_assessment_current_revision
 FOREIGN KEY (current_revision_id, id) REFERENCES assessment_revision(id, assessment_id)
 DEFERRABLE INITIALLY DEFERRED;
CREATE TRIGGER trg_assessment_revision_immutable BEFORE UPDATE OR DELETE ON assessment_revision
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('ASMT-D11');

CREATE TABLE assessment_revision_section (
 assessment_revision_id uuid NOT NULL REFERENCES assessment_revision(id) ON DELETE RESTRICT,
 section_id uuid NOT NULL REFERENCES section(id) ON DELETE RESTRICT,
 PRIMARY KEY (assessment_revision_id, section_id)
);
CREATE TRIGGER trg_assessment_revision_section_immutable BEFORE UPDATE OR DELETE ON assessment_revision_section
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('ASMT-D11');

-- Ordered, equally weighted Problems pinned to a published version (ASMT-D03/D04/D05/D12). Zero-based order.
CREATE TABLE assessment_revision_problem (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 assessment_revision_id uuid NOT NULL REFERENCES assessment_revision(id) ON DELETE RESTRICT,
 problem_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 order_index integer NOT NULL CHECK (order_index >= 0),
 FOREIGN KEY (problem_version_id, problem_id) REFERENCES problem_version(id, problem_id) ON DELETE RESTRICT,
 UNIQUE (assessment_revision_id, order_index), UNIQUE (assessment_revision_id, problem_id),
 UNIQUE (id, assessment_revision_id), UNIQUE (id, problem_version_id)
);
CREATE TRIGGER trg_assessment_revision_problem_immutable BEFORE UPDATE OR DELETE ON assessment_revision_problem
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('ASMT-D11');

-- One multi-Problem session, created on explicit Start (ASMT-D18). deadline_at = min(started_at + duration, ends_at)
-- (ASMT-D15). Extra attempt after disruption: HOD/SUPER_ADMIN with reason (OWN-9.3), audited.
-- Score: average of per-Problem best percentages incl. unanswered = 0 (ASMT-D17/D21); released per Student
-- under AFTER_CLOSE (ASMT-D24). Students see neutral statuses until released (OWN-12.8).
CREATE TABLE assessment_attempt (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 assessment_id uuid NOT NULL, assessment_revision_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, college_id uuid NOT NULL,
 student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 attempt_number integer NOT NULL CHECK (attempt_number BETWEEN 1 AND 11),                 -- max 10 + 1 extra
 is_extra_attempt boolean NOT NULL DEFAULT false,
 extra_granted_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT, extra_reason text,
 status assessment_attempt_status NOT NULL DEFAULT 'IN_PROGRESS',
 started_at timestamptz NOT NULL DEFAULT now(),
 deadline_at timestamptz NOT NULL,
 finished_at timestamptz,
 score_percent numeric(5,2) CHECK (score_percent BETWEEN 0 AND 100),
 passed boolean,
 finalized_at timestamptz,
 result_released_at timestamptz,
 FOREIGN KEY (assessment_revision_id, assessment_id) REFERENCES assessment_revision(id, assessment_id) ON DELETE RESTRICT,
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 FOREIGN KEY (assessment_id, college_id) REFERENCES assessment(id, college_id) ON DELETE RESTRICT,
 UNIQUE (assessment_id, student_membership_id, attempt_number), UNIQUE (id, assessment_revision_id),
 CHECK (deadline_at > started_at),
 CHECK ((status = 'IN_PROGRESS') = (finished_at IS NULL)),
 CHECK (is_extra_attempt = (extra_granted_by_user_id IS NOT NULL)),
 CHECK (NOT is_extra_attempt OR (extra_reason IS NOT NULL AND btrim(extra_reason) <> '')),
 CHECK ((finalized_at IS NULL) = (score_percent IS NULL) AND (score_percent IS NULL) = (passed IS NULL)),
 CHECK (result_released_at IS NULL OR finalized_at IS NOT NULL)
);
-- One active attempt per Student and Assessment (resume, never a second session).
CREATE UNIQUE INDEX uq_assessment_attempt_active ON assessment_attempt(assessment_id, student_membership_id)
 WHERE status = 'IN_PROGRESS';

-- Per-Problem state inside an attempt (ASMT-D20/D34). code_submission.context_id = assessment_attempt.id.
-- Server autosave of draft code about every 30 s (OWN-9.2) is the latest draft only; never auto-submitted.
CREATE TABLE assessment_attempt_problem (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 attempt_id uuid NOT NULL, assessment_revision_id uuid NOT NULL,
 revision_problem_id uuid NOT NULL,
 draft_language_key varchar(32) REFERENCES supported_language(language_key),
 draft_source_code text CHECK (draft_source_code IS NULL OR octet_length(draft_source_code) <= 102400),
 draft_saved_at timestamptz,
 best_code_submission_id uuid REFERENCES code_submission(id) ON DELETE RESTRICT,
 evaluation_percent numeric(5,2) CHECK (evaluation_percent BETWEEN 0 AND 100),
 finalized_at timestamptz,
 FOREIGN KEY (attempt_id, assessment_revision_id) REFERENCES assessment_attempt(id, assessment_revision_id) ON DELETE RESTRICT,
 FOREIGN KEY (revision_problem_id, assessment_revision_id) REFERENCES assessment_revision_problem(id, assessment_revision_id) ON DELETE RESTRICT,
 UNIQUE (attempt_id, revision_problem_id),
 CHECK ((draft_source_code IS NULL) = (draft_saved_at IS NULL))
);

-- ASMT-D27: append-only score history from rejudge (manual adjustment disabled in v1, ASMT-D28).
CREATE TABLE assessment_score_history (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 attempt_id uuid NOT NULL REFERENCES assessment_attempt(id) ON DELETE RESTRICT,
 previous_score_percent numeric(5,2), new_score_percent numeric(5,2) NOT NULL,
 source_run_id uuid NOT NULL REFERENCES submission_run(id) ON DELETE RESTRICT,
 changed_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE (attempt_id, source_run_id)
);
CREATE TRIGGER trg_assessment_score_history_append_only BEFORE UPDATE OR DELETE ON assessment_score_history
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('ASMT-D27');

-- ASMT-D29: off by default; only blur/paste counts with timestamps; review-only.
CREATE TABLE assessment_integrity_signal (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 attempt_id uuid NOT NULL REFERENCES assessment_attempt(id) ON DELETE RESTRICT,
 signal_type varchar(16) NOT NULL CHECK (signal_type IN ('WINDOW_BLUR','PASTE')),
 occurred_at timestamptz NOT NULL, recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_assessment_integrity_attempt ON assessment_integrity_signal(attempt_id, occurred_at);

-- ===========================================================================
-- Contests — Module 11 (CON-D01–D28, OWN-2.10, OWN-10.1–10.4, OWN-12.7, OWN-13.13)
-- ===========================================================================
-- Status machine CON-D04 (scheduler-driven UPCOMING -> LIVE -> ENDED from UTC times; start inclusive, end
-- exclusive, CON-D05). Manager: drafts in assigned Section only; no publish/cancel/archive (CON-D02).
-- Finance: no access (CON-D03). Free entry only; no penalty; no ELO (CON-D16/D26/D27, OWN-2.10).
CREATE TABLE contest (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid,
 title varchar(255) NOT NULL CHECK (btrim(title) <> ''),
 description text,
 audience contest_audience NOT NULL,
 status contest_status NOT NULL DEFAULT 'DRAFT',
 starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL,
 published_at timestamptz,
 results_finalised_at timestamptz,                                                         -- OWN-10.1
 results_finalised_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,            -- NULL = automatic
 excluded_run_ids uuid[] NOT NULL DEFAULT '{}',                                            -- stuck runs excluded at HOD finalisation
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id),
 CHECK (starts_at < ends_at),
 CHECK (audience = 'COLLEGE' OR department_id IS NOT NULL),
 CHECK (status NOT IN ('UPCOMING','LIVE','ENDED') OR published_at IS NOT NULL),
 CHECK (results_finalised_at IS NULL OR status IN ('ENDED','ARCHIVED')),
 CHECK (results_finalised_by_user_id IS NULL OR results_finalised_at IS NOT NULL)
);
CREATE INDEX ix_contest_schedule ON contest(status, starts_at, ends_at);

CREATE TABLE contest_section (
 contest_id uuid NOT NULL REFERENCES contest(id) ON DELETE RESTRICT,
 section_id uuid NOT NULL REFERENCES section(id) ON DELETE RESTRICT,
 PRIMARY KEY (contest_id, section_id)
);

-- Ordered Problems pinned at publish (CON-D11); points weight (CON-D15). Contest Problems are reserved
-- (problem.contest_reserved, OWN-12.7) until the Contest completes and the HOD releases them.
CREATE TABLE contest_problem (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 contest_id uuid NOT NULL, college_id uuid NOT NULL,
 problem_id uuid NOT NULL, problem_version_id uuid,                                        -- pinned at publish
 order_index integer NOT NULL CHECK (order_index >= 0),
 points_weight integer NOT NULL CHECK (points_weight > 0),
 FOREIGN KEY (contest_id, college_id) REFERENCES contest(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (problem_id, college_id) REFERENCES problem(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (problem_version_id, problem_id) REFERENCES problem_version(id, problem_id) ON DELETE RESTRICT,
 UNIQUE (contest_id, problem_id), UNIQUE (contest_id, order_index) DEFERRABLE INITIALLY IMMEDIATE,
 UNIQUE (id, contest_id)
);

-- GroupContest = targeting only (CON-D09, GRP-D09).
CREATE TABLE group_contest (
 group_id uuid NOT NULL, contest_id uuid NOT NULL, college_id uuid NOT NULL,
 linked_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 linked_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (group_id, contest_id),
 FOREIGN KEY (group_id, college_id) REFERENCES student_group(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (contest_id, college_id) REFERENCES contest(id, college_id) ON DELETE RESTRICT
);

-- Self-registration only (CON-D07), from publish until the end (OWN-10.4); unregister only before start (CON-D10).
CREATE TABLE contest_participant (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 contest_id uuid NOT NULL, college_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 registered_at timestamptz NOT NULL DEFAULT now(),
 unregistered_at timestamptz,
 eligibility_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb
  CHECK (octet_length(eligibility_snapshot::text) <= 2048),
 FOREIGN KEY (contest_id, college_id) REFERENCES contest(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 UNIQUE (contest_id, student_membership_id), UNIQUE (id, contest_id),
 CHECK (unregistered_at IS NULL OR unregistered_at >= registered_at)
);

-- OWN-2.10 S4: one row per participant and Problem. code_submission.context_id = contest.id (CON-D12).
-- best_score = points_weight x best_percent / 100, 2 decimals, half up (OWN-13.13); best_achieved_at = submission
-- time when the final best score was first reached (tie-break, OWN-2.10 S3). No penalty (S9).
CREATE TABLE contest_problem_result (
 participant_id uuid NOT NULL, contest_id uuid NOT NULL, contest_problem_id uuid NOT NULL,
 best_percent numeric(5,2) NOT NULL DEFAULT 0 CHECK (best_percent BETWEEN 0 AND 100),
 best_score numeric(12,2) NOT NULL DEFAULT 0 CHECK (best_score >= 0),
 best_achieved_at timestamptz,
 best_code_submission_id uuid REFERENCES code_submission(id) ON DELETE RESTRICT,
 attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
 updated_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (participant_id, contest_problem_id),
 FOREIGN KEY (participant_id, contest_id) REFERENCES contest_participant(id, contest_id) ON DELETE RESTRICT,
 FOREIGN KEY (contest_problem_id, contest_id) REFERENCES contest_problem(id, contest_id) ON DELETE RESTRICT,
 CHECK ((best_achieved_at IS NULL) = (best_code_submission_id IS NULL))
);

-- Leaderboard (OWN-10.3): total = sum of best scores; order by total DESC, then the latest of the per-Problem
-- best_achieved_at (time the final total was reached) ASC; exact ties share a rank (RANK(): 1, 1, 3).
-- Provisional while results_finalised_at IS NULL. Never exposes code or private data.
CREATE VIEW contest_leaderboard AS
SELECT p.contest_id, p.id AS participant_id, p.student_membership_id,
       coalesce(sum(r.best_score), 0)::numeric(12,2) AS total_score,
       max(r.best_achieved_at) AS final_score_reached_at,
       rank() OVER (PARTITION BY p.contest_id
                    ORDER BY coalesce(sum(r.best_score), 0) DESC,
                             max(r.best_achieved_at) ASC NULLS LAST) AS rank,
       (c.results_finalised_at IS NOT NULL) AS is_final
FROM contest_participant p
JOIN contest c ON c.id = p.contest_id
LEFT JOIN contest_problem_result r ON r.participant_id = p.id
WHERE p.unregistered_at IS NULL
GROUP BY p.contest_id, p.id, p.student_membership_id, c.results_finalised_at;

-- ===========================================================================
-- Certificates — Module 12 (CERT-D01–D28, OWN-3.2, OWN-3.3, OWN-10.5–10.7, OWN-13.19)
-- ===========================================================================
-- Department-scoped templates (OWN-3.3); 2–3 built-in A4 layouts edited by form, no raw HTML (OWN-10.6).
CREATE TABLE certificate_template (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL,
 title varchar(120) NOT NULL CHECK (char_length(btrim(title)) BETWEEN 3 AND 120),        -- CERT-D07
 layout_key varchar(32) NOT NULL,                                                          -- built-in layout id
 form_fields jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (octet_length(form_fields::text) <= 16384),
 logo_object_key varchar(512), signature_object_key varchar(512),                          -- private storage
 status certificate_template_status NOT NULL DEFAULT 'DRAFT',
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id)
);
-- OWN-13.19: title unique per Department among non-archived templates.
CREATE UNIQUE INDEX uq_certificate_template_title ON certificate_template(department_id, lower(btrim(title)))
 WHERE status <> 'ARCHIVED';

-- Publish creates an immutable version (CERT-D27); issued certificates keep their design (CERT-D14).
CREATE TABLE certificate_template_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 template_id uuid NOT NULL REFERENCES certificate_template(id) ON DELETE RESTRICT,
 version_number integer NOT NULL CHECK (version_number > 0),
 layout_key varchar(32) NOT NULL,
 form_fields jsonb NOT NULL,
 logo_object_key varchar(512), signature_object_key varchar(512),
 published_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 published_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE (template_id, version_number)
);
CREATE TRIGGER trg_certificate_template_version_immutable BEFORE UPDATE OR DELETE ON certificate_template_version
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('CERT-D14');

-- OWN-3.2: PENDING -> ISSUED only after the PDF is stored and verified -> REVOKED/EXPIRED; FAILED on generation
-- failure (retry up to 3, CERT-D26). Source XOR (CERT-D12). Manual issue by HOD/SUPER_ADMIN (CERT-D02), bulk from a
-- finalised Contest or a completed Course (OWN-10.5). Idempotent per Student + source + template version (CERT-D13).
CREATE TABLE certificate (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 course_id uuid, contest_id uuid,
 template_version_id uuid NOT NULL REFERENCES certificate_template_version(id) ON DELETE RESTRICT,
 verification_code char(26) NOT NULL UNIQUE CHECK (verification_code ~ '^[A-Z2-7]{26}$'),  -- CERT-D16 Base32
 status certificate_status NOT NULL DEFAULT 'PENDING',
 pdf_object_key varchar(512),
 generation_attempts integer NOT NULL DEFAULT 0 CHECK (generation_attempts BETWEEN 0 AND 4),
 issued_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 requested_at timestamptz NOT NULL DEFAULT now(),
 issued_at timestamptz,
 revoked_at timestamptz, revoked_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT, revocation_reason text,
 supersedes_certificate_id uuid REFERENCES certificate(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 FOREIGN KEY (course_id, college_id) REFERENCES course(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (contest_id, college_id) REFERENCES contest(id, college_id) ON DELETE RESTRICT,
 CHECK ((course_id IS NULL) <> (contest_id IS NULL)),                                     -- CERT-D12
 CHECK (status NOT IN ('ISSUED','REVOKED','EXPIRED') OR (pdf_object_key IS NOT NULL AND issued_at IS NOT NULL)),
 CHECK ((status = 'REVOKED') = (revoked_at IS NOT NULL AND revoked_by_user_id IS NOT NULL
                                 AND revocation_reason IS NOT NULL AND btrim(revocation_reason) <> ''))
);
CREATE UNIQUE INDEX uq_certificate_once ON certificate(student_membership_id, coalesce(course_id, contest_id), template_version_id)
 WHERE status IN ('PENDING','ISSUED');

-- Status history (OWN-3.2): append-only.
CREATE TABLE certificate_status_history (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 certificate_id uuid NOT NULL REFERENCES certificate(id) ON DELETE RESTRICT,
 from_status certificate_status, to_status certificate_status NOT NULL,
 actor_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,                  -- NULL = system worker
 reason text, changed_at timestamptz NOT NULL DEFAULT now()
);
CREATE TRIGGER trg_certificate_status_history_append_only BEFORE UPDATE OR DELETE ON certificate_status_history
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('OWN-3.2');

-- ===========================================================================
-- Student Analytics — Module 16 (ANA-D01–D23, OWN-16.15)
-- ===========================================================================
-- Learning paths (ANA-D04/D23; field-level review pending, provisional). Roadmap progress never grants a
-- Certificate (ANA-D05, CERT-D01).
CREATE TABLE roadmap (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL,
 title varchar(255) NOT NULL CHECK (btrim(title) <> ''), description text,
 status publish_status NOT NULL DEFAULT 'DRAFT',
 created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (department_id, college_id) REFERENCES department(id, college_id) ON DELETE RESTRICT,
 UNIQUE (id, college_id)
);
CREATE TABLE roadmap_step (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 roadmap_id uuid NOT NULL REFERENCES roadmap(id) ON DELETE RESTRICT,
 order_index integer NOT NULL CHECK (order_index >= 0),
 title varchar(255) NOT NULL CHECK (btrim(title) <> ''),
 problem_id uuid REFERENCES problem(id) ON DELETE RESTRICT,
 UNIQUE (roadmap_id, order_index) DEFERRABLE INITIALLY IMMEDIATE
);
CREATE TABLE student_roadmap (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 roadmap_id uuid NOT NULL, college_id uuid NOT NULL,
 student_membership_id uuid NOT NULL, student_role user_role NOT NULL DEFAULT 'STUDENT' CHECK (student_role = 'STUDENT'),
 started_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY (roadmap_id, college_id) REFERENCES roadmap(id, college_id) ON DELETE RESTRICT,
 FOREIGN KEY (student_membership_id, college_id, student_role) REFERENCES membership(id, college_id, role) ON DELETE RESTRICT,
 UNIQUE (roadmap_id, student_membership_id)
);
CREATE TABLE roadmap_step_progress (
 student_roadmap_id uuid NOT NULL REFERENCES student_roadmap(id) ON DELETE RESTRICT,
 roadmap_step_id uuid NOT NULL REFERENCES roadmap_step(id) ON DELETE RESTRICT,
 status roadmap_step_status NOT NULL DEFAULT 'NOT_STARTED',
 updated_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY (student_roadmap_id, roadmap_step_id)
);

-- OWN-16.15 definitions as read models. Analytics read finalised results only; operational failures are excluded
-- (they never have a COMPLETED run); cohorts under 10 Students are suppressed by the API (ANA-D privacy rule).
-- Active / inactive Student: membership status, no login-recency rule; period = whole time on the platform.
CREATE VIEW analytics_student_status AS
SELECT m.id AS student_membership_id, m.user_id, m.college_id, m.department_id, m.section_id,
       CASE WHEN m.status = 'ACTIVE' THEN 'ACTIVE'
            WHEN m.status IN ('SUSPENDED','ENDED') THEN 'INACTIVE' END AS activity_status
FROM membership m
WHERE m.role = 'STUDENT' AND m.status IN ('ACTIVE','SUSPENDED','ENDED');

-- Solved = at least one finalised submission of the Problem with all test cases passed (ACCEPTED), counted once
-- per Student + Problem, in any context. Uses each submission's latest COMPLETED run (a rejudge supersedes).
CREATE VIEW analytics_solved_problem AS
SELECT s.membership_id AS student_membership_id, s.problem_id, min(s.submitted_at) AS first_solved_at
FROM code_submission s
JOIN LATERAL (
  SELECT r.final_verdict FROM submission_run r
  WHERE r.submission_id = s.id AND r.processing_status = 'COMPLETED'
  ORDER BY r.run_number DESC LIMIT 1
) last_run ON true
WHERE last_run.final_verdict = 'ACCEPTED'
GROUP BY s.membership_id, s.problem_id;
