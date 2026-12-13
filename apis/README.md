# Data access APIs — WS09

Read-only REST and GraphQL access to the warehouse (PLAN.md section 12).
Technology **TBD (OD11)**.

| Path | Contents |
|---|---|
| [rest/](rest/) | Read-only REST API (API-001) |
| [graphql/](graphql/) | Read-only GraphQL API (API-002) |
| [shared/](shared/) | Validation, paging, rate limiting, versioning, telemetry |
| [authorization/](authorization/) | Authentication and authorization (API-004) |
| [tests/](tests/) | API tests; security tests are in `../tests/security/` |

Both APIs read the same warehouse views, so they stay consistent by
construction rather than by discipline. A view exposed to one and not the other
is a decision to record, not an oversight to leave.

## Read-only means read-only (API-003)

**Enforce it at the database principal, not in the application.** The API's
identity has `SELECT` on specific views and nothing else — no table access, no
`INSERT`/`UPDATE`/`DELETE`, no `EXECUTE` beyond what is deliberately granted.

A code-level restriction is one refactor, one injection flaw or one misrouted
handler away from being bypassed. A principal without write permission cannot
write regardless of what the code does. The grants live in
[../database/data-warehouse/Security/](../database/data-warehouse/Security/).

**Expose views, not tables.** Views are the API's contract with the warehouse
and let the dimensional model change without breaking consumers.

Never read the ERP operational database. Analytical queries against OLTP
tables are how a reporting feature takes production down.

## Design notes for whoever implements OD11

Shared across both APIs, in [shared/](shared/):

- **Pagination is mandatory on every collection endpoint.** An unpaginated
  endpoint over a fact table will be the first thing to exhaust the database.
  Cursor-based paging over a stable sort, not offset paging, which degrades on
  deep pages.
- **Rate limiting at the gateway, not in the application** (API-006), so it
  still applies when the application is unhealthy.
- **Versioning from the first release** (API-007). Retrofitting a version
  scheme onto live consumers is a migration project.
- **Validate before querying** (API-005). Reject unknown filter fields rather
  than ignoring them — silently ignoring a filter returns more data than the
  caller asked for, which is a data exposure, not a usability issue.
- **Query timeout and maximum result size.** The warehouse is shared; one
  expensive caller must not degrade it for everyone.

## GraphQL needs more than REST

GraphQL lets a caller compose a query the API author never anticipated. Over a
dimensional model that is genuinely useful, and it is also the risk: query cost
is controlled by the client rather than the server. Decide these before the
first resolver, because each is hard to add later:

- **Query depth and complexity limits.** Without them, a nested query across
  dimensions is a denial of service that needs no malice to trigger.
- **Disable introspection in Production**, or restrict it to authenticated
  callers. It is a complete map of the data model.
- **Persisted queries**, if the consumers are known. Allowing only approved
  query documents turns an open query surface into a reviewed one and makes
  cost predictable.
- **Field-level authorization.** A single endpoint means authorization cannot
  live at the route, and a field safe in one query shape may not be in another.
- **Batch the data access.** Resolvers that query per field or per row produce
  one query per returned entity — against a fact table, thousands of round
  trips for one request.
- **Rate limit by query cost, not request count.** One GraphQL request is not
  one unit of work.
