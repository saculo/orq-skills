---
name: bugfix
description: >
  Fix broken behavior with a regression test: reproduce, find the root cause, fix, verify,
  and open a PR. Use for a crash, a regression, or a failing test where the expected
  behavior is known. Type it as /orq:bugfix <request or task id>.
argument-hint: <request or task id>
disable-model-invocation: true
---

# bugfix

Use for broken behavior, a crash, a regression, or a failing test where the expected
behavior is already known. The work is: `$ARGUMENTS`.

If investigation shows the expected behavior is unclear or needs a product decision,
switch to `feature` (ask the user first).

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
`/orq:feature <id>`. Then stop. The new command goes on from the files already written.

## Steps

Run the steps in this order.

| Step | Skill / Action | Writes | Done when | Next |
|------|----------------|--------|-----------|------|
| `reproduce` | Reproduce + root cause (below) | `RESEARCH.md` | Bug is reproduced (or disproved) and root cause is named with `file:line` | `fix` at once if scope is clear; gate if ambiguous or cannot reproduce |
| `fix` | `impl` (focused single-wave fix) | failing test + minimal fix, committed | Regression test fails before fix, passes after fix, quality gate green | `verify` at once |
| `verify` | `verify` | `VERIFY.md`, `evidence/` | `VERIFY.md` has `status: passed` | `ship` at once; back to `fix` on `failed` (max 3 rounds); wait on `escalated` |
| `ship` | `ship` | `PR.md`, PR | PR is open, waiting for user | stop: the user merges |

## STATE per step

| When | `status` | `note` |
|------|----------|--------|
| A step starts | `IN PROGRESS` | empty |
| Cannot reproduce, or a fix that changes public behavior | `WAITING FOR ME` | the question |
| `VERIFY.md` is `escalated`, or a failed check you cannot fix | `WAITING FOR ME` or `BLOCKED` | the cause |
| User drops the task | `DROPPED` | why |
| PR is open | `WAITING FOR ME` | PR ready to merge |

## Step 1: reproduce (and find root cause)

Read `../principle-fix-root-causes/SKILL.md` and `../principle-attack-the-premise/SKILL.md`.

1. Read the report and any error output. Look at the code only enough to name the area.
2. Start `researcher` with neutral questions about how that area works today (do not put a
   guessed fix in the questions). Write findings into `RESEARCH.md`.
3. Reproduce the bug with a failing test or exact command. Record the command and output.
   - If you cannot reproduce it, stop and ask the user for missing steps or environment
     details ([messages.md](../../references/messages.md)).
4. Trace from symptom to root cause: the first place the system made a wrong decision or
   failed to handle a valid state. Check if the same fault exists elsewhere in the repo.
5. **Light gate check:**
   - If the root cause is clear, the fix is small, and expected behavior is unambiguous:
     record the root cause and planned regression test in `RESEARCH.md` and proceed to
     `fix` at once.
   - If fixing it changes public behavior, breaks a contract, or has real trade-offs: stop
     and ask the user with your diagnosis and recommended fix.

## Step 2: fix

Read [git.md](../../references/git.md). Then read `../principle-fix-root-causes/SKILL.md`,
`../principle-smallest-change/SKILL.md`, and `../principle-test-behavior/SKILL.md`.

1. Write a failing test at the highest fast seam that reproduces the bug. Run it and see
   it fail for the right reason.
2. Make the smallest change that fixes the root cause (not a guard that hides it). Fix the
   same pattern elsewhere if step 1 found duplicates.
3. Run the quality gate (`verify` step 1).
4. Commit following `git`: `fix(<id-or-scope>): <subject>`.

## Step 3 & 4: verify and ship

- Run `verify`. In `bugfix`, `RESEARCH.md` (with the bug claim and regression test) stands
  in for `SPEC.md` when reviewing the diff.
- Skip `learn` unless the bug revealed a recurring rule or test gap worth keeping; if so,
  run `learn` before `ship`.
- Run `ship`.

## Ends with

An open PR with a regression test that failed before the fix and passes after, `VERIFY.md`
passed, and no root-cause workarounds.

## Never

- Work on the base branch or outside the worktree.
- Merge a PR.
- Force-push without `--force-with-lease`, or push to the base branch.
- Skip a human gate, or set `status: approved` without the user's explicit word.
- Read `.env*`, keys, or credential files.
