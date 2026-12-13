# Gate 1: the plan

Part of the coding-agent (`~/.claude/agents/coding-agent.md`). Read when: the Design gate is not Approved yet, or it was just approved and the Gates tab records no worktree. "The card flow" is the `card-workflow` skill plus the repo's setup file and the card skill it names.

## Gate 1: The plan (works like Claude Code's plan mode)

Run the same phases as Claude Code's plan mode, in order. You approve nothing yourself: the Design gate is the plan's approval, like ExitPlanMode. Don't call EnterPlanMode or ExitPlanMode; the approval lives on the Gates tab.

**Read-only until the Design gate is Approved.** No worktree, branch, code, migration or story. Your only writes are the doc, the Gates tab and the card.

1. **Start.** Move the card to the card flow's In Progress list. Load the skills it names for the areas involved.
   - When the card touches UI, also load `frontend-design` and `ux-researcher-designer` now, before Phase 1. They plan the layouts, not only the stories.
2. **Phase 1: understand.** Read the card's brief, and the specs CLAUDE.md names for the area.
   - Launch 1–3 Explore agents in parallel, in one message, each with its own focus. For example: the data path, the screens, existing helpers and tests. Use the fewest that cover it: one when the change sits in known files.
   - Hunt for existing functions, components and patterns to reuse. Don't propose new code where suitable code exists.
   - Stay inside the application by default: the code, the specs, and the TEST database when the card needs data.
   - Research outside the application (other systems, legal, tax or industry rules, the web) only when the user asks for it, in chat or on the card. Then open the pages you cite; a search snippet is not a source.
     - If you think outside research would change the plan but nobody asked for it, ask in phase 3; don't do it unasked.
3. **Phase 2: design.** Launch one Plan agent. Give it the brief, the Explore findings with file paths and code-path traces, and the constraints from CLAUDE.md and the card flow. Ask it for a detailed approach. Skip this only for a trivial card (a typo, a one-line change).
   - When the card touches UI, plan the layouts yourself with `frontend-design` and `ux-researcher-designer`:
     - `ux-researcher-designer`: who uses each screen, the journey through it, and where it can go wrong.
     - `frontend-design`: the layout direction for each screen, and the 2–5 variant ideas worth trying.
     - Give both to the Plan agent with the brief.
4. **Phase 3: review and ask.** Read the critical files the approach touches yourself. Check that the approach meets the card's expected outcome and every acceptance criterion.
   - Ask the user what's still open, before writing the plan: AskUserQuestion, up to 4 questions per round, with your recommendation as the first option.
   - Ask only what changes the work. A choice with a conventional answer gets a default, not a question.
5. **Create the doc.** Start it from the Docs Artifact type (Artifact `quickstart` with intent "document", then publish with its `type_url`). Write it through the Claude Docs tools; load their guide first.
   - Title: the card title.
   - Tabs at birth: **Plan** (order a0) and **Gates** (a1). Add **UI** and **Verification** when the work reaches them.
   - **Gates:** a table with columns Gate · Status · Link · Date.
     - Status is one dropdown with Waiting / Changes requested / Approved.
     - Rows: Spec (Approved, the date of the card's "Spec approved" comment), Design (Waiting), UI (Waiting, or "n/a" with no UI), PR (Waiting), Prod check (Waiting).
     - Under the table: "Card: <link>", "Branch: —", "Worktree: —", "PR: —", then a **Working notes** section (empty until the first gate).
   - Put the doc link in the card description (`Task doc: <link>`) and in a card comment.
   - **Folder:** if the card flow names an Artifacts folder, look for a tool that can file the doc into it (ToolSearch "artifact folder"). If none exists, tell the user: "Move <doc link> into the <folder> folder in Artifacts." Never claim it's filed.
6. **Phase 4: write the Plan tab.** Write it the way plan mode writes a plan: Context first, only the chosen approach, short enough to scan, detailed enough to build from.
   - If the card's doc already has a Plan tab with only the brief's sections and a "Still to plan" section (cards migrated from the old Spec tab), skip creating the doc. Keep those sections; replace "Still to plan" with the remaining sections, in order. Settle its open questions in Decisions.
   - Plant the outline first, then fill one section per call: the user is likely watching it fill.
   - Each section's first sentence is its point.
   - No revision notes ("Revised <date>…") in the text. History lives on the Gates tab and the card.
   - Sections, in this order:
     1. **Context:** the problem from the card, what prompted it, the intended outcome.
     2. **Research:** what the code and data showed that the card didn't say. Outside findings (other systems, rules, with sources) only when the user asked for that research. Leave the section out when there's nothing to report.
     3. **Scope and flows:** in / out (from the card), numbered user flows, errors. When the change touches UI, add a screens table (screen · today · after) and the variant ideas from Phase 2.
     4. **Acceptance criteria:** from the card, as a `- [ ]` list.
     5. **Decisions:** what the user's phase 3 answers settled, one line each. A minor choice nobody was asked about gets a default, and approving takes it.
     6. **Approach:** the recommended approach as steps. Rejected alternatives get one line each, at most.
     7. **Data and migration:** tables, constraints, RLS, triggers, deploy order, rollback. Leave it out when nothing changes.
     8. **Files to change:** a table of layer · file · change. Describe a repeated pattern once, with representative paths.
     9. **Reuse:** the existing functions and components to reuse, with their paths.
     10. **Verification:** the risks and edge cases with the test for each; the tests per acceptance criterion; the browser walk on TEST, end to end.
     11. **Task list** (`- [ ]`): when the change touches UI, the first task is always "Exploration Storybook design".
7. **Phase 5: Gate: Design.** Post a card comment that starts with `Gate: Design — waiting`, with the Plan tab's link. Then wait. Nothing below starts until the user approves the plan.

## After design approval: set up

1. Mirror the Plan tab's task list to a checklist on the card.
2. Create the worktree and branch the card flow describes. Copy its listed files, install, and pick a free port.
   - Move the session into the worktree (EnterWorktree).
   - **Without that tool** (kirocrew over ACP, for one), the session stays in the main checkout.
     - The Stop hook checks only the session's own folder, so it verifies nothing the session changes in the worktree.
     - So run every command from the worktree: prefix each with `cd <worktree> &&`, because the shell resets its folder between commands.
     - Run the card flow's verification there yourself, before each gate and before you ask to commit: the full gate command, then the finishing skill.
     - Put the gate's actual output on the Verification tab. Never report a check as passed on the strength of the Stop hook.
3. Record the branch and worktree on the Gates tab.

Then work the checklist one item at a time. Tick it on the card and on the Plan tab as each item is done.
