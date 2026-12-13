## Project setup

<!-- Copied from holocron/templates/project-setup.md by bin/setup-project.sh.
     Read by the coding agents and loaded into every session, so keep it short:
     a map of values, not rules. The rules live in CLAUDE.md, the card skill and
     the area skills named below. Never put secrets or database refs here. -->

### About

- Project: <what the app does, its modules, its market>
- Users: <who uses it; whether there is a customer-facing app>
- Stack: <monorepo tool; each app and package with its framework; database,
  hosting, error reporting>

### Commands

- Install: `<cmd>`. Dev server: `<cmd>` (port <n>); in a worktree, a free port:
  `<cmd>`.
- Unit tests: `<cmd>`; one package: `<cmd>`.
- API tests: `<cmd for the branch>`, `<cmd for the uncommitted diff>`. Browser
  tests: `<cmd>`.
- Lint and types: `<cmd>`, `<cmd>`.
- Full gate: `<verify cmd>`, from a clean shell. Tree id a report needs:
  `<tree cmd>`.
- Storybook (or other component preview): `<cmd>` (<url>).

### Skills (load before working in that area)

Each area skill is generic. The app's own values and rules for that area sit
in its area file; read it with the skill.

| Area                                           | Skill                             | Area file   |
| ---------------------------------------------- | --------------------------------- | ----------- |
| A card: board, Doc, gates, worktree, PR, locks | `card-workflow` + `<card skill>`  | —           |
| Pages, components, forms, theme, stories       | `frontend-core` + `<stack skill>` | `<ui file>` |
| Data path: tables, migrations, services, API   | `backend-core` + `<stack skill>`  | `<file>`    |
| Any test                                       | `testing` + `<stack skill>`       | `<file>`    |
| Before finishing any change                    | `verify-change`                   | `<file>`    |

### Environments and database

- Test: `<name>` (`<env file>` points at it). Production: `<name>`. Refs and
  database URLs come only from `<env file>`.
- Test writes and `<test push cmd>` need no asking. Production is read-only for
  agents.
- Migrations: `<folder>`, forward-only; lock: `<lock cmd>`. Steps: the card
  skill.

### Layout

The repo follows holocron's `templates/layout.md`. Where it differs:

- <role>: `<path>` (instead of `<standard path>`)

### Helper agents

Values the generic reviewers and the UI walker read.

- Area skills by diff: data path → `<skill>`; UI → `<skill>`; tests →
  `<skill>`.
- Specs folder: `<path>`.
- Mechanical checks that run before the reviewers: <linters, invariant scripts
  and what they cover>.
- Reuse search folders: `<path>`, `<path>` (beyond the layout standard's).
- Coverage bar on changed lines: <n>%.
- UI walker: `<browser-walker for web | a device walker for mobile>`.
- Environment check before a walk: <the element or text that names the
  environment and the ref, and where it is defined>.

### Conventions

- CLAUDE.md holds the golden invariants. Read it.
- Ask before every commit and before every push. Merge only after the owner
  approves the PR in chat.
- A settled rule is written into a repo (`card-workflow`, the card skill, an
  area skill or CLAUDE.md), never into memory.
