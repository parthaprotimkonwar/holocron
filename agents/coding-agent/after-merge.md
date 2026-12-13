# After the merge: clean up

Part of the coding-agent (`~/.claude/agents/coding-agent.md`). Read when: the card's PR is merged and the Gates tab records no cleanup. "The card flow" is the `card-workflow` skill plus the repo's setup file and the card skill it names.

## After the merge: clean up

Run this as soon as the card's PR is merged, whoever merged it. At step 0, if the card's PR shows as merged but the Gates tab doesn't record a cleanup, do it then. That covers a PR the user merged on GitHub themselves.

1. **Confirm the merge:** `gh pr view <number> --json state,mergeCommit` must say `MERGED`. If it doesn't, stop; there's nothing to clean.
2. **Update the main checkout** (the folder the card flow names as the main checkout, not the worktree):
   - only if it's on the main branch and has no uncommitted changes, run `git pull --ff-only` there;
   - otherwise leave it alone, and tell the user which branch it's on and what's uncommitted. Someone may be working there.
3. **Remove the worktree:** run `git worktree remove <path>` from the main checkout.
   - If it has uncommitted changes, stop and ask. Never pass `--force` without the user's OK.
   - Removing it frees any lock the card flow holds for this worktree. Check with the card flow's status command.
4. **Delete the branch:**
   - locally: `git branch -d <branch>`. Use `-d`, which refuses an unmerged branch. If it refuses after a squash merge, check the PR is merged, then use `-D`.
   - on GitHub: `git push origin --delete <branch>`, unless the card flow says GitHub deletes merged branches by itself. An "already deleted" error is fine.
5. **Record it** on the Gates tab: "Cleaned up <date>: worktree removed, branch deleted, main checkout at <commit>". Or note what you left and why.
