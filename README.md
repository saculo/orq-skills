# orq-skills

Three commands for software engineering work. Each one runs a track of steps with human
gates and fresh-context subagents.

Built on the conventions of [pstack](https://github.com/cursor/plugins/tree/main/pstack)
(`disable-model-invocation: true` on skills) and
[humanlayer/skills](https://github.com/humanlayer/skills) (top-level
`skills/<name>/SKILL.md` with on-demand docs), using the workflows, modeling tools,
principles, and agents of [orqestrai](https://github.com/saculo/orqestrai).

## Commands

Type the command with a request or a task id. Skills never trigger by themselves.

| Command | When it fits | Track |
|---------|--------------|-------|
| `/orq:feature` | New behavior or a change to existing product behavior | triage → plan → impl → verify → learn → ship |
| `/orq:bugfix` | Broken behavior, crash, regression, or failing test | reproduce → fix → verify → ship |
| `/orq:investigate` | Read-only question, spike, audit, or scoping | triage → research → ship |

`/orq:investigate` writes a report in `docs/research/` and ships it as a PR. It changes
no code.

## How a command starts

- With `orq` on PATH: the command runs `orq new` and the task opens in its own session.
- Without `orq`: the command makes a branch and a worktree and runs here.
- With a task id: the command resumes from STATE.

STATE is a file in the task folder. It holds the task state. See
`references/task-files.md`.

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
  feature/                     # Entry command /orq:feature
  bugfix/                      # Entry command /orq:bugfix
  investigate/                 # Entry command /orq:investigate
  triage/                      # Step skills (disable-model-invocation: true)
  plan/
  impl/
  verify/
  learn/
  ship/
  grill/                       # Design-tree grilling
  research/                    # Read-only research step
  problem-class/               # Modeling tools (loaded on demand)
  consistency-unit/
  context-distilling/
  principle-*/                 # Engineering principles (adapted from pstack)
references/                    # Shared docs, loaded on demand
  workspace.md
  task-files.md                # STATE and task files
  messages.md
  git.md                       # All git mechanics
  github.md                    # All gh mechanics
  templates/                   # BRIEF, RESEARCH, SPEC, VERIFY, LEARN, PR, REPORT
agents/
  researcher.md                # Neutral codebase research (read-only)
  implementer.md               # One spec task, test-first, never commits
  verifier.md                  # Drives running app, never reads code
  reviewer.md                  # Hypotheses-first diff review vs spec & standards
  learner.md                   # Extracts at most 5 lasting project updates
scripts/
  check-skills.sh              # Lints layout, frontmatter, links, and banned calls
  check-skills.test.sh         # Tests the lint on broken copies of the tree
```

## Credits

Workflows, modeling tools, and agents from [orqestrai](https://github.com/saculo/orqestrai).
Skill and principle conventions adapted from
[pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT © 2026 Lauren Tan)
and [humanlayer/skills](https://github.com/humanlayer/skills).
