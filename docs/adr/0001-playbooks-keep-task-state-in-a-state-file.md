# 1. Playbooks keep task state in a STATE file and never call orq

**Status:** accepted (T-0020, 2026-12-04)

**Context:** The playbooks read and wrote task state through the orq server
(`orq show`, `orq set-state`, `orq create-artifact`). The plugin did not work without orq,
and orq had to know each step. orqestrai T-0017 made `orq new` open a session with
`ORQ_STATE`, the path to a plain STATE file (`docs/state.md` in orqestrai).

**Decision:** The playbooks write `step`, `status` and `note` in STATE at each step, wait,
gate and drop. Without `ORQ_STATE` they keep the same file at
`.orqestrai/tasks/<name>/STATE` in the worktree. The only orq call is `orq new`, to start
a task when orq is on PATH. Task file templates live in the plugin
(`references/templates/`). `check-skills.sh` bans the old calls.

**Why:** The plugin works with or without orq, and orq only reads a file to show status.

**Cost:** The STATE format is a contract with orqestrai. A format change there needs a
change here (`references/task-files.md`). Two plugins named `orq` are not handled.
