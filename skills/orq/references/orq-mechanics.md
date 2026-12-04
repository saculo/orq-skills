# orq CLI, git, and GitHub mechanics

The `orq` CLI and server handle only mechanics: database state, task file templates, git
worktrees, and GitHub PR links. Playbooks and skills own all reasoning and workflow logic.

## Tracked mode vs standalone mode

| Mechanic | Tracked mode (`$ORQ_TASK` set or task id given) | Standalone mode (prompt only) |
|----------|-------------------------------------------------|-------------------------------|
| Read task state | `orq show <id>` | Read chat prompt and `.orqestrai/tasks/<slug>/` if present |
| Verify workspace | `git rev-parse --show-toplevel` must equal `orq show` worktree; `echo $ORQ_TASK` must print `<id>` | Must not be on the base branch when writing code; create a branch (`git` skill) |
| Task folder | `.orqestrai/tasks/<id>/` | `.orqestrai/tasks/<slug>/` (only for playbooks that write task files) |
| Create task file | `orq create-artifact <id> <NAME>` (`RESEARCH`, `BRIEF`, `SPEC`, `VERIFY`, `LEARN`, `PR`) | Write `.orqestrai/tasks/<slug>/<NAME>.md` directly with frontmatter `status:` |
| Step started | `orq set-state <id> <step> "IN PROGRESS"` | Note in chat / task file frontmatter |
| Record playbook | `orq set-state <id> <step> "IN PROGRESS" --playbook <name>` | Note in task file frontmatter |
| Waiting for user | `orq set-state <id> <step> "WAITING FOR ME" --note "<full message>"` | Output the message in chat and end your turn |
| Blocked | `orq set-state <id> <step> BLOCKED --note "<full message>"` | Output the blocked message in chat and end your turn |
| User answered | `orq set-state <id> <step> "IN PROGRESS"` | Continue the step |
| Dropped task | `orq set-state <id> triage DROPPED --note "<reason>"` | Stop and report the drop reason |
| Open PR | `gh pr create --base <base> --title "<title>" --body-file <PR.md>` | Same (`gh pr create`) |
| Merge status | `orq show` / `orq ls` reads GitHub and sets `MERGED` | User merges PR on GitHub |

## Tracked mode startup checks

Run at the start of every tracked session (including after a restart):

1. Run `orq show <id>`. It gives the step, status, playbook (`type`), and worktree path.
2. Check that `git rev-parse --show-toplevel` equals that worktree path. If it does not,
   stop and tell the user. Never work in another checkout.
3. Check that `echo $ORQ_TASK` prints `<id>`. If it does not, guard hooks are off: tell the
   user to restart with `orq resume <id>`.
4. Read the files in `.orqestrai/tasks/<id>/`. The `status:` line in each file's
   frontmatter and `orq show` together tell you where the task is.

## Standalone branch setup

In standalone mode, before writing any files for `feature` or `bugfix`:

1. Check the current branch (`git branch --show-current`).
2. If on the base branch (`main` / `master`), create a new branch from the latest base
   branch: `git checkout -b orq/<slug>`.
3. Never commit to the base branch.

## Commit and PR rules

- Follow the `git` skill for all staging, commit messages, rebasing, and pushing.
- Never merge a PR, approve a PR, push to the base branch, or set `MERGED` yourself.
- Never run `orq clean`; the user runs it after merge.
