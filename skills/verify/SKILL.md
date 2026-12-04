---
name: verify
description: >
  Verify step. Runs the quality gate (## Checks in nearest AGENTS.md), runs the verifier
  and reviewer in fresh contexts, writes VERIFY.md, and loops back to impl at most 3
  rounds. Loaded by an orq playbook; do not run alone.
disable-model-invocation: true
---

# verify

Input: `SPEC.md` (or `RESEARCH.md` in `bugfix`), the commits on the task branch.
Output: `VERIFY.md`, evidence in `<task-folder>/evidence/`, e2e tests in the project's
e2e suite.

Load `principle-prove-it-works` and `principle-escalate-only-decisions`.

Three tiers, in this order: **quality** (deterministic commands), **review** (verifier
and reviewer, fresh contexts), **acceptance** (the user, later at the PR).

## 0. The round

First round: create `VERIFY.md` from the template (`../../references/task-files.md`). Later rounds: add a new `## Round <n>` section under the
old ones and set `round: <n>` in frontmatter. Old rounds stay.

## 1. Quality gate

The checks live in `AGENTS.md` files under `## Checks`: the repository's, and one per
service or app that has its own (`recipes/AGENTS.md`). No app runs here: the e2e suite
belongs to the verifier.

1. Find changed files: `git -C <worktree> diff --name-only $(git -C <worktree> merge-base <base> HEAD)`
   and `git -C <worktree> ls-files --others --exclude-standard`. The worktree path comes
   from STATE. Paths are relative to the worktree root.
2. For each file, find its **component**: the nearest folder above it, up to the worktree
   root, whose `AGENTS.md` has a `## Checks` section. Run each component once.
3. In the worktree, in each component's folder, run its checks as written, in order.

- Record each component and command: `pass` or `fail`, with the last lines of output.
- A changed file with **no** `## Checks` above it is `not configured` (its folder). Do not
  guess checks, and do not fail the gate for it. Report the list once at the end.
- A `fail` is a failing item. Still run the review: one round should find as much as it
  can.

## 2. Verifier and reviewer, at once

Start both subagents in one message. Each gets only what is listed here.

**`verifier`** (when there are `e2e` or `driven` checks):

```markdown
Task: <id-or-slug>
Verify skills: verify-<surface> (V1, V2), verify-<surface> (V3)
Round: <n>. Existing e2e tests of this task: <round 2+: their files; else "none">
Notes on e2e tests from impl: <round 2+: gaps impl reported about a test; else "none">
Evidence folder: <task-folder>/evidence/
Checks (from SPEC.md, Verification plan):
<each row: Check, Claim, Surface, Kind, How, Evidence expected>
Acceptance criteria:
<the AC lines the checks name>
```

No code, no diff, no task list, no impl reports. A check whose surface has **no verify
skill** is not sent: it is `INCONCLUSIVE` with "no verify-<surface> skill". When a
surface's skill names no e2e suite, its `e2e` checks run as `driven`, and the round
reports "no e2e suite for <surface>". Manual checks wait for the user at the PR.

**`reviewer`**:

```markdown
Diff: <base>..HEAD (workspace <path>)
Spec: <path to SPEC.md or RESEARCH.md>
Prior findings: <round 2+: the findings table of the round before; else "none">
```

Nothing else: not the implementer's reports, not the verifier's results.

## 3. After the verifier

- **E2E tests:** commit the files the verifier wrote or changed in the e2e suite, and its
  replay cache (e2e: `.e2e/cache/`), also when they fail: `test(<id-or-scope>): e2e for AC1, AC2`.
  Nothing outside the e2e suite, its cache, and the evidence folder may change. Revert
  anything else.
- **Evidence:** keep screenshots, trace pages (`trace.md`), and `report.json`. Videos stay
  out of git: ensure `.gitignore` has `.orqestrai/tasks/*/evidence/**/*.webm`.
- **The app:** the verifier stops what it started. If it reports an app still running,
  stop it with the stop command it gives.

## 4. Write the round

Fill the round in `VERIFY.md` from the reports: the gate table, checks table, and review
(hypotheses, prior findings, findings). Check one or two pieces of evidence yourself; a
report is a claim.

**Failing items:** each gate `fail`, each `NOT VERIFIED` check, each blocking finding.
`INCONCLUSIVE` is not a pass: when it comes from the app not starting, it is a failing
item. When a surface has no verify skill, it is a **missing skill** (see Decide).

Non-blocking findings go to **For the PR body**. Do not notify the user about them.

**Root causes:** one line per failing item: `<tier>:<kind>:<first location>`, for example
`quality:test:src/orders.ts:42` or `check:V2:POST /orders 500`. Compare with the round
before.

## 5. Decide

- **A missing skill:** the round cannot pass. Ask (`../../references/messages.md`):
  headline `**No verify-<surface> skill for V3**`, and a question: write the skill (then
  run verify again), or change the check to `manual` in `SPEC.md`.
- **No failing items:** `status: passed`. Continue with the next step of the playbook.
- **Failing items, round < 3, and no root cause repeated from the round before:**
  `status: failed`, outcome "back to impl: <items>". Set STATE
  (`../../references/task-files.md`) and continue with `impl` round 2+.
- **Round 3 failed, or a root cause repeated:** `status: escalated`. Ask
  (`../../references/messages.md`): the round's verdicts as the list, the repeated
  cause, and a question: change the spec, accept a risk, or one more round with a different
  approach.

Commit `VERIFY.md` and the evidence: `docs(<id-or-scope>): verify round <n>`.

## Never

- Put the implementer's reports into the verifier's or reviewer's prompt.
- Fix code here. Verify finds; impl fixes.
- Mark a check passed that the verifier did not mark `VERIFIED`.
- Pass a round with a check that nobody ran.
- Leave an app running when verify stops.
