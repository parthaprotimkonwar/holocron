# The card and the task Doc

## The board

- Refer to cards by number (#48). The board name: the card skill.
- New tickets go through the task-creator. A follow-up found mid-card gets a
  placeholder card right away, so it isn't lost.

## The card

- task-creator writes only the brief: `## Problem`, `## Expected outcome`,
  `## Acceptance criteria` (`- [ ]`), `## Out of scope`, and assumptions if any.
  No design on the card. The owner's yes on it is the Spec approval.
- Read every card comment before planning and at every resume, not just the
  newest.
- The card description carries `Task doc: <link>`.
- Checklist: after design approval, mirror the Plan tab's task list onto the
  card. Each PR the card raises gets its own items. Tick each item as you go.

## The Doc

- One Claude Doc per card, created by the coding agent at pickup (tabs and the
  Gates table: `gate1-plan.md`). Its link goes in the card description and in
  the PR body.
- Folder: the Artifacts folder the card skill names. No tool can file a doc
  into a folder yet, so ask the owner to move it. Never claim it's filed.
- Tabs: **Plan** (the Design gate approves it), **Gates** (Status dropdown per
  gate, then the Working notes), **UI** (each variant's link and screenshot, a
  verdict per variant, the pick), **Verification** (the run report summary,
  test results, deviations).
- Research stays inside the app (code, specs, test data). Outside research
  (other systems, tax or legal rules, the web) only when the owner asks for it.
- When the card touches UI, the task list ends with its own item: delete the
  exploration once the winner is built.

## Keeping it current

- Update the card and the Doc on every decision, not only at gates.
- Read the Doc's comment threads at every resume and answer each in its thread.
- When the owner says stop, or the context grows large, write the Working notes
  (done, next, open issues, worktree, branch, port) so a new chat loses nothing.
- No Markdown export of the Doc goes into the repo. The PR still updates the
  system specs it changes (which ones: the card skill).

## UI gate

- Exploration variants (2–5) sit next to the page, in the folder and story
  title the card skill names.
- Show each variant in context on the real screen: start from a "Today" story
  of the screen as it is, and change one thing per variant.
- A UI gate needs the hosted preview link (how to build it: the card skill) on
  the UI tab and in the `Gate: UI` comment.

## Done

- The owner confirms on prod → set Prod check to Approved, move the card to the
  done list and set Trello's complete flag on the card.
- A card that only adds or changes tests has no prod step: it goes straight to
  done after the merge.
- Every wrap-up message offers to move the card to done.
