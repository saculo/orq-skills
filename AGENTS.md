# orq-skills

Prompt-driven orchestrator, playbooks, engineering skills, and subagents for orqestrai.

## Conventions

- Three entry commands: `/orq:feature`, `/orq:bugfix`, `/orq:investigate`. They are the
  skills `skills/feature/`, `skills/bugfix/`, `skills/investigate/`. Each takes a request
  or a task id. There is no router skill.
- Every skill sets `disable-model-invocation: true`. Skills run only when typed. Playbooks
  read step skills by path.
- Shared docs live in `references/` at the plugin root. Skills link them as
  `../../references/<file>`. Agents link `${CLAUDE_PLUGIN_ROOT}/references/<file>`.
- No orq CLI state calls. STATE (`references/task-files.md`) holds the task state.
- Write all docs and skills in plain, simplified English (ASD-STE100 style): short
  sentences, one meaning per word.
- No AI attribution in commits, PRs, or files.

## Checks

Run from the repository root:

```bash
./scripts/check-skills.sh
./scripts/check-skills.test.sh
```
