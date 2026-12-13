# Layout standard

Where things live in an app repo. The skills, reviewers and agents assume this
layout; an app's setup file (`.claude/rules/project-setup.md`, section
**Layout**) lists only where it differs.

## Repo roles

| Role                       | Path                    | Holds                                                    |
| -------------------------- | ----------------------- | -------------------------------------------------------- |
| Web app                    | `apps/web`              | The web frontend and its route handlers                  |
| Mobile app                 | `apps/mobile`           | The mobile app or the native shell around the web app    |
| Domain service (per module) | `services/<name>`      | Contracts (schemas, types), services, repositories       |
| Shared utilities           | `packages/utils`        | Pure helpers with no framework or database               |
| Shared UI                  | `packages/ui`           | Components shared by more than one app                   |
| Database                   | `supabase/` (or the stack's folder) | Migrations, seed, config                     |
| Repo scripts               | `scripts/`              | Verify gate, locks, db wrappers, one-off tooling         |
| Specs                      | `.claude/specs/`        | App, domain, database and feature specs                  |

A module owns its service folder and its database schema. Modules talk through
their service's public entry (`index.ts`), never through another module's
internals.

## Frontend folders (inside each app's `src/`)

| Folder        | Holds                                                                 |
| ------------- | --------------------------------------------------------------------- |
| router folder | Routes and pages; its name is the stack's (`app/` for Next.js)        |
| `features/`   | Feature components used by more than one route (a page's own parts sit beside it) |
| `components/` | Shared components and wrappers; `components/ui/` holds generated building blocks |
| `hooks/`      | Data and state hooks                                                  |
| `lib/`        | App-only helpers, API clients, config                                 |
| `server/`     | Server-only code: request handlers' helpers, auth, env                |

## Tests

Tests sit beside what they test: `__tests__/` next to the file for unit tests.
Tests that run against a whole app sit at that app's root: `api-tests/` (real
routes against the test environment) and `e2e/` (browser specs). Database
checks sit with the scripts that run them.

## Reuse search order

Before writing a helper or component, look in this order: the page's own
folder, `features/`, `components/`, `lib/`, `packages/ui`, `packages/utils`.
