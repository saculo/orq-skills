# Workspace

Read this first. It tells a playbook command how to start a task and how to resume one.
The command takes one argument: `<request or task id>`.

STATE format and task folder: see [task-files.md](task-files.md).
Git steps: see [git.md](git.md). gh steps: see [github.md](github.md).
Gate and message shape: see [messages.md](messages.md).

Every git and gh call runs against the worktree path from STATE.
Use `git -C <worktree>`. Run gh with the worktree as its directory.
Your session cwd can be the home repo.

## 1. What is the argument

- A task id (`T-NNNN`), or a slug that has a STATE file: go to **Resume**.
- Anything else is a request: go to **Start**.

## 2. Start (argument is a request)

1. `$ORQ_STATE` is set: you are in a task already. Do not start a second task.
   Say so and stop.
2. Run `command -v orq`.

### With orq on PATH

Pick the project. Take it from the request. If it is not clear, ask the user, with the
known names. To learn them, run `orq new` with a wrong project name: it fails and lists
the known names. Then run:

```
orq new --project <project> --playbook <this command name> "<request>"
```

The command name is `feature`, `bugfix` or `investigate`.
Pass the output to the user as it is. It prints `<id>  <worktree>`.
If the Herdr space is not open, orq keeps the task and prints the command that opens it later.
Pass that line too.
Then stop. Do no task work in this session.

### Without orq

1. Find the base branch: `base_branch` in `.orqestrai/config.toml`,
   else the origin HEAD branch, else `main`.
2. `git fetch origin <base>`. With no remote, use the local base branch.
3. Make a slug from the request: short, kebab-case.
4. Make the worktree and branch:
   `git worktree add -b orq/<slug> .orqestrai/worktrees/<slug> origin/<base>`
   (`<base>` for a local base).
5. Add `.orqestrai/worktrees/` to `.git/info/exclude`, if it is not there.
6. Write `.orqestrai/tasks/<slug>/STATE` in the worktree. Use the rules in
   [task-files.md](task-files.md): step `new`, status `TODO`, `worktree` = the absolute
   worktree path, `branch: orq/<slug>`, the request after the blank line.
7. Go on as in **Resume**, with the slug as the id. Run the playbook in this session.

## 3. Resume (argument is a task id)

1. Find STATE. Use the first that exists:
   1. `$ORQ_STATE`
   2. `${ORQ_HOME:-~/.orq}/tasks/<id>/STATE`
   3. `.orqestrai/worktrees/<id>/.orqestrai/tasks/<id>/STATE` (a task started without orq)
2. No STATE: tell the user that the task is not found. Stop.
3. Read `worktree`, `branch`, `playbook`, `step` and `status` from STATE.
4. Check the worktree:
   - The worktree path must exist.
   - `git -C <worktree> branch --show-current` must equal `branch`.
   - If a check fails, tell the user what is wrong. Stop. Never work somewhere else.
5. `playbook` is not this command: stop. Name the right command: `/orq:<playbook> <id>`.
6. `status` is `MERGED` or `DROPPED`: say that the task is done. Stop.
7. `step` is `ship` and the status is `WAITING FOR ME`: do the **Merge check**.
8. Else go on from `step`. `new` means the first step of the playbook.
   Read the task files in `.orqestrai/tasks/<id>/` of the worktree first.

### Merge check (at ship)

Read the state of the branch's PR through [github.md](github.md).

- Merged: write status `MERGED` in STATE.
- Closed without a merge: write status `DROPPED` in STATE.
- Open: leave STATE as it is. Tell the user that the PR is still open.

Then stop.

## Never

- Work on the base branch or outside the worktree.
- Merge a PR.
- Read `.env*` or key files.
