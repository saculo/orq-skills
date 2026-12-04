---
id: T-0020
status: draft
risk: medium
---

# One command per playbook, STATE kept by the playbooks, no orq calls

## Open decisions
- D9 Acceptance criteria AC1–AC9 below (depends on the brief): asked as Q9.
- D10 Seams (depends on D9): asked as Q10.
- D11 How the prompt-driven ACs are verified; no `verify-<surface>` skill exists (depends on D9): asked as Q11.

## Decisions
- (from BRIEF.md) Q1 feature, as scoped; Q4 typed-only commands; Q5 MERGED/DROPPED on return; Q6 one name `investigate`; Q7 report PR; Q8 brief approved.

## Acceptance criteria (proposed, Q9)
- **AC1** The plugin has three typed-only commands, `/orq:feature`, `/orq:bugfix`, `/orq:investigate`, each taking a request or a task id. `skills/orq/` (the router) is gone. Every skill sets `disable-model-invocation: true`.
- **AC2** Given a request, outside a task, with `orq` on PATH: the command runs `orq new --project <p> --playbook <its name> "<request>"`, with the project taken from the request, or asked with the known names. It reports the task and where the session opened, and does no task work.
- **AC3** Given a request, with no `orq` on PATH: the command makes branch `orq/<slug>` and worktree `.orqestrai/worktrees/<slug>` (git-excluded) from the fresh base branch, writes `.orqestrai/tasks/<slug>/STATE` there, and runs the playbook in this session.
- **AC4** Given a task id: the command finds STATE (`$ORQ_STATE`, then `${ORQ_HOME:-~/.orq}/tasks/<id>/STATE`, then `.orqestrai/tasks/<id>/STATE`), checks that the worktree has the STATE branch, and goes on from `step` (`new` = the first step). A STATE for another playbook: it stops and names the right command.
- **AC5** At each step start, wait, block, gate and drop, the playbook sets `step`, `status` and `note` (the message headline) in STATE. The file stays valid in the T-0017 format (keys, blank line, request).
- **AC6** Given a task id whose STATE waits at `ship`: the command checks the branch's PR with gh and writes `MERGED`, or `DROPPED` when closed without a merge; an open PR leaves STATE as it is and says so.
- **AC7** No `orq set-state`, `orq show`, `orq create-artifact`, `orq start`, `orq resume`, `orq clean`, `ORQ_TASK` or `ORQ_DATA` in skills, agents or README. Task file templates live in the plugin. All git mechanics are in one reference (`git.md`), all gh mechanics in one (`github.md`).
- **AC8** `/orq:investigate`: triage (one round of scope questions, `BRIEF.md` gate) → research (report `docs/research/<topic>.md`: question, Answer, Evidence table with a proof or "not proven" per claim, Recommendation naming `/orq:feature` or `/orq:bugfix`; long output in `evidence/`) → ship (a PR with only the report and the task files). It never changes product code.
- **AC9** `scripts/check-skills.sh` enforces the new layout (AC1, the AC7 word list, every linked reference exists) and passes. `AGENTS.md`, `README.md` and the plugin manifests describe the three commands.

## Design (decided by me; reversible)
- Shared references at the plugin root, `references/`: `workspace.md` (start, resume, checks, MERGED on return), `task-files.md` (STATE contract and the task folder), `messages.md` (gates and message shape, from `gates-and-messages.md`), `git.md`, `github.md`, and `templates/<NAME>.md` (ported from orqestrai's `packages/cli/templates/`). Skills link them as `../../references/<file>`, because a skill's folder is the only base a reader is sure of.
- The `git` skill becomes `references/git.md`; `orq-mechanics.md` is split into `workspace.md`, `task-files.md` and `github.md`. Because the request puts all git and gh in two references.
- Entry skills are the playbooks: `skills/feature/`, `skills/bugfix/`, `skills/investigate/` (from `playbooks/*.md`). A new step skill `skills/research/` holds the investigate triage and research (from orqestrai's `research` skill); `ship` gets the research variant.
- Every git and gh call runs against the worktree path from STATE (`git -C <worktree>`, gh run in it), because an orq session's cwd is the home repo.
- STATE in the no-orq mode is committed with the step files; `note` is the message headline only (STATE allows one line); the full message goes in chat.
- The request lives only in STATE; `REQUEST.md` is no longer read.
- Triage reads `.orqestrai/out-of-scope/` only (no orq archive).
