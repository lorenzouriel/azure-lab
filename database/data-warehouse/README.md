# Data warehouse — WS07

The analytical model built from ERP operational data (PLAN.md section 10).
**Empty — not designed yet.** No `.sqlproj` exists until OD09 settles the
sizing and storage architecture.

A separate project from [../operational-erp/](../operational-erp/) per
ADR-0004, under the same `database/` tree and following the same SSDT folder
convention per ADR-0005.

| Path | Contents |
|---|---|
| `Tables/Dimensions/` | `dim_*` — conformed dimensions with surrogate keys |
| `Tables/Facts/` | `fact_*` — facts at a declared grain |
| `Indexes/` | Clustered columnstore on facts, rowstore on dimensions |
| `Views/` | Reporting and API-facing views |
| `Functions/` | Scalar and table-valued functions |
| `StoredProcedures/` | Load procedures, SCD handling, partition maintenance |
| `Security/` | Schemas, roles, the read-only principal the APIs connect as |
| `Storage/` | Partition functions and schemes for the fact tables |
| `PostDeployment/` | Date dimension population, unknown members, seed rows |
| `Tests/` | Grain, surrogate key, integrity and SCD assertions |

Mirroring the ERP project's layout is deliberate: both projects open and read
the same way, and `Tables/` subdivides into `Dimensions/` and `Facts/` rather
than becoming two top-level folders, because they are both tables.

Target platform is Azure SQL Database:
`<DSP>Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider</DSP>`.

## Conventions

- `dim_<entity>`, `fact_<process>`. Lower case with underscores, matching the
  ERP project's existing object naming.
- Every dimension has an integer surrogate key `<entity>_key` (DW-002). The
  business key is kept as an attribute, never used as the foreign key.
- Every dimension has an **unknown member at key `-1`**, so a fact with a
  missing or late-arriving dimension value still loads. Facts are never
  silently dropped and foreign keys are never left null.
- **Every fact table declares its grain in a comment at the top of the file**
  (DW-003). One row per what? It is the most useful line in the file and the
  first thing a reviewer should check.
- Clustered columnstore on facts (DW-005); rowstore on dimensions, which are
  small and accessed by key.
- Date and time dimensions use meaningful integer keys (`yyyymmdd`), so
  partitioning and range queries work without a join.
- The SCD type goes in each dimension's file header (DW-004). The test for
  Type 2 is whether a historical fact must be reported against the attribute
  values current when it happened — for an employee's cost centre, usually
  yes; for a corrected spelling, no.
- Index files are named `<schema>.<table>.indexes.sql`, as in the ERP project.

## Designing it

Start from the questions, not the table list. The existing reporting views in
`../operational-erp/Views/reporting.*` state what the business already asks
for: plant yield, overtime leaderboard, card decline rate, warehouse position.

**Design the conformed dimensions before the first fact table.** Date, item,
employee, cost centre and plant are shared across business processes, and a
dimension conformed after two facts already use it has to be rebuilt.

Read [../../docs/architecture/data-architecture.md](../../docs/architecture/data-architecture.md)
first — the source data has deliberate inconsistencies (columns that disagree
with each other, identifiers that dangle by construction, computed columns
that carry the real semantics) and a dimensional design that assumes
well-behaved source data will not survive contact with it.

## Security

`Security/` holds the schemas, the warehouse roles, and the **read-only
principal the APIs connect as** (API-003): `SELECT` on specific views and
nothing else — no table access, no write permission.

## Partitioning and performance

`../operational-erp/Storage/pf_month_*.sql` and the ERP's three
`maintenance.usp_*` procedures implement monthly partitioning with split,
merge and compress. That pattern is a **starting point** for the fact tables
(DW-006), not a template — partition boundaries should follow the analytical
query pattern, which rarely matches the operational one.

Benchmarks must be established before Production deployment (DW-009), against
realistic volumes including projected growth (NFR-002) — not against a
Development subset. See [../../tests/performance/](../../tests/performance/).
