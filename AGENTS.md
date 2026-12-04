# orq-skills

Prompt-driven orchestrator, playbooks, engineering skills, and subagents for orqestrai.

## Conventions

- One front-door router skill: `skills/orq/SKILL.md`. It routes prompts to playbooks in
  `skills/orq/playbooks/` and loads on-demand docs from `skills/orq/references/`.
- Every non-router skill in `skills/<name>/SKILL.md` sets `disable-model-invocation: true`,
  so only `/orq` triggers automatically and playbooks load sub-skills explicitly.
- Deep documentation and guidelines live in `references/` next to `SKILL.md` and load on
  demand.
- Write all docs and skills in plain, simplified English (ASD-STE100 style): short
  sentences, one meaning per word.
- No AI attribution in commits, PRs, or files.

## Checks

Run from the repository root:

```bash
./scripts/check-skills.sh
```
