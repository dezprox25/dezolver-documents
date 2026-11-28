-- DEZOLVER runnable demo schema — PostgreSQL 17 (OWN-1.10)
-- Apply to an empty demo database. Production migration is separate.
-- Authority: PRODUCT-DECISION-BASELINE-2026-11-16 (OWN-x.y) > 2026-11-11 baseline > module ADOPTED-DECISIONS.
-- Session 12 follow-ups are resolved (OWN-12.x, baseline Section 11) and cited where they apply.
-- Sessions 13/14 (baseline Section 12, 23 Nov 2026): College onboarding (OWN-13.6), DEMO/TRIAL read-only window
-- (OWN-13.2), MFA fields (OWN-13.20), version columns (OWN-13.10), Judge0 cleanup (OWN-13.8), Problem bulk
-- import job (OWN-14.1).
-- Session 15 (baseline Section 13, 23 Nov 2026): DEMO/TRIAL expiry, read-only window, SUSPENDED and extension on the
-- Subscription with College status untouched (OWN-15.1); seat usage = active + pending reservations (OWN-15.2);
-- reactivation without a free seat -> 409 (OWN-15.3); MFA reset attribution and 10 recovery codes (OWN-15.4);
-- import job access, duplicate rule, 24-hour import key and 100 MiB limit (OWN-15.6/15.7); Manager manual
-- SECTION_ONLY authoring in the demo (OWN-15.8). These approvals do not authorise executing this SQL.
-- Status: reviewed manually; NOT executed against a PostgreSQL server (see IMPLEMENTATION/demo/README.md).
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Enumerations
-- ---------------------------------------------------------------------------
CREATE TYPE user_role AS ENUM ('SUPER_ADMIN','FINANCE_TEAM','HOD','MANAGER','STUDENT');
CREATE TYPE user_status AS ENUM ('INVITED','ACTIVE','SUSPENDED','DEACTIVATED','ARCHIVED');
CREATE TYPE membership_status AS ENUM ('PENDING','ACTIVE','SUSPENDED','ENDED');               -- OWN-7.4
CREATE TYPE org_status AS ENUM ('ACTIVE','SUSPENDED','DEACTIVATED','ARCHIVED');
CREATE TYPE subscription_status AS ENUM ('PENDING','ACTIVE','GRACE_PERIOD','SUSPENDED','CANCELLED');
CREATE TYPE entitlement_type AS ENUM ('DEMO','TRIAL','PAID');                                 -- OWN-2.2, ERR-D27
CREATE TYPE invitation_status AS ENUM ('PENDING','ACCEPTED','EXPIRED','CANCELLED','REVOKED');  -- OWN-2.1, OWN-7.2
CREATE TYPE publish_status AS ENUM ('DRAFT','PUBLISHED','ARCHIVED');
CREATE TYPE difficulty AS ENUM ('EASY','MEDIUM','HARD');
CREATE TYPE problem_scope AS ENUM ('DEPT_WIDE','SECTION_ONLY');                                -- OWN-3.6: no GLOBAL in v1
CREATE TYPE submission_context AS ENUM ('PRACTICE','COURSE','LAB','ASSESSMENT','CONTEST');
CREATE TYPE processing_status AS ENUM ('QUEUED','RUNNING','COMPLETED','FAILED','CANCELLED');
-- MEMORY_LIMIT_EXCEEDED is kept for forward compatibility but is UNUSED in v1 (OWN-2.10 S7):
-- Judge0 CE has no MLE status; memory overrun surfaces as a Runtime Error (EVAL-D03/D13).
CREATE TYPE judge_verdict AS ENUM ('ACCEPTED','WRONG_ANSWER','TIME_LIMIT_EXCEEDED','MEMORY_LIMIT_EXCEEDED','RUNTIME_ERROR','COMPILATION_ERROR');
CREATE TYPE run_reason AS ENUM ('INITIAL','REJUDGE','RECOVERY');                               -- RECOVERY: OWN-8.3
-- Operational (non-Student) failure classes, from SUBMIT-D14 / EVAL-D09 / EVAL-D14 / OWN-8.2. Never a verdict.
CREATE TYPE operational_failure_kind AS ENUM (
 'JUDGE0_INTERNAL_ERROR',      -- Judge0 status 13
 'JUDGE0_EXEC_FORMAT_ERROR',   -- Judge0 status 14
 'JUDGE0_UNKNOWN_STATUS',      -- status not in the deployed /statuses mapping
 'JUDGE0_UNAVAILABLE',         -- provider unreachable / retries exhausted before handoff
 'TOKEN_MISSING_OR_DUPLICATE', -- partial batch, missing or duplicate token
 'TESTCASE_DEADLINE_EXCEEDED', -- 120 s from test case processing start (OWN-8.2)
 'RUN_DEADLINE_EXCEEDED',      -- 15-minute hard cap from dispatch (OWN-8.2)
 'WORKER_ERROR',               -- worker crash/internal error after retries
 'CONFIGURATION_ERROR'         -- e.g. missing/empty test case set, disabled language (EVAL-D09)
);
CREATE TYPE queue_status AS ENUM ('PENDING','PROCESSING','RETRY','COMPLETED','DEAD_LETTER');
CREATE TYPE judge_run_status AS ENUM ('PENDING','SUBMITTED','COMPLETED','ERROR');
CREATE TYPE outbox_status AS ENUM ('PENDING','PROCESSING','RETRY','DELIVERED','DEAD_LETTER'); -- FSM-D14
CREATE TYPE audit_outcome AS ENUM ('SUCCESS','FAILURE','DENIED','ERROR');                      -- AUD-D21
CREATE TYPE onboarding_status AS ENUM ('SUBMITTED','UNDER_REVIEW','NEEDS_INFORMATION','APPROVED','REJECTED'); -- ORG-D03
-- OWN-14.1 bulk import job. COMPLETED = every Problem created; REJECTED = validation errors, nothing created,
-- error report available; FAILED = operational failure, nothing created. Demo design; the transition list belongs
-- in the central state-transition catalogue (OWN-11.4).
CREATE TYPE import_job_status AS ENUM ('QUEUED','PROCESSING','COMPLETED','REJECTED','FAILED');

-- ---------------------------------------------------------------------------
-- Helper functions
-- ---------------------------------------------------------------------------
-- OWN-8.5: at most 10 tags, each 1..32 characters after trimming.
CREATE FUNCTION dz_tags_valid(p_tags text[]) RETURNS boolean
LANGUAGE sql IMMUTABLE AS $$
 SELECT cardinality(p_tags) <= 10
    AND NOT EXISTS (SELECT 1 FROM unnest(p_tags) AS t(tag)
                    WHERE tag IS NULL OR char_length(btrim(tag)) NOT BETWEEN 1 AND 32)
$$;

-- Generic guard for immutable / append-only tables. TG_ARGV[0] carries the decision reference.
CREATE FUNCTION dz_forbid_mutation() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION '% is immutable or append-only (%): % is not permitted', TG_TABLE_NAME, TG_ARGV[0], TG_OP;
END
$$;

-- ---------------------------------------------------------------------------
-- Organisation (Module 2)
-- ---------------------------------------------------------------------------
-- OWN-13.10 / ORG-D38 / ERR-D02: mutable admin entities carry `version` for optimistic concurrency.
-- Ordinary update: UPDATE ... SET ..., version = version + 1, updated_at = now() WHERE id = $1 AND version = $2;
-- zero rows updated (row exists) -> HTTP 409 stale. Status changes use the same check.
-- OWN-13.6 / ORG-D11: a College is created only from an APPROVED college_onboarding (deferred check below).
CREATE TABLE college (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name varchar(255) NOT NULL,
 domain varchar(255), status org_status NOT NULL DEFAULT 'ACTIVE',
 timezone varchar(64) NOT NULL DEFAULT 'Asia/Kolkata',
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX uq_college_domain ON college(lower(domain)) WHERE domain IS NOT NULL;
CREATE TABLE department (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 name varchar(255) NOT NULL, code varchar(50) NOT NULL, status org_status NOT NULL DEFAULT 'ACTIVE',
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id, college_id)
);
CREATE UNIQUE INDEX uq_department_name ON department(college_id,lower(name));
CREATE UNIQUE INDEX uq_department_code ON department(college_id,upper(code));
CREATE TABLE section (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department_id uuid NOT NULL REFERENCES department(id) ON DELETE RESTRICT,
 name varchar(255) NOT NULL, code varchar(50) NOT NULL, status org_status NOT NULL DEFAULT 'ACTIVE',
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id, department_id)
);
CREATE UNIQUE INDEX uq_section_name ON section(department_id,lower(name));
CREATE UNIQUE INDEX uq_section_code ON section(department_id,upper(code));

-- ---------------------------------------------------------------------------
-- Identity, memberships and Manager Sections (Module 1)
-- ---------------------------------------------------------------------------
-- password_hash is NULL until the invitation is accepted (OWN-2.1); an ACTIVE user always has one.
-- OWN-13.20 MFA: authenticator-app TOTP for SUPER_ADMIN and FINANCE_TEAM, mandatory before go-live (before any
-- real College or real Student data), enforced by the backend. mfa_enforced is set for every User holding a
-- SUPER_ADMIN or FINANCE_TEAM membership; while it is true no session is issued without a valid TOTP code or an
-- unused recovery code. mfa_totp_secret_ref references the TOTP secret, encrypted at rest by the application
-- (KMS-backed); the secret is never returned after enrolment and never logged or audited. A dummy-data demo may
-- run with mfa_enforced = false. No impersonation in v1 (OWN-13.20 narrows AUTH-D14).
-- OWN-13.4/13.5 (application-enforced, under a lock on the affected rows): only SUPER_ADMIN reactivates a
-- DEACTIVATED User; restoring an ARCHIVED User returns it to DEACTIVATED; nobody suspends, deactivates,
-- archives or demotes themselves; the last active SUPER_ADMIN cannot be deactivated.
-- OWN-15.3: reactivating a DEACTIVATED Student consumes a seat again; under the subscription-row lock (and the
-- Department allocation row) the same capacity check as an invitation runs (active seats + live reservations + 1
-- <= limit); when no seat is available the request is rejected with 409 SEAT_CAPACITY_EXCEEDED and nothing changes.
-- OWN-15.4 MFA recovery: another active, MFA-verified SUPER_ADMIN (never the User themselves) may reset a User's
-- authenticator access with a reason (audited fail-closed): mfa_totp_secret_ref/mfa_enrolled_at are cleared, unused
-- recovery codes revoked, sessions revoked, mfa_reset_at/mfa_reset_by_user_id recorded; the User re-enrols at the
-- next sign-in. Recovery, code use, reset and device replacement (re-enrolment) are audited.
CREATE TABLE app_user (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email varchar(255) NOT NULL,
 password_hash varchar(255), full_name varchar(255) NOT NULL, phone varchar(30),
 status user_status NOT NULL DEFAULT 'INVITED', email_verified_at timestamptz,
 mfa_enforced boolean NOT NULL DEFAULT false,                              -- OWN-13.20
 mfa_totp_secret_ref varchar(512),                                         -- OWN-13.20 encrypted secret reference
 mfa_enrolled_at timestamptz,
 mfa_reset_at timestamptz,                                                 -- OWN-15.4 last reset by another SUPER_ADMIN
 mfa_reset_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,     -- OWN-15.4
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT ck_app_user_active_has_password CHECK (status <> 'ACTIVE' OR password_hash IS NOT NULL),
 CONSTRAINT ck_app_user_mfa_enrolment CHECK ((mfa_totp_secret_ref IS NULL) = (mfa_enrolled_at IS NULL)),
 CONSTRAINT ck_app_user_mfa_reset CHECK ((mfa_reset_at IS NULL) = (mfa_reset_by_user_id IS NULL)
  AND (mfa_reset_by_user_id IS NULL OR mfa_reset_by_user_id <> id))         -- OWN-15.4: never a self-reset
);
CREATE UNIQUE INDEX uq_user_email_normalized ON app_user(lower(btrim(email)));   -- OWN-7.3 globally unique

-- OWN-13.20 secure recovery codes: shown once at generation, stored only as a slow salted hash (same password
-- hashing service), single-use (used_at). Regeneration revokes every unused code of the User (revoked_at).
-- OWN-15.4: each set has exactly 10 codes, inserted in the enrolment/regeneration transaction (application-enforced);
-- an MFA reset revokes every unused code.
CREATE TABLE mfa_recovery_code (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 code_hash varchar(255) NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 used_at timestamptz, revoked_at timestamptz,
 CHECK (used_at IS NULL OR revoked_at IS NULL)
);
CREATE INDEX ix_mfa_recovery_code_live ON mfa_recovery_code(user_id) WHERE used_at IS NULL AND revoked_at IS NULL;

-- No academic_batch anywhere (OWN-7.5).
-- Scope rules:
--  SUPER_ADMIN  : platform (no College)
--  FINANCE_TEAM : College
--  HOD          : College + Department (one non-ENDED HOD per Department, ORG-D30)
--  MANAGER      : College + Department; Sections via manager_section (OWN-7.11)
--  STUDENT      : College required; Section optional; Section implies Department (OWN-7.7).
--                 The CHECK is required because the composite Section FK is MATCH SIMPLE and would
--                 otherwise be skipped when department_id is NULL.
CREATE TABLE membership (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 role user_role NOT NULL, college_id uuid REFERENCES college(id) ON DELETE RESTRICT,
 department_id uuid, section_id uuid,
 register_number varchar(64),                                              -- OWN-7.6 optional, audited
 status membership_status NOT NULL DEFAULT 'PENDING', is_primary boolean NOT NULL DEFAULT false,
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(section_id,department_id) REFERENCES section(id,department_id) ON DELETE RESTRICT,
 CONSTRAINT uq_membership_id_user_college UNIQUE(id,user_id,college_id),          -- target of code_submission FK
 CONSTRAINT uq_membership_id_role_department UNIQUE(id,role,department_id),       -- target of manager_section FK
 CONSTRAINT uq_membership_id_user_role UNIQUE(id,user_id,role),                   -- target of problem_import_job FK
 CONSTRAINT uq_membership_id_college_role UNIQUE(id,college_id,role),             -- target of 003 Student/Manager FKs (OWN-16.18)
 CONSTRAINT ck_membership_scope CHECK (
  (role='SUPER_ADMIN' AND college_id IS NULL AND department_id IS NULL AND section_id IS NULL) OR
  (role='FINANCE_TEAM' AND college_id IS NOT NULL AND department_id IS NULL AND section_id IS NULL) OR
  (role IN ('HOD','MANAGER') AND college_id IS NOT NULL AND department_id IS NOT NULL AND section_id IS NULL) OR
  (role='STUDENT' AND college_id IS NOT NULL AND (section_id IS NULL OR department_id IS NOT NULL))
 ),
 CONSTRAINT ck_membership_register_number CHECK (
  register_number IS NULL OR (college_id IS NOT NULL AND btrim(register_number) <> '')
 )
);
CREATE INDEX ix_membership_user_status ON membership(user_id,status);
CREATE INDEX ix_membership_scope ON membership(college_id,department_id,section_id,role) WHERE status='ACTIVE';
CREATE UNIQUE INDEX uq_membership_primary ON membership(user_id) WHERE is_primary AND status='ACTIVE';
-- OWN-7.7/7.9: one non-ENDED Student membership per User per College (transfer updates placement, history via audit).
CREATE UNIQUE INDEX uq_membership_student_college ON membership(user_id,college_id)
 WHERE role='STUDENT' AND status<>'ENDED';
-- OWN-7.9: no duplicate staff membership for the same role/scope (ORG-D30/D34 allow several Departments).
CREATE UNIQUE INDEX uq_membership_staff_scope ON membership(user_id,role,college_id,department_id) NULLS NOT DISTINCT
 WHERE role<>'STUDENT' AND status<>'ENDED';
-- OWN-7.6: register number unique per College when present (case-insensitive, trimmed).
-- Demo assumption: uniqueness is over non-ENDED memberships so history rows are preserved.
CREATE UNIQUE INDEX uq_membership_register_number ON membership(college_id,upper(btrim(register_number)))
 WHERE register_number IS NOT NULL AND status<>'ENDED';
-- ORG-D30: one HOD reference per Department.
CREATE UNIQUE INDEX uq_department_hod ON membership(department_id) WHERE role='HOD' AND status<>'ENDED';

-- OWN-7.11: FINANCE_TEAM/SUPER_ADMIN create the Manager at College + Department; the HOD assigns Sections.
-- The composite FK guarantees: the membership is a MANAGER membership and the Section belongs to its Department.
-- Ending an assignment sets ended_at (history preserved; no delete in normal operation).
CREATE TABLE manager_section (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 manager_membership_id uuid NOT NULL,
 manager_role user_role NOT NULL DEFAULT 'MANAGER' CHECK (manager_role='MANAGER'),
 department_id uuid NOT NULL, section_id uuid NOT NULL,
 assigned_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 assigned_at timestamptz NOT NULL DEFAULT now(),
 ended_at timestamptz, ended_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 FOREIGN KEY(manager_membership_id,manager_role,department_id)
  REFERENCES membership(id,role,department_id) ON DELETE RESTRICT,
 FOREIGN KEY(section_id,department_id) REFERENCES section(id,department_id) ON DELETE RESTRICT,
 CHECK ((ended_at IS NULL AND ended_by_user_id IS NULL)
     OR (ended_at IS NOT NULL AND ended_by_user_id IS NOT NULL AND ended_at >= assigned_at))
);
CREATE UNIQUE INDEX uq_manager_section_active ON manager_section(manager_membership_id,section_id) WHERE ended_at IS NULL;
CREATE INDEX ix_manager_section_section ON manager_section(section_id) WHERE ended_at IS NULL;

-- Sessions: access token 15 min in memory; opaque rotating refresh token stored as hash only.
-- OWN-7.8: admin-class roles (SUPER_ADMIN, FINANCE_TEAM, HOD, MANAGER) 30-minute idle expiry evaluated
-- from last_used_at; remember-me (7 days) for STUDENT only.
CREATE TABLE refresh_session (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 membership_id uuid REFERENCES membership(id) ON DELETE RESTRICT, token_hash varchar(255) NOT NULL UNIQUE,
 family_id uuid NOT NULL DEFAULT gen_random_uuid(), rotated_from_id uuid REFERENCES refresh_session(id),
 remember_me boolean NOT NULL DEFAULT false,
 expires_at timestamptz NOT NULL, last_used_at timestamptz NOT NULL DEFAULT now(),
 revoked_at timestamptz, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_refresh_active ON refresh_session(user_id,expires_at) WHERE revoked_at IS NULL;

-- ---------------------------------------------------------------------------
-- College onboarding (Module 2: ORG-D01-D07, ORG-D11; OWN-13.6)
-- ---------------------------------------------------------------------------
-- SUPER_ADMIN records the onboarding (on behalf of a College contact, ORG-D01), reviews it
-- (SUBMITTED -> UNDER_REVIEW -> NEEDS_INFORMATION / APPROVED / REJECTED, ORG-D03) and, after APPROVED, explicitly
-- selects Create College (ORG-D07). Approval never creates the College. Conversion sets college_id in the same
-- transaction as the College insert; a repeated conversion returns the linked College (unique college_id).
-- reviewed_by/reviewed_at hold the latest review; every review action is audited (ORG-D04). No payment fields
-- (ORG-D05: Module 3 owns payment). Likely duplicates (normalised name/email/domain) are flagged for review,
-- never auto-merged or auto-rejected (ORG-D02). A single administrative screen may drive all steps (OWN-13.6).
CREATE TABLE college_onboarding (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_name varchar(255) NOT NULL CHECK (btrim(college_name) <> ''),
 contact_person varchar(255) NOT NULL CHECK (btrim(contact_person) <> ''),
 contact_email varchar(255) NOT NULL CHECK (btrim(contact_email) <> ''),
 phone varchar(30), address text,
 student_count integer CHECK (student_count >= 0),
 department_details jsonb CHECK (department_details IS NULL OR jsonb_typeof(department_details) IN ('object','array')),
 status onboarding_status NOT NULL DEFAULT 'SUBMITTED',
 submitted_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 reviewed_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 reviewed_at timestamptz,
 college_id uuid UNIQUE REFERENCES college(id) ON DELETE RESTRICT,       -- ORG-D06
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT ck_onboarding_review CHECK ((reviewed_by_user_id IS NULL) = (reviewed_at IS NULL)
  AND (status = 'SUBMITTED' OR reviewed_by_user_id IS NOT NULL)),
 CONSTRAINT ck_onboarding_conversion CHECK (college_id IS NULL OR status = 'APPROVED')
);
CREATE INDEX ix_college_onboarding_status ON college_onboarding(status,created_at DESC);
CREATE INDEX ix_college_onboarding_email ON college_onboarding(lower(btrim(contact_email)));   -- duplicate flagging

-- OWN-13.6 / ORG-D11: no direct-create bypass. Checked at COMMIT: every new College is linked to an APPROVED
-- onboarding record in the same transaction.
CREATE FUNCTION dz_check_college_from_onboarding() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM college_onboarding WHERE college_id = NEW.id AND status = 'APPROVED') THEN
  RAISE EXCEPTION 'College % must be created from an APPROVED college_onboarding (OWN-13.6, ORG-D11)', NEW.id;
 END IF;
 RETURN NULL;
END
$$;
CREATE CONSTRAINT TRIGGER trg_college_from_onboarding AFTER INSERT ON college
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION dz_check_college_from_onboarding();

-- ---------------------------------------------------------------------------
-- Entitlements and seats (Module 3)
-- ---------------------------------------------------------------------------
CREATE TABLE plan (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(40) NOT NULL UNIQUE,
 name varchar(120) NOT NULL, status publish_status NOT NULL DEFAULT 'PUBLISHED',
 included_seats integer NOT NULL CHECK(included_seats>=0), created_at timestamptz NOT NULL DEFAULT now()
);
-- OWN-2.2: DEMO and TRIAL are activated by SUPER_ADMIN without payment, are time-limited and carry a
-- configurable seat limit. PAID follows plan -> invoice -> payment (outside the demo slice).
-- seat_limit is the College capacity (SUB-D20). Period is half-open [starts_at, ends_at) (SUB-D10).
-- OWN-13.2 / OWN-15.1: DEMO/TRIAL include all v1 features. Expiry applies to the SUBSCRIPTION, not the College: when
-- ends_at passes without conversion the Subscription is READ-ONLY until read_only_until (always exactly ends_at + 30 days
-- = 720 hours, ck_subscription_free_entitlement): users log in and view; no new submissions or content. A scheduled
-- platform-worker job then sets status SUSPENDED and suspended_at; all data is preserved. Extending = SUPER_ADMIN moves
-- ends_at (reason required, audited fail-closed); read_only_until moves with it, and a SUSPENDED DEMO/TRIAL whose new
-- ends_at is in the future returns to ACTIVE (suspended_at cleared). Read-only is derived from these timestamps (not a
-- stored status); College.status is never read or rewritten by any of this (ORG-D18, FSM-D03, SUB-D15).
-- OWN-13.3 / OWN-15.2: lowering a DEMO/TRIAL seat_limit below current usage (active seats + live reservations) -> 409.
CREATE TABLE subscription (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 plan_id uuid NOT NULL REFERENCES plan(id) ON DELETE RESTRICT,
 entitlement_type entitlement_type NOT NULL, status subscription_status NOT NULL,
 starts_at timestamptz NOT NULL, ends_at timestamptz, seat_limit integer NOT NULL CHECK(seat_limit>=0),
 read_only_until timestamptz,                                              -- OWN-13.2/15.1 (DEMO/TRIAL only)
 suspended_at timestamptz,                                                 -- OWN-15.1 set with status SUSPENDED
 activated_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10 (SUB-D40)
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK(ends_at IS NULL OR ends_at>starts_at),
 CONSTRAINT ck_subscription_free_entitlement CHECK (
  (entitlement_type='PAID' AND read_only_until IS NULL) OR
  (entitlement_type IN ('DEMO','TRIAL') AND ends_at IS NOT NULL AND activated_by_user_id IS NOT NULL
   AND read_only_until = ends_at + interval '720 hours')                  -- OWN-15.1: exactly 30 days after the end date
 ),
 CONSTRAINT ck_subscription_suspended_at CHECK ((status='SUSPENDED') = (suspended_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_active_subscription ON subscription(college_id) WHERE status='ACTIVE';

-- OWN-7.1: optional Department cap. No row = Students activate against College capacity only.
-- Enforced in the allocating transaction while holding a lock on the College's active subscription row:
--  * sum(allocated_seats) per College <= subscription.seat_limit
--  * allocated_seats >= current Department usage = ACTIVE + SUSPENDED Student memberships + live Student invitation
--    reservations of that Department (OWN-15.2); otherwise 409
-- Allocation changes never deactivate Students. Department usage is derived, never a stored counter.
CREATE TABLE department_seat_allocation (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 college_id uuid NOT NULL, department_id uuid NOT NULL UNIQUE,
 allocated_seats integer NOT NULL CHECK(allocated_seats>=0),
 version integer NOT NULL DEFAULT 1 CHECK(version>0),                      -- optimistic concurrency (SUB-D40)
 set_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT
);

-- OWN-2.1 / OWN-7.2 / AUTH-D26: single-use activation link, valid 7 days, token stored as SHA-256 hex only.
-- The invited membership (PENDING) carries College/Department scope; user is reached through it.
-- Seat reservation: reserves_seat is true for STUDENT invitations (staff consume no seat, SUB-D19).
-- A reservation is held while status='PENDING' AND expires_at > now(); EXPIRED/CANCELLED/REVOKED release it.
-- Capacity check at invitation time (atomic, under the subscription-row lock, plus the Department allocation
-- row when present): active seats (ACTIVE+SUSPENDED Student memberships) + live reservations + 1 <= capacity.
-- The seat is consumed when the membership becomes ACTIVE (acceptance), in the same transaction.
-- Accepting a valid invitation sent to the exact normalised address counts as email verification
-- (OWN-12.4): the accepting transaction sets app_user.email_verified_at. The 24-hour verification link
-- (OWN-7.13) is used only for a later email-address change.
CREATE TABLE invitation (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 membership_id uuid NOT NULL REFERENCES membership(id) ON DELETE RESTRICT,
 token_hash char(64) NOT NULL UNIQUE CHECK (token_hash ~ '^[0-9a-f]{64}$'),
 status invitation_status NOT NULL DEFAULT 'PENDING',
 reserves_seat boolean NOT NULL,
 invited_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NOT NULL DEFAULT now() + interval '7 days',
 accepted_at timestamptz,
 ended_at timestamptz, ended_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 CONSTRAINT ck_invitation_expiry CHECK (expires_at > created_at AND expires_at <= created_at + interval '7 days'),
 CONSTRAINT ck_invitation_accepted CHECK ((status='ACCEPTED') = (accepted_at IS NOT NULL)),
 CONSTRAINT ck_invitation_ended CHECK ((status IN ('EXPIRED','CANCELLED','REVOKED')) = (ended_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_invitation_pending_membership ON invitation(membership_id) WHERE status='PENDING';
CREATE INDEX ix_invitation_reservations ON invitation(expires_at) WHERE status='PENDING' AND reserves_seat;

-- ---------------------------------------------------------------------------
-- Languages (Module 6; OWN-2.3, OWN-2.8, OWN-8.6, OWN-8.8)
-- ---------------------------------------------------------------------------
-- judge0_language_id / judge0_language_name / runtime_version are CONFIGURED values read from GET /languages
-- of the connected Judge0 instance at provisioning; never hard-coded in application code (OWN-2.8).
-- A language cannot be enabled until provisioning has verified it (verified_at).
-- time_multiplier: effective CPU time = Problem base time x multiplier (OWN-8.6). No memory multiplier.
-- starter_template: default starter code per language (OWN-8.8); no per-Problem starter code in v1.
CREATE TABLE supported_language (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 language_key varchar(32) NOT NULL UNIQUE CHECK (language_key ~ '^[a-z][a-z0-9_]*$'),
 judge0_language_id integer NOT NULL CHECK (judge0_language_id>0),
 judge0_language_name varchar(255) NOT NULL,
 judge0_ce_version varchar(32) NOT NULL,
 runtime_version varchar(100) NOT NULL,
 time_multiplier numeric(4,2) NOT NULL CHECK (time_multiplier>0),
 starter_template text NOT NULL CHECK (char_length(starter_template)>=1 AND octet_length(starter_template)<=102400),
 verified_at timestamptz,
 enabled boolean NOT NULL DEFAULT false,
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10
 updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(judge0_ce_version,judge0_language_id),
 CONSTRAINT ck_language_enabled_verified CHECK (NOT enabled OR verified_at IS NOT NULL)
);

-- ---------------------------------------------------------------------------
-- Problems (Module 5)
-- ---------------------------------------------------------------------------
-- Authoring (PROB-D01, OWN-15.8, in the demo): SUPER_ADMIN anywhere; HOD in its College + Department; MANAGER creates and
-- updates only SECTION_ONLY Problems (and their draft test cases and draft audience) whose Sections are all among its
-- active manager_section rows; never DEPT_WIDE. Since OWN-16.40 the Manager also publishes, archives and restores
-- those Problems and may change their published audience within its Sections. Application-enforced in the transaction.
-- Every Problem belongs to a College (OWN-3.6). Base time limit 100..5000 ms (PROB-D11 lower bound,
-- OWN-12.9 maximum 5 s). Effective CPU limit per run = MIN(base x language multiplier, 15 s) (OWN-12.9),
-- pinned on submission_run.effective_time_limit_ms; wall time >= effective CPU limit and within Judge0's
-- MAX_WALL_TIME_LIMIT (default 20 s).
-- contest_reserved (OWN-12.7): while true the Problem's versions are reachable only through the authorised
-- Contest (Module 11, outside the demo slice), never through Practice, Course or Lab; backend-enforced.
-- After the Contest completes the HOD may release it (contest_released_at), reusing the same immutable version.
-- Memory is stored in KB and never exceeds Judge0's default max_memory_limit 256000 KB (OWN-2.7, R-B07).
-- Limits (OWN-8.5): statement <= 64 KiB; <= 10 tags of <= 32 chars.
CREATE TABLE problem (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 department_id uuid NOT NULL, created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 title varchar(255) NOT NULL,
 statement text NOT NULL CHECK (octet_length(statement) BETWEEN 1 AND 65536),
 difficulty difficulty NOT NULL,
 tags text[] NOT NULL DEFAULT '{}' CHECK (dz_tags_valid(tags)),
 time_limit_ms integer NOT NULL DEFAULT 2000 CHECK(time_limit_ms BETWEEN 100 AND 5000),
 memory_limit_kb integer NOT NULL DEFAULT 256000 CHECK(memory_limit_kb BETWEEN 8192 AND 256000),
 allowed_languages text[] NOT NULL, is_public boolean NOT NULL DEFAULT false,
 scope problem_scope NOT NULL, status publish_status NOT NULL DEFAULT 'DRAFT', published_version_id uuid,
 contest_reserved boolean NOT NULL DEFAULT false, contest_released_at timestamptz,
 contest_released_by_user_id uuid REFERENCES app_user(id) ON DELETE RESTRICT,
 import_job_id uuid,                                                       -- OWN-14.1; FK added after problem_import_job
 version integer NOT NULL DEFAULT 1 CHECK (version>0),                     -- OWN-13.10 (draft edits)
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 UNIQUE(id,college_id),
 CHECK(cardinality(allowed_languages)>0),
 CONSTRAINT ck_problem_published_has_version CHECK (status<>'PUBLISHED' OR published_version_id IS NOT NULL),
 CONSTRAINT ck_problem_contest_release CHECK (
  (contest_released_at IS NULL) = (contest_released_by_user_id IS NULL)
  AND (NOT contest_reserved OR contest_released_at IS NULL))
);
CREATE INDEX ix_problem_scope_status ON problem(college_id,department_id,status,difficulty);

-- OWN-3.6: draft SECTION_ONLY audience — one or more Sections of the owning College.
-- No Problem -> Group targeting in v1 (OWN-12.6).
CREATE TABLE problem_section (
 problem_id uuid NOT NULL, college_id uuid NOT NULL, department_id uuid NOT NULL, section_id uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(problem_id,section_id),
 FOREIGN KEY(problem_id,college_id) REFERENCES problem(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(section_id,department_id) REFERENCES section(id,department_id) ON DELETE RESTRICT
);

-- OWN-2.5 / R-B05: draft test cases are stored against the Problem and are freely editable.
-- Order is zero-based and contiguous at publish (EVAL-D11); order_index <= 49 caps the set at 50 (OWN-8.5).
-- The order unique key is DEFERRABLE so PUT /problems/:id/test-cases can reorder atomically.
CREATE TABLE problem_test_case (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_id uuid NOT NULL REFERENCES problem(id) ON DELETE RESTRICT,
 input_text text NOT NULL CHECK (octet_length(input_text)<=1048576),
 expected_output text NOT NULL CHECK (octet_length(expected_output)<=1048576),
 is_hidden boolean NOT NULL DEFAULT false,
 order_index integer NOT NULL CHECK(order_index BETWEEN 0 AND 49),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT uq_problem_test_case_order UNIQUE(problem_id,order_index) DEFERRABLE INITIALLY IMMEDIATE
);

-- Immutable published snapshot (PROB-D17, OWN-2.5). UPDATE/DELETE are blocked by trigger.
CREATE TABLE problem_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_id uuid NOT NULL REFERENCES problem(id) ON DELETE RESTRICT,
 version_number integer NOT NULL CHECK(version_number>0), title varchar(255) NOT NULL,
 statement text NOT NULL CHECK (octet_length(statement) BETWEEN 1 AND 65536),
 difficulty difficulty NOT NULL, tags text[] NOT NULL DEFAULT '{}' CHECK (dz_tags_valid(tags)),
 time_limit_ms integer NOT NULL CHECK(time_limit_ms BETWEEN 100 AND 5000),
 memory_limit_kb integer NOT NULL CHECK(memory_limit_kb BETWEEN 8192 AND 256000),
 allowed_languages text[] NOT NULL, is_public boolean NOT NULL, scope problem_scope NOT NULL,
 published_at timestamptz NOT NULL, created_by_user_id uuid NOT NULL REFERENCES app_user(id),
 created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(problem_id,version_number), UNIQUE(id,problem_id),
 CHECK(cardinality(allowed_languages)>0)
);
ALTER TABLE problem ADD CONSTRAINT fk_problem_published_version
 FOREIGN KEY(published_version_id,id) REFERENCES problem_version(id,problem_id)
 DEFERRABLE INITIALLY DEFERRED;

-- Frozen audience of a published version (copied from problem_section at publish, like test cases).
-- OWN-13.9: each published ProblemVersion freezes its Section audience. An audience-only change on a published
-- Problem automatically inserts a NEW problem_version copying the latest published version's content and test
-- cases unchanged, with the new audience; it never publishes pending draft content edits.
CREATE TABLE problem_version_section (
 problem_version_id uuid NOT NULL, problem_id uuid NOT NULL, college_id uuid NOT NULL,
 department_id uuid NOT NULL, section_id uuid NOT NULL,
 PRIMARY KEY(problem_version_id,section_id),
 FOREIGN KEY(problem_version_id,problem_id) REFERENCES problem_version(id,problem_id) ON DELETE RESTRICT,
 FOREIGN KEY(problem_id,college_id) REFERENCES problem(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(section_id,department_id) REFERENCES section(id,department_id) ON DELETE RESTRICT
);

-- Published test cases: immutable copies inserted only by the publishing transaction (OWN-2.5).
CREATE TABLE test_case (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_version_id uuid NOT NULL REFERENCES problem_version(id) ON DELETE RESTRICT,
 input_text text NOT NULL CHECK (octet_length(input_text)<=1048576),
 expected_output text NOT NULL CHECK (octet_length(expected_output)<=1048576),
 is_hidden boolean NOT NULL DEFAULT false,
 order_index integer NOT NULL CHECK(order_index BETWEEN 0 AND 49), created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(problem_version_id,order_index), UNIQUE(id,problem_version_id)
);

CREATE TRIGGER trg_problem_version_immutable BEFORE UPDATE OR DELETE ON problem_version
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('OWN-2.5/PROB-D17');
CREATE TRIGGER trg_problem_version_section_immutable BEFORE UPDATE OR DELETE ON problem_version_section
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('OWN-2.5/PROB-D17');
CREATE TRIGGER trg_test_case_immutable BEFORE UPDATE OR DELETE ON test_case
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('OWN-2.5');

-- Publish gate, checked at COMMIT of the publishing transaction (deferred constraint trigger):
--  * at least one visible test case (OWN-8.7)
--  * <= 50 cases, order_index contiguous from 0 (OWN-8.5, EVAL-D11)
--  * <= 10 MiB combined input + expected output (OWN-8.5)
--  * SECTION_ONLY has >= 1 frozen Section; DEPT_WIDE has none (OWN-3.6)
CREATE FUNCTION dz_check_problem_version_publishable() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
 v_total integer; v_visible integer; v_max integer; v_bytes bigint; v_sections integer;
BEGIN
 SELECT count(*), count(*) FILTER (WHERE NOT is_hidden), max(order_index),
        coalesce(sum(octet_length(input_text)::bigint + octet_length(expected_output)::bigint), 0)
   INTO v_total, v_visible, v_max, v_bytes
   FROM test_case WHERE problem_version_id = NEW.id;
 IF v_visible < 1 THEN
  RAISE EXCEPTION 'ProblemVersion % needs at least one visible test case (OWN-8.7)', NEW.id;
 END IF;
 IF v_total > 50 OR v_max <> v_total - 1 THEN
  RAISE EXCEPTION 'ProblemVersion % test cases must be <= 50 with contiguous order (OWN-8.5, EVAL-D11)', NEW.id;
 END IF;
 IF v_bytes > 10485760 THEN
  RAISE EXCEPTION 'ProblemVersion % test data exceeds 10 MiB (OWN-8.5)', NEW.id;
 END IF;
 SELECT count(*) INTO v_sections FROM problem_version_section WHERE problem_version_id = NEW.id;
 IF (NEW.scope = 'SECTION_ONLY' AND v_sections < 1) OR (NEW.scope = 'DEPT_WIDE' AND v_sections > 0) THEN
  RAISE EXCEPTION 'ProblemVersion % audience does not match scope % (OWN-3.6)', NEW.id, NEW.scope;
 END IF;
 RETURN NULL;
END
$$;
CREATE CONSTRAINT TRIGGER trg_problem_version_publishable AFTER INSERT ON problem_version
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION dz_check_problem_version_publishable();

-- OWN-14.1 bulk Problem import. One upload = one ZIP of at most 100 MiB (OWN-15.7) (problems.csv or problems.xlsx
-- manifest with a visible-cases column + one folder per Problem of numbered pairs 01.in/01.out, 02.in/02.out..., number =
-- order, optional statement.md), at most 100 Problems. The complete archive and its structure are validated before any
-- Problem is created (OWN-15.7). One College + Department target per job (OWN-15.6). Runs as a background job on the PLATFORM worker (claimed from
-- this table with FOR UPDATE SKIP LOCKED + renewable lease, like submission_queue).
--  * Scope is derived from the authenticated membership, never from the ZIP/spreadsheet: actor_user_id,
--    actor_membership_id and actor_role come from the session (composite FK keeps them consistent).
--    HOD -> its College + Department; MANAGER -> its College + Department, SECTION_ONLY Problems for its assigned
--    Sections only (manager_section); SUPER_ADMIN -> platform authorisation, target College + Department taken from
--    the request and validated. FINANCE_TEAM and STUDENT have no access (actor_role check).
--  * Every row and file is fully validated before anything is created (fields, OWN-8.5/OWN-12.9 limits, enabled
--    languages OWN-2.3, audience/Sections, >= 1 visible case OWN-8.7). Any error -> REJECTED with a row-by-row
--    error report in private storage; nothing is created.
--  * Creation is atomic: one transaction inserts every problem (status DRAFT, created_by_user_id = actor,
--    import_job_id = this job), problem_section and problem_test_case rows and sets COMPLETED. Nothing is
--    published, archived or restored by an import.
--  * Duplicate protection (OWN-14.1, OWN-13.10, OWN-15.6): mandatory Idempotency-Key per actor membership, valid 24 hours
--    (ERR-D25), held in problem_import_idempotency (same key + same file_sha256 within 24 h -> the original job; same key +
--    different file -> 409; after 24 h the key may be reused). The same file content for the same College + Department
--    is rejected with 409 DUPLICATE_IMPORT (referencing the existing job) after a COMPLETED import, and also while one is
--    QUEUED or PROCESSING (uq_problem_import_file_live); after a REJECTED or FAILED job it may be uploaded again.
--  * Job status and error report are readable only by the uploader (actor_user_id), the HOD of (college_id,
--    department_id) and SUPER_ADMIN (OWN-15.6); application-enforced; others get 404.
CREATE TABLE problem_import_job (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 actor_user_id uuid NOT NULL, actor_membership_id uuid NOT NULL,
 actor_role user_role NOT NULL CHECK (actor_role IN ('SUPER_ADMIN','HOD','MANAGER')),
 college_id uuid NOT NULL, department_id uuid NOT NULL,
 idempotency_key varchar(128) NOT NULL CHECK (idempotency_key ~ '^[ -~]{16,128}$'),   -- printable ASCII
 file_sha256 char(64) NOT NULL CHECK (file_sha256 ~ '^[0-9a-f]{64}$'),
 file_size_bytes bigint NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 104857600),   -- <= 100 MiB (OWN-15.7)
 file_object_key varchar(1024) NOT NULL,                                   -- private upload object
 status import_job_status NOT NULL DEFAULT 'QUEUED',
 problem_count integer CHECK (problem_count >= 0),                         -- manifest rows, NULL until parsed
 created_count integer NOT NULL DEFAULT 0 CHECK (created_count >= 0),
 error_count integer NOT NULL DEFAULT 0 CHECK (error_count >= 0),
 error_report_object_key varchar(1024),                                    -- downloadable row-by-row report
 failure_code varchar(100),
 lease_owner varchar(128), lease_expires_at timestamptz,
 attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
 created_at timestamptz NOT NULL DEFAULT now(), started_at timestamptz, completed_at timestamptz,
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(actor_membership_id,actor_user_id,actor_role) REFERENCES membership(id,user_id,role) ON DELETE RESTRICT,
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 UNIQUE(id,college_id),
 CHECK ((status='PROCESSING' AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL) OR status<>'PROCESSING'),
 CONSTRAINT ck_import_terminal_time CHECK ((status IN ('COMPLETED','REJECTED','FAILED')) = (completed_at IS NOT NULL)),
 CONSTRAINT ck_import_atomic CHECK (
  (status='COMPLETED' AND problem_count BETWEEN 1 AND 100 AND created_count=problem_count AND error_count=0)
  OR (status<>'COMPLETED' AND created_count=0)),
 CONSTRAINT ck_import_rejected_report CHECK (status<>'REJECTED' OR (error_count>0 AND error_report_object_key IS NOT NULL)),
 CONSTRAINT ck_import_failed_code CHECK ((status='FAILED') = (failure_code IS NOT NULL))
);
CREATE UNIQUE INDEX uq_problem_import_file_live ON problem_import_job(college_id,department_id,file_sha256)
 WHERE status IN ('QUEUED','PROCESSING','COMPLETED');
CREATE INDEX ix_problem_import_claim ON problem_import_job(created_at,id) WHERE status='QUEUED';
CREATE INDEX ix_problem_import_lease ON problem_import_job(lease_expires_at) WHERE status='PROCESSING';
CREATE INDEX ix_problem_import_actor ON problem_import_job(actor_membership_id,created_at DESC);
CREATE INDEX ix_problem_import_target ON problem_import_job(college_id,department_id,created_at DESC);  -- HOD job list

-- OWN-15.6 / ERR-D25: 24-hour import idempotency, same pattern as submission_idempotency (no permanent key):
--   INSERT ... ON CONFLICT ON CONSTRAINT uq_problem_import_idempotency_scope DO UPDATE
--     SET file_sha256=EXCLUDED.file_sha256, job_id=EXCLUDED.job_id, created_at=now(), expires_at=now()+interval '24 hours'
--     WHERE problem_import_idempotency.expires_at <= now() RETURNING id;
--   row returned -> new/expired key: create the job (same transaction); no row -> live key: same file_sha256 -> return
--   the original job; different file -> 409. Expired rows are purged by housekeeping.
CREATE TABLE problem_import_idempotency (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 actor_membership_id uuid NOT NULL REFERENCES membership(id) ON DELETE RESTRICT,
 idempotency_key varchar(128) NOT NULL CHECK (idempotency_key ~ '^[ -~]{16,128}$'),   -- printable ASCII
 file_sha256 char(64) NOT NULL CHECK (file_sha256 ~ '^[0-9a-f]{64}$'),
 job_id uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NOT NULL DEFAULT now() + interval '24 hours',
 CONSTRAINT uq_problem_import_idempotency_scope UNIQUE(actor_membership_id,idempotency_key),
 CONSTRAINT fk_problem_import_idempotency_job FOREIGN KEY(job_id)
  REFERENCES problem_import_job(id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED,
 CHECK (expires_at > created_at)
);
CREATE INDEX ix_problem_import_idempotency_expiry ON problem_import_idempotency(expires_at);
-- Imported Problems point at their job, in the same College.
ALTER TABLE problem ADD CONSTRAINT fk_problem_import_job
 FOREIGN KEY(import_job_id,college_id) REFERENCES problem_import_job(id,college_id) ON DELETE RESTRICT;

-- ---------------------------------------------------------------------------
-- Submissions (Modules 6/7, Option B)
-- ---------------------------------------------------------------------------
-- college_id + composite FKs: the Student membership, the Problem and the submission are in one College.
-- attempt_number is a sequence, not a quota counter. Owner modules (Lab/Assessment) exclude submissions
-- whose runs ended only in operational failure from attempt limits (OWN-8.3); the demo is PRACTICE only.
-- idempotency_key/request_hash are kept for traceability; replay protection lives in submission_idempotency.
CREATE TABLE code_submission (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL,
 problem_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 student_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT, membership_id uuid NOT NULL,
 context submission_context NOT NULL, context_id uuid, attempt_number integer NOT NULL CHECK(attempt_number>0),
 language_key varchar(32) NOT NULL REFERENCES supported_language(language_key), source_code text NOT NULL,
 idempotency_key varchar(128) NOT NULL, request_hash char(64) NOT NULL,
 submitted_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(problem_version_id,problem_id) REFERENCES problem_version(id,problem_id) ON DELETE RESTRICT,
 FOREIGN KEY(problem_id,college_id) REFERENCES problem(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(membership_id,student_user_id,college_id) REFERENCES membership(id,user_id,college_id) ON DELETE RESTRICT,
 UNIQUE(id,problem_version_id),
 CHECK(char_length(source_code)>=1 AND octet_length(source_code)<=102400),        -- SUBMIT-D08 100 KiB
 CHECK(length(idempotency_key) BETWEEN 16 AND 128),
 CHECK((context='PRACTICE' AND context_id IS NULL) OR (context<>'PRACTICE' AND context_id IS NOT NULL))
);
CREATE UNIQUE INDEX uq_submission_attempt ON code_submission
(student_user_id,problem_id,context,coalesce(context_id,'00000000-0000-0000-0000-000000000000'::uuid),attempt_number);
CREATE INDEX ix_submission_student_problem ON code_submission(student_user_id,problem_id,submitted_at DESC);
CREATE INDEX ix_submission_college_time ON code_submission(college_id,submitted_at DESC);

-- OWN-3.7 / SUBMIT-D10 / ERR-D25: 24-hour idempotency WITHOUT a permanent unique key on code_submission.
-- One row per (Student, context, contextId, key); the row is reusable once expired.
-- Concurrency rule (single statement, READ COMMITTED is sufficient):
--   1. The API generates the new submission UUID first, then runs
--        INSERT INTO submission_idempotency(student_user_id,context,context_id,idempotency_key,request_hash,submission_id)
--        VALUES (...)
--        ON CONFLICT ON CONSTRAINT uq_submission_idempotency_scope DO UPDATE
--          SET request_hash=EXCLUDED.request_hash, submission_id=EXCLUDED.submission_id,
--              created_at=now(), expires_at=now()+interval '24 hours'
--          WHERE submission_idempotency.expires_at <= now()
--        RETURNING id;
--      A concurrent request with the same key blocks on the unique index until the first commits or rolls back.
--   2. A row returned  -> key is new or its previous use expired: create code_submission (same UUID),
--      run 1 and queue row in the same transaction. The deferred FK verifies the submission exists at COMMIT.
--   3. No row returned -> a live (< 24 h) reservation exists and is now locked: SELECT it;
--      same request_hash -> replay the original 202 outcome (no new attempt/run);
--      different request_hash -> HTTP 409. Nothing else is written.
--   A rollback releases the reservation automatically (ERR-D07 pre-commit failure).
--   Expired rows are purged by a housekeeping job; purge is never required for correctness.
CREATE TABLE submission_idempotency (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 student_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 context submission_context NOT NULL, context_id uuid,
 idempotency_key varchar(128) NOT NULL CHECK (idempotency_key ~ '^[ -~]{16,128}$'),   -- printable ASCII
 request_hash char(64) NOT NULL,
 submission_id uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NOT NULL DEFAULT now() + interval '24 hours',
 CONSTRAINT uq_submission_idempotency_scope
  UNIQUE NULLS NOT DISTINCT (student_user_id,context,context_id,idempotency_key),
 CONSTRAINT fk_submission_idempotency_submission FOREIGN KEY(submission_id)
  REFERENCES code_submission(id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED,
 CHECK (expires_at > created_at)
);
CREATE INDEX ix_submission_idempotency_expiry ON submission_idempotency(expires_at);

-- One row per execution generation: INITIAL (run 1), REJUDGE (OWN-2.6) or RECOVERY (OWN-8.3).
-- Final verdict and score live only here. Earlier runs are never overwritten (append-only history).
-- Pinned per run: Judge0 version and language ID, effective time limit (base x multiplier, OWN-8.6) and memory.
-- Timestamps (OWN-8.2): dispatched_at = first handoff to Judge0 (15-minute hard-cap anchor);
-- processing_started_at = first test case seen in Judge0 "Processing". Queue waiting never counts.
-- compile_output: protected copy capped at 64 KiB (EVAL-D25 default); Student view shows <= 16 KiB (OWN-8.1).
-- score_percent: computed from exact counts, stored as the official 2-decimal value (OWN-2.9, OWN-12.11),
-- rounded half up (OWN-13.13): round(100 * passed::numeric / total, 2) in numeric arithmetic, never float.
-- "Stale" (> 5 min unresolved) is computed from these timestamps for display, never stored (OWN-12.12).
CREATE TABLE submission_run (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 run_number integer NOT NULL CHECK(run_number>0), reason run_reason NOT NULL DEFAULT 'INITIAL',
 recovers_run_id uuid,
 processing_status processing_status NOT NULL DEFAULT 'QUEUED',
 final_verdict judge_verdict, score_percent numeric(5,2) CHECK(score_percent BETWEEN 0 AND 100),
 passed_count integer CHECK(passed_count>=0), total_case_count integer CHECK(total_case_count>0),
 max_execution_time_ms integer CHECK(max_execution_time_ms>=0), max_memory_usage_kb integer CHECK(max_memory_usage_kb>=0),
 judge0_ce_version varchar(32) NOT NULL, language_key varchar(32) NOT NULL REFERENCES supported_language(language_key),
 judge0_language_id integer NOT NULL CHECK (judge0_language_id>0),
 runtime_version varchar(100) NOT NULL,
 effective_time_limit_ms integer NOT NULL CHECK (effective_time_limit_ms BETWEEN 1 AND 15000),  -- OWN-12.9 cap 15 s
 memory_limit_kb integer NOT NULL CHECK (memory_limit_kb BETWEEN 8192 AND 256000),
 compile_output text CHECK (compile_output IS NULL OR octet_length(compile_output)<=65536),
 compile_output_truncated boolean NOT NULL DEFAULT false,
 operational_failure operational_failure_kind, failure_code varchar(100),
 dispatched_at timestamptz, processing_started_at timestamptz,
 completed_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(submission_id,problem_version_id) REFERENCES code_submission(id,problem_version_id) ON DELETE RESTRICT,
 UNIQUE(submission_id,run_number), UNIQUE(id,problem_version_id), UNIQUE(id,submission_id),
 -- Completed runs carry the full result; anything else has no verdict and no score.
 CHECK((processing_status='COMPLETED' AND final_verdict IS NOT NULL AND score_percent IS NOT NULL
        AND passed_count IS NOT NULL AND total_case_count IS NOT NULL AND completed_at IS NOT NULL)
    OR (processing_status<>'COMPLETED' AND final_verdict IS NULL AND score_percent IS NULL)),
 -- FAILED means operational failure and only that; it is never Wrong Answer or 0 % (FSM-D06, OWN-8.3).
 CONSTRAINT ck_run_failure_class CHECK ((processing_status='FAILED') = (operational_failure IS NOT NULL)),
 CONSTRAINT ck_run_terminal_time CHECK ((processing_status IN ('QUEUED','RUNNING')) = (completed_at IS NULL)),
 CONSTRAINT ck_run_dispatch_order CHECK (processing_started_at IS NULL
  OR (dispatched_at IS NOT NULL AND processing_started_at >= dispatched_at)),
 CHECK(passed_count IS NULL OR total_case_count IS NULL OR passed_count<=total_case_count),
 CONSTRAINT ck_run_reason_number CHECK ((reason='INITIAL') = (run_number=1)),
 CONSTRAINT ck_run_recovery_link CHECK ((reason='RECOVERY') = (recovers_run_id IS NOT NULL))
);
-- A RECOVERY run recovers one earlier run of the same submission, at most once (OWN-8.3: one automatic
-- recovery, no duplicate recovery). The worker never creates a RECOVERY for a RECOVERY run.
ALTER TABLE submission_run ADD CONSTRAINT fk_run_recovers
 FOREIGN KEY(recovers_run_id,submission_id) REFERENCES submission_run(id,submission_id) ON DELETE RESTRICT;
CREATE UNIQUE INDEX uq_submission_run_recovers ON submission_run(recovers_run_id) WHERE recovers_run_id IS NOT NULL;
-- At most one active run per submission: manual rejudge is rejected (409) while a run or its recovery is
-- QUEUED/RUNNING (OWN-8.3). A RECOVERY run is created QUEUED immediately when the failure is recorded.
CREATE UNIQUE INDEX uq_submission_run_active ON submission_run(submission_id)
 WHERE processing_status IN ('QUEUED','RUNNING');
CREATE INDEX ix_submission_run_parent ON submission_run(submission_id,run_number DESC);
CREATE INDEX ix_submission_run_status ON submission_run(processing_status,created_at);

-- OWN-2.6 / SUBMIT-D20 / EVAL-D07: SUPER_ADMIN rejudge request with mandatory reason. Created in the same
-- transaction as its REJUDGE run (and a fail-closed audit_log row, OWN-3.1). Append-only.
CREATE TABLE rejudge_request (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 submission_id uuid NOT NULL, resulting_run_id uuid NOT NULL UNIQUE,
 requested_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 reason text NOT NULL CHECK (btrim(reason)<>''),
 requested_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(resulting_run_id,submission_id) REFERENCES submission_run(id,submission_id) ON DELETE RESTRICT
);
CREATE INDEX ix_rejudge_request_submission ON rejudge_request(submission_id,requested_at DESC);
CREATE TRIGGER trg_rejudge_request_append_only BEFORE UPDATE OR DELETE ON rejudge_request
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('OWN-2.6');

-- One row per test case execution / Judge0 token. Hidden results and raw output are server-side only.
-- processing_started_at drives the 120-second per-test-case deadline (OWN-8.2).
CREATE TABLE judge_run (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_run_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 test_case_id uuid NOT NULL, testcase_order integer NOT NULL CHECK(testcase_order>=0),
 is_hidden boolean NOT NULL, status judge_run_status NOT NULL DEFAULT 'PENDING',
 judge0_token varchar(255) UNIQUE, judge0_status_id smallint, verdict judge_verdict,
 execution_time_ms integer CHECK(execution_time_ms>=0),
 memory_usage_kb integer CHECK(memory_usage_kb>=0), stdout text, stderr text, safe_error_code varchar(100),
 dispatched_at timestamptz, processing_started_at timestamptz,
 completed_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 judge0_deleted_at timestamptz,                                            -- OWN-13.8 cleanup recorded
 UNIQUE(submission_run_id,test_case_id),
 CHECK (judge0_deleted_at IS NULL OR judge0_token IS NOT NULL),
 FOREIGN KEY(submission_run_id,problem_version_id) REFERENCES submission_run(id,problem_version_id) ON DELETE RESTRICT,
 FOREIGN KEY(test_case_id,problem_version_id) REFERENCES test_case(id,problem_version_id) ON DELETE RESTRICT,
 CHECK (processing_started_at IS NULL OR (dispatched_at IS NOT NULL AND processing_started_at >= dispatched_at))
);
CREATE INDEX ix_judge_run_submission ON judge_run(submission_run_id,testcase_order);
-- OWN-13.8: the Judge0 submission is deleted (authorised DELETE, ENABLE_SUBMISSION_DELETE=true) only after the
-- run's result or operational failure is committed. Fallback cleanup scans tokens of terminal runs
-- (COMPLETED/FAILED) not yet deleted; tokens of QUEUED/RUNNING runs are never deleted.
CREATE INDEX ix_judge_run_cleanup_pending ON judge_run(created_at)
 WHERE judge0_token IS NOT NULL AND judge0_deleted_at IS NULL;

-- Durable PostgreSQL queue (OWN-1.4). college_id must equal code_submission.college_id (same transaction).
-- OWN-12.15: workers dispatch with bounded execution concurrency (configured cap on in-flight Judge0 jobs);
-- a burst is never dispatched all at once. Queue wait, Judge0 time and end-to-end latency are measured apart.
CREATE TABLE submission_queue (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_run_id uuid NOT NULL UNIQUE REFERENCES submission_run(id) ON DELETE RESTRICT,
 college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT, status queue_status NOT NULL DEFAULT 'PENDING',
 available_at timestamptz NOT NULL DEFAULT now(), lease_owner varchar(128), lease_expires_at timestamptz,
 attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), max_attempts integer NOT NULL DEFAULT 3 CHECK(max_attempts BETWEEN 1 AND 10),
 last_error_code varchar(100), created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK((status='PROCESSING' AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL) OR status<>'PROCESSING')
);
-- OWN-3.4 round-robin per College, FIFO inside a College:
--  1. pick the College with claimable work whose submission_queue_college_turn.last_claimed_at is oldest
--     (NULLS FIRST, ties by college_id); Colleges with nothing pending are skipped naturally;
--  2. claim its oldest row: WHERE college_id=$1 AND status IN ('PENDING','RETRY') AND available_at<=now()
--     ORDER BY created_at, id FOR UPDATE SKIP LOCKED LIMIT 1;
--  3. set PROCESSING + 30-second renewable lease, and upsert the College turn row, in the same transaction.
-- Expired leases (PROCESSING, lease_expires_at < now()) are reclaimed via ix_submission_queue_lease.
CREATE INDEX ix_submission_queue_college_fifo ON submission_queue(college_id,created_at,id)
 WHERE status IN ('PENDING','RETRY');
CREATE INDEX ix_submission_queue_lease ON submission_queue(lease_expires_at) WHERE status='PROCESSING';
CREATE TABLE submission_queue_college_turn (
 college_id uuid PRIMARY KEY REFERENCES college(id) ON DELETE RESTRICT,
 last_claimed_at timestamptz NOT NULL
);

-- ---------------------------------------------------------------------------
-- Platform: transactional outbox, audit log, rate limiting
-- ---------------------------------------------------------------------------
-- OWN-2.6 / FSM-D14/D15 / ERR-D13: source mutation and outbox row commit together; dispatcher claims with
-- FOR UPDATE SKIP LOCKED + lease; max 8 attempts with exponential back-off + jitter; then DEAD_LETTER.
-- Payload is ID-only: never source code, Judge0 tokens, hidden test data, passwords or tokens.
CREATE TABLE outbox_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 event_id uuid NOT NULL UNIQUE DEFAULT gen_random_uuid(),
 event_type varchar(100) NOT NULL, schema_version smallint NOT NULL DEFAULT 1 CHECK (schema_version>0),
 aggregate_type varchar(100) NOT NULL, aggregate_id uuid NOT NULL,
 payload jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(payload)='object'),
 payload_hash char(64) NOT NULL,
 correlation_id uuid,
 status outbox_status NOT NULL DEFAULT 'PENDING',
 attempts integer NOT NULL DEFAULT 0 CHECK (attempts>=0),
 max_attempts integer NOT NULL DEFAULT 8 CHECK (max_attempts BETWEEN 1 AND 8),
 available_at timestamptz NOT NULL DEFAULT now(), lease_owner varchar(128), lease_expires_at timestamptz,
 last_error_code varchar(100),
 created_at timestamptz NOT NULL DEFAULT now(), delivered_at timestamptz,
 CHECK ((status='PROCESSING' AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL) OR status<>'PROCESSING'),
 CONSTRAINT ck_outbox_delivered CHECK ((status='DELIVERED') = (delivered_at IS NOT NULL))
);
CREATE INDEX ix_outbox_claim ON outbox_event(available_at,created_at) WHERE status IN ('PENDING','RETRY');
CREATE INDEX ix_outbox_lease ON outbox_event(lease_expires_at) WHERE status='PROCESSING';
CREATE INDEX ix_outbox_aggregate ON outbox_event(aggregate_type,aggregate_id,created_at);
-- Consumer-side duplicate protection: insert (consumer, event_id) in the consumer's own transaction.
-- No FK to outbox_event so delivered events can be archived after 30 days (ERR-D21).
CREATE TABLE outbox_consumer_receipt (
 consumer_name varchar(100) NOT NULL, event_id uuid NOT NULL,
 processed_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(consumer_name,event_id)
);

-- Minimal shared Module 15 AuditLog (OWN-2.6). Canonical field names per AUD-D01 (actorId, targetId,
-- targetType, createdAt, ipAddress, userAgent, action, metadata) + required outcome enum (AUD-D21)
-- + eventId/schemaVersion/correlationId persisted per AUD-D17. No tenantId/subjectId/scope columns
-- (AUD-D17, AUD-QA-100). action carries the event type name (AUD-D12 "action/eventType").
-- actor_id NULL = system actor; anonymous/system actor serialization remains open in Module 15.
-- metadata: allowlisted keys only (AUD-D06); <= 8 KB, read as 8,192 bytes of serialized jsonb (OWN-11.3);
-- oversized payloads are rejected, never truncated. Nesting depth <= 3 is validated by the application.
-- user_agent column keeps the canonical varchar(1000) type with the AUD-D15 500-character limit.
-- Append-only (AUD-D09): UPDATE/DELETE/TRUNCATE blocked by trigger; app role should hold INSERT/SELECT only.
-- Selective fail-closed (OWN-3.1): privileged events insert here in the business transaction.
CREATE TABLE audit_log (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 event_id uuid NOT NULL UNIQUE,                                            -- AUD-D08 idempotency
 action varchar(100) NOT NULL,
 schema_version smallint NOT NULL DEFAULT 1 CHECK (schema_version>0),
 actor_id uuid,
 target_type varchar(100), target_id varchar(255),
 outcome audit_outcome NOT NULL,
 metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
 ip_address varchar(255),
 user_agent varchar(1000),
 correlation_id uuid,
 event_hash char(64) NOT NULL,                                             -- SHA-256 of canonical event (AUD-D08/D09)
 created_at timestamptz NOT NULL DEFAULT now(),
 CONSTRAINT ck_audit_metadata CHECK (jsonb_typeof(metadata)='object' AND octet_length(metadata::text)<=8192),
 CONSTRAINT ck_audit_user_agent CHECK (user_agent IS NULL OR char_length(user_agent)<=500),
 CONSTRAINT ck_audit_target CHECK ((target_type IS NULL) = (target_id IS NULL))
);
CREATE INDEX ix_audit_log_time ON audit_log(created_at DESC,id DESC);
CREATE INDEX ix_audit_log_actor ON audit_log(actor_id,created_at DESC);
CREATE INDEX ix_audit_log_target ON audit_log(target_type,target_id,created_at DESC);
CREATE INDEX ix_audit_log_action ON audit_log(action,created_at DESC);
CREATE TRIGGER trg_audit_log_append_only BEFORE UPDATE OR DELETE ON audit_log
 FOR EACH ROW EXECUTE FUNCTION dz_forbid_mutation('AUD-D09');
CREATE TRIGGER trg_audit_log_no_truncate BEFORE TRUNCATE ON audit_log
 FOR EACH STATEMENT EXECUTE FUNCTION dz_forbid_mutation('AUD-D09');

-- OWN-1.9 / OWN-11.6: PostgreSQL-backed atomic fixed-window rate limiting (Redis deferred).
-- policy_key names a configured policy (limits live in configuration, not here). subject_hash is a SHA-256
-- of the subject (user ID, IP, ...) so no raw IP or identifier is stored. One atomic statement per request:
--   INSERT INTO rate_limit_counter(policy_key,subject_hash,window_start,window_seconds,request_count)
--   VALUES ($1,$2,$3,$4,1)
--   ON CONFLICT (policy_key,subject_hash,window_start)
--   DO UPDATE SET request_count=rate_limit_counter.request_count+1, updated_at=now()
--   RETURNING request_count;
-- count > limit -> HTTP 429 with Retry-After = window end - now. Old windows are purged by window_start.
CREATE TABLE rate_limit_counter (
 policy_key varchar(64) NOT NULL, subject_hash char(64) NOT NULL,
 window_start timestamptz NOT NULL, window_seconds integer NOT NULL CHECK (window_seconds>0),
 request_count integer NOT NULL DEFAULT 0 CHECK (request_count>=0),
 updated_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(policy_key,subject_hash,window_start)
);
CREATE INDEX ix_rate_limit_counter_purge ON rate_limit_counter(window_start);

-- ---------------------------------------------------------------------------
-- Comments
-- ---------------------------------------------------------------------------
COMMENT ON TABLE code_submission IS 'Stable Student attempt/parent; not the aggregate grading result.';
COMMENT ON TABLE submission_run IS 'Each initial execution/rejudge/recovery; authoritative final verdict and score live here.';
COMMENT ON COLUMN submission_run.final_verdict IS 'NULL until completed; operational failure is never Wrong Answer.';
COMMENT ON COLUMN submission_run.score_percent IS 'NULL until completed; official stored 2-decimal value (OWN-2.9, OWN-12.11). Failed/incomplete runs are never zero-score wrong answers.';
COMMENT ON COLUMN submission_run.operational_failure IS 'Set only when processing_status = FAILED (OWN-8.3); never a Student verdict.';
COMMENT ON TABLE judge_run IS 'Per-testcase execution data; hidden results/raw output are server-side only.';
COMMENT ON TABLE submission_queue IS 'Durable PostgreSQL queue intent; job payload is ID-only; round-robin per College (OWN-3.4).';
COMMENT ON TABLE submission_idempotency IS '24-hour idempotency reservation (OWN-3.7); reusable after expiry.';
COMMENT ON TABLE problem_test_case IS 'Draft test cases on the Problem (OWN-2.5); copied to test_case at publish.';
COMMENT ON TABLE test_case IS 'Immutable published test cases of a ProblemVersion (OWN-2.5).';
COMMENT ON TABLE manager_section IS 'HOD-assigned Sections of a Manager membership (OWN-7.11).';
COMMENT ON TABLE invitation IS 'Single-use 7-day activation link with optional Student seat reservation (OWN-2.1, OWN-7.2).';
COMMENT ON TABLE department_seat_allocation IS 'Optional Department seat cap (OWN-7.1).';
COMMENT ON COLUMN supported_language.judge0_language_id IS 'Configured from GET /languages of the connected Judge0 instance (OWN-2.8); seed values are examples to verify.';
COMMENT ON TYPE judge_verdict IS 'MEMORY_LIMIT_EXCEEDED is unused in v1 (OWN-2.10 S7); Judge0 CE has no MLE status.';
COMMENT ON COLUMN problem.contest_reserved IS 'Contest-only visibility until the Contest completes and the HOD releases it (OWN-12.7); backend-enforced.';
COMMENT ON TABLE college_onboarding IS 'SUPER_ADMIN onboarding, review and approval before explicit College creation (ORG-D01-D07/D11, OWN-13.6).';
COMMENT ON TABLE problem_import_job IS 'Background bulk Problem import on the platform worker; DRAFT-only, atomic, <= 100 Problems, ZIP <= 100 MiB; one target; DUPLICATE_IMPORT after success (OWN-14.1, OWN-15.6, OWN-15.7).';
COMMENT ON TABLE problem_import_idempotency IS '24-hour import idempotency key bound to the file hash (OWN-15.6, ERR-D25); reusable after expiry.';
COMMENT ON TABLE mfa_recovery_code IS 'Single-use MFA recovery codes, hash only, 10 per set (OWN-13.20, OWN-15.4).';
COMMENT ON COLUMN app_user.mfa_reset_by_user_id IS 'Another active SUPER_ADMIN who last reset this User''s authenticator access; never the User (OWN-15.4).';
COMMENT ON COLUMN app_user.mfa_enforced IS 'Backend-enforced TOTP MFA; mandatory for SUPER_ADMIN/FINANCE_TEAM before go-live (OWN-13.20).';
COMMENT ON COLUMN subscription.read_only_until IS 'DEMO/TRIAL Subscription read-only window end = ends_at + 30 days; then SUSPENDED; extension moves ends_at (OWN-13.2, OWN-15.1).';
COMMENT ON COLUMN subscription.suspended_at IS 'Set when the Subscription becomes SUSPENDED; College.status is not changed (OWN-15.1).';
COMMENT ON COLUMN judge_run.judge0_deleted_at IS 'Judge0 submission deleted after the result was persisted, or by fallback cleanup (OWN-13.8).';
