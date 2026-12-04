# Testing

## What can be tested here

- The one automated seam is `scripts/check-skills.sh`: a lint on the repository tree
  (layout, frontmatter, banned orq calls, links to `references/`).
- Each lint rule has a case in `scripts/check-skills.test.sh`. A case copies the tree to a
  temp folder (`make_copy`), breaks one thing, and expects exit 1 and the file name on
  stderr (`expect_reject`). A new lint rule gets a new case in the same shape.
- Prompt behavior (start, resume, STATE updates, gates, ship) runs only in a live agent
  session. No verify skill drives one. Plan marks those checks `manual`; the user runs
  them at the PR.
