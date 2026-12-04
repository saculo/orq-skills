---
id: T-0020
---

# Research: the orq-skills entry, its orq calls, and the orqestrai STATE contract

Questions were asked without the request, so the findings describe the code as it is.
Two researchers: one on this repo, one on `saculo/orqestrai` (branch
`orq/T-0017-a-small-orq-a-launcher-and-a-status-view` = "A", and `main` = "M").

## One router skill, `/orq`, is the only entry and it picks the playbook

**Question:** How does a user start work with this plugin today?

`skills/orq/SKILL.md` is the only skill without `disable-model-invocation: true`. It takes
`<prompt or task-id>`, detects tracked mode (`$ORQ_TASK` set or a `T-NNNN` argument) or
standalone mode, and routes to one of `playbooks/feature.md`, `bugfix.md`,
`investigation.md` by a table and four rules.

**Evidence:**
- `skills/orq/SKILL.md:1-9`: frontmatter, `argument-hint: <prompt or task-id>`.
- `skills/orq/SKILL.md:17-27`: mode detection; tracked mode runs `orq show`.
- `skills/orq/SKILL.md:29-57`: routing table, rules, switching playbooks.
- `AGENTS.md:7-10`: the one-router convention.

**Tests:** none. `scripts/check-skills.sh` is a structural lint only.

## The skills call the orq CLI in many places

**Question:** Where do the skills call or mention the `orq` CLI?

`orq show`, `orq set-state`, `orq create-artifact`, `orq clean`, `orq resume`, `orq start`,
`$ORQ_TASK` and `$ORQ_DATA` appear in the router, both references, triage, plan, verify,
ship, git and the learner agent. Other step skills point to `orq/references/orq-mechanics.md`
for "record BLOCKED / wait for the user". `orq new` / `orq ls` in the modeling skills are
worked examples, not calls.

**Evidence:**
- `skills/orq/references/orq-mechanics.md:11-34`: all state calls and the start-up checks.
- `skills/orq/references/gates-and-messages.md:25`: `orq set-state … "WAITING FOR ME"`.
- `skills/triage/SKILL.md:32,54,123`; `skills/plan/SKILL.md:30`; `skills/verify/SKILL.md:23`;
  `skills/ship/SKILL.md:37`; `agents/learner.md:48`: `orq create-artifact` and `set-state`.
- `skills/git/SKILL.md:13`: `orq start` makes the branch and worktree.
- `skills/impl/SKILL.md:62,106`, `skills/verify/SKILL.md:112`, `skills/ship/SKILL.md:21,60`,
  `skills/grill/SKILL.md:50`: indirect, through `orq-mechanics.md`.

**Tests:** none.

## git and gh mechanics are split over four files, with duplicates

**Question:** Where do the git and gh mechanics live?

Most git rules are in `skills/git/SKILL.md`; push and `gh pr create` are in
`skills/ship/SKILL.md`; `orq-mechanics.md` repeats the branch setup and `gh pr create`.
"Link `gh-pr`" is named in the feature playbook but no file says how.

**Evidence:**
- `skills/git/SKILL.md:11-57`: branches, staging, commits, rebase, never-list.
- `skills/ship/SKILL.md:19-24,60-67,82-85`: fetch, rebase, push, `gh pr create`, `gh pr edit`.
- `skills/orq/references/orq-mechanics.md:20,39-48`: the same `gh pr create` and branch setup.
- `skills/orq/playbooks/feature.md:17`: "link `gh-pr`", not defined anywhere.

**Tests:** none.

## Task state is the frontmatter `status:` of each task file plus `orq show`

**Question:** What task files do the skills read and write, and how does a step find where
a task is after a restart?

Files live in `.orqestrai/tasks/<id>/` (tracked) or `<slug>/` (standalone). Templates come
from `orq create-artifact` (outside this repo). Frontmatter values: `approved` (BRIEF,
SPEC), `passed`/`failed`/`escalated` (VERIFY), `applied` (LEARN). The task status
(`IN PROGRESS` … `MERGED`) lives only in the orq database. Standalone mode has no restart
logic.

**Evidence:**
- `skills/orq/references/orq-mechanics.md:11,14,15-22,27-34`.
- `skills/verify/SKILL.md:110-114`; `skills/learn/SKILL.md:42`; `gates-and-messages.md:8-12`.

**Tests:** none.

## The investigation playbook is read-only and reports in chat, with no gate

**Question:** Describe the three playbooks.

`feature`: triage → plan → impl → verify → learn → ship, gates BRIEF and SPEC. `bugfix`:
reproduce → fix → verify → ship, a light gate. `investigation`: research → report; never
edits or commits; the report is a chat summary (or `docs/spikes/<slug>.md` if asked) with
Direct answer, Findings, Open questions, Recommended next step.

**Evidence:**
- `skills/orq/playbooks/feature.md:7-26`; `bugfix.md:13-62`; `investigation.md:1-48`.

**Tests:** none.

## check-skills.sh is tied to the `skills/orq/` router layout

**Question:** What does `scripts/check-skills.sh` enforce?

Five rules: valid manifests; each skill has frontmatter with `name` = folder and a
`description`; every skill but `orq` sets `disable-model-invocation: true`, and `orq` must
not; links from `skills/orq/SKILL.md` to `playbooks/` and `references/` exist; agents have
frontmatter; the strings `orq:task` and `playbook-feature` appear nowhere. The summary line
globs `skills/orq/playbooks/*.md`.

**Evidence:**
- `scripts/check-skills.sh:13-22,24-54,56-60,62-68,70-74,81`.

**Tests:** the script is the check.

## Skills are referenced by bare name; the plugin is named `orq`

**Question:** How are skills named and referenced?

`plugin.json` declares `"skills": ["./skills/"]` and plugin name `orq`, so a skill folder
`skills/<name>` is the command `/orq:<name>`. Files refer to skills by bare name (`git`,
`triage`) or by path (`orq/references/…`); `orq:consistency-unit` is the only prefixed one.

**Evidence:**
- `.claude-plugin/plugin.json:2-12`.
- `skills/principle-test-behavior/references/GUIDELINES.md:122`.

**Tests:** none.

## `orq new` (T-0017) opens `/orq:<playbook> <id>` from the home repo with ORQ_STATE set

**Question:** What does `orq new` do, and what does the session get?

`orq new --project <p> --playbook <b> "<request>"` looks the project up in the `[projects]`
settings table (unknown name fails and lists the known ones), claims `T-NNNN` by `mkdir`,
makes branch `orq/<id>-<slug>` and worktree `$ORQ_HOME/worktrees/<project>/<id>-<slug>`
from `origin/<base>`, writes STATE (`step: new`, `status: TODO`), then opens a Herdr tab
that runs, **in the home repo**:
`env ORQ_TASK=<id> ORQ_STATE=<path> claude --model <m> --add-dir=<worktree> "/orq:<playbook> <id>"`.
The playbook name is used as the command name as is. The space not open → task kept, the
command to open it later printed.

**Evidence:**
- A:`packages/cli/src/new.ts:21-70`; A:`packages/cli/src/cli.ts:55-69`.
- A:`packages/core/src/sessions/adapters/claude-code/harness.ts:8-25` (checked).
- A:`packages/core/src/sessions/adapters/hc/hc.ts:84-125`.
- A:`packages/core/src/tasks/domain.ts:16`: playbook name is only `^[a-z][a-z0-9-]*$`.

**Tests:** A:`test/new.test.ts`, A:`test/verify-t0017.test.ts` (not read).

## STATE is `key: value` lines, a blank line, then the request

**Question:** How is STATE read and written?

Keys `project, task, playbook, step, status, note, worktree, branch`; all but `note`
required and non-empty; `status` one of `TODO, IN PROGRESS, WAITING FOR ME, BLOCKED,
DROPPED, MERGED`; `step`/`playbook` free text; `note` one line. A broken file shows as
`UNREADABLE` with the reason in `orq status`. The session finds the file through
`ORQ_STATE`; the path is `$ORQ_HOME/tasks/<id>/STATE`. orq writes it once; the docs say the
playbooks write every change after, including `MERGED`. No skill reads `ORQ_STATE` yet.

**Evidence:**
- A:`docs/state.md`; A:`packages/core/src/tasks/state.ts:22-61`; A:`domain.ts:10`.
- A:`packages/core/src/tasks/status.ts:24-47`; A:`packages/cli/src/status.ts:14-22`.

**Tests:** A:`test/status.test.ts` (not read).

## orqestrai's research playbook (PR #41) delivers a proven report as a PR

**Question:** Describe the research playbook and step on orqestrai main.

Steps triage → research → ship; one gate (BRIEF.md, after one round of scope questions,
then the agent decides the rest). Every claim has a proof: **Docs** (link, quote when the
wording matters), **Command** (command + output; long output in `evidence/`), or **Code**
(`file:line`); otherwise it is marked **not proven** with why, and is never the only
support of the recommendation (the cheapest check that settles it is named as a risk).
Report `docs/research/<topic>.md`: H1 = the question, **Answer**, **Evidence** table
(`# | Claim | Proven | Proof`), **Recommendation**. Ship has a research variant: PR.md is
What and why, Answer, Recommendation, link to the report, not-proven claims named. Never
changes product code. Glossary: "research", not "spike" or "investigation".

PR #41 is **merged** into orqestrai main (2026-12-04 07:38 UTC), not closed.

**Evidence:**
- M:`plugin/skills/workflow/playbook-research/SKILL.md:11-21`.
- M:`plugin/skills/workflow/research/SKILL.md:8-66`.
- M:`plugin/skills/workflow/ship/SKILL.md:8-10,53-58,94`.
- M:`.orqestrai/tasks/T-0016/BRIEF.md`, `LEARN.md`.
- `gh pr view 41 -R saculo/orqestrai`: `MERGED 2026-12-04T07:38:14Z` (ran).

**Tests:** none for skills.

## Open

- How the session works on the worktree when its cwd is the home repo (only `--add-dir`):
  every git and gh call must target the worktree path from STATE. Design, for plan.
- Who writes `MERGED` after the session that opened the PR has ended.
