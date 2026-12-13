# EP09 — Data APIs

**Workstream:** WS09
**Size:** L
**Status:** Blocked
**Blocked by:** **OD11** — implementation technology

## Goal

Read-only REST and GraphQL access to the warehouse, authenticated and rate
limited. PLAN.md section 12.

Both APIs read the same warehouse views, so they stay consistent by
construction rather than by discipline.

## Stories

### EP09-S01 — Decide the API technology (OD11)

**Intent:** The technology choice is constrained by what it must do, not by
preference.
**Requirements:** API-009
**Depends on:** EP07-S10
**Size:** S

Acceptance criteria:
- [ ] Must support Managed Identity, VNet integration, Entra ID
      authentication and gateway-level rate limiting.
- [ ] GraphQL cost analysis and persisted queries available, or a plan for
      them.
- [ ] ADR accepted.

### EP09-S02 — API-facing views

**Intent:** Views are the API's contract with the warehouse, and let the
dimensional model change without breaking consumers.
**Requirements:** API-001, API-002, API-003
**Depends on:** EP07-S05
**Size:** M

Acceptance criteria:
- [ ] Every exposed entity is a view, **never a table**.
- [ ] Views are stable in shape; internal model changes do not alter them.
- [ ] A view exposed to one API and not the other is a recorded decision, not
      an oversight.

### EP09-S03 — Authentication and authorization

**Intent:** Entra ID, no API keys.
**Requirements:** API-004
**Depends on:** EP09-S01, EP04-S01
**Size:** M

Acceptance criteria:
- [ ] Entra ID authentication on every endpoint.
- [ ] Authorization by consumer, scoped to the views they may read.
- [ ] Unauthenticated and under-privileged callers are rejected, asserted in
      `tests/security/`.

### EP09-S04 — Read-only enforcement at the database

**Intent:** A code-level restriction is one refactor, one injection flaw or
one misrouted handler away from being bypassed.
**Requirements:** API-003
**Depends on:** EP07-S10, EP09-S02
**Size:** S

Acceptance criteria:
- [ ] The API connects as a principal with `SELECT` on named views only.
- [ ] A write attempt fails **at the database**, not in application code.
- [ ] Neither API can reach the ERP operational database at all.

### EP09-S05 — REST endpoints

**Intent:** API-001.
**Requirements:** API-001, API-005
**Depends on:** EP09-S02, EP09-S03
**Size:** L

Acceptance criteria:
- [ ] Endpoints for the entities EP09-S02 exposes.
- [ ] **Pagination mandatory on every collection endpoint** — cursor-based
      over a stable sort, not offset paging, which degrades on deep pages.
- [ ] Unknown filter fields are **rejected, not ignored**. Silently ignoring a
      filter returns more data than the caller asked for, which is a data
      exposure rather than a usability issue.
- [ ] Query timeout and maximum result size enforced.

### EP09-S06 — GraphQL endpoints

**Intent:** GraphQL lets a caller compose a query the author never
anticipated — useful over a dimensional model, and the risk is that query cost
is controlled by the client.
**Requirements:** API-002, API-005
**Depends on:** EP09-S02, EP09-S03
**Size:** L

Acceptance criteria:
- [ ] **Query depth and complexity limits** — without them a nested query
      across dimensions is a denial of service that needs no malice.
- [ ] **Introspection disabled in Production**, or restricted to
      authenticated callers. It is a complete map of the data model.
- [ ] Persisted queries, if the consumers are known.
- [ ] **Field-level authorization** — a single endpoint means authorization
      cannot live at the route.
- [ ] Data access is batched; resolvers do not query per field or per row.

### EP09-S07 — Rate limiting and throttling

**Intent:** At the gateway, so it still applies when the application is
unhealthy.
**Requirements:** API-006
**Depends on:** EP09-S05, EP09-S06
**Size:** M

Acceptance criteria:
- [ ] Limits enforced at the gateway, not in application code.
- [ ] GraphQL is limited **by query cost, not request count** — one request is
      not one unit of work.
- [ ] Per-consumer quotas.
- [ ] Throttling behaviour verified under load in `tests/performance/`.

### EP09-S08 — Versioning

**Intent:** Retrofitting a version scheme onto live consumers is a migration
project.
**Requirements:** API-007
**Depends on:** EP09-S05, EP09-S06
**Size:** S

Acceptance criteria:
- [ ] A version scheme exists from the first release.
- [ ] A deprecation policy is published.
- [ ] Two versions can run concurrently.

### EP09-S09 — API monitoring

**Intent:** API-008.
**Requirements:** API-008
**Depends on:** EP09-S05, EP01-S08
**Size:** S

Acceptance criteria:
- [ ] Latency percentiles, error rate, throttling events and per-consumer
      usage visible.
- [ ] Alerts on error rate and latency, each linking to a runbook.
