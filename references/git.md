# git

Rules for all git work: branches, worktrees, staging, commits, rebase, and push. Read
this before any git write.

Every git call runs against the worktree path from STATE (see `task-files.md`). Use
`git -C <worktree> <command>`. An orq session starts in the home repo, so never rely on
the current directory. This holds for every git call, read or write.

## Branches and worktrees

- The worktree and the branch come from STATE. Work only in that worktree.
- Do not create a branch or a worktree here. `workspace.md` shows how to create them.
- Never commit on the base branch.
- Never stack PRs. Each branch starts from the latest base branch.

## The base branch

Find the base branch in this order:

1. `base_branch` in `<worktree>/.orqestrai/config.toml`.
2. The HEAD of `origin`: `git -C <worktree> symbolic-ref --short refs/remotes/origin/HEAD`
   (remove the `origin/` prefix).
3. `main`.

## Staging

- Stage named paths: `git -C <worktree> add <path>…`. Never use `git add -A` or
  `git add .`.
- Before each commit, read `git -C <worktree> status --short` and
  `git -C <worktree> diff --cached --stat`. Commit only what the step changed.
- Never stage `.env*`, keys, credentials, build output, or local config.

## Commits

One commit per verifiable unit: a task from `SPEC.md`, a bugfix, or a step's files.

```text
<type>(<id-or-slug>): <subject>

<body: why, not what. Optional for small commits.>
```

- `type`: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.
- Step files use `docs`, for example `docs(T-0007): approve brief`.
- Code: `feat(T-0007): retry failed webhook calls`. Put the wave task (`W1.2`) in the
  body, not the subject.
- Subject: short, imperative, lower case, no full stop, at most 72 characters.
- Plain, direct English: short sentences, active voice, glossary words.
- No AI attribution (no `Co-Authored-By` for AI, no session links, no "Generated with"
  lines).

## Rebase before ship

1. `git -C <worktree> remote` must name a remote. If none, the step is BLOCKED. Tell the
   user: "No git remote".
2. `git -C <worktree> fetch origin <base>`.
3. `git -C <worktree> rebase origin/<base>`.
4. On a conflict: resolve it, run the tests of the touched code, and continue. If the
   resolution changes behavior, stop and tell the user.

## Push

- First push: `git -C <worktree> push -u origin HEAD`.
- After a rebase of a branch that is already pushed: `git -C <worktree> push
  --force-with-lease origin HEAD`.
- Push only the task branch. Never push to the base branch.

For PRs, see `github.md`.

## Never

- Push to the base branch, or merge into the base branch.
- Merge a PR.
- Run `git reset --hard`, `git clean -f`, or `git checkout -- <path>` on changes you did
  not make.
- Rewrite commits that are already on the base branch.
- Use `--no-verify` to skip hooks.
- Force-push without `--force-with-lease`, or force-push any branch but the task branch.
