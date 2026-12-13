# EP07 — Data Warehouse

**Workstream:** WS07
**Size:** XL
**Status:** Blocked
**Blocked by:** **OD09** — sizing and storage architecture

## Goal

An analytical star schema built from ERP operational data, supporting
reporting, downstream applications and the AI use cases. PLAN.md section 10.

Read [../architecture/data-architecture.md](../architecture/data-architecture.md)
before starting. The source data has deliberate inconsistencies — columns that
disagree with each other, identifiers that dangle by construction, computed
columns that carry the real semantics — and a dimensional design assuming
well-behaved source data will not survive contact with it.

## Stories

### EP07-S01 — Dimensional design from the business questions

**Intent:** Start from the questions, not the table list.
**Requirements:** DW-001, DW-003
**Depends on:** EP03-S02
**Size:** L

Acceptance criteria:
- [ ] The four existing reporting views — plant yield, overtime leaderboard,
      card decline rate, warehouse position — are each traced to the facts and
      dimensions that would answer them.
- [ ] Every candidate fact has a **declared grain**.
- [ ] Bus matrix produced: business processes against conformed dimensions.
- [ ] Known source inconsistencies documented as expectations, so they are not
      later mistaken for load bugs.

### EP07-S02 — Create the warehouse SQL project

**Intent:** The project does not exist yet; `database/data-warehouse/` is an
empty structure.
**Requirements:** DW-001, DW-008
**Depends on:** EP00-S08
**Size:** S

Acceptance criteria:
- [ ] `rcd_dw.sqlproj` created, targeting
      `SqlAzureV12DatabaseSchemaProvider`.
- [ ] Added to `database/rcd.sln`; `dotnet build` succeeds.
- [ ] **No `ProjectReference` to the ERP project** — ADF moves the data and
      neither database queries the other.
- [ ] Follows the SSDT folder convention per ADR-0005.

### EP07-S03 — Conformed dimensions

**Intent:** A dimension conformed after two facts already use it has to be
rebuilt. These come first.
**Requirements:** DW-002, DW-004
**Depends on:** EP07-S01, EP07-S02
**Size:** L

Acceptance criteria:
- [ ] Date, item, employee, cost centre and plant dimensions built.
- [ ] Integer surrogate key `<entity>_key` on each; the business key is kept
      as an attribute and **never** used as the foreign key.
- [ ] **Unknown member at key `-1`** on every dimension.
- [ ] Date and time dimensions use `yyyymmdd` integer keys, so partitioning
      and range queries work without a join.
- [ ] SCD type declared in each file header.

### EP07-S04 — Slowly changing dimension handling

**Intent:** The test for Type 2 is whether a historical fact must be reported
against the attribute values current when it happened.
**Requirements:** DW-004
**Depends on:** EP07-S03
**Size:** M

Acceptance criteria:
- [ ] Each dimension's type justified — employee cost centre usually yes, a
      corrected spelling no.
- [ ] Type 2 dimensions carry effective-from, effective-to and current-flag.
- [ ] Tests assert that a historical fact joins to the correct version.

### EP07-S05 — Fact tables

**Intent:** The measurements.
**Requirements:** DW-001, DW-003
**Depends on:** EP07-S03
**Size:** XL

Acceptance criteria:
- [ ] Facts built for the processes EP07-S01 identified.
- [ ] **Grain declared in a comment at the top of every file.**
- [ ] Foreign keys to dimensions only, never to business keys.
- [ ] A fact with a missing dimension value loads against the unknown member;
      facts are never silently dropped and foreign keys are never null.
- [ ] Computed-column semantics respected — `signed_quantity` is what sums to
      a net position, not `quantity`.

### EP07-S06 — Clustered columnstore indexes

**Intent:** The reason the warehouse can answer analytical queries at all.
**Requirements:** DW-005
**Depends on:** EP07-S05
**Size:** M

Acceptance criteria:
- [ ] Clustered columnstore on fact tables; rowstore on dimensions.
- [ ] Segment elimination demonstrated on a representative query.
- [ ] Compression ratio measured and recorded.

### EP07-S07 — Partitioning strategy

**Intent:** The ERP's monthly partitioning is a starting point, not a
template — analytical query patterns rarely match operational ones.
**Requirements:** DW-006
**Depends on:** EP07-S05, EP00-S08
**Size:** M

Acceptance criteria:
- [ ] Partition boundaries chosen from the analytical query pattern, with the
      reasoning recorded.
- [ ] Maintenance procedures for split, merge and compress.
- [ ] Columnstore interaction with partitioning verified, not assumed.

### EP07-S08 — Load procedures

**Intent:** Where the transformation logic lives, if the ELT decision goes
that way.
**Requirements:** DW-001, DW-007
**Depends on:** EP07-S05, EP06-S05
**Size:** L

Acceptance criteria:
- [ ] Dimension loads handle inserts, updates and SCD transitions.
- [ ] Fact loads are **idempotent** — re-running a period replaces rather than
      duplicates.
- [ ] Late-arriving dimensions handled without dropping facts.
- [ ] The transformation-location decision (ADF data flows versus SQL load
      procedures) is recorded as an ADR, and
      `data-engineering/transformations/` is either used or deleted.

### EP07-S09 — Data quality rules

**Intent:** A failing check must block the load. Loading data known to be
wrong and flagging it afterwards means every downstream consumer serves wrong
answers until someone reads the flag.
**Requirements:** DW-007
**Depends on:** EP07-S08
**Size:** M

Acceptance criteria:
- [ ] Rules for completeness, referential integrity, uniqueness at the
      declared grain, validity and freshness.
- [ ] **Reconciliation against the source** for the same period — the only
      check that catches a load that is internally consistent and wrong.
- [ ] A failing check blocks the load, demonstrably.
- [ ] Thresholds recorded **with their reasoning**, or the first seasonal peak
      will widen them until they never fire.

### EP07-S10 — Warehouse security and read-only principals

**Intent:** API-003 is enforced here, at the database, not in the API code.
**Requirements:** API-003, SEC-004
**Depends on:** EP07-S02, EP04-S05
**Size:** S

Acceptance criteria:
- [ ] Schemas and roles in `Security/`.
- [ ] The API principal has `SELECT` on named views and nothing else.
- [ ] A write attempt by that principal fails at the database.

### EP07-S11 — Separate Development and Production warehouses

**Intent:** Changes tested in Development before Production (PLAN.md
section 10.5).
**Requirements:** DW-008
**Depends on:** EP07-S02, EP12-S04
**Size:** S

Acceptance criteria:
- [ ] Both environments deployed from the same project, parameters differing
      only.
- [ ] Deployment is automated; Production requires an approval.
- [ ] The warehouse deploys **without** the ERP project being deployed.
