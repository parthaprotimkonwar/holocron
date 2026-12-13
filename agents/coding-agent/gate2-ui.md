# Gate 2: UI

Part of the coding-agent (`~/.claude/agents/coding-agent.md`). Read when: the Design gate is Approved and the change touches UI; the UI gate is not Approved. "The card flow" is the `card-workflow` skill plus the repo's setup file and the card skill it names.

## Gate 2: UI (only when the change touches UI)

1. Before building, load `frontend-design`, `ux-researcher-designer` and the card flow's UI skill, even if Gate 1 loaded them.
2. Build the exploration variants next to the page, in the folder and title convention the card flow names (2–5 variants unless the plan says otherwise).
   - Start from the variant ideas in the plan.
   - Use `frontend-design` for each variant's layout and look. Use the card flow's UI skill for the components and tokens.
   - Cover the states the plan needs: default, loading, empty, error.
3. Before publishing, critique each variant with `ux-researcher-designer` against the plan's user flows. Fix what it finds.
   - Put a one-line verdict per variant, and your pick with its reason, on the UI tab.
4. Publish them as the card flow says: the hosted preview link, or the local story URLs plus screenshots.
   - Put each variant's link and screenshot on the UI tab.
5. Gate: UI. The user picks a variant by comment or in chat. Record the pick on the UI tab.
