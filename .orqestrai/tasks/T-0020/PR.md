<!-- orqestrai T-0020. Written by ship from the task files in .orqestrai/tasks/T-0020/. -->

## What and why
Today one `/orq` router guesses the playbook from the prompt, and the skills keep task state
through the orq server (`orq show`, `orq set-state`, `orq create-artifact`). orqestrai
T-0017's `orq new` opens `/orq:<playbook> <id>` from the home repo with `ORQ_STATE` set, and
nothing here answered it. Now there are three typed commands, `/orq:feature`, `/orq:bugfix`,
`/orq:investigate`, each taking a request or a task id. The playbooks keep their own state in
STATE and make no orq calls except `orq new`. `investigate` takes the useful parts of
orqestrai's research playbook (PR #41).

## Acceptance criteria
- [x] **AC1** Three typed-only commands, no router. V7 (B1, B3, B5): lint and lint test pass.
- [ ] **AC2** Request + `orq` on PATH → `orq new`, then stop. Manual: V1.
- [ ] **AC3** Request, no `orq` → branch, worktree `.orqestrai/worktrees/<slug>`, STATE, run here. Manual: V2.
- [ ] **AC4** Task id → find STATE, check the worktree, go on from `step`; wrong playbook → name the right command. Manual: V3, V4.
- [ ] **AC5** STATE `step`/`status`/`note` at each step, wait, gate, drop. Manual: V3.
- [ ] **AC6** Back at a task waiting at ship → `MERGED`, or `DROPPED` for a PR closed without merge. Manual: V5.
- [x] **AC7** No orq state calls; templates in `references/templates/`; git in `references/git.md`, gh in `references/github.md`. V7 (B2): the lint bans the calls in skills, agents, references and README.
- [ ] **AC8** `/orq:investigate`: scope round + brief gate → proven report in `docs/research/<topic>.md` → report-only PR. Manual: V6.
- [x] **AC9** The lint enforces the layout (B1–B5 pass); AGENTS.md, README and manifests describe the three commands.

## For you to check
Prompt behavior runs only in a live session (Q11).
- [ ] V1 (AC2): in the home session with T-0017's `orq` on PATH, type `/orq:investigate "<question>"` naming a project. It runs `orq new --project <p> --playbook investigate …`, names the task and its Herdr tab, and stops.
- [ ] V2 (AC3): in a scratch git repo with no `orq` on PATH, type `/orq:feature "add a hello script"`. Branch `orq/<slug>`, worktree `.orqestrai/worktrees/<slug>` and its STATE appear; triage ends round 1 with STATE `WAITING FOR ME`.
- [ ] V3 (AC4, AC5): answer the round in the session from V1 or V2. STATE goes to `IN PROGRESS`, then to the next step or wait; `orq status` shows each change.
- [ ] V4 (AC4): `/orq:bugfix <id>` on a task whose STATE says `playbook: feature` stops and names `/orq:feature <id>`.
- [ ] V5 (AC6): after merging a task's PR, `/orq:<playbook> <id>` writes `MERGED` in STATE.
- [ ] V6 (AC8): run V1's investigate to the end: one scope round, the brief gate, a PR with only `docs/research/<topic>.md` and the task files; each claim has a proof or "not proven".

## Verify
Rounds: 2. Quality gate: `check-skills.sh` pass, `check-skills.test.sh` pass (B1–B5).
Review: 1 blocking finding fixed (R1: impl, verify and ship ran bare git in the session cwd,
not the worktree; now `git -C <worktree>` for reads and writes), 2 small ones fixed (R2:
`playbook` may change in STATE on a switch; R3: research template paths).

## Open findings (not blocking)
- R4: a broken sentence in `skills/ship/SKILL.md:88-89` ("…and run" / "In the worktree: `gh pr edit …`").

## Learn
- **L1** Agent rule: every git call is `git -C <worktree>`, reads too; gh runs in the worktree. `AGENTS.md`
- **L2** Agent rule: every path to a reference or template is plugin-relative, also in plain text. `AGENTS.md`
- **L3** `check-skills.sh` is the one seam; each lint rule gets a copy-and-break case. `.orqestrai/testing.md`
- **L4** ADR 0001: playbooks keep task state in STATE and never call orq but `orq new`. `docs/adr/0001-playbooks-keep-task-state-in-a-state-file.md`

## Decisions
- Commands start only when typed (`disable-model-invocation: true` on every skill) (Q4).
- MERGED/DROPPED are written when the user comes back to a task waiting at ship; nothing watches (Q5).
- One name, `investigate`, in the skill, `--playbook` and STATE (Q6); its report ships as a PR (Q7).
- Shared docs in `references/` at the plugin root; the `git` skill became `references/git.md`; the request lives only in STATE.

## Risk
Medium: the entry and every state call of every playbook changed, and most of it is proven
only by the manual checks above. Blast radius: every task run through this plugin (start,
resume, gates, ship). Assumes T-0017 merges with STATE as documented, and orqestrai's own
`orq` plugin is not installed next to this one.
