# github

Rules for all GitHub work with `gh`: open a PR, edit its body, and read its state.

Run `gh` with the worktree as its directory: `(cd <worktree> && gh <command>)`. The
worktree path comes from STATE (see `task-files.md`). An orq session starts in the home
repo, so never rely on the current directory. For branch and push rules, see `git.md`.

## No gh

If `gh` is not installed, or `gh auth status` fails, tell the user. Say what is missing
and how to fix it. Set the step to BLOCKED and stop.

## Open a PR

```bash
(cd <worktree> && gh pr create --base <base> --title "<title>" --body-file <task-folder>/PR.md)
```

- `<base>` is the base branch (see `git.md`).
- `<title>` follows the commit format: `<type>(<id-or-slug>): <subject>`.
- The body is `PR.md` in the task folder.

## Edit a PR

After a change, update `PR.md`, push the branch (see `git.md`), then run:

```bash
(cd <worktree> && gh pr edit <url> --body-file <task-folder>/PR.md)
```

## Read the PR state

Get the PR of the task branch:

```bash
(cd <worktree> && gh pr view <branch> --json number,url,state)
```

`<branch>` is the branch from STATE. `state` maps to STATE like this:

| `state` | Action on STATE |
|---------|-----------------|
| `MERGED` | Write `MERGED`. |
| `CLOSED` | Write `DROPPED` with the note "PR closed without merge". |
| `OPEN` | Change nothing. Tell the user the PR is still open, with its URL. |

If `gh pr view` finds no PR for the branch, change nothing and tell the user.

## Never

- Merge a PR.
- Approve a PR.
- Push to the base branch.
