# DEZOLVER Agentic Build Plan

**Status:** Working plan, approved in principle by the project owner on 16 November 2026.
**Approach:** Spec-driven development with AI agents. A planner agent produces the build plan from this repository; build agents implement it task by task under human review.

---

## 1. Principle

> The planning agent must only **plan**. It must never have to guess, resolve contradictions or fill gaps in the documents.

AI agents follow documents literally. Where two documents disagree, an agent picks one, or builds both. Where a rule is missing, it invents one, and that guess becomes code. **The documents must be complete and conflict-free before an agent plans from them.**

---

## 2. The four steps

| Step | Who | Output | Exit condition |
|---|---|---|---|
| **1. Make documents build-ready** | Project owner decides; agents help edit | Conflict-free, complete documents | Every item in the [Document Readiness Review](02-DOCUMENT-READINESS-REVIEW.md) is closed or explicitly deferred |
| **2. Planner agent produces the build plan** | Planner agent → **owner approves** | Ordered task list with spec IDs and acceptance tests | Owner has approved the plan; the planner raised no open questions |
| **3. Set up the build agents** | Owner + agent | Agent instruction file and per-task context packs | Instruction file approved; first task's context pack ready |
| **4. Build daily, task by task** | Build agent → tests → **owner reviews** | Working, tested code | Every task merged with passing tests and review |

---

## 3. Step 1: Make the documents build-ready

Tracked in [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md).

Readiness checklist:
- [ ] **Technology and repository decisions made by the owner:** implementation repository, backend framework, ORM, queue, hosting, Judge0 hosting, frontend stack. An agent must not choose these.
- [ ] **Golden-path blockers closed:** Student invitation/activation, demo entitlement, supported language list.
- [ ] **No contradictions** between Architecture, Starter Infrastructure, the Demo Pack, the Product Decision Baseline and the module documents.
- [ ] **Product Decision Baseline applied** to Modules 10–18, the contest sub-documents, QA expected results and cross-module reviews.
- [ ] **Contest ranking and Judge0 suggestions S1–S9 approved or rejected:** [03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md](03-CONTEST-RANKING-AND-JUDGE0-SUGGESTIONS.md).
- [ ] **Document precedence rule written:** which document wins when two disagree.
- [ ] **Demo schema corrected.**
- [ ] **Build inputs present:** UI designs, engineering standards, non-functional targets.
- [ ] **Housekeeping done:** broken links, citation tokens, README claims, counts.

---

## 4. Step 2: Planner agent produces the build plan

**Input:** the build-ready repository plus the precedence rule.

**Required output** for each task:
- a short title and goal
- size: half a day to one day of work
- dependencies on earlier tasks
- the **spec IDs** it implements (e.g. SUBMIT-D05, EVAL-D18, CON-D19)
- the **acceptance tests**: QA IDs from the module QA-TEST-CASES files
- files and areas it will touch

**Task order follows the demo plan** (OWN-16.6; [roadmap §2a](../ARCHITECTURE/10-IMPLEMENTATION-ROADMAP.md#2a-demo-plan-own-166-24-november-2026)). The demo includes all main features:

1. Repository scaffold, CI, database migrations, seed
2. Authentication and sessions (Module 1)
3. Organisation: College, Department, Section, Membership (Module 2)
4. Entitlement for the demo (Module 3, minimal)
5. Problems, versions and test cases (Module 5)
6. Code submission and queue (Module 6)
7. Judge0 worker and evaluation (Modules 6 and 7)
8. Student result views with hidden-case masking (Module 7)
9. Groups (Module 10)
10. Labs and Lab Scoring (Module 8)
11. Assessments (Module 9)
12. Contests, scoring, ranking and leaderboard (Module 11)
13. Certificates (Module 12)
14. Student Analytics (Module 16, definitions OWN-16.15)
15. Demo acceptance: load test (500 active users, 150 simultaneous submissions) and the Demo Pack checklist
16. After the demo: Support Tickets (Module 14) first (OWN-16.8); then Courses and Enrollment (Module 4, OWN-16.24), Notifications (Module 13), PAID billing, production readiness, in the dependency order of the [Implementation Readiness report](../FUNCTIONAL-SPECIFICATION/CROSS-MODULE-REVIEW/IMPLEMENTATION-READINESS.md) (Gates A–E)

Each feature task includes that feature's main audit events (Module 15, OWN-16.17), state rules (Module 17) and failure handling (Module 18).

**Rules for the planner:**
- If a document gap is found, list it as a question. **Do not answer it.**
- Approved Product Decision Baseline entries win over older module text (subject to the precedence rule).

**Owner approval is required before any code is written.**

---

## 5. Step 3: Set up the build agents

### 5.1 Agent instruction file

A file such as `CLAUDE.md`, read by every build agent on every task. It contains:
- the technology stack and versions
- repository structure and coding standards
- the document precedence rule
- security rules that are never broken, for example:
  - never expose hidden test cases, raw Judge0 output or Judge0 tokens to Students
  - always derive tenant and role scope on the server
  - never commit secrets or real student data
  - operational failures are never Wrong Answer or 0
- the definition of done (Section 6.2)
- the stop rule: **if the documents are unclear, stop and ask; never invent behaviour**

### 5.2 Per-task context pack

Build agents do **not** receive every document at once. Too much context lowers accuracy. Each task gets:
- the instruction file
- the task from the approved plan
- only the relevant spec sections, decisions and QA cases

The agent may look up further documents when it needs them.

---

## 6. Step 4: Build daily, task by task

### 6.1 Daily loop

1. The build agent picks the next approved task.
2. It implements the task with tests.
3. **Tests must pass:** unit and integration tests, plus the QA cases named in the task.
4. **Review:** a reviewer agent checks the code against the spec, then the owner reviews. Security, tenant isolation, authorization and Judge0 handling always get a human review.
5. Merge, and mark the task done in the plan.
6. **If a document gap is found:** stop, record the question, let the owner decide, update the document, then continue.

### 6.2 Definition of done (per task)

- [ ] Implements exactly the spec IDs listed in the task, with no invented behaviour
- [ ] All named QA cases are automated and passing
- [ ] No hidden-data leak in any Student-facing response, log or error
- [ ] Database changes are migrations, not manual edits
- [ ] Reviewed and merged
- [ ] Plan updated; any document change recorded

### 6.3 Keeping documents and code in sync

- When a decision changes during the build, update the **Product Decision Baseline first**, then the module documents, then the code.
- The documents remain the source of truth. Code that disagrees with an approved document is a bug.

---

## 7. Roles

| Role | Responsibility |
|---|---|
| Project owner | Makes decisions, approves the plan, reviews code, owns the precedence rule |
| Planner agent | Reads documents, produces the ordered task plan, raises questions |
| Build agent | Implements one task at a time with tests |
| Reviewer agent | Checks code against specs and security rules before human review |

---

## 8. Current position

**Step 1 is in progress.** See [02-DOCUMENT-READINESS-REVIEW.md](02-DOCUMENT-READINESS-REVIEW.md) for the open items.
