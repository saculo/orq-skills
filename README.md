# orq-skills

A prompt-driven orchestrator and skill set for software engineering. Instead of one fixed
workflow, `/orq` reads your prompt, picks a playbook, and runs its steps with human gates
and fresh-context subagents.

Built on the conventions of [pstack](https://github.com/cursor/plugins/tree/main/pstack)
(one router skill with `playbooks/` and `disable-model-invocation: true` on sub-skills)
and [humanlayer/skills](https://github.com/humanlayer/skills) (top-level `skills/<name>/SKILL.md`
with on-demand `references/`), using the workflows, modeling tools, principles, and agents
of [orqestrai](https://github.com/saculo/orqestrai).

## Playbooks

Invoke `/orq <what you want>` (or `/orq <task-id>` in a tracked session). The router picks
the playbook that fits your prompt:

| Playbook | When it fits | Track |
|----------|--------------|-------|
| `feature` | New behavior or a change to existing product behavior | `triage` → `plan` → `impl` → `verify` → `learn` → `ship` |
| `bugfix` | Broken behavior, crash, regression, or failing test | `reproduce` → `fix` → `verify` → `ship` |
| `investigation` | Read-only question, spike, audit, or scoping | `research` → `report` (no code changes) |

## Standalone or with `orq` CLI

`orq-skills` works in two modes:

- **Standalone:** run `/orq <prompt>` in any git repo. No `orq-server` or CLI is needed.
  Playbooks write task files under `.orqestrai/tasks/<slug>/` when needed and use `git`
  and `gh` directly.
- **Tracked (`orq` CLI + server):** when `ORQ_TASK` is set or you pass a task id
  (`/orq T-0001`), the router uses `orq` strictly for mechanics: DB state (`orq show`,
  `orq set-state`), task file templates (`orq create-artifact`), worktree checks, and
  GitHub PR linking.

## Install

### Claude Code / Antigravity CLI (`agy`)

```bash
# Claude Code
claude plugin marketplace add saculo/orq-skills
claude plugin install orq@orq-skills --scope user

# Local checkout
claude --plugin-dir ~/Projects/orq-skills
```

### `npx skills` (Claude Code, Codex, Cursor, and other harnesses)

```bash
npx skills add saculo/orq-skills
```

## Layout

```text
.claude-plugin/
  plugin.json                  # Claude Code / agy plugin manifest
  marketplace.json             # Marketplace catalog
skills/
  orq/                         # Front-door router skill (/orq)
    SKILL.md                   # Routing table, mode detection, lifecycle
    playbooks/                 # Prompt-selected playbooks
      feature.md
      bugfix.md
      investigation.md
    references/                # Loaded on demand
      orq-mechanics.md         # Thin orq CLI/server, git, and gh mechanics
      gates-and-messages.md    # Human gate rules and message shape
  triage/                      # Step skills (disable-model-invocation: true)
  plan/
  impl/
  verify/
  learn/
  ship/
  grill/                       # Design-tree grilling
  git/                         # Branch, staging, commit, rebase, push rules
  problem-class/               # Modeling tools (loaded on demand)
  consistency-unit/
  context-distilling/
  principle-*/                 # Engineering principles (adapted from pstack)
    principle-test-behavior/
      SKILL.md
      references/GUIDELINES.md
agents/
  researcher.md                # Neutral codebase research (read-only)
  implementer.md               # One spec task, test-first, never commits
  verifier.md                  # Drives running app, never reads code
  reviewer.md                  # Hypotheses-first diff review vs spec & standards
  learner.md                   # Extracts at most 5 lasting project updates
scripts/
  check-skills.sh              # Validates frontmatter, structure, and links
```

## Credits

Workflows, modeling tools, and agents from [orqestrai](https://github.com/saculo/orqestrai).
Router, playbook, and principle conventions adapted from
[pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT © 2026 Lauren Tan)
and [humanlayer/skills](https://github.com/humanlayer/skills).
