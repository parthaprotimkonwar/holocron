# Browser tests

Paths, ports, projects, fixtures and helpers: the area file.

The test-environment guard, run ledger, tags, builders, teardown and sweeper
are the API harness's; `e2e/` never copies them. Money on screen is matched
with the app's own formatter, never a hand-built currency string.

## Add a browser test

1. Give the flow a scenario ID and a row in the app's scenario list.
2. Create `e2e/<area>/<flow>.spec`; title it `<ID> · <the flow in plain words>`.
   A flow that crosses modules and roles lives in the cross-module area.
3. Import `test` and `expect` only from the support folder's test file. Take
   data from fixtures; add a fixture when a spec needs a fresh row of its own,
   and create it inside the run's organization.
4. Drive screens through one helper per screen; add one when a screen is new. A
   helper does what a person does there and owns its locators. Steps across
   screens that several specs in one area repeat go in that area's steps file.
5. A spec run as another role sets the role option in a describe block named
   for the role; the browser starts signed in as it.
6. Cut the flow into named steps, and end with a database check of what was
   saved (status, totals, payments) when money or stock moves.
7. A new role maps to the pool actor it uses (add the actor first if none
   fits) and its entity; a new device size gets its own project.
8. Run the new spec twice; both green before the PR.

## Rules

- Locators: by role with the accessible name, then by label, then by text, with
  the words on screen. No CSS, XPath or test ids; an element without an
  accessible name gets one in the app, in the same PR. When two fields share a
  label on one screen, the placeholder is the fallback, with a comment saying
  which field it means.
- Scope before matching (the dialog, then its button), and check the role: a
  control that navigates is a link, not a button. Never pick the first of
  several copies; scope to the one you mean.
- Never wait a fixed time. Wait on assertions that retry (visible, URL, count).
  Toasts are asserted by their exact words in the notifications region; words
  the server makes up take an anchored pattern. On a phone toasts cover footer
  buttons, so wait for them to clear before pressing one.
- Specs never share rows: each makes its own through a fixture. A per-item
  balance means each spec starts from its own item and the stock it seeds.
- Money is exact: work out the expected amount from the seeded prices (say why
  in a comment), wait for the screen to show it, and assert the saved rows
  equal it. Never scrape a number off the screen and compare it with itself.
- Numbers the app counts per entity (ticket and bill numbers) are read from the
  database, never assumed: other specs share the entity.
- A spec never signs in: the browser starts with the role's saved login, which
  global setup keeps renewed. Only the sign-in spec uses the form, and it takes
  a rate-guard slot first. A cross-role flow opens a second browser as the
  other role.
- Dates are the property's time zone; the browser runs on the same clock, so a
  date picker's "today" agrees. Pick a date by the field's label.
- Focused tests are forbidden and retries are 0, so a flaky test fails loudly.
  No console output; use step titles and annotations.
- A real bug the suite finds gets its own card and an expected failure with
  `[bug #NN]` in the title until the fix ships. A workaround that keeps a flow
  testable says so in a comment naming the card.
- Before a PR, run the areas the change touches once, and each new or edited
  spec twice; run everything for shared code. Not part of the gate or the Stop
  hook. Never reuse a dev server already on the test port.
