---
id: T-0020
status: draft
---

# One command per playbook, and playbooks that keep their own state in STATE, with no orq calls

**Category:** feature

**Triage check:** Not built. Looked at the entry skill (`skills/orq/SKILL.md`), both
references, every step skill and agent, and `scripts/check-skills.sh`: one `/orq` router,
and state kept through `orq show` / `orq set-state` / `orq create-artifact`. Nothing reads
`ORQ_STATE` or a STATE file. Out-of-scope match: none (no `.orqestrai/out-of-scope/`, no
archive for this repo). Related: orqestrai T-0017 (the new `orq new` and STATE, not merged
yet) and T-0016 (the research playbook; PR #41 is **merged** on orqestrai main, not
dropped; T-0018 is to remove orqestrai's plugin skills).

**Current behavior:** The user runs `/orq <prompt or T-NNNN>`. The router guesses the
playbook from the prompt. In tracked mode the skills read and write the task state through
the orq server (`orq show`, `orq set-state`, `orq create-artifact`) and expect the session
to run inside the worktree. The investigation playbook answers in chat and writes no file.
git and gh steps are spread over `git`, `ship` and `orq-mechanics.md`.

**Desired behavior:**
- Three commands, one per playbook: `/orq:feature`, `/orq:bugfix`, `/orq:investigate`.
  Each takes a request ("Add something") or a task id (`T-NNNN`). No `/orq` router.
- Given a request, outside a task:
  - `orq` on PATH: run `orq new --project <p> --playbook <b> "<request>"` (project from
    the request, else ask), tell the user where the session opened, and stop.
  - no `orq`: make the branch and worktree, and run the playbook in this session.
- Given a task id: read its STATE and go on from its `step`.
- The playbook writes `step`, `status` and `note` in STATE at each step and gate, in the
  T-0017 format (`ORQ_STATE` path). Without `ORQ_STATE`, the same fields in
  `.orqestrai/tasks/<name>/STATE`.
- No `orq set-state`, `orq show` or `orq create-artifact` anywhere. git and gh mechanics
  live in one place each.
- The investigation playbook takes the useful parts of orqestrai's research playbook.

**Who sees it:** the user, when they start a task (from the home session or any repo) and
when they come back to one; `orq status`, which reads the STATE the playbooks write.

**Scope:**
- The three entry commands; removing the router.
- Shared references: workspace (start/resume), task files and STATE, git, github.
- Removing every orq CLI call from skills and agents; templates inside the skills.
- The investigation playbook, with the parts of the research playbook decided below.
- `AGENTS.md`, `README.md` and `scripts/check-skills.sh` follow the new layout.

**Out of scope:**
- Changes to orqestrai (the `orq` CLI, STATE format, its own plugin).
- Changing the steps of the feature and bugfix playbooks, other than their state calls.

**Open decisions:**
- D2 Name of the investigation playbook (nothing): asked again as Q6.
- D3 What the investigation playbook delivers (nothing): asked again as Q7.

**Decisions:**
- Q1 My reading: yes, feature, not built; do it as scoped.
- Q2 Investigation playbook name: the user asked how it works; explained and asked again as Q6.
- Q3 What investigate delivers: "just do investigation; a fix is done via another playbook". Investigate never fixes; (a) or (b) unclear, asked again as Q7.
- Q4 Plain prompts: yes, the three commands start only when typed (`disable-model-invocation: true`).
- Q5 MERGED and DROPPED: yes, a command given a task id waiting at ship checks the PR with gh and writes MERGED (merged) or DROPPED (closed without merge); nothing watches in the background.

**Assumptions:**
- Task files (BRIEF, SPEC, …) stay in the worktree at `.orqestrai/tasks/<id>/` and go in
  the PR. The request lives only in STATE; there is no `REQUEST.md`.
- Triage reads only `.orqestrai/out-of-scope/`; it stops reading orq's archive.
- orqestrai's own plugin (also named `orq`) is not installed next to this one, or is gone
  after T-0018. Two plugins with one name are not handled.
- The session may run in the home repo with the worktree only as `--add-dir`; every git
  and gh call targets the worktree path from STATE (design for plan).
