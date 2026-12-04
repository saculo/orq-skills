# Playbook: bugfix

Use for broken behavior, a crash, a regression, or a failing test where the expected
behavior is already known.

If investigation shows the expected behavior is unclear or requires a product decision,
switch to the `feature` playbook (ask the user first).

## Steps

Run the steps in this order.

| Step | Skill / Action | Writes | Done when | Next |
|------|----------------|--------|-----------|------|
| `reproduce` | Reproduce + root cause (below) | `RESEARCH.md` | Bug is reproduced (or disproved) and root cause is named with `file:line` | `fix` at once if scope is clear; gate if ambiguous or cannot reproduce |
| `fix` | `impl` (focused single-wave fix) | failing test + minimal fix, committed | Regression test fails before fix, passes after fix, quality gate green | `verify` at once |
| `verify` | `verify` | `VERIFY.md`, `evidence/` | `VERIFY.md` has `status: passed` | `ship` at once; back to `fix` on `failed` (max 3 rounds); wait on `escalated` |
| `ship` | `ship` | `PR.md`, PR | PR is open, waiting for user | stop: the user merges |

## Step 1: reproduce (and find root cause)

Load `principle-fix-root-causes` and `principle-attack-the-premise`.

1. Read the report and any error output. Look at the code only enough to name the area.
2. Start `researcher` with neutral questions about how that area works today (do not put a
   guessed fix in the questions). Write findings into `RESEARCH.md`.
3. Reproduce the bug with a failing test or exact command. Record the command and output.
   - If you cannot reproduce it, stop and ask the user for missing steps or environment
     details (`references/gates-and-messages.md`).
4. Trace from symptom to root cause: the first place the system made a wrong decision or
   failed to handle a valid state. Check if the same fault exists elsewhere in the repo.
5. **Light gate check:**
   - If the root cause is clear, the fix is small, and expected behavior is unambiguous:
     record the root cause and planned regression test in `RESEARCH.md` and proceed to
     `fix` at once.
   - If fixing it changes public behavior, breaks a contract, or has real trade-offs: stop
     and ask the user with your diagnosis and recommended fix.

## Step 2: fix

Load `git`, `principle-fix-root-causes`, `principle-smallest-change`, and
`principle-test-behavior` (and its `references/GUIDELINES.md`).

1. Write a failing test at the highest fast seam that reproduces the bug. Run it and see
   it fail for the right reason.
2. Make the smallest change that fixes the root cause (not a guard that hides it). Fix the
   same pattern elsewhere if step 1 found duplicates.
3. Run the quality gate (`verify` step 1).
4. Commit following `git`: `fix(<id-or-scope>): <subject>`.

## Step 3 & 4: verify and ship

- Run `verify`. In `bugfix`, `RESEARCH.md` (with the bug claim and regression test) stands
  in for `SPEC.md` when reviewing the diff.
- Skip `learn` unless the bug revealed a recurring rule or test gap worth keeping; if so,
  run `learn` before `ship`.
- Run `ship`.

## Ends with

An open PR with a regression test that failed before the fix and passes after, `VERIFY.md`
passed, and no root-cause workarounds.
