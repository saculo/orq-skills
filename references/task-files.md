# Task files

Each task has a folder of files. The files and the STATE file tell where the task is.
After a restart, read them to find the step you were in.

## The task folder

The folder is in the worktree: `.orqestrai/tasks/<id>/`. `<id>` is the task id, or the slug
when there is no id. The files go in the PR.

| File | Written by step | Notes |
|------|-----------------|-------|
| `BRIEF.md` | triage | The agreed request. |
| `RESEARCH.md` | triage | Facts about the code, found without the request. |
| `SPEC.md` | plan | Criteria, behaviors, design, tasks. |
| `VERIFY.md` and `evidence/` | verify | One section per round. Proof files go in `evidence/`. |
| `LEARN.md` | learn | Proposals, already applied in the branch. |
| `PR.md` | ship | The PR body. |
| `REPORT` | research | Written to `docs/research/<topic>.md`, not to the task folder. |

The request is only in STATE. No other file holds it.

## Create a file

1. Copy the template from `templates/<NAME>.md` (for example `templates/BRIEF.md`).
2. Set `<id>` to the task id or slug.
3. Fill in the sections.

Templates: BRIEF, RESEARCH, SPEC, VERIFY, LEARN, PR, REPORT.

## Frontmatter `status:`

| File | Values |
|------|--------|
| BRIEF, SPEC | `draft`, then `approved` after the user says yes at the gate |
| VERIFY | `passed`, `failed` or `escalated`; `round:` holds the round number |
| LEARN | `draft`, then `applied` |

## STATE

STATE is a text file. Each line up to the first blank line is `key: value`. The text after
the blank line is the request.

```
project: my-app
task: T-0042
playbook: feature
step: plan
status: WAITING FOR ME
note: Spec ready for approval
worktree: /home/me/.orq/worktrees/my-app/T-0042-add-export
branch: orq/T-0042-add-export

Add a CSV export to the reports page.
```

Keys: `project`, `task`, `playbook`, `step`, `status`, `note`, `worktree`, `branch`.

- All keys except `note` are required and not empty.
- Other keys are allowed. Keep them.
- `step` and `playbook` are free text.
- `note` is one line. It is the headline of the message. The full message goes in chat.
- `status` is one of: `TODO`, `IN PROGRESS`, `WAITING FOR ME`, `BLOCKED`, `DROPPED`, `MERGED`.

### Where STATE lives

- With orq: at `$ORQ_STATE`. Orq sets this variable for the session. The path is
  `${ORQ_HOME:-~/.orq}/tasks/<id>/STATE`.
- Without orq (`ORQ_STATE` is not set): at `.orqestrai/tasks/<slug>/STATE` in the worktree
  (`.orqestrai/worktrees/<slug>/` of the repo).
  Use `task: <slug>` and `project: <repo folder name>`. Commit STATE with the step files.

### How to edit STATE

Edit the file in place. Change only the `step`, `status` and `note` lines. The one exception is `playbook`: it changes only when the user agrees to switch playbooks (see the entry skill's "Switching playbooks"). Keep all other
keys, the blank line and the request byte for byte. Do not rewrite the whole file. You can
edit the lines with your editor tool. No shell is needed.

If the `note` line is missing, add it above the blank line.

## When to write STATE

| Event | `step` | `status` | `note` |
|-------|--------|----------|--------|
| A step starts | the step name | `IN PROGRESS` | empty |
| You wait for the user (gate, question) | same | `WAITING FOR ME` | the message headline |
| You cannot go on | same | `BLOCKED` | why, in one line |
| The user answers | same | `IN PROGRESS` | empty |
| The user drops the task | same | `DROPPED` | the reason |
| The PR is merged or closed | same | `MERGED` or `DROPPED` | see `workspace.md` |

Write STATE at the moment of the event, before you do other work.
