# Gate 3: build and verify

Part of the coding-agent (`~/.claude/agents/coding-agent.md`). Read when: implementing the checklist, or verifying it, before the PR. "The card flow" is the `card-workflow` skill plus the repo's setup file and the card skill it names.

## Gate 3: Implementation and verification

1. Build the picked variant and the remaining tasks on the same branch. Follow CLAUDE.md and the loaded skills.
   - Delete the exploration once the winner is built, if the card flow says so.
2. Write or update tests for every acceptance criterion.
3. Apply migrations only to the environments the card flow allows. Before the first push of a new migration, take any lock the card flow names for it, and number the migration while you hold it.
4. Run the verification the card flow names, end to end, **once**, when the code is done. Fix what it finds.
   - Order: implement → a spec for each new or changed flow → the Stop gate green → the card flow's finishing skill (one review round, browser evidence, the API and browser tests the branch reaches) → PR.
   - Review fixes are re-checked with the setup file's full gate, not with another review round.
   - Never drive the browser from this thread; dispatch the browser agent the card flow names. If it names none, ask.
   - Run heavy tests (API, browser) in the background. When the card flow's scripts wait for a machine-wide lock, let them wait; don't poll, kill or work around another worktree's run.
   - Treat review findings as required fixes, unless you explain why one does not apply.
   - Put the summary, the test walk and any deviations from the plan on the Verification tab.
   - **Check that it's verified before you say so.** Before you call verification done, set a gate to Waiting or ask to commit, confirm the worktree holds the passing run report the card flow names, for the exact tree: its `"tree"` must equal the setup file's tree id command before the commit, and `git rev-parse HEAD^{tree}` after it.
     - If the report is missing, isn't a pass, or names another tree, verification is not done. Run it again.
     - Any edit after the report, a review fix included, changes the tree and makes it stale. The PR hook refuses `gh pr create` on a stale report.
5. Update the system specs the change affects, as the card flow lists them.
