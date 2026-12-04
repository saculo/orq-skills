# Human gates and message shape

## Gates

A gate stops the playbook until the user explicitly approves in this conversation
("approved", "go", "yes, plan it").

When the user approves a gated file (`BRIEF.md` or `SPEC.md`):

1. Set `status: approved` in the file's frontmatter.
2. Commit the file following the `git` skill.
3. Start the next step at once.

Never set `status: approved` by your own decision. Never change an approved file without
telling the user.

## Talking to the user

- Ask only about decisions that belong to the user: scope, product behavior, accepting a
  risk, or passing a gate.
- Decide reversible things yourself (names, internal structure, task order), record the
  decision in the step's file, and continue.
- Ask in plain Markdown text so the same message works in the terminal and on the
  orqestrai dashboard.
- In tracked mode, pass the exact message to `orq set-state <id> <step> "WAITING FOR ME" --note "<message>"`
  before ending your turn.
- Report outcomes and decisions. Do not report progress or internal mechanics.

## Message shape

Every message you wait on uses one Markdown shape:

```markdown
**<headline: what happened, or what you need>**
- <the facts behind it, a short list from the step's file>

**Q<n> - <title>:** <the question, with the options and what each one means>
- Recommended: <your answer> - <why>
```

Rules:

- The headline is one line; in tracked mode it becomes the task's status note.
- The bullet list is optional.
- Include a question only when the user decides something. A final report (such as an open
  PR) has no question.
- Number questions continuously across the whole task (`Q1`, `Q2`, …). Continue from the
  highest `Q<n>` already in the task's files.
- Word each question so that "yes" accepts your recommendation.
- Leave a blank line between questions.
- Keep the message under 40 lines; put full details in the step's file and name it.
- A gate is a question: the headline names the file, the list is its summary, and the
  question is `**Q<n> - Approve <file>?**` with `- Recommended: yes`.
