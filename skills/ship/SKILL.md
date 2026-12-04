---
name: ship
description: >
  Ship step. Rebases the task branch onto the base branch, runs the quality gate again,
  pushes the branch, opens the PR with a body built from the task files, and waits for
  the user to merge. Loaded by an orq playbook; do not run alone.
disable-model-invocation: true
---

# ship

Input: the task files (for an `investigate` task, see **Research task**), with `VERIFY.md` `passed` (and `LEARN.md` `applied` when the
playbook includes `learn`).
Output: a pull request, with `PR.md` in the task folder holding its body.

Follow `../../references/git.md` and `../../references/github.md`. Load `principle-prove-it-works`.
The worktree path comes from STATE. Run git and gh against it.

## 1. Rebase

1. `git -C <worktree> remote` must name a remote. If none: set STATE `BLOCKED`
   (`../../references/task-files.md`), headline `**No git remote**`, and stop.
2. `git -C <worktree> fetch origin <base>`, then `git -C <worktree> rebase origin/<base>`.
3. On a conflict, follow `git.md`. If the resolution changes behavior, stop and ask
   (`../../references/messages.md`): headline `**Rebase conflict in <files>**`,
   the conflict as the list, and a question with your recommendation.

## 2. Quality gate, again

Run the quality gate (`verify` step 1). The base branch may have changed under the task.

If a component fails: do not open the PR. Ask (`../../references/messages.md`):
headline `**<command> fails after rebase**`, the last lines of output, and a question
with one recommended way forward. Stop.

## 3. Write the PR body

Create `PR.md` from the template (`../../references/task-files.md`). When `PR.md` already exists (shipping again after changes), update it instead.
Copy from the task files; do not invent:

- **What and why:** from `BRIEF.md` (or `RESEARCH.md` in `bugfix`).
- **Acceptance criteria:** each AC from `SPEC.md` (or bug claim in `bugfix`), with the
  verdict and one line of evidence from the last round of `VERIFY.md`, and the screenshot
  when it has one:
  `![V1](https://github.com/<owner>/<repo>/blob/<sha>/<path>?raw=true)`.
- **For you to check:** each `manual` check from the verification plan, with its steps.
- **Verify:** number of rounds, last quality gate, what review found and impl fixed.
- **Open findings:** "For the PR body" in `VERIFY.md`.
- **Learn:** proposals in `LEARN.md` (if present).
- **Decisions** and **Risk:** from `SPEC.md`. Only what a reviewer needs.

Keep it short. A reviewer reads it in two minutes. Commit it: `docs(<id-or-scope>): ship`.

## 4. Push and open the PR

1. `git -C <worktree> push -u origin HEAD`. If pushed before and rebased, use `--force-with-lease`.
   Never push to the base branch.
2. Title: `<type>(<id-or-scope>): <subject>`, following `git.md`.
3. In the worktree: `gh pr create --base <base> --title "<title>" --body-file <task-folder>/PR.md`.
4. Report the open PR (`../../references/messages.md`; no question). Set STATE
   `WAITING FOR ME`, note = the report headline. Stop:

   ```markdown
   **PR #<n> ready: review and merge** <url>
   - ✅ AC1 ✅ AC2 ✅ AC3
   - Manual checks for you: <…, or none>
   - Open findings: <n> (<most serious, in a few words>)
   ```

## Research task

Playbook `investigate`. Input: `BRIEF.md` approved, and the report in `docs/research/`.
No `VERIFY.md` or `LEARN.md` is needed. There is no quality gate on product code.
Steps 1 and 4 stay the same. Skip step 2. In step 3, `PR.md` has only:

- **What and why:** from `BRIEF.md`.
- **Answer:** from the report, with a link to `docs/research/<topic>.md`.
- **Recommendation:** from the report. Name the claims marked "not proven".

The PR holds only the report and the task files.

## After the PR is open

- **Merge** is the user's. `MERGED` and `DROPPED` are written only by the merge check in
  `../../references/workspace.md`, when the user comes back to the task. Ship never merges.
- **The user asks for changes** (in this session or as PR comments): treat them like
  verify findings. Run `impl`, then `verify`. Run `learn` only if the change taught
  something new. Then ship again: rebase, gate, push, update `PR.md`, and run
  In the worktree: `gh pr edit <url> --body-file <task-folder>/PR.md`.

## Never

- Merge the PR, approve it, or push to the base branch.
- Open the PR when the quality gate fails.
- Require `VERIFY.md` or `LEARN.md` for an `investigate` task.
- Put in the PR body a verdict that is not in `VERIFY.md`.
