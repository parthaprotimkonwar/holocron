---
name: card-workflow
description: Generic rules for taking a Trello card from brief to prod with the coding agents — stages, approvals, gate comments, the task Doc, worktree, verification, PR, locks, environments. Load with the repo's own card skill (named in its setup file), which supplies the values.
---

# Card workflow

One card goes brief → plan → UI → build → PR → merge → prod check. The card
holds the brief; the task Doc holds everything after it. The repo's **card
skill** (named in `.claude/rules/project-setup.md`; `card-flow` in hotel-app)
supplies every value this skill leaves open: list names, commands, paths,
environments. When a value is missing there, ask.

## Stages

| Stage                           | List role (names: the card skill) |
| ------------------------------- | --------------------------------- |
| Inbox                           | backlog                           |
| Ready (brief on card, no Doc)   | ready                             |
| Design, UI, implementation      | in progress                       |
| Needs attention                 | stays in progress                 |
| Merged and live, owner checking | merged and live                   |
| Owner confirmed on prod         | done                              |

"Done" includes any prod migration. There are no labels: a gate is a card
comment that starts with `Gate: Design`, `Gate: UI`, `Gate: PR` or `Blocked:`.

## Approvals and hard stops

- Approval comes only from the owner: in chat, or a row set to Approved on the
  Doc's Gates tab. "start working on <Plan link>" means Design is approved.
- Ask before every commit and before every push. They are separate approvals.
- Merge only after the owner approves the PR in chat.
- Production is read-only for agents. Writes to the test environment need no
  asking: do them and mention them.
- Never write a database or project ref into a file; refs come from the env
  file the card skill names. Never run a raw migration push; use the card
  skill's wrapped commands.

## Locks

A lock is a machine-wide queue for one shared thing, named by the card skill:

- **Testbed:** one API run, browser run or walk at a time. The test scripts
  take it themselves; a second run waits. Let it wait; never kill or work
  around another worktree's run.
- **Schema:** one card changes the shared test schema at a time. Take it before
  the card's first push of a new migration; removing the worktree frees it. At
  every resume, take it again if the work needs it and it is no longer held.

## Where a new rule goes

A rule the owner settles is written into a repo, never into Claude or KiroCrew
memory, as part of the card's change:

- generic to every app (how cards, gates, reviews work) → holocron: this skill,
  a gate file or a core skill;
- one app's value or procedure → that app's card skill or setup file;
- an area convention → the app's area skill; an always-true invariant →
  the app's CLAUDE.md.

Memory keeps only personal how-to-work preferences.

## References (read the one for your step)

| Step                                                   | File                       |
| ------------------------------------------------------ | -------------------------- |
| Card brief, Doc, Gates, checklist, comments, UI, Done  | `references/card-doc.md`   |
| Worktree setup, the git guard                          | `references/worktree.md`   |
| Verification, running tests, the PR, merge, deploy     | `references/verify-pr.md`  |
| Environments, migrations, the schema lock, prod        | `references/environments.md` |
