---
name: research
description: >
  Step skill of /orq:investigate. Triage (one round of scope questions, then an approved
  BRIEF.md) and the research itself: evidence where each claim says how it was proven,
  and a report in docs/research/. Do not run it alone.
disable-model-invocation: true
---

# research

Input: the request in STATE (see `../../references/task-files.md`).
Output: `BRIEF.md`, then `docs/research/<topic>.md`. Long output goes in
`.orqestrai/tasks/<id>/evidence/`.

An investigation answers a question with evidence and a recommendation. It changes no
product code. Load `../principle-prove-it-works/SKILL.md`.

## Triage

1. Read the request in STATE. Read `AGENTS.md`, `CLAUDE.md` and `GLOSSARY.md`, if they
   exist. Look at the reports in `docs/research/`, so you do not answer a question twice.
2. Create `BRIEF.md` from `../../references/templates/BRIEF.md` (see `../../references/task-files.md`).
   Fill the parts that fit an investigation: the **question** (one sentence, in the
   title), the **scope** (what you will look at), what is **out**, and the **decisions**
   (how deep, which sources, what may run on this machine). Remove the parts that do
   not fit.
3. Ask one round of scope questions with `../grill/SKILL.md`. Put the answers in
   `BRIEF.md`. Ask only what you cannot decide yourself. Do not ask a second round.
   Decide the rest and write it in the brief.
4. The gate: the user approves `BRIEF.md`, as `../../references/messages.md` says. It is
   the only gate of this playbook.

## Research

Answer the question in `BRIEF.md`, inside its scope. Do not change product code.

For a question about code, send `researcher` subagents. Give each a neutral question,
not your guess. For separate areas, run 2 or 3 in parallel. Check one or two key
citations yourself.

Every claim in the report says how it was proven. Use one of three proofs:

- **Docs:** a link to the page. Add the quote when the wording matters.
- **Command:** the command to re-run it, and its output. If the output is long, save it
  in `.orqestrai/tasks/<id>/evidence/<name>.txt` (or `.md`), commit it, and link it.
- **Code:** `file:line`.

A claim you could not prove is marked **not proven**, with the reason (blocked page, no
access, no time). A not-proven claim is never the only support of the recommendation. If
the recommendation needs one, name it as a risk. Name the cheapest check that would
settle it.

## The report

Create `docs/research/<topic>.md` from `../../references/templates/REPORT.md` (a short, lowercase name
for the topic). It has the question as the H1, then **Answer** (first), the **Evidence**
table (one row per claim), and the **Recommendation**.

The Recommendation names the risks of not-proven claims. When the user wants to act, it
names the next command: `/orq:feature` or `/orq:bugfix`, with a request.

Keep it short. Commit the report and `evidence/` at the end of the step, as
`../../references/git.md` says. Then ship: `../ship/SKILL.md`, research variant.

## Never

- Change product code. Run no command that changes the user's machine or data outside
  the task worktree, unless `BRIEF.md` allows it.
- Write a claim without a proof or a "not proven" mark.
- Make a not-proven claim the only support of the recommendation.
- Ask a second round of scope questions.
- Write `RESEARCH.md`, `SPEC.md`, `VERIFY.md` or `LEARN.md`.
