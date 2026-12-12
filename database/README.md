# Databases

Two SQL database projects, one solution. Layout and target platforms per
[ADR-0005](../docs/architecture/architecture-decisions/0005-sql-project-layout.md).

| Path | Workstream | Contents |
|---|---|---|
| [operational-erp/](operational-erp/) | WS03 | **Source** ERP OLTP schema — the only working code in the repository |
| [data-warehouse/](data-warehouse/) | WS07 | Analytical star schema — empty, not designed yet |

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

`operational-erp` **does not build.** One error:

    Security/roles.sql(32,26): SQL71501: Permission has an unresolved
    reference to object [generator]

This is pre-existing. At commit `5ab2e3f` the same project failed with six
errors; the data generator was never committed. See
[operational-erp/README.md](operational-erp/README.md#the-missing-data-generator).
