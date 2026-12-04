---
name: git
description: >
  Git rules: branches, worktrees, staging, commit messages, rebasing, and pushing. Load
  before any git write (branch, commit, rebase, push).
disable-model-invocation: true
---

# git

## Branches and worktrees

- **Tracked mode:** `orq start` creates the branch `orq/<id>-<slug>` and its worktree. Do
  not create branches or worktrees yourself. Work only in the task's worktree.
- **Standalone mode:** never commit on the base branch (`main` / `master`). Branch from
  the latest base branch (`git checkout -b orq/<slug>`) before making changes. Never
  stack PRs.

## Staging

- Stage named paths: `git add <path>…`. Never use `git add -A` or `git add .`.
- Before each commit, read `git status --short` and `git diff --cached --stat`. Commit
  only what the step changed.
- Never stage `.env*`, keys, credentials, build output, or local config.

## Commits

One commit per verifiable unit: a task from `SPEC.md`, a bugfix, or a step's files.

```text
<type>(<id-or-scope>): <subject>

<body: why, not what. Optional for small commits.>
```

- `type`: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.
- Step files use `docs`, for example `docs(T-0007): approve brief`.
- Code: `feat(T-0007): retry failed webhook calls`. Put the wave task (`W1.2`) in the
  body, not the subject.
- Subject: short, imperative, lower case, no full stop, at most 72 characters.
- Plain, direct English: short sentences, active voice, glossary words.
- No AI attribution (`Co-Authored-By` for AI, session links, or "Generated with" lines).

## History

- Rebase the task branch onto the base branch before `ship`: `git rebase origin/<base>`.
- On conflict: resolve it, run the tests of the touched code, continue. If the resolution
  changes behavior, stop and tell the user.
- Force-push only the task branch, and only with `--force-with-lease`.

## Never

- Push to the base branch or merge into the base branch.
- Run `git reset --hard`, `git clean -f`, or `git checkout -- <path>` on changes you did
  not make.
- Rewrite commits that are already on the base branch.
- Use `--no-verify` to skip hooks.
