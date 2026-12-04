---
id: T-0020
status: approved
risk: medium
---

# One command per playbook, STATE kept by the playbooks, no orq calls

## Open decisions
none.

## Decisions
- (from BRIEF.md) Q1 feature, as scoped; Q4 typed-only commands; Q5 MERGED/DROPPED on return; Q6 one name `investigate`; Q7 report PR; Q8 brief approved.
- Q9 Acceptance criteria: yes, AC1–AC9 as below.
- Q10 Seams: yes, `scripts/check-skills.sh` is the one automated seam.
- Q11 Proving AC2–AC6 and AC8: (b) manual checks at the PR; no `verify-plugin` skill.
- Q12 Approve SPEC.md: yes.

## Acceptance criteria
- **AC1** The plugin has three typed-only commands, `/orq:feature`, `/orq:bugfix`, `/orq:investigate`, each taking a request or a task id. `skills/orq/` (the router) is gone. Every skill sets `disable-model-invocation: true`.
- **AC2** Given a request, outside a task, with `orq` on PATH: the command runs `orq new --project <p> --playbook <its name> "<request>"`, with the project taken from the request, or asked with the known names. It reports the task and where the session opened, and does no task work.
- **AC3** Given a request, with no `orq` on PATH: the command makes branch `orq/<slug>` and worktree `.orqestrai/worktrees/<slug>` (git-excluded) from the fresh base branch, writes `.orqestrai/tasks/<slug>/STATE` there, and runs the playbook in this session.
- **AC4** Given a task id: the command finds STATE (`$ORQ_STATE`, then `${ORQ_HOME:-~/.orq}/tasks/<id>/STATE`, then `.orqestrai/tasks/<id>/STATE`), checks that the worktree has the STATE branch, and goes on from `step` (`new` = the first step). A STATE for another playbook: it stops and names the right command.
- **AC5** At each step start, wait, block, gate and drop, the playbook sets `step`, `status` and `note` (the message headline) in STATE. The file stays valid in the T-0017 format (keys, blank line, request).
- **AC6** Given a task id whose STATE waits at `ship`: the command checks the branch's PR with gh and writes `MERGED`, or `DROPPED` when closed without a merge; an open PR leaves STATE as it is and says so.
- **AC7** No `orq set-state`, `orq show`, `orq create-artifact`, `orq start`, `orq resume`, `orq clean`, `ORQ_TASK` or `ORQ_DATA` in skills, agents or README. Task file templates live in the plugin. All git mechanics are in one reference (`git.md`), all gh mechanics in one (`github.md`).
- **AC8** `/orq:investigate`: triage (one round of scope questions, `BRIEF.md` gate) → research (report `docs/research/<topic>.md`: question, Answer, Evidence table with a proof or "not proven" per claim, Recommendation naming `/orq:feature` or `/orq:bugfix`; long output in `evidence/`) → ship (a PR with only the report and the task files). It never changes product code.
- **AC9** `scripts/check-skills.sh` enforces the new layout (AC1, the AC7 word list, every linked reference exists) and passes. `AGENTS.md`, `README.md` and the plugin manifests describe the three commands.

## Operations
| Operation | Class | Why |
|-----------|-------|-----|
| Start a task from a request (`orq new`, or branch + worktree + STATE) | integration | It drives `orq` or git; the skill only builds the call and reports. |
| Resume from a task id (find and read STATE) | CRUD | Reads one file and picks the step; no rules beyond the lookup order. |
| Update STATE at a step, wait, gate, drop | CRUD | Rewrites three header lines of one file. |
| MERGED/DROPPED on return | integration | Reads the PR state from GitHub through gh. |
| Lint the plugin (`check-skills.sh`) | transformation | Files in, a list of errors out; pure and deterministic. |

## Seams
- `scripts/check-skills.sh` (exit code and error lines, run on a repository tree): catches a broken layout, a missing frontmatter key, a skill without `disable-model-invocation: true`, a banned orq word, a link to a missing reference.

## Behaviors
- **B1 (AC1, AC7, AC9)** The lint passes on the repository.
  Given the finished tree. When `./scripts/check-skills.sh` runs. Then it exits 0 and prints the counts.
  Level: integration. Seam: `check-skills.sh`. Pattern: none.
- **B2 (AC7, AC9)** The lint rejects a banned orq call.
  Given a copy of the tree with `orq set-state` added to a skill (and, separately, to an agent). When the lint runs on the copy. Then it exits 1 and names the file.
  Level: integration. Seam: `check-skills.sh`. Pattern: none.
- **B3 (AC1, AC9)** The lint rejects a skill that can trigger by itself.
  Given a copy of the tree with `disable-model-invocation: true` removed from one skill. When the lint runs. Then it exits 1 and names the skill.
  Level: integration. Seam: `check-skills.sh`. Pattern: none.
- **B4 (AC9)** The lint rejects a link to a missing reference.
  Given a copy of the tree where a skill links `../../references/missing.md`. When the lint runs. Then it exits 1 and names the link.
  Level: integration. Seam: `check-skills.sh`. Pattern: none.
- **B5 (AC1, AC9)** The lint rejects a router folder.
  Given a copy of the tree with `skills/orq/SKILL.md` added back. When the lint runs. Then it exits 1.
  Level: integration. Seam: `check-skills.sh`. Pattern: none.

AC2–AC6 and AC8 are prompt behavior: proven by manual checks at the PR (Q11).

## Design
- Shared references at the plugin root, `references/`: `workspace.md` (start, resume, checks, MERGED on return), `task-files.md` (STATE contract and the task folder), `messages.md` (gates and message shape, from `gates-and-messages.md`), `git.md`, `github.md`, and `templates/<NAME>.md` (BRIEF, RESEARCH, SPEC, VERIFY, LEARN, PR, REPORT; ported from orqestrai's `packages/cli/templates/` and research skill). Skills link them as `../../references/<file>`, because a skill's folder is the only base a reader is sure of.
- The `git` skill becomes `references/git.md`; `orq-mechanics.md` is split into `workspace.md`, `task-files.md` and `github.md`; `gates-and-messages.md` becomes `messages.md`. Because the request puts all git and gh in two references.
- Entry skills are the playbooks: `skills/feature/`, `skills/bugfix/`, `skills/investigate/` (from `playbooks/*.md`). Each one opens with "read `workspace.md`", then its step table. A new step skill `skills/research/` holds the investigate triage and research (from orqestrai's `research` skill); `ship` gets the research variant (PR.md: What and why, Answer, Recommendation, link to the report, not-proven claims).
- Every git and gh call runs against the worktree path from STATE (`git -C <worktree>`; gh run with the worktree as its directory), because an orq session's cwd is the home repo.
- STATE is edited in place: only the `step`, `status`, `note` lines change; the other keys, the blank line and the request stay. `note` is the message headline (STATE allows one line); the full message goes in chat. In the no-orq mode STATE is committed with the step files.
- The request lives only in STATE; `REQUEST.md` is no longer read.
- Triage reads `.orqestrai/out-of-scope/` only (no orq archive).
- The lint changes in wave 2 with the skills it checks, so the quality gate is green after each wave.
- The lint test is `scripts/check-skills.test.sh`: it copies the tree to a temp folder, breaks one thing per case, and expects a failure. `AGENTS.md` `## Checks` runs both scripts.
- The ban list matches commands, not the word `orq`: `orq new` (AC2) and `orq ls` (worked examples in the modeling skills) stay allowed.

## Tasks
### Wave 1
- **W1.1** Write `references/task-files.md` (task folder, STATE contract: format, keys, statuses, where it lives with and without orq, how to edit it, when to write it) and `references/templates/` (BRIEF, RESEARCH, SPEC, VERIFY, LEARN, PR, REPORT). Touches: `references/task-files.md`, `references/templates/*`. Serves: AC5, AC7. Tests: none (B1 in W2.4).
- **W1.2** Write `references/workspace.md`: given a request (orq on PATH → `orq new`, stop; no orq → branch, worktree, STATE, inline), given a task id (find STATE, check worktree and branch, playbook match, go on from `step`; at ship WAITING → MERGED/DROPPED through `github.md`). Touches: `references/workspace.md`. Serves: AC2, AC3, AC4, AC6.
- **W1.3** Write `references/git.md` (from `skills/git/SKILL.md`, the branch/worktree parts of `orq-mechanics.md` and `ship`, all with `git -C <worktree>`) and `references/github.md` (`gh pr create`, `gh pr edit`, `gh pr view` state for AC6). Remove `skills/git/`. Touches: `references/git.md`, `references/github.md`, `skills/git/`. Serves: AC7.
- **W1.4** Write `references/messages.md` from `skills/orq/references/gates-and-messages.md`: waiting = STATE `WAITING FOR ME` + note headline, then end the turn. Touches: `references/messages.md`. Serves: AC5.

### Wave 2
- **W2.1** Entry skills `skills/feature/SKILL.md` and `skills/bugfix/SKILL.md` from the playbooks (typed-only frontmatter, `argument-hint: <request or task id>`, workspace first, step table, STATE per step). Remove `skills/orq/`. Touches: `skills/feature/`, `skills/bugfix/`, `skills/orq/`. Serves: AC1, AC2, AC3, AC4, AC5.
- **W2.2** `skills/investigate/SKILL.md` (steps triage → research → ship, one gate) and `skills/research/SKILL.md` (scope round and brief, proof rules, report from `templates/REPORT.md`, never product code). Touches: `skills/investigate/`, `skills/research/`. Serves: AC1, AC8.
- **W2.3** Step skills and agents use the references, with no orq calls: triage, plan, impl, verify, learn, ship (plus its research variant), grill, and `agents/*.md`. Touches: `skills/{triage,plan,impl,verify,learn,ship,grill}/SKILL.md`, `agents/*.md`. Serves: AC5, AC7, AC8.
- **W2.4** `scripts/check-skills.sh` for the new layout (no router, every skill typed-only, ban list, `../../references/*` links exist, summary counts) and `scripts/check-skills.test.sh`; `AGENTS.md` (conventions, both checks), `README.md`, `.claude-plugin/*.json`. Touches: `scripts/*`, `AGENTS.md`, `README.md`, `.claude-plugin/*`. Serves: AC1, AC7, AC9. Tests: B1–B5.

## Verification plan
| Check | Claim | Surface | Kind | How (what a user does and sees) | Evidence |
|-------|-------|---------|------|---------------------------------|----------|
| V1 | AC2 | cli | manual | In the home session, with T-0017's `orq` on PATH, type `/orq:investigate "<question>" ` naming a project. The session runs `orq new --project <p> --playbook investigate …`, names the task and its Herdr tab, and stops. | the reply; `orq status` row |
| V2 | AC3 | cli | manual | In a scratch git repo with no `orq` on PATH, type `/orq:feature "add a hello script"`. A branch `orq/<slug>`, a worktree `.orqestrai/worktrees/<slug>` and its `STATE` appear; triage starts and ends round 1 with STATE `WAITING FOR ME`. | `git worktree list`; the STATE file |
| V3 | AC4, AC5 | cli | manual | In the session V1 opened (or `/orq:feature <slug>` after V2), answer the round. STATE goes to `IN PROGRESS`, then the next step or wait; `orq status` shows each change. | STATE before and after |
| V4 | AC4 | cli | manual | Type `/orq:bugfix <id>` for a task whose STATE says `playbook: feature`. It stops and names `/orq:feature <id>`. | the reply |
| V5 | AC6 | cli | manual | After merging a task's PR, type `/orq:<playbook> <id>`. STATE says `MERGED`. | STATE |
| V6 | AC8 | cli | manual | Run V1's investigate to the end: one scope round, the brief gate, then a PR holding only `docs/research/<topic>.md` and the task files; each claim has a proof or "not proven". | the PR |
| V7 | AC1, AC7, AC9 | — | (impl) | B1–B5 through `check-skills.sh` and its test, in the quality gate. | gate output |

Manual because (Q11) the behavior is in prompts run by a live agent session; no verify skill drives one here.

## Risk
medium: the change rewrites the entry and every state call of every playbook, and most of it is proven only by hand at the PR. Blast radius: every task run through this plugin (start, resume, gates, ship). Priority: T-0017's `orq new` opens `/orq:<playbook> <id>` with `ORQ_STATE`, which nothing here answers yet.

## Assumptions
- Claude Code lets a user type a skill that sets `disable-model-invocation: true` (as `/orq:<name>`), and a playbook can read a step skill's `SKILL.md` by path.
- T-0017 merges with STATE as in its `docs/state.md`; a later format change needs a follow-up here.
- orqestrai's own plugin (also `orq`) is not installed next to this one.

## Impl notes
