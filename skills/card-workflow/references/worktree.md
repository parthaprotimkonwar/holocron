# Worktree (one per card)

## Set up, after design approval

1. `git worktree add <path> -b <prefix>/<slug> origin/<main branch>`; the path
   pattern and prefixes (`feat|fix|chore`): the card skill.
2. Copy the gitignored files the card skill lists into it, then install.
3. Move the session into the worktree (EnterWorktree). The Stop-hook gate checks
   only the session's own folder; work done anywhere else is checked only by
   the full verify command and the PR hook.
4. Dev server on a free port, if the card needs one.
5. Record the branch and worktree on the Gates tab.

**Without EnterWorktree** (kirocrew over ACP), the session stays in the main
checkout. Prefix every command with `cd <worktree> &&`, and run the full verify
command and the finishing skill there yourself. Never report a check as passed
on the strength of the Stop hook.

## The git guard

- Run git one command per call. The guard rejects chained or redirected git.
- Git output can't be redirected: use `git diff --output=<file>`.
- It also refuses any command it can't prove runs no git, such as
  `env -i HOME=… <verify command>` or sourcing an env file first. Put the
  command in a two-line script under `/private/tmp` and run that:

  ```sh
  # /private/tmp/verify.sh
  cd "$1" && exec env -i HOME="$HOME" PATH="$PATH" TERM=dumb <verify command>
  ```

  `bash /private/tmp/verify.sh <worktree>`.

- Never bare `git stash`: the stash is shared across worktrees and sessions.

## After the merge

The cleanup steps: `~/.claude/coding-agent/after-merge.md`. The main checkout
path, the lock status command and whether GitHub deletes merged branches: the
card skill.
