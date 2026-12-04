---
name: grill
description: >
  Design-tree grilling. Asks the user questions one frontier at a time, finds code facts
  first, and records every answer at once. Loaded by triage and plan; do not run alone.
disable-model-invocation: true
---

# grill

You and the user reach a shared understanding of one task. Questions follow the **design
tree**. The step that loads this skill gives you two things: the file where answers go
and the kind of decisions to grill.

## The design tree

Decisions depend on each other. Write the open decisions down, each with the decisions it
depends on. Keep this list in the step's file so a restart can rebuild it.

The **frontier** is every open decision whose prerequisites are settled: the questions you
can ask now without guessing at an answer you have not heard. Example, "retries for the
webhook sender":

- D1 Which failures are retryable? (depends on nothing)
- D2 Retry inline or in the background? (nothing)
- D3 Does the background queue survive a restart? (D2 = background)
- D4 Backoff and max attempts? (D2)
- D5 What does the caller see after the last failure? (nothing)

Round 1 asks D1, D2, D5. If the answer to D2 is "inline", D3 is gone and D4 changes.
Round 2 asks the new frontier.

## A round

1. **Find the facts first.** A question about what the code does, what exists, or how
   something works today is a fact, not a decision. Get it yourself. For more than a quick
   look, start `researcher` with neutral questions. Never ask the user a fact.
2. **Ask the whole frontier** in one message (`../../references/messages.md`):

   ```markdown
   **<step> round <r>: <what these questions decide>**

   **Q<n> - <title>:** <the question, with the options and what each one means>
   - Recommended: <your answer> - <why>
   ```

   Number questions across rounds and steps (never restart at Q1). Word each question so
   that "yes" accepts your recommendation. A question whose answer depends on another
   question in the same round waits for the next round.
3. Wait for the user (set STATE `WAITING FOR ME`, `../../references/messages.md`) and end your turn.
4. **When the user answers**, write each answer into the step's file at once, one line:
   `Q<n> <decision>: <answer>`. Then recompute the tree: an answer can settle, add, or
   remove decisions.

An answer that is unclear or contradicts an earlier answer becomes a new question for the
next round. Say which answers conflict.

## Domain words while you grill

Load `principle-model-the-domain`. While you grill:

- **Check terms against `GLOSSARY.md`.** "The glossary says Cancellation is X; you seem
  to mean Y. Which one?"
- **Sharpen vague words.** "Account: the Customer or the User?"
- **Make it concrete.** Invent a short edge-case scenario that forces a precise answer.
- **Check claims against the code.** "You say partial cancel exists; the code cancels
  whole orders. Which is right?"

When a term is settled, add or update it in `GLOSSARY.md` at once:

```markdown
## <Term>
<What it is, in one or two sentences. No implementation details.>
_Avoid_: <other words for the same thing>
```

Only domain terms go there, not general programming words.

A term that means two things, or a concept nobody can place, is a signal for
`context-distilling`. Load it only then. Keep it calm: one signal, a few questions, then
back to the tree.

## ADRs

Offer an ADR (`docs/adr/NNNN-<slug>.md`, a few sentences: context, decision, why) only
when all three are true: the decision is hard to reverse, a reader would be surprised
without the context, and there was a real trade-off. Otherwise the decision stays in the
step's file.

## Done

The frontier is empty: every branch visited, nothing silently assumed. Anything you still
assume is written under **Assumptions** in the step's file so the user sees it at the gate.
