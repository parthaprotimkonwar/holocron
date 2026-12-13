# Environments, migrations and the schema lock

Names, refs and commands: the card skill. The rules:

## Environments

- Two environments at least: **test** (the dev app points at it) and **prod**.
  A retired project stays listed as retired; never point anything at it.
- Refs and database URLs come only from the env file the card skill names.
  Scripts read them through guards that fail closed. Tests use fixture refs.
- Test: writes, test data and test-schema pushes are fine without asking. Do it
  and mention it.
- Prod is read-only for agents. Queries run in a read-only transaction. Never
  edit prod hosting settings for a test.

## A migration

- Forward-only; never edit an applied one.
- Update the schema spec and the generated types the card skill names.
- Never a raw migration push: use the wrapped commands, which name the target
  and ask for a typed confirmation on a destructive prod step.

## The schema lock

1. The status command names the holder.
2. Before the card's first push of a new migration, take the lock in the
   background. It waits while another worktree holds it, which can take days.
   An interrupted wait keeps waiting until the release command cancels it.
3. Number the migration while you hold it: the next free number on the main
   branch. Until then it carries a pending name, which the push command and the
   PR hook refuse.
4. A branch with no new migration needs no lock.
5. The lock is held until the PR merges and the worktree is removed; removing
   the worktree frees it. Release it early only for an abandoned card.
6. At every resume, if the card needs the lock and the worktree no longer
   holds it, take it again. Taking a lock you hold is safe.

## Prod migrations

- The owner runs the prod push from a pulled main checkout. The agent never
  does.
- A drop or rename ships after the code that stops using it has deployed. A
  column the hot paths read must reach prod before the merge.
- Write this hand-off on the Doc and on the card.
