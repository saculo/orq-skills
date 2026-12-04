---
name: impl
description: >
  Implementation step. Runs the tasks of an approved SPEC.md wave by wave, one implementer
  subagent per task, then commits each task. In round 2+ it fixes what verify found.
  Loaded by an orq playbook; do not run alone.
disable-model-invocation: true
---

# impl

Input: the approved `SPEC.md` (or `RESEARCH.md` in `bugfix`); in round 2+ also `VERIFY.md`.
Output: code and tests in the workspace, one commit per task.

Follow `../../references/git.md`. Load `principle-smallest-change`, `principle-sequence-verifiable-units`, and
`principle-fix-root-causes`. In round 2+ also load `principle-attack-the-premise`.

## 1. Plan the waves

Read `SPEC.md`: **Tasks** (waves), **Acceptance criteria**, **Behaviors**, **Seams**,
**Design**. Run the waves in order. A wave starts only when the one before it is
committed.

Before a wave, check that no two of its tasks name the same file or module. If two do,
run those two one after the other.

## 2. Start one implementer per task

Start all tasks of the wave at once: one `implementer` subagent per task, in one message.
Each prompt holds **only** what that task needs, copied from `SPEC.md`:

```markdown
Task <W1.2>: <the task block: what, Touches, Serves, Tests>

Acceptance criteria it serves:
<AC lines>

Behaviors to test:
<B lines: given / when / then, level, seam, pattern>

Seams: <the seams these behaviors use>
Design that applies: <the Design lines that shape this task, or "none">

Workspace: <path>. Test command: the test command under `## Checks` in the AGENTS.md
nearest to the files the task changes, run in that folder; or "none configured: find the
test command".
```

Do not add the brief, the research, other tasks, or this conversation. If the task needs
them, the spec is incomplete: that is a gap.

## 3. After the wave

Read each report.

- **Gap** — the implementer needs a decision the spec does not give:
  - reversible and inside the agreed scope (a name, an internal shape, the order of work):
    decide it, add a line to **Impl notes** at the end of `SPEC.md`
    (`<W1.2>: <decision>, because <reason>`), and start that task again with the answer;
  - it changes behavior, scope, or a seam: ask the user (`../../references/messages.md`).
    Work that does not depend on it continues.
- **Blocked:** set STATE `BLOCKED` (`../../references/task-files.md`) with what blocks, what
  you tried, what is done, and a question for the way forward. Stop:

  ```markdown
  **Blocked in wave 2: the payments API rejects test keys**
  - Tried: the sandbox key from .env.example, the staging URL
  - Done: W1.1–W1.3 (wave 1)

  **Q<n> - How do I get past it?** <the options>
  - Recommended: a fake at the PaymentGateway seam - the spec allows it
  ```

- **Outside the task:** a file touched outside the task is allowed only when the report
  says why and it is needed. Otherwise revert that file and start the task again.

Check it yourself; a report is a claim:

1. `git -C <worktree> status --short`: the changed files match the reports.
2. Run the quality gate once for the whole workspace (`verify` step 1). A red test stops
   the wave: send the failing task back to its implementer with the output.
3. Commit **each task separately**, following `../../references/git.md`: stage that task's files by name,
   `feat(<id-or-scope>): <subject>` (or `fix`, `test`, `refactor`), `<W1.2>` in the body.

Then start the next wave.

## 4. Round 2+ (back from verify)

Read the last round of `VERIFY.md`. The work is its failing items: a quality-gate command
that failed, each `NOT VERIFIED` check, each blocking finding.

- Find the cause before you fix (`principle-fix-root-causes`). If the same cause came back
  from the round before, question the approach, not only the code
  (`principle-attack-the-premise`).
- Group the items by the task they belong to. Start one implementer per group, with the
  task block as in step 2 plus the failing items and their evidence. Not the reviewer's
  other findings, not the verifier's reasoning.
- An item that shows the spec itself is wrong is not a fix: ask the user.
- A failing e2e test is fixed in the app, never in the test. E2E tests belong to `verify`.
  If an implementer reports that one is wrong, write it into `VERIFY.md` under the round
  for the verifier to decide next round.
- Commit as in step 3: `fix(<id-or-scope>): <subject>`, the round and items in the body.

## 5. Done

All waves committed and tests green: set STATE (`../../references/task-files.md`) and
continue with `verify`.
