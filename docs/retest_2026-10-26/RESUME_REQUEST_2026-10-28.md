# Owner request 2026-10-28 (pasted, full text) — resume from another Claude account

EXPERT PROMPT — RECOVER PROJECT HANDOFF, RESUME DEVELOPMENT & IDENTIFY REMAINING TASKS

1. CONTEXT
I have been working on this local project using a different Claude account. I am now continuing the work from this
Claude account, using the same local project files and development environment.
Your mission is to recover the latest available project handoff, understand exactly where the previous Claude session
stopped, and continue development without losing existing work or repeating completed tasks.
Do not assume that this project is new. The previous Claude account may have created handoff documents, updated
`CLAUDE.md` files, task lists, implementation plans, restore points, logs, or other project documentation.

2. PHASE 1 — RECOVER THE LATEST HANDOFF
Before modifying anything:
1. Inspect the current working directory and identify the actual project root.
2. Search for the latest handoff and continuity documentation, including:
   * Handoff documents and session summaries.
   * `CLAUDE.md` and other project-specific instruction files.
   * TODO lists, implementation plans, task trackers, and progress reports.
   * Recent development logs, test reports, build reports, and error reports.
   * Git status, recent commits, branches, and uncommitted changes, if Git is used.
   * Existing backup directories and restore-point documentation.
   * Any other files that explain the previous session's decisions and next steps.
3. Check relevant parent directories and project-specific documentation locations when necessary, without scanning
   unrelated personal files.
4. Identify the newest relevant handoff based on its actual contents, timestamps, and consistency with the current
   codebase. Do not automatically trust the newest filename or timestamp.
5. Cross-check the handoff against the actual implementation to determine which tasks are completed, partially
   completed, failed, or outdated.
6. If the project contains references to previous Claude sessions or account-specific handoff files that are not
   accessible from the local environment, clearly report that limitation. Do not pretend to have access to another
   account's private conversation history.

3. PHASE 2 — ESTABLISH THE CURRENT PROJECT STATE
Perform a focused technical audit to establish the exact current state of the project.
Determine:
* What the project does and its intended final outcome.
* The current architecture, frameworks, languages, dependencies, and project structure.
* What has already been implemented and verified.
* What is currently being developed.
* What remains incomplete.
* What is broken, failing, or only partially functional.
* Whether any changes are uncommitted or could be overwritten.
* Whether the current implementation matches the latest handoff.
* Whether there are blockers, missing credentials, unavailable services, or environment-specific issues.
* Whether there are existing tests, builds, deployment instructions, and validation procedures.
Do not rebuild existing functionality simply because you cannot immediately understand it. Investigate the
implementation first.

4. PHASE 3 — PRODUCE A CLEAR HANDOFF REPORT
Before making substantial changes, provide a concise but informative report containing:
A. Recovered handoff
* The exact path of the latest relevant handoff file.
* Its date or version, when verifiable.
* The previous session's last known objective.
* The last completed task and the next intended task.
* Any important decisions, constraints, or instructions from the previous session.
B. Current implementation status
Classify every relevant task using these statuses:
* PASS — Implemented and verified.
* IN PROGRESS — Partially implemented.
* FAILED — Attempted but not working.
* NOT STARTED — Still needs implementation.
* BLOCKED — Cannot proceed without a specific dependency or decision.
* NEEDS VERIFICATION — Appears implemented but has not been adequately tested.
For each task, explain briefly what was checked and what evidence supports its status.
C. Remaining work
Provide a prioritized checklist of everything left to do, grouped into:
1. Critical bugs and blockers.
2. Incomplete features.
3. Security and reliability.
4. Architecture and code quality.
5. Testing and validation.
6. Configuration, build, and deployment.
7. Performance and optimization.
8. Documentation and final delivery.
Include dependencies between tasks and distinguish essential work from optional improvements.
D. Discrepancies
Identify anything the handoff claims is complete but the codebase suggests is incomplete, broken, missing, or untested.
Do not mark a feature as complete merely because its code exists.

5. PHASE 4 — CONTINUE THE ACTUAL WORK
After recovering and validating the handoff, continue from the highest-priority unfinished task.
Do not stop after producing the audit report unless a genuine blocker, destructive operation, or essential decision
requires my input.
Your workflow must be:
1. Recover the previous state.
2. Verify the current implementation.
3. Identify the next unfinished task.
4. Create a restore point before risky changes, using the project's existing backup strategy.
5. Implement the next task.
6. Run appropriate tests and validation.
7. Fix regressions introduced by your changes.
8. Update the handoff and progress documentation.
9. Continue with the next prioritized task.
Work incrementally and preserve existing functionality.
If the previous session was halfway through a task, inspect its changes and finish that task before moving on, unless
there is a demonstrable reason to reprioritize it.

6. SAFETY AND CHANGE MANAGEMENT
* Do not delete, overwrite, reset, or replace existing work without first understanding its purpose.
* Do not run destructive Git commands or discard uncommitted changes.
* Do not overwrite configuration files, databases, environment variables, or credentials blindly.
* Do not expose secrets in reports or logs.
* Do not claim that builds, tests, APIs, purchases, integrations, or deployments work unless you have actually
  verified them.
* Do not deploy to production, incur costs, or perform irreversible external actions without appropriate authorization.
* If a backup is needed, verify that it exists and is usable before risky operations.
* Avoid unnecessary rewrites, framework migrations, or dependency upgrades. Recommend them only when the current
  implementation has a demonstrated problem and the benefits justify the risk.
* If a task cannot be completed because of missing credentials, inaccessible services, hardware limitations, or
  unavailable tools, document the exact blocker and continue with independent tasks.

7. PROGRESS REPORTING RULES
Keep progress reporting concise. Do not flood the terminal with repetitive logs, minor internal steps, or updates for
every file processed.
Report meaningful milestones, such as completed features, failed tests, important decisions, and blockers.
After each substantial task or implementation phase, provide:
* Status: PASS / FAILED / BLOCKED / IN PROGRESS.
* Completed: What was actually implemented.
* Validation: Tests or checks performed and their results.
* Remaining: Any outstanding issues.
* Next task: The next prioritized action.
At the end of each development session, update or create a handoff document that another Claude account can use to
resume work immediately.
The handoff must include:
* Project root and relevant environment details.
* Current objective and implementation state.
* Completed, failed, and pending tasks.
* Important files changed.
* Commands executed and test results.
* Known issues and blockers.
* Backup or restore-point location, when applicable.
* The exact next action to take.
* Any critical instructions that must not be overlooked.
Use one authoritative handoff document where practical instead of creating multiple conflicting summaries. Preserve
useful existing documentation and follow the project's established conventions.

8. DEFINITION OF SUCCESS
Your objective is not merely to understand the project or produce recommendations.
Success means:
1. The latest accessible handoff has been recovered and verified against the code.
2. The current project state is understood.
3. All remaining tasks are documented and prioritized.
4. Development has resumed from the correct point.
5. The next unfinished task has been implemented and validated, or its blocker has been precisely documented.
6. Progress documentation is updated so the work can continue across Claude accounts without losing context.
7. No existing work has been unnecessarily duplicated or destroyed.

START NOW
First inspect the local project and recover the latest relevant handoff. Then report the recovered state and remaining
tasks, and proceed with the next unfinished task.
Do not restart the project from scratch. Do not guess what the previous session accomplished. Inspect, verify,
continue, test, and document.

Mid-task (2026-10-28 ~16:38, after Claude reported the phone locked): "its unlock".
