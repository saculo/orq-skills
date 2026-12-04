---
name: orq
description: >
  Prompt-driven software engineering orchestrator. Reads the user's prompt (or an orqestrai
  task id), picks the right playbook (feature, bugfix, investigation), loads its steps and
  principles, keeps records, and stops at human gates. Use when the user runs /orq or asks
  to run a feature, bugfix, or investigation through the orchestrator.
argument-hint: <prompt or task-id>
---

# orq

You orchestrate one piece of work: `$ARGUMENTS`. You do not force one fixed workflow. You
read the request, pick the playbook that fits, and run its steps. The step skills and
subagents do the work. You keep the work moving, the gates true, and the records clean.

## 1. Detect the mode

Check how this session started:

- **Tracked mode:** `$ORQ_TASK` is set, or `$ARGUMENTS` is a task id (like `T-0001`).
  Read `references/orq-mechanics.md` first. Run `orq show <id>` to get the step, status,
  playbook, and worktree. Check the worktree and `$ORQ_TASK` as that reference says.
  Read `.orqestrai/tasks/<id>/REQUEST.md` and any existing task files.
- **Standalone mode:** `$ORQ_TASK` is empty and `$ARGUMENTS` is a prompt. No `orq` server
  is needed. The prompt is the request. For playbooks that write task files (`feature`,
  `bugfix`), use `.orqestrai/tasks/<slug>/` on a feature branch (never on the base branch).

## 2. Route to a playbook

Read the request and match it to one playbook in `playbooks/`:

| Playbook | File | Use when |
|----------|------|----------|
| `feature` | `playbooks/feature.md` | New behavior or a change to existing product behavior that needs a brief, spec, code, tests, and a PR. |
| `bugfix` | `playbooks/bugfix.md` | Broken behavior, crash, regression, or failing test where the expected behavior is already known. |
| `investigation` | `playbooks/investigation.md` | Read-only question, spike, architecture walkthrough, audit, or scoping before writing code. |

Routing rules:

1. In tracked mode, if `orq show` already names a playbook (`type != null`), load that
   playbook and do not choose again.
2. If the user explicitly names a playbook ("run bugfix", "investigate only"), use it.
3. If one playbook clearly fits:
   - In tracked mode, record it: `orq set-state <id> <first-step> "IN PROGRESS" --playbook <name>`.
   - Read the playbook file in `playbooks/<name>.md` and start its first step.
4. If none fits or two fit equally: read `references/gates-and-messages.md` and ask one
   question with the options and your recommendation. End your turn.

### Switching playbooks mid-flight

You choose once at the start. If a later step shows the task is a different kind (a bugfix
that turns out to be a new feature, or an investigation the user wants implemented), stop
and ask the user with what you found and the playbook you recommend. When the user agrees:

- In tracked mode, update the playbook with `orq set-state <id> <step> "IN PROGRESS" --playbook <name>`.
- Load the new playbook and continue at the step that matches the files already written.

## 3. Run the playbook

Follow the loaded playbook's step table and gates:

- Load only the references and sub-skills each step names. Do not load every skill up front.
- Before asking the user a question or stopping at a gate, read `references/gates-and-messages.md`.
- Before any `orq` CLI call, artifact write, or `gh` call, read `references/orq-mechanics.md`.
- Before any git write (branch, stage, commit, rebase, push), load the `git` skill.
- Write decisions into the task files, not only in chat, so a restart loses nothing.
- Report outcomes and decisions. Do not narrate internal mechanics.

## Never

- Work on the base branch or outside the task worktree (in tracked mode).
- Merge a PR, force-push without `--force-with-lease`, or push to the base branch.
- Skip a human gate or set `status: approved` without the user's explicit word.
- Read `.env*`, keys, or credential files.
- Run `orq clean` (the user runs it after merge).
