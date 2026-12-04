# Playbook: investigation

Use for read-only questions, spikes, architecture walkthroughs, audits, or scoping before
writing code.

**Read-only contract:** never edit application code, never commit code changes, and never
open a PR unless the user explicitly asks to save a spike report document.

## Steps

Run the steps in this order.

| Step | Action | Writes | Done when | Next |
|------|--------|--------|-----------|------|
| `research` | Neutral codebase / doc research | `RESEARCH.md` (if tracked) or notes | Every question answered with `file:line` or command evidence | `report` at once |
| `report` | Structured findings report | Chat summary (or `docs/spikes/<slug>.md` if asked) | User has clear findings, evidence, and options | stop |

## Step 1: research

Load `principle-prove-it-works` and `principle-attack-the-premise`.

1. Break the user's prompt into 2–7 concrete, neutral questions about how the system works
   today (data flow, boundaries, constraints, failure modes, tests).
2. For separate areas, run 2–3 `researcher` subagents in parallel, each with its own
   questions.
3. Verify the key `file:line` citations yourself before citing them. Separate what you
   **read** from what you **ran**.
4. If the user asked a feasibility or tool spike, check real behavior or official docs. Say
   explicitly what was proven live vs read from docs only.

## Step 2: report

Present a concise, structured report:

- **Direct answer:** 1–3 sentences answering the core question up front.
- **Findings:** one header per finding stating what is true, backed by `path:line` or
  command output.
- **Open questions / gaps:** anything that could not be settled without running live or
  asking a stakeholder.
- **Recommended next step:** if the user wants to act on this, name the playbook that fits
  (`feature` or `bugfix`) and why.

In tracked mode, write `RESEARCH.md` and mark the task `WAITING FOR ME` with the report
summary so the user can decide whether to close it or switch to `feature` / `bugfix`.

## Ends with

Verified, evidence-backed answers and zero unwanted edits to the repository.
