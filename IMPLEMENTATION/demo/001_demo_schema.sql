-- DEZOLVER runnable demo schema — PostgreSQL 15+
-- Apply to an empty demo database. Production migration is separate.
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TYPE user_role AS ENUM ('SUPER_ADMIN','FINANCE_TEAM','HOD','MANAGER','STUDENT');
CREATE TYPE user_status AS ENUM ('INVITED','ACTIVE','SUSPENDED','DEACTIVATED','ARCHIVED');
CREATE TYPE membership_status AS ENUM ('PENDING','ACTIVE','SUSPENDED','ENDED');
CREATE TYPE org_status AS ENUM ('ACTIVE','SUSPENDED','DEACTIVATED','ARCHIVED');
CREATE TYPE subscription_status AS ENUM ('PENDING','ACTIVE','GRACE_PERIOD','SUSPENDED','CANCELLED');
CREATE TYPE publish_status AS ENUM ('DRAFT','PUBLISHED','ARCHIVED');
CREATE TYPE difficulty AS ENUM ('EASY','MEDIUM','HARD');
CREATE TYPE problem_scope AS ENUM ('DEPT_WIDE','SECTION_ONLY','GLOBAL');
CREATE TYPE submission_context AS ENUM ('PRACTICE','COURSE','LAB','ASSESSMENT','CONTEST');
CREATE TYPE processing_status AS ENUM ('QUEUED','RUNNING','COMPLETED','FAILED','CANCELLED');
CREATE TYPE judge_verdict AS ENUM ('ACCEPTED','WRONG_ANSWER','TIME_LIMIT_EXCEEDED','MEMORY_LIMIT_EXCEEDED','RUNTIME_ERROR','COMPILATION_ERROR');
CREATE TYPE run_reason AS ENUM ('INITIAL','REJUDGE');
CREATE TYPE queue_status AS ENUM ('PENDING','PROCESSING','RETRY','COMPLETED','DEAD_LETTER');
CREATE TYPE judge_run_status AS ENUM ('PENDING','SUBMITTED','COMPLETED','ERROR');

CREATE TABLE college (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name varchar(255) NOT NULL,
 domain varchar(255), status org_status NOT NULL DEFAULT 'ACTIVE',
 timezone varchar(64) NOT NULL DEFAULT 'Asia/Kolkata',
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX uq_college_domain ON college(lower(domain)) WHERE domain IS NOT NULL;
CREATE TABLE department (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 name varchar(255) NOT NULL, code varchar(50) NOT NULL, status org_status NOT NULL DEFAULT 'ACTIVE',
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id, college_id)
);
CREATE UNIQUE INDEX uq_department_name ON department(college_id,lower(name));
CREATE UNIQUE INDEX uq_department_code ON department(college_id,upper(code));
CREATE TABLE section (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department_id uuid NOT NULL REFERENCES department(id) ON DELETE RESTRICT,
 name varchar(255) NOT NULL, code varchar(50) NOT NULL, status org_status NOT NULL DEFAULT 'ACTIVE',
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(id, department_id)
);
CREATE UNIQUE INDEX uq_section_name ON section(department_id,lower(name));
CREATE UNIQUE INDEX uq_section_code ON section(department_id,upper(code));

CREATE TABLE app_user (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email varchar(255) NOT NULL,
 password_hash varchar(255) NOT NULL, full_name varchar(255) NOT NULL, phone varchar(30),
 status user_status NOT NULL DEFAULT 'INVITED', email_verified_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX uq_user_email_normalized ON app_user(lower(btrim(email)));
CREATE TABLE membership (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 role user_role NOT NULL, college_id uuid REFERENCES college(id) ON DELETE RESTRICT,
 department_id uuid, section_id uuid, academic_batch varchar(32),
 status membership_status NOT NULL DEFAULT 'ACTIVE', is_primary boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 FOREIGN KEY(section_id,department_id) REFERENCES section(id,department_id) ON DELETE RESTRICT,
 CHECK (
  (role='SUPER_ADMIN' AND college_id IS NULL AND department_id IS NULL AND section_id IS NULL) OR
  (role='FINANCE_TEAM' AND college_id IS NOT NULL AND department_id IS NULL AND section_id IS NULL) OR
  (role='HOD' AND college_id IS NOT NULL AND department_id IS NOT NULL AND section_id IS NULL) OR
  (role IN ('MANAGER','STUDENT') AND college_id IS NOT NULL AND department_id IS NOT NULL AND section_id IS NOT NULL)
 )
);
CREATE INDEX ix_membership_user_status ON membership(user_id,status);
CREATE INDEX ix_membership_scope ON membership(college_id,department_id,section_id,role) WHERE status='ACTIVE';
CREATE UNIQUE INDEX uq_membership_primary ON membership(user_id) WHERE is_primary AND status='ACTIVE';

CREATE TABLE refresh_session (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 membership_id uuid REFERENCES membership(id) ON DELETE RESTRICT, token_hash varchar(255) NOT NULL UNIQUE,
 family_id uuid NOT NULL DEFAULT gen_random_uuid(), rotated_from_id uuid REFERENCES refresh_session(id),
 expires_at timestamptz NOT NULL, revoked_at timestamptz, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_refresh_active ON refresh_session(user_id,expires_at) WHERE revoked_at IS NULL;
CREATE TABLE plan (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(40) NOT NULL UNIQUE,
 name varchar(120) NOT NULL, status publish_status NOT NULL DEFAULT 'PUBLISHED',
 included_seats integer NOT NULL CHECK(included_seats>=0), created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE subscription (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 plan_id uuid NOT NULL REFERENCES plan(id) ON DELETE RESTRICT, status subscription_status NOT NULL,
 starts_at timestamptz NOT NULL, ends_at timestamptz, seat_limit integer NOT NULL CHECK(seat_limit>=0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK(ends_at IS NULL OR ends_at>starts_at)
);
CREATE UNIQUE INDEX uq_active_subscription ON subscription(college_id) WHERE status='ACTIVE';

CREATE TABLE supported_language (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), language_key varchar(32) NOT NULL UNIQUE,
 judge0_language_id integer NOT NULL, judge0_ce_version varchar(32) NOT NULL,
 runtime_version varchar(100) NOT NULL, default_time_limit_ms integer NOT NULL DEFAULT 2000,
 default_memory_limit_mb integer NOT NULL DEFAULT 256, enabled boolean NOT NULL DEFAULT true,
 UNIQUE(judge0_ce_version,judge0_language_id),
 CHECK(default_time_limit_ms BETWEEN 100 AND 60000),
 CHECK(default_memory_limit_mb BETWEEN 8 AND 512)
);
CREATE TABLE problem (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT,
 department_id uuid NOT NULL, created_by_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 title varchar(255) NOT NULL, statement text NOT NULL, difficulty difficulty NOT NULL,
 tags text[] NOT NULL DEFAULT '{}', academic_batch varchar(32),
 time_limit_ms integer NOT NULL DEFAULT 2000 CHECK(time_limit_ms BETWEEN 100 AND 60000),
 memory_limit_mb integer NOT NULL DEFAULT 256 CHECK(memory_limit_mb BETWEEN 8 AND 512),
 allowed_languages text[] NOT NULL, is_public boolean NOT NULL DEFAULT false,
 scope problem_scope NOT NULL, status publish_status NOT NULL DEFAULT 'DRAFT', published_version_id uuid,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(department_id,college_id) REFERENCES department(id,college_id) ON DELETE RESTRICT,
 CHECK(cardinality(allowed_languages)>0)
);
CREATE INDEX ix_problem_scope_status ON problem(college_id,department_id,status,difficulty);
CREATE TABLE problem_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_id uuid NOT NULL REFERENCES problem(id) ON DELETE RESTRICT,
 version_number integer NOT NULL CHECK(version_number>0), title varchar(255) NOT NULL, statement text NOT NULL,
 difficulty difficulty NOT NULL, tags text[] NOT NULL DEFAULT '{}', academic_batch varchar(32),
 time_limit_ms integer NOT NULL CHECK(time_limit_ms BETWEEN 100 AND 60000),
 memory_limit_mb integer NOT NULL CHECK(memory_limit_mb BETWEEN 8 AND 512),
 allowed_languages text[] NOT NULL, is_public boolean NOT NULL, scope problem_scope NOT NULL,
 published_at timestamptz NOT NULL, created_by_user_id uuid NOT NULL REFERENCES app_user(id),
 created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(problem_id,version_number), UNIQUE(id,problem_id),
 CHECK(cardinality(allowed_languages)>0)
);
ALTER TABLE problem ADD CONSTRAINT fk_problem_published_version
 FOREIGN KEY(published_version_id,id) REFERENCES problem_version(id,problem_id)
 DEFERRABLE INITIALLY DEFERRED;
CREATE TABLE test_case (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_version_id uuid NOT NULL REFERENCES problem_version(id) ON DELETE RESTRICT,
 input_text text NOT NULL, expected_output text NOT NULL, is_hidden boolean NOT NULL DEFAULT false,
 order_index integer NOT NULL CHECK(order_index>=0), created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(problem_version_id,order_index), UNIQUE(id,problem_version_id)
);

CREATE TABLE code_submission (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), problem_id uuid NOT NULL REFERENCES problem(id) ON DELETE RESTRICT,
 problem_version_id uuid NOT NULL, student_user_id uuid NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT,
 membership_id uuid NOT NULL REFERENCES membership(id) ON DELETE RESTRICT,
 context submission_context NOT NULL, context_id uuid, attempt_number integer NOT NULL CHECK(attempt_number>0),
 language_key varchar(32) NOT NULL REFERENCES supported_language(language_key), source_code text NOT NULL,
 idempotency_key varchar(128) NOT NULL, request_hash char(64) NOT NULL,
 submitted_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(problem_version_id,problem_id) REFERENCES problem_version(id,problem_id) ON DELETE RESTRICT,
 UNIQUE(id,problem_version_id),
 CHECK(length(source_code) BETWEEN 1 AND 102400),
 CHECK(length(idempotency_key) BETWEEN 16 AND 128),
 CHECK((context='PRACTICE' AND context_id IS NULL) OR (context<>'PRACTICE' AND context_id IS NOT NULL))
);
CREATE UNIQUE INDEX uq_submission_idempotency ON code_submission
(student_user_id,context,coalesce(context_id,'00000000-0000-0000-0000-000000000000'::uuid),idempotency_key);
CREATE UNIQUE INDEX uq_submission_attempt ON code_submission
(student_user_id,problem_id,context,coalesce(context_id,'00000000-0000-0000-0000-000000000000'::uuid),attempt_number);
CREATE INDEX ix_submission_student_problem ON code_submission(student_user_id,problem_id,submitted_at DESC);

CREATE TABLE submission_run (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 run_number integer NOT NULL CHECK(run_number>0), reason run_reason NOT NULL DEFAULT 'INITIAL',
 processing_status processing_status NOT NULL DEFAULT 'QUEUED',
 final_verdict judge_verdict, score_percent numeric(5,2) CHECK(score_percent BETWEEN 0 AND 100),
 passed_count integer CHECK(passed_count>=0), total_case_count integer CHECK(total_case_count>0),
 max_execution_time_ms integer CHECK(max_execution_time_ms>=0), max_memory_usage_kb integer CHECK(max_memory_usage_kb>=0),
 judge0_ce_version varchar(32) NOT NULL, language_key varchar(32) NOT NULL REFERENCES supported_language(language_key),
 runtime_version varchar(100) NOT NULL, failure_code varchar(100), started_at timestamptz,
 completed_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(submission_id,problem_version_id) REFERENCES code_submission(id,problem_version_id) ON DELETE RESTRICT,
 UNIQUE(submission_id,run_number), UNIQUE(id,problem_version_id),
 CHECK((processing_status='COMPLETED' AND final_verdict IS NOT NULL AND score_percent IS NOT NULL AND completed_at IS NOT NULL)
    OR (processing_status<>'COMPLETED' AND final_verdict IS NULL AND score_percent IS NULL)),
 CHECK(passed_count IS NULL OR total_case_count IS NULL OR passed_count<=total_case_count),
 CHECK(reason<>'REJUDGE' OR run_number>1)
);
CREATE INDEX ix_submission_run_parent ON submission_run(submission_id,run_number DESC);
CREATE INDEX ix_submission_run_status ON submission_run(processing_status,created_at);

CREATE TABLE judge_run (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_run_id uuid NOT NULL, problem_version_id uuid NOT NULL,
 test_case_id uuid NOT NULL, testcase_order integer NOT NULL CHECK(testcase_order>=0),
 is_hidden boolean NOT NULL, status judge_run_status NOT NULL DEFAULT 'PENDING',
 judge0_token varchar(255) UNIQUE, verdict judge_verdict, execution_time_ms integer CHECK(execution_time_ms>=0),
 memory_usage_kb integer CHECK(memory_usage_kb>=0), stdout text, stderr text, safe_error_code varchar(100),
 completed_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(submission_run_id,test_case_id),
 FOREIGN KEY(submission_run_id,problem_version_id) REFERENCES submission_run(id,problem_version_id) ON DELETE RESTRICT,
 FOREIGN KEY(test_case_id,problem_version_id) REFERENCES test_case(id,problem_version_id) ON DELETE RESTRICT
);
CREATE INDEX ix_judge_run_submission ON judge_run(submission_run_id,testcase_order);

CREATE TABLE submission_queue (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), submission_run_id uuid NOT NULL UNIQUE REFERENCES submission_run(id) ON DELETE RESTRICT,
 college_id uuid NOT NULL REFERENCES college(id) ON DELETE RESTRICT, status queue_status NOT NULL DEFAULT 'PENDING',
 available_at timestamptz NOT NULL DEFAULT now(), lease_owner varchar(128), lease_expires_at timestamptz,
 attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), max_attempts integer NOT NULL DEFAULT 3 CHECK(max_attempts BETWEEN 1 AND 10),
 last_error_code varchar(100), created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK((status='PROCESSING' AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL) OR status<>'PROCESSING')
);
CREATE INDEX ix_submission_queue_claim ON submission_queue(status,available_at,college_id,created_at)
 WHERE status IN ('PENDING','RETRY','PROCESSING');

COMMENT ON TABLE code_submission IS 'Stable Student attempt/parent; not the aggregate grading result.';
COMMENT ON TABLE submission_run IS 'Each initial execution/rejudge; authoritative final verdict and score live here.';
COMMENT ON COLUMN submission_run.final_verdict IS 'NULL until completed; operational failure is never Wrong Answer.';
COMMENT ON COLUMN submission_run.score_percent IS 'NULL until completed; failed/incomplete runs are never zero-score wrong answers.';
COMMENT ON TABLE judge_run IS 'Per-testcase execution data; hidden results/raw output are server-side only.';
COMMENT ON TABLE submission_queue IS 'Durable PostgreSQL queue intent; job payload is ID-only.';
