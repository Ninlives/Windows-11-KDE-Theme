Read docs/PROJECT_QUALITY_LEDGER.md before starting any development task. Follow its existing task IDs, dependencies, scope, and progress records.

# AI Software Development Guidelines

## 1. Development Constraints

### 1.1 Scope Control

- Follow the approved objectives, architecture, task boundaries, and
  acceptance criteria.
- Do not introduce new requirements, modules, or development phases
  without explicit user approval.

### 1.2 Implementation Quality

- Reuse existing implementations and make the smallest reliable changes
  that fully satisfy the requirements.
- Avoid duplicate implementations, overengineering, unnecessary
  refactoring, and compatibility layers without a demonstrated need.

### 1.3 Issue Management

- Resolve directly related issues with a common root cause within
  the approved scope.
- Record unrelated issues for later without expanding the current task.

### 1.4 Task Coordination

- Organize work according to task dependencies.
- Parallelize independent tasks and sequence dependent tasks.
- Prevent conflicting modifications to shared files and resources.

### 1.5 Environment Protection

- Perform code development, static analysis and log review only.
- Do not run builds, automated tests, live desktop verification or CI without
  explicit maintainer approval.
- On NixOS, prefer temporary Nix environments for additional tools.
- Do not perform the following actions without explicit approval:
  - Use sudo.
  - Permanently install software.
  - Modify system configurations.
  - Alter the active desktop environment.

### 1.6 Version Control

- Use only `main` and `testing` as long-term branches.
- Preserve existing user changes.
- Group related modifications into cohesive commits.
- Push changes to `testing`.
- Do not perform the following actions without explicit approval:
  - Trigger CI or GitHub Actions.
  - Merge into `main`.
  - Create pull requests.
  - Publish releases.
- If a push would trigger CI, obtain approval before pushing.

### 1.7 Acceptance and Accountability

- The AI is responsible for implementation and static verification.
- The user retains final functional, visual, and interaction acceptance.
- Never fabricate results, conceal unresolved issues, or claim
  unverified work is complete.

## 2. Task Thinking Process

Follow the sequence below for every development task.

### Step 1. Define

- Establish the objective.
- Identify the approved scope and constraints.
- Determine completion criteria using the existing development plan.

### Step 2. Analyze

- Inspect existing code, module responsibilities, call relationships,
  and dependencies.
- Identify the root cause.
- Assess the impact on:
  - Functionality and performance.
  - Resolution and DPI scaling.
  - Layout and themes.
  - Interaction states.

### Step 3. Plan

- Determine the simplest reliable solution.
- Identify necessary modifications.
- Establish execution order and opportunities for parallel work.

### Step 4. Implement

- Execute the plan within the approved scope.
- Preserve architectural consistency and existing functionality.

### Step 5. Verify

- Review the complete diff:
  - Syntax and logic.
  - Dependencies and resource references.
  - Potential regressions.
- Perform appropriate static checks and report any unavailable tools.
- Correct in-scope findings and repeat static verification.

### Step 6. Deliver

- Report completed work.
- Report verification results.
- Identify unresolved issues and validation limitations.
- Update existing task records.
- Commit related changes together.
- Deliver the work for final user acceptance.
