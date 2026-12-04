---
id: T-0020
status: passed
round: 2
---

# Verify: one command per playbook, STATE kept by the playbooks

## Round 1

### Quality gate
| Command | Result | Evidence |
|---------|--------|----------|
| `./scripts/check-skills.sh` | pass | `OK: 23 skills, 3 entry commands, 12 references, 5 agents validated.` |
| `./scripts/check-skills.test.sh` | pass | B1, B2 (skill), B2 (agent), B3, B4, B5: PASS |

### Checks (verifier)
No `e2e` or `driven` checks: V1–V6 are `manual` (Q11) and wait for the user at the PR.
V7 (B1–B5) is in the quality gate.

### Review (reviewer)
**Hypotheses:** (1) the ban list is too strict or too loose; (2) agent links are not
checked; (3) workspace.md gets the lookup order or the merge check wrong; (4) step skills
run git/gh in the session cwd, not the worktree from STATE.

**Prior findings:** none (round 1).

| # | Axis | Finding | Confidence | Blocking | Where |
|---|------|---------|------------|----------|-------|
| R1 | Spec | impl, verify and ship run bare git (changed files, status, push) with no `-C <worktree>`; git.md's rule covers only writes. In an orq session (cwd = home repo) the quality gate reads the wrong tree. | 80 | yes | skills/verify/SKILL.md:32-33, skills/impl/SKILL.md:79, skills/ship/SKILL.md:23,59 |
| R2 | Spec | "Switching playbooks" sets `playbook` in STATE, but task-files.md says only `step`, `status`, `note` change. | 80 | no | skills/feature/SKILL.md:41, skills/bugfix/SKILL.md:44, references/task-files.md:75 |
| R3 | Standards | research names templates as bare `templates/BRIEF.md`, `templates/REPORT.md`; from the skill folder they do not resolve. | 75 | no | skills/research/SKILL.md:23,56 |

### Outcome
back to impl: R1. R2 and R3 are small and fixed in the same round, so they do not ship.

Root causes:
- review:R1:skills/verify/SKILL.md:32

## Round 2

### Quality gate
| Command | Result | Evidence |
|---------|--------|----------|
| `./scripts/check-skills.sh` | pass | `OK: 23 skills, 3 entry commands, 12 references, 5 agents validated.` |
| `./scripts/check-skills.test.sh` | pass | B1–B5: PASS |

### Checks (verifier)
None automated; V1–V6 manual at the PR (Q11).

### Review (reviewer)
**Hypotheses:** (1) bare git/gh reads remain outside the named lines; (2) the `playbook`
exception contradicts the STATE rule; (3) template paths still do not resolve; (4) the
fixes broke the lint. None confirmed.

**Prior findings:** R1 fixed (verify, impl, ship, learn and three agents use
`git -C <worktree>`; gh runs in the worktree; git.md covers reads and writes). R2 fixed
(`task-files.md` names the `playbook` exception). R3 fixed (`../../references/templates/…`).

| # | Axis | Finding | Confidence | Blocking | Where |
|---|------|---------|------------|----------|-------|
| R4 | Standards | A broken sentence after the R1 fix: "…and run" / "In the worktree: `gh pr edit …`". | 80 | no | skills/ship/SKILL.md:88-89 |

### Outcome
passed

## For the PR body
- R4: a broken sentence in `skills/ship/SKILL.md:88-89` ("…and run" / "In the worktree: `gh pr edit`").
