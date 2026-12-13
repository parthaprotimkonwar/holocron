---
name: backend-core
description: Generic backend and data-path rules - layering, services, repositories, input validation, errors, migrations, module boundaries, client call chain, logging. Load for any server-side or data-path change.
---

# Backend core

Also load the stack skills the setup file (`.claude/rules/project-setup.md`)
names for the data path (`nextjs`, `supabase`: their `references/backend.md`),
and read the app's backend area file it names (hotel-app:
`.claude/app-rules/backend.md`). That file supplies every concrete value:
paths, packages, class names, schemas, commands. When a value is missing, ask.

Assume the stack the setup file names in every plan. Do not add other
databases or auth providers without explicit instruction.

## Layering

```text
Route      → Service          → Repository          → Database
(validate)   (business logic)   (single-table CRUD)
```

- **UI routes** import service singletons from the app's services barrel. Never query the database directly.
- **Services**: business rules, permission checks, orchestration across repositories. Import repository singletons. Return typed data; throw the app's service error on a business-rule failure. Never call the database client directly.
- **Repositories**: 1:1 with a table. Wrap the client call, unwrap its result and error, throw the app's repository error on failure. No business logic, no cross-table joins; services orchestrate. Named exceptions are listed in the area file.
- **Types**: generated row and insert types for database rows; types inferred from the request/domain schemas in service signatures.
- Each repository and service has an interface (`I{Entity}Repository`, `I{Entity}Service`) in an `interfaces/` folder beside it.

### Singletons (no constructor injection)

- Repositories are stateless (client created per method call), so they are safe as singletons.
- A barrel in the repositories folder and one in the services folder export the singleton instances. Register every new repository or service there.
- Services import repository singletons directly.

### Errors

- Repository error: database failures (constraint violations, connection errors).
- Service error: business-rule failures (`FORBIDDEN`, `NOT_FOUND`, `CONFLICT`).
- A repository error bubbles through the service when the service has nothing to add.
- One error handler, called in every route's `catch`, maps both to HTTP: service error → its status (400/403/404/409); repository error → 500, except the database's bad-input codes → 400; a body that does not parse → 400.
- A caller's malformed request is a 400, never a 500. Refuse a malformed entity id before any database call; a signed-out caller still gets 401 first.
- An amount too large to store is a 400, never a 500. Cap every money or quantity field in a request schema at its column's size, then chain the field's own lower bound and message.

## Module boundaries

- Each module owns its database schema. Tables, views, functions and triggers live in module schemas, never in the default schema.
- **Module-to-module foreign keys are forbidden**, except the bridges the area file names. A new one needs an explicit decision and an update to that list.
- Cross-cutting tables use the polymorphic pattern: `entity_type TEXT + entity_id UUID + CHECK (entity_type IN (...))`, not one id column per entity type. Triggers in the shared schema clean up on entity delete.
- Module packages mirror the database schemas. Each has a browser-safe contracts entry (schemas, types) and a server-only entry (repositories, services). Contracts carry no Node built-ins and no server-only imports.
- A consumer that is not the server app imports contracts only, never a server entry. Enforce it with a lint boundaries element, not review.
- Module-level singletons used across packages load lazily (dynamic import inside a method) to avoid circular load chains.
- A module mock (`vi.mock`) replaces every export. To keep the rest, spread the actual module, or import the unmocked symbols from a separate subpath. So keep error classes and client factories on their own subpaths.
- A new module package copies an existing one's layout (contracts, server, dual-entry manifest) and is added to the lint boundaries elements.

## Validation and contracts

- Validate every external input with a schema: bodies, query and path params, forms. Never trust a raw request body or form data.
- Schemas sit per domain: entity schemas, API request/response schemas, form schemas, and a barrel. Import from the barrel. Form schemas import shared nested schemas from the entity file instead of copying them.
- Derive types from schemas. Reuse schemas between server and client. Prefer small composable schemas.
- Database enum values are the source of truth: declare enums as string literals matching them.

## API design

- Schemas are the single source of truth for request, response and error shapes.
- Request: runtime safe-parse. Response: a type annotation on the result (`const result: ResponseType = await service.method(...)`), no runtime parse on output.
- An endpoint with no body still defines an empty object request schema.
- Every route carries the OpenAPI annotations the app's generator scans.
- **Authorization lives in services**, not routes or repositories.
- A route about one entity starts with the app's entity-auth helper, which loads the caller, their roles and the entity row in one call.

| Type | Pattern | Example |
| --- | --- | --- |
| Request | `{Action}{Entity}RequestSchema` | `CreateGuestRequestSchema` |
| Response | `{Action}{Entity}ResponseSchema` | `CreateGuestResponseSchema` |
| Paginated | `List{Entity}sPaginatedResponseSchema` | `ListBookingsPaginatedResponseSchema` |
| Service interface | `I{Entity}Service` | `IGuestService` |
| Repository interface | `I{Entity}Repository` | `IGuestRepository` |

### Pagination

New lists are page-based, through the app's pagination helpers:

- Request `?page=&page_size=` (coerced, with a default and a max page size), extended with the list's filters. Response `{ items, page, page_size, total, total_pages }`.
- Repository: exact count, a stable order (`id` as tie-break), a range from the page. Handle a page past the last row: the service serves the clamped page.
- Aggregates over the filtered list go in a separate `…/summary` endpoint keyed on the filters only. When list and summary need identical filtering, put the filter in one database function both call.
- Client: page state in the URL; export across pages by fetching all; page queries keep the previous data while loading.
- Don't copy older hand-rolled lists.

## Client call chain

Client components never call `fetch()` directly: hook → call function →
endpoint constant. Layers, hook rules and component roles:
`references/client-call-chain.md`.

## Database workflow

- The app's database spec is the source of truth for schema (tables, relations, indexes, constraints, row security, triggers). Read it while planning; update it on every schema change.
- Migrations are forward-only. **Never edit an applied migration.** Apply only through the app's wrapper command.
- A new migration takes the app's schema lock before its first push, and is numbered under it.
- After any schema change, update the generated types.
- When planning a data change, propose: the spec update, the migration SQL, the repositories needed or changed, the services that use them, the UI that calls those services.

## Logging

- Log through the app's logger facade. Never `console.*` for something worth keeping, never a provider SDK; only the facade's provider folder imports it. Lint blocks both.
- Every successful mutation logs, declared once in its hook's `meta`. Every `catch` rethrows or logs, passing the error as `{ error: err }`.
- Name events `area.action`. Attributes are flat primitives: ids, codes, counts. Never personal data or typed text.
- In tests, mock the logger module and assert its calls; never reach into the facade's internals.
- The provider sits behind the facade. To switch, implement it in the provider folder, register it, change the facade config.
