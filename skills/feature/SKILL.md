---
name: feature
description: >
  Run a feature through brief, spec, code, tests, verify, learn, and a PR, with human gates.
  Use for new behavior or a change to existing product behavior. Type it as
  /orq:feature <request or task id>.
argument-hint: <request or task id>
disable-model-invocation: true
---

# feature

Use for new behavior or a change to existing product behavior that needs a brief, a spec,
code, tests, and a PR. The work is: `$ARGUMENTS`.

## How to run

1. Read [workspace.md](../../references/workspace.md) first. Give it `$ARGUMENTS` as the
   argument. It tells you how to start a task from a request or resume one from a task id.
   If it says to stop, stop.
2. Then run the step table below, from the step in STATE (`new` is the first step).

Skills named in the table (`triage`, `plan`, `impl`, `verify`, `learn`, `ship`, and
the principles) are in sibling folders. Read them by path: `../<name>/SKILL.md`.

Rules for every step:

- At each step start, wait, block, gate and drop: set `step`, `status` and `note` in STATE.
  Follow [task-files.md](../../references/task-files.md).
- Before a question or a gate, read [messages.md](../../references/messages.md).
- Before any git write (branch, stage, commit, rebase, push), read [git.md](../../references/git.md).
- Before any `gh` call, read [github.md](../../references/github.md).
- Load only the references and sub-skills the step names. Do not load all up front.
- Write decisions into the task files, not only in chat, so a restart loses nothing.
- Report outcomes and decisions. Do not narrate internal mechanics.

## Switching playbooks

You choose the playbook once, at the start. If a later step shows the task is another kind,
stop and ask the user. Give what you found and the command you recommend. On yes, set
`playbook` in STATE to the new name. Tell the user the new command, for example
`/orq:bugfix <id>`. Then stop. The new command goes on from the files already written.

## Steps

Run the steps in this order.

| Step | Skill | Writes | Done when | Next |
|------|-------|--------|-----------|------|
| `triage` | `triage` | `RESEARCH.md`, `BRIEF.md` | `BRIEF.md` has `status: approved`, or task is `DROPPED` | `plan` at once; stop if dropped |
| `plan` | `plan` | `SPEC.md` | `SPEC.md` has `status: approved` | `impl` at once |
| `impl` | `impl` | code, tests, one commit per task | every wave committed, tests green | `verify` at once |
| `verify` | `verify` | `VERIFY.md`, `evidence/`, e2e tests | `VERIFY.md` has `status: passed` | `learn` at once; back to `impl` on `failed`; wait for user on `escalated` |
| `learn` | `learn` | `LEARN.md`, applied proposals | `LEARN.md` has `status: applied` | `ship` at once |
| `ship` | `ship` | `PR.md`, PR | PR is open, waiting for user | stop: the user merges |

## STATE per step

| When | `status` | `note` |
|------|----------|--------|
| A step starts | `IN PROGRESS` | empty |
| `BRIEF.md` ready | `WAITING FOR ME` | Brief ready for approval |
| `SPEC.md` ready | `WAITING FOR ME` | Spec ready for approval |
| Question, `escalated`, or a failed check you cannot fix | `WAITING FOR ME` or `BLOCKED` | the question or the cause |
| User drops the task | `DROPPED` | why |
| PR is open | `WAITING FOR ME` | PR ready to merge |

## Gates

- `BRIEF.md` (after `triage`): user approves problem and scope.
- `SPEC.md` (after `plan`): user approves ACs, seams, waves, and verification plan.

## Ends with

An open PR, `VERIFY.md` with `status: passed`, and `LEARN.md` with `status: applied`.

## Never

- Work on the base branch or outside the worktree.
- Merge a PR.
- Force-push without `--force-with-lease`, or push to the base branch.
- Skip a human gate, or set `status: approved` without the user's explicit word.
- Read `.env*`, keys, or credential files.
