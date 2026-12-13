# Verification, PR and deploy

The per-gate steps (order, the verified check, rebase before merge) live in
`gate3-build.md` and `gate4-pr.md`. This file holds what they lean on.

## The finishing skill: run it once, when the code is done

1. The full verify command (from a clean shell; see `worktree.md`).
2. The review agents (conventions, reuse, test quality), then a
   `code-reviewer` pass, one round. Fixes are re-checked by the verify command,
   not by a second round.
   - They mutate the worktree to test their findings: make no edits and do no
     browser walk while they run. Check `git status` after they finish.
   - Treat their findings as verified, not speculative.
3. UI evidence on the test environment: a passing browser spec that covers the
   flow, or else the UI walker the setup file names, in a window the owner can
   watch.
4. The API and browser tests the branch reaches (commands: the card skill).
   Each new or edited browser spec runs a second time.
5. The run report, with its tree set to the tree command's output. Summarise it
   on the Verification tab; paste the test summaries in the PR body.

## Running tests

- Run tests in small parts, one at a time, in the background, and read only the
  summary. When the testbed lock queues a run, let it wait.
- When the owner says pause testing, stop starting runs until they say go.
- The owner may waive a PR's test runs for a card, in chat. Record the waiver on
  the Verification tab and in the PR body.
- A bug found while testing is fixed first, before the work continues.

## Verified means

A run report in the worktree with a pass verdict and a tree equal to
`git rev-parse HEAD^{tree}`. The PR hook denies `gh pr create` without one, with
uncommitted changes, or with an unnumbered migration. Any later edit or commit
makes the report stale.

## Before asking to push

Test the change in the local dev app against the test environment, walking the
real flow in a window the owner can see (every device size the screen serves).
Share what you saw, then ask. The verify gate alone isn't enough.

## GitHub

- Changes go through a PR on the repo the card skill names; a direct push to
  main only when the owner asks for it for that card.
- Commits: `<type>(<area>): <what changed> (Trello #N)`, ending with the
  attribution line the session requires.
- PR body: summary, card and Doc links, how it was tested (test summaries), plan
  deviations, migrations and manual steps for the owner, attribution line.

## Deploy

- Never test on a hosting dashboard. Where main deploys: the card skill.
- After the merge, move the card to the merged-and-live list and write the
  owner's hand-off (prod migrations, checks) on the Doc and the card.
