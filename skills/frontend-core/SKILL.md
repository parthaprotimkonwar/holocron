---
name: frontend-core
description: Stack-neutral UI rules. Load whenever you build or edit anything visual - a page, screen, component, wrapper, button, badge, form, table, dialog, empty or loading state, colour, theme, or a story/preview - or ask which component or variant to use.
---

# Frontend core

Also load the stack skill the setup file names (`nextjs` for Next.js) and read
the app's UI area file the setup file names (in hotel-app:
`.claude/app-rules/ui.md`). This skill holds the rules for any stack; the stack
skill holds the framework's; the area file holds the app's paths, names and
values. Where this skill says "the app's X", the area file names it.

## Code style

- Use the language's strict mode and current framework APIs, no legacy ones.
- Keep modules and files small and focused.
- Use the app's absolute import alias everywhere. A same-folder barrel may use
  relative imports.
- A simple component keeps all its code in one entry file. A complex one splits
  into sub-files, with the entry file as the barrel that stitches them.
- Log through the app's logger, never the console (CLAUDE.md, _Logging_).

## Where files live

- A page's own components sit beside it, at the most specific route level.
  Shared by sibling pages: move them to the parent route.
- Global hooks, contexts and providers live in the app's global folders.
  Page-local ones sit beside the page, by the same pattern.
- A page-local hook goes in a hooks folder beside the page, never loose among
  components. A data hook joins its domain's existing hook file, not a new
  per-action file.
- A component folder with several components splits into sub-files behind a
  barrel.
- Place files by these rules even when neighbours don't follow them. No lint
  checks placement, so ask the conventions reviewer to check it.
- Where tests live and how they are named: the `testing` skill.
- Generated building blocks (`components/ui/`) are internal. Pages and feature
  components never import them; every block a page needs has a wrapper in
  `components/<component>/`.

## Reuse before you build

Check in this order:

1. The app's existing wrappers in `components/<component>/`.
2. The stack's component library: add the block, then write a wrapper for it.
3. Only then a fully custom component.

Pages and features import the wrapper, never the building block.

**Wrapper-first.** Before using a library component, read its docs for every
sub-pattern (a skeleton's form, table and card shapes) and write a wrapper
sub-component for each, exported from the barrel. Wrappers expose a clean
props API (`title`, `description`, `footer`, `variant`); low-level parts
(headers, titles) stay internal. A composite wraps its parts into one
high-level component, so a UI change lives in one place.

## Banned native patterns

| Pattern                         | Use instead                                        |
| ------------------------------- | -------------------------------------------------- |
| Native confirm                  | The app's confirm dialog                           |
| Native alert                    | A toast or an inline alert                         |
| Native prompt                   | A dialog with a form input                         |
| Native date input               | The app's date picker (form variant in forms)      |
| Text loading ("Loading...")     | A skeleton matching the layout's shape             |
| Raw table element               | The app's data table                               |
| Raw select element              | The app's Select or Combobox (below)               |
| Raw button element in app code  | The app's Button                                   |
| A dialog or drawer's raw parts  | The props-based dialog or drawer wrapper           |

### Select or Combobox?

- **A list from data that can grow** (items, suppliers, staff): a searchable
  combobox, or its form-field version in a form.
- **A fixed short enum** (status, unit, payment method; about 5 options or
  fewer): a plain select, or its form-field version. A search box on three
  options is friction.
- A filter picker that can't be cleared offers an "All …" option first, mapped
  to no filter.
- A picker with no visible label (say, in a table cell) passes an accessible
  label.

## Buttons, badges, variants

- One Button component, not one per behaviour. Props select action, link or
  icon-only. An icon-only button must carry an accessible label.
- **Always pass `variant` explicitly** on buttons, badges and alerts, never
  rely on the default. Intent stays grep-searchable.
- Shared wrappers take semantic props (`variant`, `size`, `fullWidth`, …), not
  style overrides. Only building blocks take raw styling.
- A status-to-variant map gives defaults; each page owns its choice, so one
  status may differ between pages.
- Every destructive action confirms through the confirm dialog in its
  destructive style.

## Icons

Use icons to reinforce meaning on action buttons, menu items, empty states and
nav links. Icon + text for primary actions; icon-only for compact table action
columns. Import icons one by one. The app's area file names the set, size and
mapping.

## Forms

- Every form uses the app's form library with a schema resolver. Form schemas
  live where the area file says.
- Standard fields use the app's shared form-field components (pass the form
  and a type-safe name). Hand-wire a field only for bespoke inputs (custom
  pickers, multi-checkbox arrays, file uploads).
- Show field-level errors, not just a form-level alert. Every field carries
  short helper text with business context.

## Pages and lists

- Every page wraps its content in the app's page shell, on **every** return
  path (loading, error, success).
- **Loop bodies are named components.** When a list renders through a loop
  (`.map()`), extract each item's markup into a named component (`GuestCard`,
  `RoomTypeRow`), even for simple rows. Co-locate it beside the page.

## Theme tokens only

- Never hardcode colours in app code: no hex, `rgb()`/`hsl()`/`oklch()`, or
  palette names. Use the theme's semantic tokens (destructive, success,
  warning, info, muted…). Only the building blocks and the theme config are
  exempt.
- Links use the app's contrast-safe link token, never the primary colour.
- Use semantic typography tokens, never raw or arbitrary font sizes.

## Accessibility

- WCAG 2.1 AA contrast: **4.5:1** normal text, **3:1** large text (≥18px, or
  ≥14px bold).
- Interactive elements don't rely on colour alone (WCAG 1.4.1): add an
  underline, border or icon.

## Stories and previews

- Every shared UI component has a story (or the stack's preview). A UI task
  that creates a component lists the story in its acceptance criteria.
- A story that seeds data turns off refetching, so the seed is not refetched.
- **Exploration variants** (a UI gate) live beside the page they explore, even
  for a page that doesn't exist yet; never in a top-level folder. Shared mocks
  go in the nearest common parent's exploration folder.
  - Build on the real page, never from scratch: screenshot it on TEST, then add
    a **Today** story that rebuilds it from its real components and data inside
    the real chrome. Each variant is Today plus one change. A changed
    production component is a local copy marked "Copy of X; the only change:
    Y".
  - Implementation starts after the owner picks a variant. Deleting the
    exploration folder is its own task item.
