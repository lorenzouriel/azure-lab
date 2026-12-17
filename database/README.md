# Databases

Two SQL database projects, one solution. Layout and target platforms per
[ADR-0005](../docs/architecture/architecture-decisions/0005-sql-project-layout.md).

| Path | Workstream | Contents |
|---|---|---|
| [operational-erp/](operational-erp/) | WS03 | **Source** ERP OLTP schema |
| [data-warehouse/](data-warehouse/) | WS07 | Analytical star schema — designed in ADR-0006 (proposed); dimensions and phase 1 facts built |

```bash
dotnet build rcd.sln                 # from this directory
```

They are separate projects on purpose (ADR-0004): different grains, different
indexing strategies, independent deployment lifecycles, and the warehouse must
be deployable without touching the operational database. There is **no
`ProjectReference` between them** — Azure Data Factory moves the data, and
neither database queries the other.

## Folder convention

Both projects use the **SSDT convention** — `Tables/`, `Indexes/`, `Views/`,
`Functions/`, `StoredProcedures/`, `Security/`, `Storage/`,
`PostDeployment/`, `Tests/` — PascalCase, one folder per object type. This is
the layout the ERP project has always had, and the warehouse mirrors it so
that both open and read the same way.

It differs deliberately from the lower-case hyphenated convention used
everywhere else in the repository: inside a SQL project, follow the SQL
project convention. A developer who opens the solution in Visual Studio or
Azure Data Studio sees what they expect.

The projects use explicit, ordered `Build` items with
`EnableDefaultSqlItems=false`, so the SDK infers nothing from directory
names — the convention is for people, not for the toolchain.

| Folder | Holds |
|---|---|
| `Tables/` | Table definitions. The warehouse splits these into `Dimensions/` and `Facts/`. |
| `Indexes/` | Index definitions, named `<schema>.<table>.indexes.sql` |
| `Views/` | Views |
| `Functions/` | Scalar and table-valued functions |
| `StoredProcedures/` | Procedures |
| `Security/` | Schemas, roles, RLS policies, grants |
| `Storage/` | Partition functions and schemes |
| `PostDeployment/` | Post-deployment scripts, and `MigrationScripts/` beneath |
| `Tests/` | Assertions run against a deployed database |

## Current state

Both projects build. `data-warehouse` is designed in
[ADR-0006](../docs/architecture/architecture-decisions/0006-data-warehouse-model-and-storage.md).
Built so far: the project, its schemas, the 13 conformed dimensions, five junk
dimensions and the six phase 1 facts. Partitioning waits on row counts per
table and the OD09 service tier.

Neither database can be loaded with data: the project's data generator was
never committed and has been removed. See
[operational-erp/README.md](operational-erp/README.md#no-data-loader).
