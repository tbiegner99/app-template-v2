<!--
SYNC IMPACT REPORT
==================
Version change: 2.1.0 → 2.2.0

Added sections (ported from the come-back constitution, genericised):
  - XVII. Mobile Form Inputs — shared input components only; no raw TextFormField.
  - XVIII. Application Logging Standards — level guidance, per-layer logging, PII rule,
    privileged-action audit rule.
  - XIX. ER Diagram as Modeling Guidance — docs/er-diagram.mmd is a guide kept in sync with
    migrations.
  - XX. UTC Timestamp Discipline — UTC end-to-end; convert only at display.
  - XXI. Styling Conventions — semantic colors, CSS Modules, FlexRow/FlexColumn, mobile built-ins.
  - XXII. Enumerated Values Over String Literals.
  - XXIII. Web Responsiveness — no horizontal scroll at phone/tablet widths.

Modified sections:
  - X. Database Migrations — migrations MUST be idempotent.
  - XI. Backend (Go) — request logging carries http_status; non-2xx logged at warn/error.
  - III. Offline-First — rationale reworded to be app-neutral.

Not ported (come-back specific): Server-First Writes, Soft Deletes for Synced Records,
Backend API Documentation (OpenAPI), non-HTTP service rules.

Version change: 2.0.1 → 2.1.0

Added sections:
  - XVI. Testing Standards — new "Widgetbook Catalog Coverage" subsection: every new/changed
    shared widget under mobile/lib/components/** must have a matching Widgetbook catalog entry
    under mobile/widgetbook/lib/use_cases/**, enforced via the pre-push hook (.husky/pre-push)
    today, with CI enforcement to follow once a CI pipeline exists for this repo.
    See specs/012-widgetbook-docs/.

Version change: 2.0.0 → 2.0.1

Modified sections:
  - XVI. Testing Standards — added numeric-prefix naming rule for both Playwright and mobile E2E
    spec files (e.g. 01-login.spec.ts); applies to web/apps/control-center/test/e2e/ and
    test/mobile/e2e/

Version change: 1.9.0 → 2.0.0

Added sections:
  - XVI. Testing Standards — unit test 85% coverage enforcement via Husky pre-push hook,
    integration test data helper requirements, web/mobile E2E setup/teardown rules,
    test-only API access policy

Version change: 1.8.0 → 1.9.0

Added sections:
  - XV. Server-Side Pagination & Filtering — all bulk list endpoints must be POST /<resource>/list
    with PaginationParams body, PagedResponse[T] envelope, domain field mapping, and frontend
    Table/useServerTableParams integration pattern

Version change: 1.7.0 → 1.8.0

Modified principles:
  - IV. Internationalisation (i18n): expanded with web-specific pattern — TranslatedText for
    JSX content, dictionary.translate() for prop strings, all keys in translations.json,
    dot-notation key hierarchy required

Version change: 1.6.0 → 1.7.0

Added sections:
  - XIV. Web Form Inputs — all form inputs must use TextInput (and other form components) from
    @__SLUG__/components; raw <input>, <select>, or <textarea> HTML elements are prohibited

Version change: 1.5.0 → 1.6.0

Added sections:
  - XII. Icon Usage — all icons must be re-exported through @__SLUG__/components Icons.tsx;
    no direct @mui/icons-material imports outside the components package

Version change: 1.4.0 → 1.5.0

Added sections:
  - XIII. Web Frontend Data Layer — all HTTP calls must go through datasource/mapper; no direct
    fetch/axios calls permitted in views, controllers, contexts, hooks, or services

Version change: 1.3.0 → 1.4.0

Added sections:
  - XI. Backend (Go) Standards

Version change: 1.2.0 → 1.3.0

Added sections:
  - X. Database Migrations

Version change: 1.1.0 → 1.2.0

Modified principles:
  - II. Strict MVC Layering: controllers MUST call service layer, never datasources directly

Added sections:
  - IX. Routing (go_router, routePath/displayName on every page, central AppRouter)

Version change: 1.0.0 → 1.1.0

Added sections:
  - VIII. Database Table Conventions

Templates reviewed:
  - data-model.md for 002-favorites-side-menu updated to comply

Version change: (none) → 1.0.0 (initial ratification)

Modified principles: N/A (initial)

Added sections:
  - Core Principles (I–VII)
  - Offline-First & Connectivity
  - Architecture Layering
  - Governance

Removed sections: N/A

Templates reviewed:
  - .specify/templates/plan-template.md ✅ compatible
  - .specify/templates/spec-template.md ✅ compatible
  - .specify/templates/tasks-template.md ✅ compatible

Deferred TODOs:
  - TODO(DEVELOPMENT_WORKFLOW): PR/review process and CI gates to be defined in a future amendment.
-->

# __DISPLAY_NAME__ Mobile Constitution

## Core Principles

### I. Component Reusability

All reusable UI elements MUST be extracted into shared components. Every UI element MUST be
designed for reuse before being placed inline in a screen. Files MUST NOT exceed 500 lines;
any file approaching this limit MUST be split by responsibility.

**Rationale**: Prevents duplication, reduces regression surface, and keeps screens readable.

### II. Strict MVC Layering

The codebase MUST enforce a three-layer separation:

- **Datasource layer**: All server and database interactions MUST go through a wrapper client
  (e.g., `HttpClient`, `DBClient`). Raw calls MUST NOT appear in services or controllers.
- **Service layer**: Business logic lives here. Services call datasources; they MUST NOT contain
  view logic or direct UI state.
- **Controller layer**: Owns data-load state and exposes it to the view. Controllers MUST NOT
  contain view-rendering logic. Views MUST NOT contain data-fetching or business logic.
  Controllers MUST call the service layer exclusively — direct datasource calls from a
  controller are not permitted.

**Rationale**: Clear boundaries make testing, refactoring, and onboarding predictable.
Services remain the single place where business rules live, making them independently
unit-testable without a controller or UI in the loop.

### III. Offline-First

The UI MUST operate exclusively off the local database or P2P/Bluetooth connections unless a
feature specification explicitly states otherwise. Server sync is a background operation; it MUST
NOT be a prerequisite for any UI interaction. Connectivity loss MUST NOT degrade core
functionality.

**Rationale**: Users' network coverage is unreliable or absent at times, and the app must keep
working through it. Safety-relevant flows in particular cannot depend on connectivity.

### IV. Internationalisation (i18n)

All user-facing text MUST be translated. Hardcoded strings in UI code are not permitted.
Translation keys MUST be defined before a screen is considered complete.

**Web frontend (control-center)**:
- All translation keys MUST be defined in `src/i18n/translations.json` before use.
- Keys MUST use hierarchical dot notation: `controlCenter.<domain>.<key>`
  (e.g. `controlCenter.manageUsers.title`). Shared cross-domain keys use `controlCenter.common.<key>`.
- JSX text content → wrap with `<TranslatedText i18nKey="..." />` from `@__SLUG__/components`.
- Prop strings (labels, placeholders, tooltips) → call `dictionary.translate('...')` via
  `const { dictionary } = useI18n()` from `@__SLUG__/components`.
- Raw string literals rendered as visible text are **prohibited** in pages, controllers,
  and shared components.

**Rationale**: Multilingual workforces require full localisation for safety-critical
instructions to be understood correctly.

### V. Rust Handles Document Compilation

All Typst document compilation MUST be performed by the Rust FFI library. Flutter code MUST NOT
implement document-generation logic. The Flutter layer is responsible only for invoking the
Rust interface and rendering results.

**Rationale**: Keeps the document engine portable, testable in isolation, and free of UI
framework constraints.

### VI. Standardised Theming & Gutters

All colours, typography, spacing, and gutters MUST be defined in the central theme. Inline
style values (magic numbers, hardcoded colours) are not permitted in widget code.

**Rationale**: Visual consistency and the ability to retheme globally without touching
individual screens.

### VII. Platform Support

The app MUST support both iOS and Android. Any feature that cannot be delivered on both
platforms simultaneously MUST be explicitly scoped and approved before work begins.

### VIII. Database Table Conventions

Every database table MUST include a `date_created` column (ISO-8601 UTC text, set on insert,
never updated). Tables whose rows are updatable MUST also include a `last_modified` column
(ISO-8601 UTC text, updated on every write). These columns are set by the datasource layer, not
by the database engine.

Display ordering of rows MUST use a meaningful data column (e.g. display name, timestamp)
rather than a dedicated `sort_order` integer unless an explicit user-controlled drag-to-reorder
feature is specified. When the natural sort key is a display name, order alphabetically
ascending.

Primary keys MUST be the column that best represents uniqueness for the entity:
- Use a natural unique key (e.g. route path, username) when one exists and is immutable after
  creation, rather than a surrogate integer.
- Use `INTEGER PRIMARY KEY AUTOINCREMENT` only when no stable natural key exists.

**Rationale**: Consistent audit columns make debugging sync conflicts straightforward.
Natural primary keys eliminate unnecessary id→entity lookups and make cross-table references
self-documenting.

### IX. Routing

The app MUST use go_router as the single routing system. Every page (screen) MUST declare a
static `routePath` constant (e.g. `static const routePath = '/profile'`) and a static
`displayName` constant (e.g. `static const displayName = 'Profile'`). All routes MUST be
registered in the central `AppRouter` at startup. No `Navigator.push` or `Navigator.pushNamed`
calls are permitted outside of `AppRouter`; all navigation MUST go through go_router's
`context.go(...)` or `context.push(...)`.

**Rationale**: A single declarative router makes deep-linking, the favorites system, and future
web/desktop support trivial. Co-locating `routePath` and `displayName` on the page class
eliminates the need for a separate registry and makes the relationship between a route string
and its human-readable label impossible to get out of sync.

### X. Database Migrations

All schema changes MUST be managed via Liquibase. Migration files MUST live in
`database/migrations/` and MUST be registered in the master changelog before the change
is considered complete.

**File naming**: `YYYYMMDD_NNN_description.sql` where `NNN` is a zero-padded sequence number
that resets to `001` each day (e.g. `20260424_001_create_users.sql`).

**Direction**: Migrations are forward-only. Rollback scripts are not required.

**Destructive DDL**: Any migration containing a `DROP TABLE`, `DROP COLUMN`, or other
operation with potential data loss MUST include an explicit SQL comment at the top of the
file explaining the justification (e.g. `-- Dropping legacy_tokens: superseded by oauth_tokens, no active rows in any env`).

**Mobile migrations**: Flutter SQLite migrations (in `mobile/lib/core/db/migrations/`) MUST
follow the same `YYYYMMDD_NNN_description.dart` naming convention. Function names MUST use
the camelCase equivalent: `migrationYYYYMMDDNNNDescription()`.

**Idempotent migrations**: Every migration MUST be idempotent — running it a second time
(re-applied after a partial failure, a changelog reset, or a repeated app-start migration run)
MUST be a no-op and MUST NOT error or alter data. This applies to both backend (Postgres,
Liquibase) and mobile (SQLite) migrations. Guard each statement accordingly: `CREATE TABLE IF
NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`, `ADD COLUMN IF NOT EXISTS` (Postgres) or a
`PRAGMA table_info` existence check before `ALTER TABLE ... ADD COLUMN` (SQLite, which lacks
`IF NOT EXISTS` there), `DROP ... IF EXISTS`, and data backfills/seed inserts written as
upserts or `WHERE NOT EXISTS`/`ON CONFLICT DO NOTHING` so they don't duplicate rows.

**Source of truth**: Migration files are the current source of truth for schema state.
A canonical environment database will eventually take over this role; when that transition
occurs this section will be amended.

**Rationale**: Consistent naming and a required master-changelog registration prevent
out-of-order or orphaned migrations. Requiring justification comments on destructive changes
creates a lightweight audit trail without introducing process overhead.

### XI. Backend (Go) Standards

**Architecture**: The backend follows Domain-Driven Design. Each domain package MUST contain:
`controller`, `service`, `datasource`, `mapper`, `models`, and a `routes` file. A global
`routes` package aggregates all domain routes. No business logic is permitted outside the
service layer; no database/network calls are permitted outside the datasource layer.

**HTTP Router**: `gorilla/mux` is the standard router. All routes MUST be registered through
the global routes aggregator.

**Error Handling**: Handlers and services MUST return standard `error` values. A central
middleware is responsible for translating errors into HTTP responses. Handlers MUST NOT write
error responses directly. This convention anticipates a future move to typed errors that map
to specific HTTP status codes; when that transition occurs, the middleware MUST be updated to
switch on error type.

**Logging**: `zap` is the standard logging library. Log level MUST be configured via
environment variable. HTTP requests MUST be logged at `DEBUG` level, with `http_status` as a
structured field on every entry — not just interpolated into the message string, so it's
queryable in GCP Cloud Logging. This is centralised in `middleware.RequestLog`
(`src/middleware/request_log.go`), the single place every request is guaranteed to be logged
regardless of which domain handled it: a non-2xx response is logged at an elevated level (`warn`
for 4xx, `error` for 5xx) with the response body's leading bytes attached as a `reason` field,
independent of whatever the handler/service layer separately chose to log. Domain-level error
logging (e.g. `logger.LoggerFromContext(ctx).Error(...)` inside a controller) is additive
context, not a substitute for this — see XVIII for the full per-layer breakdown. Passwords and any
Personally Identifiable Information (PII) MUST NOT appear in logs under any circumstances —
this applies to request bodies, query parameters, headers, and error messages.

**Rationale**: DDD boundaries keep domains independently testable and prevent cross-domain
coupling. Centralised error handling ensures consistent HTTP response shapes. Structured
JSON logging via zap integrates cleanly with GCP Cloud Logging.

### XII. Icon Usage

All icons used anywhere in the web frontend (control-center or any web app) MUST be imported
exclusively from `@__SLUG__/components`. Direct imports from `@mui/icons-material` or any
other icon library are not permitted outside of `web/apps/components`.

When a new icon is needed, it MUST first be added as a named re-export in
`web/apps/components/src/elements/icons/Icons.tsx`, then imported from `@__SLUG__/components`
at the point of use. The Icons file is the single registry of all icons available to web apps.

**Rationale**: Centralising icon imports means the underlying icon library can be swapped or
upgraded in one place. It also prevents icon name drift where different files import the same
conceptual icon under different names.

### XIII. Web Frontend Data Layer

The web frontend MUST enforce the same layered architecture as the backend and mobile app.
All server interactions MUST go through a dedicated **datasource** object. No `fetch`, `axios`,
or any other HTTP call is permitted directly in a view, controller, context, hook, or service.

**Datasource layer**: Each domain MUST have a datasource file (e.g.
`src/domains/auth/datasource.ts`) responsible for all HTTP calls within that domain.
Datasources MUST NOT contain business logic.

**Mapper layer**: Every datasource response MUST pass through a **mapper** before being
returned. Mappers translate raw server objects to typed UI models. Mappers MUST be pure
functions with no side effects. Datasource return types MUST be UI models, not raw API
shapes.

**Service layer**: Business logic lives in a service. Services call datasources; they MUST NOT
make HTTP calls directly.

**Controllers / context**: Controllers and context providers call services or datasources.
They MUST NOT contain HTTP calls or raw response parsing.

**Directory structure**:
```
src/domains/<domain>/
  datasource.ts   ← HTTP calls only
  mapper.ts       ← raw → UI model translation
  service.ts      ← business logic
  models.ts       ← UI-layer type definitions
```

**Rationale**: Decouples UI components from the network layer, makes server contract changes
easy to contain in one file, and makes the mapping between server shapes and UI models
explicit and testable.

### XV. Server-Side Pagination & Filtering

All bulk list endpoints (fetching more than one resource, not by ID) MUST support server-side
pagination and filtering via a `POST /<resource>/list` endpoint. Plain `GET` endpoints that
return unbounded lists are **prohibited**.

**Request body** (shared across all domains):
```json
{
  "page": 0,
  "pageSize": 25,
  "sort": "fieldName",
  "sortDir": "asc",
  "filters": [
    { "field": "fieldName", "op": "eq|contains|gt|lt|gte|lte", "value": "..." }
  ]
}
```

**Response envelope** (Go generic, reused across all domains):
```go
type PagedResponse[T any] struct {
    Data     []T `json:"data"`
    Total    int `json:"total"`
    Page     int `json:"page"`
    PageSize int `json:"pageSize"`
}
```

**Field mapping**: Each domain MUST define a `columnMap` that translates filter/sort field
names (as exposed in the API) to database column names. Unknown fields MUST be rejected with
a 400. Internal column names MUST NOT be accepted directly — this prevents schema leakage.

**Frontend**:
- The `Table` component manages pagination/sort/filter UI state internally and exposes a single
  `onParamsChange` callback with the aggregate state.
- Pages store table params in the URL via `useServerTableParams` for deep-linking.
- The `Table` component debounces search input (300ms) and resets to page 0 on search or sort change.
- Pages only manage: calling the datasource, passing `rows`, `rowCount`, and `loading` back to the table.

### XIV. Web Form Inputs

All user-facing form inputs in the web frontend MUST use the form components from
`@__SLUG__/components`. Raw HTML elements (`<input>`, `<select>`, `<textarea>`) are
**prohibited** in pages, controllers, and shared components.

**Required components** (from `@__SLUG__/components`):
- Text fields → `TextInput`
- File / image selection → `FilePicker`
- Other form primitives → use or add to the components package before using a raw element

**Adding new input types**: If a required input type does not yet exist in the components
package, it MUST be created there first and exported, then consumed. Do not reach for raw
HTML elements as a shortcut.

**Rationale**: Centralises theming, validation UX, and accessibility in one place.
Raw inputs bypass the design system and produce inconsistent styling across the app.

### XVII. Mobile Form Inputs

All user-facing form inputs in the Flutter app MUST use the shared input components from
`mobile/lib/components/elements/inputs/`. Raw `TextFormField`, `TextField`, or any other ad-hoc
input widget constructed inline in a screen is **prohibited**.

**Required components** (from `mobile/lib/components/elements/inputs/`):
- Free-text fields → `TextInput`
- Password entry → `PasswordInput`
- Phone numbers → `PhoneInput`
- Other form primitives → use the matching existing component before reaching for a raw widget

**Adding new input types**: If a required input type does not yet exist in
`mobile/lib/components/elements/inputs/`, it MUST be created there first — either as a new
standalone component, or as a **wrapper component** around an existing one (e.g. `PasswordInput`
wraps `TextInput` to add obscure-text toggling; `PhoneInput` wraps a `FormField` around the
underlying phone package to plug required/format validation into the ancestor `Form`) — then
consumed from the screen. Every such component is subject to the Widgetbook Catalog Coverage
rule (XVI): a new or changed input component MUST ship with a matching use-case file.

**Rationale**: Centralises theming, validation UX (error text placement, obscure-text toggles),
and accessibility in one place. Inline `TextFormField`s bypass the design system, silently drift
in styling, and tend to reimplement validation logic (e.g. "required" checks) outside the
`Form`'s own validation pipeline instead of through it.

### XVIII. Application Logging Standards

Every layer that touches the network or local persistence — not just the backend — MUST log
enough for a developer to reconstruct what happened from log output alone, without attaching a
debugger. This applies especially to sync, auth, and any other subsystem where failures are
silent to the user by design (e.g. Offline-First's "sync failures MUST be handled gracefully").

**Level guidance** (mobile `__SLUG_UPPER__Logger`, backend `zap` — same intent, either library):

- **`error`/`fatal`**: any caught exception that aborts an operation, always with the triggering
  error object and stack trace attached, not just interpolated into the message string.
- **`warning`**: any non-2xx HTTP response (4xx or 5xx) MUST be logged at the boundary where it's
  guaranteed to be seen regardless of what any individual caller/handler does — on the mobile
  client, that's the datasource layer (status code plus the response body/reason, logged when the
  response is received, not deferred to whether the caller happens to log the resulting thrown
  exception); on the backend, that's `middleware.RequestLog` (XI), which logs every response's
  `http_status` and, for non-2xx, a captured `reason` from the response body — this is enforced
  once centrally rather than left to each domain controller to remember.
- **`info`**: user-relevant lifecycle events and their outcome — a sync run starting/finishing
  (with duration and success/failure), sign-in/sign-out, a scheduled job firing. Sparse enough to
  read in production at default verbosity, complete enough to answer "did this run, and did it
  work." This is also where a generic operation-completed summary belongs when the operation
  itself is routine but its outcome is worth always having (e.g. `DatabaseClient`'s
  `<op> completed in Xms: rows=N` / `affected=N` / `id=N` — every query/insert/update/delete logs
  this at `info`, regardless of log-level configuration, so "did this write happen and affect
  what I expected" never depends on debug being enabled).
- **`debug`**: MUST include, at minimum, every outbound request/query and its key parameters
  before it runs — entity name, cursor, HTTP method/URL, SQL table/where-clause/values. This is
  the level a developer reaches for first when triaging a bug report; it must never be empty for
  a subsystem that just failed. Per-entity/per-page/per-item progress within a larger operation
  (e.g. each page of a paginated sync, each entity in a multi-entity run) belongs here too.
- **`trace`**: full request/response bodies and other high-volume payloads, gated behind the
  lowest level so it's opt-in for deep debugging, not part of normal debug-level output.

**No failure goes unlogged**: every failure MUST produce at least one log line, at a severity
chosen by predictability and blast radius — `info` for an expected/anticipated failure (e.g.
validation rejected, not found), `warning` for a recoverable failure the system continues past,
`error` for an unpredictable or flow-breaking failure (including any 5xx), `fatal` for a
system-level or configuration failure that takes out an entire feature/process.

**Where to log, by layer** (mirrors the MVC/DDD layering in II, XI, XIII): each layer logs what it
alone knows, so no single failure produces either silence or triplicated log lines for the same
event.

- **Datasource layer**: owns request/response logging — the debug-level request-summary/
  result-summary pair and the trace-level full-body dump described above both belong here, at the
  point the actual HTTP/DB call is made. Other layers MUST NOT re-log raw request/response bodies
  the datasource already logged.
- **Service layer**: logs the business-level *why*, not the *what bytes* — a decision made, a
  fallback taken, a computed result (e.g. "using cached tier: network unreachable", "sync
  produced N rows, applying M inserts / K tombstones"). This is also where cross-datasource
  orchestration failures get their `error` log with context, since the service is the layer that
  knows which business operation was in flight when a datasource call failed.
- **Controller layer**: logs at the user-action boundary — that an action was invoked and its
  outcome (`info` on success, `error` on failure surfaced to the UI), not the mechanics
  underneath. A controller log line should read like something a support engineer would want to
  grep for ("sign-in submitted for user X failed: <reason>"), leaving the service/datasource logs
  to supply the underlying detail.

**PII rule (applies everywhere, not just backend)**: Passwords, tokens, and any Personally
Identifiable Information MUST NOT appear in logs at any level — this applies to request/response
bodies, query parameters, headers, and error messages. Redact or omit rather than truncate.

**Privileged/admin action audit rule**: any controller-layer action that mutates privileged state
(role changes, disabling/enabling an account, creating/deleting a user or admin, changing billing
configuration) MUST log one line per attempt — success or failure — including the actor (the
calling admin/user's id from their session — a bootstrap/system-actor caller logs a fixed
sentinel like `"system-actor-bootstrap"` instead of a blank field), the action, the target, and
the outcome, at whatever severity the level guidance above assigns it. This is the
controller-layer "user-action boundary" rule above, made explicit for privileged actions
specifically — the log line should read like something a support/security reviewer would grep
for.

**Rationale**: The cost of under-logging only shows up during an incident, when it's too late to
add the missing line — sync and auth bugs in particular are usually intermittent and
environment-specific, so a log stream that only shows "sync failed for X" without the request
that produced it forces a repro instead of a read. Making debug-level request/response logging a
baseline expectation (not something bolted on after the first hard-to-diagnose bug) keeps this
consistent across subsystems as they're built, rather than ad hoc per feature.

### XIX. ER Diagram as Modeling Guidance

`docs/er-diagram.mmd` (Mermaid ER diagram) MUST be consulted when designing or changing any
database model, table, or entity relationship. It is a **guide, not a total source of truth**: it
is expected to lag the real schema and may be missing fields, tables, or relationships that exist
in migrations (Principle X) or code.

- **During planning**: compare the diagram against the actual schema (migrations, models) for the
  entities involved. Any discrepancy — missing field, missing table, missing/incorrect
  relationship — MUST be called out explicitly in the plan rather than silently trusted or
  silently ignored.
- **During implementation**: whenever a migration changes the schema for a modeled entity,
  `docs/er-diagram.mmd` MUST be updated in the same change to match the resulting schema.
- Migration files (Principle X) remain the authoritative source of truth for schema state; the ER
  diagram is a human-readable map used for orientation and planning, kept in sync but never
  overriding what the migrations actually define.

**Rationale**: An ER diagram that's out of date is worse than useless if treated as authoritative —
it actively misleads planning. Treating it as guidance to be verified (not trusted blindly) gets
the orientation benefit of a diagram without the risk of building against a stale shape, while the
update-on-implementation rule keeps the drift bounded instead of compounding release after release.

### XX. UTC Timestamp Discipline

All timestamps MUST be stored, computed, and transmitted in UTC end-to-end — Postgres, mobile
SQLite, Go, and JSON wire values. The UI is the only layer permitted to convert a timestamp to a
viewer's local timezone, and only at the point of display.

- **Database connections**: every backend database connection MUST set its session timezone to
  UTC as a connection-time parameter (e.g. `timezone=UTC` in the DSN), not a one-off `SET TIME ZONE` issued after connecting (which
  only affects that one pooled connection, not every connection the pool later opens). Without
  this, a `TIMESTAMPTZ` column scanned into a Go `string` field is formatted by the driver using
  the session's `TimeZone` setting — silently local-server time, not UTC, if never set.
- **Backend (Go)**: timestamps MUST be produced with `time.Now().UTC().Format(time.RFC3339)` (or
  equivalent) — never a bare `time.Now()` or a local-zone format. Every timestamp in an API
  response MUST be a UTC, `Z`-suffixed string.
- **Mobile**: local SQLite timestamp columns remain UTC ISO-8601 text (Principle VIII). Any place
  a date/time is shown to the user MUST convert from UTC to the device's current timezone at
  render time via the shared `FormattedDate` component
  (`mobile/lib/components/elements/typography/FormattedDate.dart`), not an ad hoc per-screen
  `DateFormat`. A caller MAY pass an explicit timezone to render in one other than the device's
  own (e.g. showing another user's local time); absent that, `FormattedDate` uses the device's
  current timezone.
- **Never store or interpret a timestamp as local/server time.** A concept that's inherently
  local (e.g. "9am every day, wherever the user is") stores the UTC instant plus the relevant
  timezone identifier — never a bare local wall-clock value with no zone attached.

**Rationale**: A UTC-only pipeline end-to-end removes an entire class of off-by-N-hours bugs (e.g. timestamps read back shifted by the Postgres session's local timezone offset because the connection never fixed its session timezone to UTC). Making UTC the only representation anywhere except the final render leaves exactly one place responsible for the one genuinely timezone-sensitive concern: what a human viewer expects to see.

### XXI. Styling Conventions (Web & Mobile)

**Colors**: Code MUST prefer semantic/theme colors — theme palette roles such as `primary.main`,
`error.main`, `text.primary`, `text.secondary`, and `divider` (web/MUI), or their mobile theme
equivalents — over raw design-token/palette values (e.g. `Palette.navy[500]`, `Palette.red[600]`).
Reaching directly into a raw palette is permitted only as a justified one-off, when no semantic
role fits the case (e.g. a decorative accent with no theme meaning), not as a default shortcut.

**Web styling mechanism**: Web components MUST prefer CSS classes authored via CSS Modules, using
theme-provided CSS custom properties (variables), over inline `sx` props or JS style objects.
Inline styling is permitted only when a value MUST be computed dynamically at runtime (e.g.
derived from props/data in a way that cannot be expressed as a static class or CSS variable
override) and there is no reasonable way to express it as a class.

**Layout primitives**: Web code MUST prefer the shared `FlexRow`/`FlexColumn` components
(`web/apps/components/src/elements/containers/Flex.tsx`) over a raw `Box`/`div` styled with an
ad hoc `display: 'flex'` (whether via `sx` or a CSS class) for simple row/column flex layouts.
`FlexRow`/`FlexColumn`'s `gap`/`align`/`justify`/`wrap`/`grow`/`shrink`/`basis` props MUST be used
in place of hand-written `alignItems`/`justifyContent`/`flexWrap`/`flexGrow` equivalents. A raw
flex container remains acceptable when the layout needs a flex feature `FlexRow`/`FlexColumn`
doesn't expose, or when the element must already be a specific HTML tag/MUI component for other
reasons (e.g. `component="ol"`).

**Mobile built-ins**: Mobile screens MUST prefer the shared Typography elements and built-in
Button components (the shared components for text/actions) over custom-styled
text or pressable widgets, wherever a built-in option satisfies the requirement. A custom
implementation is only justified when no existing Typography/Button variant can be configured
to meet the need, in which case it should be added to the shared component library rather than
built inline (Principle I).

**Rationale**: Semantic/theme colors and shared typography/button components track a single
source of truth (the theme), so a rebrand or dark-mode fix updates every consumer at once — a
raw palette reference or hand-rolled `fontSize`/`fontWeight` silently drifts and often breaks
dark mode, since raw palette shades aren't necessarily mirrored in the dark theme. CSS Modules
with theme variables keep styling declarative, cacheable by the browser, and diffable, whereas
inline `sx`/style objects recompute on every render and scatter the same values across call
sites. Dynamic, data-derived values are the one case a static class genuinely cannot express, so
inline styling remains an accepted escape hatch there.

### XXII. Enumerated Values Over String Literals

A field or parameter whose value is drawn from a fixed, known set — a status, tone, kind, mode,
role, or similar — MUST be modeled as a string-valued enum/union type, not as a bare `string`
compared or switched on against raw literals scattered across call sites.

- **TypeScript (web)**: use a union of string literals (`type Tone = 'default' | 'alert'`) or a
  `string` enum, not `string` with ad hoc `=== 'alert'` checks. Exhaustiveness (a `switch` with a
  `never`-typed default, or an object literal keyed by every member) MUST be preferred over an
  `if`/`else if` chain wherever the compiler can enforce it, so adding a new member surfaces every
  place that needs updating instead of silently falling through.
- **Go (backend)**: use a defined string type with `const` values (`type Status string; const
  StatusPending Status = "pending"`), not a bare `string` parameter compared against inline
  string literals.
- **Dart (mobile)**: use an `enum` (with a string `name`/custom value getter where the wire format
  is a string) rather than a bare `String` compared against literals.
- **Wire/storage boundary**: the underlying value MAY still be a plain string in JSON, SQL, or
  logs — this principle governs how that value is represented and compared in code, not the
  serialized shape. A boundary layer converts between the wire string and the enum/union type.

**Rationale**: A raw string comparison compiles and runs cleanly even when one side is misspelled
(`'sucess'` vs `'success'`) — the bug surfaces only as a silently unmatched branch, often far from
where the typo was introduced, and is invisible to the type checker. An enum/union type makes every
valid value a compile-time-checked identifier: a typo is a compile error, not a runtime surprise,
and renaming or adding a member is a mechanical, tool-assisted change rather than a grep-and-hope.

### XXIII. Web Responsiveness

The user-facing web web app (`the user-facing web app`) MUST be fully responsive. Every page MUST be
fully usable at phone and tablet widths with no horizontal scrolling — this includes any
persistent navigation chrome (e.g., top and side menus), which MUST adapt at narrow widths
(e.g., a side menu collapsing to a toggleable drawer) rather than being clipped or forcing
horizontal scroll. This principle applies to the signed-in web app and to any public,
signed-out pages it serves (e.g., a shared link).

**Rationale**: End users are predominantly on phones. A layout that only works at desktop width fails the primary audience.

## Offline-First & Connectivity

- Local database is the source of truth for all UI state.
- Server sync transfers data to/from the local DB; sync failures MUST be handled gracefully
  and surfaced to the user without blocking the UI.
- P2P and Bluetooth communication pathways are first-class citizens alongside the local DB.
- Features that require live server access MUST be explicitly marked as such in their spec.

## Architecture Layering

```
View  ←→  Controller  ←→  Service  ←→  Datasource (HttpClient / DBClient)
```

- Each layer communicates only with the layer directly adjacent to it.
- Data-load states (loading, success, error, empty) are defined and owned by the Controller.
- Services encapsulate all business rules; they are independently unit-testable.
- Datasources are the only code permitted to open network connections or database handles.

## Governance

This constitution supersedes all other informal practices. Amendments require:

1. A written proposal describing the change and its rationale.
2. Documentation of any migration plan for existing code.
3. Version increment per semantic versioning rules below.

**Versioning policy**:
- MAJOR: Backward-incompatible principle removal or redefinition.
- MINOR: New principle or section added, or material expansion of existing guidance.
- PATCH: Clarifications, wording fixes, non-semantic refinements.

All implementation plans and specs MUST include a Constitution Check confirming compliance
with the principles above before work begins.

TODO(DEVELOPMENT_WORKFLOW): PR review requirements, required CI gates, and branch naming
conventions to be defined and added as a future MINOR amendment.

---

## XVI. Testing Standards

### Unit Tests

- Every project (`web/apps/components`, `web/apps/control-center`, `backend/__SLUG__`, `mobile/`) MUST have a unit test suite runnable with a single command.
- Each suite MUST report line/statement coverage as a percentage.
- Minimum coverage threshold: **85% lines** (web, mobile) or **85% statements** (Go).
- A pre-push git hook (`.husky/pre-push`, installed automatically via `npm install` at repo root) enforces this threshold. Bypassing with `--no-verify` requires explicit team approval.

### Integration Tests

- All API integration tests live at `test/integration/` and are written in TypeScript (Vitest, `environment: 'node'`).
- Every registered API endpoint MUST have at least one happy-path test and one error-path test.
- **Data helpers are mandatory**: each domain exposes helper functions at `test/integration/helpers/<domain>.ts` that create test data via real API calls with sensible defaults and override support. Hand-rolled test data is prohibited.
- Every test that creates data MUST call `deleteUser()` / `deleteUsers()` in `afterEach` / `afterAll` teardown, even on failure. Orphaned test data is a failing condition.
- The suite MUST be environment-agnostic: configuration is `BASE_URL` + `TEST_API_KEY` only; no environment-specific code changes required.

### Web E2E Tests

- Playwright tests live at `web/apps/control-center/test/e2e/`.
- Tests that require a user account MUST call `createUser()` from the integration helpers in setup and `deleteUser()` in teardown — no shared or pre-existing test accounts.
- Login and logout flows (happy path + common sad paths) are required coverage.
- Test spec files MUST be named with a numeric prefix followed by a descriptive name, e.g. `01-auth.spec.ts`, `02-login-sad-paths.spec.ts`. Suites are ordered and discovered by this prefix.

### Mobile E2E Tests

- Appium/WebdriverIO tests live at `test/mobile/e2e/`, written in TypeScript.
- Tests MUST import data helpers from `test/integration/helpers/` for all user creation and teardown.
- Every mobile test that requires a user account creates and destroys that account — no shared accounts.
- Test spec files MUST follow the same numeric-prefix naming convention as Playwright specs, e.g. `01-login.spec.ts`, `02-logout.spec.ts`.

### Test-Only APIs

- Test-only backend endpoints are always registered; they are not hidden behind a feature flag.
- Access is controlled exclusively by the `X-Test-Api-Key` header. If `TEST_API_KEY` env var is unset or empty on the server, all requests to test endpoints return `403 Forbidden`.
- No session cookie or user role is required beyond the key.
- Test-only APIs MUST be usable by integration data helpers to enable clean teardown in any environment.

### Widgetbook Catalog Coverage

- The `mobile/widgetbook/` Flutter project is the Storybook-equivalent component catalog for
  reusable widgets and reusable screen/navigation-shell components. It documents widgets from
  `mobile/lib/components/**`; it MUST NOT document single-purpose app screens.
- Every widget file added or changed under `mobile/lib/components/<sub-path>/<name>.dart` MUST
  have a corresponding catalog use-case file at
  `mobile/widgetbook/lib/use_cases/<sub-path>/<name>_use_case.dart`.
- This is enforced by a pre-push hook step (`.husky/pre-push`, "widgetbook catalog coverage"
  section) that blocks the push if any changed widget is missing its use-case file. Bypassing
  with `--no-verify` requires explicit team approval, consistent with the unit-test coverage
  rule above.
- CI enforcement of this rule MUST be added once a CI pipeline exists for this repo; until then,
  the pre-push hook is the sole enforcement mechanism.

**Version**: 2.2.0 | **Ratified**: 2026-04-22 | **Last Amended**: 2026-11-06
