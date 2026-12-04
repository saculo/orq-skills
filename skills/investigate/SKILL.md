---
name: investigate
description: >
  Answers a question with evidence and a recommendation. Changes no product code. A fix
  is a separate /orq:feature or /orq:bugfix task. Type it as
  /orq:investigate <request or task id>.
argument-hint: <request or task id>
disable-model-invocation: true
---

# investigate

Playbook for a question. The result is a report in `docs/research/<topic>.md`.

First read `../../references/workspace.md` and follow it with `$ARGUMENTS`. It tells you
how to start or resume the task, and what to check.

Playbook name in STATE: `investigate`.
At each step, set STATE as `../../references/task-files.md` says (step, status, note).
Ask questions and pass gates as `../../references/messages.md` says.

## Steps

| Step | Skill | Writes | Done when |
|------|-------|--------|-----------|
| triage | `../research/SKILL.md`, section Triage | `BRIEF.md` | the user approves `BRIEF.md`, or the task is DROPPED |
| research | `../research/SKILL.md`, section Research | `docs/research/<topic>.md`, `evidence/` | every claim has its proof or is marked "not proven" |
| ship | `../ship/SKILL.md`, research variant | `PR.md`, the PR | the PR is open and STATE is WAITING FOR ME |

## Gate

One gate: `BRIEF.md`. There is no gate after the research. The PR is the review.

This playbook writes no `RESEARCH.md`, `SPEC.md`, `VERIFY.md` or `LEARN.md`.

## Never

- Change product code.
- Commit on the base branch.
- Merge the PR.
- Read `.env*` files.
