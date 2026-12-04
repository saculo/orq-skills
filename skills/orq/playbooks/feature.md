# Playbook: feature

Use for new behavior or a change to existing product behavior that needs a brief, a spec,
code, tests, and a PR.

## Steps

Run the steps in this order.

| Step | Skill | Writes | Done when | Next |
|------|-------|--------|-----------|------|
| `triage` | `triage` | `RESEARCH.md`, `BRIEF.md` | `BRIEF.md` has `status: approved`, or task is `DROPPED` | `plan` at once; stop if dropped |
| `plan` | `plan` | `SPEC.md` | `SPEC.md` has `status: approved` | `impl` at once |
| `impl` | `impl` | code, tests, one commit per task | every wave committed, tests green | `verify` at once |
| `verify` | `verify` | `VERIFY.md`, `evidence/`, e2e tests | `VERIFY.md` has `status: passed` | `learn` at once; back to `impl` on `failed`; wait for user on `escalated` |
| `learn` | `learn` | `LEARN.md`, applied proposals | `LEARN.md` has `status: applied` | `ship` at once |
| `ship` | `ship` | `PR.md`, PR, link `gh-pr` | PR is open, waiting for user | stop: the user merges |

## Gates

- `BRIEF.md` (after `triage`): user approves problem and scope.
- `SPEC.md` (after `plan`): user approves ACs, seams, waves, and verification plan.

## Ends with

An open PR, `VERIFY.md` with `status: passed`, `LEARN.md` with `status: applied`, and (in
tracked mode) the PR linked to the task.
