---
id: T-0020
status: applied
---

# Learn: one command per playbook, STATE kept by the playbooks

<!-- status: draft | applied. Every proposal is already applied in the task branch; the
user accepts it by merging the PR, or asks to drop it. -->

## What happened
Two verify rounds. Round 1 went back to impl on R1: impl, verify and ship ran bare git
(no `-C <worktree>`), so in an orq session (cwd = home repo) they read the wrong tree. R2
(the `playbook` key exception in STATE) and R3 (bare `templates/…` paths in research) were
fixed in the same round. Round 2 passed with one cosmetic finding (R4, a sentence broken by
the R1 fix). The user chose manual checks at the PR for all prompt behavior (Q11); the
lint is the one automated seam (Q10).

## Proposals
| # | Kind | Change | Evidence in this task | Applied in |
|---|------|--------|-----------------------|------------|
| L1 | agent-rules | Every git call in a skill or agent is `git -C <worktree>`, reads too; gh runs in the worktree. | VERIFY round 1 R1 (blocking, 4 files), its fix caused R4 in round 2; SPEC Design | `AGENTS.md` |
| L2 | agent-rules | The `../../references/` rule holds for plain-text paths and templates too, not only links. | VERIFY round 1 R3 (`skills/research/SKILL.md:23,56`); the lint checks only links | `AGENTS.md` |
| L3 | testing | The lint is the one automated seam; new lint rules get a copy-and-break case; prompt behavior is manual at the PR. | SPEC Q10, Q11, B2–B5, Verification plan V1–V6 | `.orqestrai/testing.md` |
| L4 | adr | Playbooks keep task state in a STATE file and never call orq (only `orq new`); the STATE format is a contract with orqestrai. | REQUEST; BRIEF Desired behavior; SPEC Assumptions (T-0017 format) and Risk | `docs/adr/0001-playbooks-keep-task-state-in-a-state-file.md` |

## Considered, not proposed
- Glossary entries (playbook, entry command, step skill, STATE): no `GLOSSARY.md` yet, and
  no term caused confusion in a round. `investigate` vs `research` is settled in BRIEF Q6.
- A verify skill for the plugin: the user rejected it for this task (Q11); not an
  out-of-scope concept, only a choice of proof.
- A lint rule for bare `git` in skills: code change, not a learn change; L1 states the rule.
- Out-of-scope: the user rejected no concept.
