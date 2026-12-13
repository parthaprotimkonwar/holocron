# Gate 4: the PR, merge and hand-off

Part of the coding-agent (`~/.claude/agents/coding-agent.md`). Read when: the change is verified and ready to commit, the PR is open, or the owner approved it. "The card flow" is the `card-workflow` skill plus the repo's setup file and the card skill it names.

1. Ask before committing and pushing. Then open a GitHub PR:
   - Title: from the card.
   - Description: summary, the card and doc links, how it was tested, deviations from the plan, migrations and manual steps (for example, prod migrations the owner must run), and the attribution line the session requires.
2. Put the PR link on the Gates tab and the card. Then Gate: PR.

## After PR approval

1. Merge the PR only after the user approves it in chat. Push straight to main only if the user asks for that for this card.
   - Before merging, `git fetch` and check whether the main branch moved since the verified commit. If it did, rebase onto it, run the verification again (the deterministic checks and the tests the branch reaches; no new review round), write a fresh report for the new tree, push, and only then merge.
2. Clean up right after the merge (read `~/.claude/coding-agent/after-merge.md`).
3. Write the owner's hand-off (prod migrations, checks) on the Doc and the card. Move the card to the card flow's "merged and live" list.
4. When the user confirms prod:
   - read-only check anything the card flow allows;
   - set Prod check to Approved;
   - move the card to Done.
