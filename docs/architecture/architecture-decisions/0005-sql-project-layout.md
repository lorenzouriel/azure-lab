# ADR-0005: SQL project layout and target platforms

- **Status:** Accepted
- **Date:** 2026-12-12
- **Open decision:** — (implementation detail of ADR-0004; feeds OD03)
- **Requirements:** DW-001, DW-008, MIG-002, OPS-004
- **Deciders:** Project owner

## Context

The project has two SQL database projects: the ERP operational schema
(migrated from SQL Server 2019) and the analytical warehouse to be built from
it. ADR-0004 settled that they stay **separate projects**; it did not say
where they live or what they target.

Toolchain facts:

- Both are SDK-style projects (`Microsoft.Build.Sql`), not classic SSDT.
  SDK-style projects build with `dotnet build` on Linux, which is what allows
  CI on a hosted runner (ADR-0003). Classic SSDT would have forced Windows
  runners.
- The projects use **explicit, ordered `Build` items** with
  `EnableDefaultSqlItems=false`, so folder naming is free — the SDK does not
  infer object types from directory names.
- Azure Data Factory moves data between the two databases. Neither project
  queries the other.

## Decision

All SQL database projects live under `database/`, one project per
subdirectory, with a single solution at the top:

    database/
    ├── rcd.sln
    ├── operational-erp/        # ERP operational schema
    │   ├── rcd_erp.sqlproj
    │   ├── Tables/  Indexes/  Storage/
    │   ├── Views/   Functions/  StoredProcedures/
    │   ├── Security/
    │   ├── PostDeployment/MigrationScripts/
    │   └── Tests/
    └── data-warehouse/
        ├── Tables/Dimensions/  Tables/Facts/
        ├── Indexes/  Views/  Functions/  StoredProcedures/
        ├── Security/  Storage/  PostDeployment/
        └── Tests/

Both projects keep the **SSDT folder convention** — PascalCase, one folder per
object type — which is what the ERP project has always used. The warehouse
mirrors it so both projects open and read the same way, with `Tables/`
subdividing into `Dimensions/` and `Facts/` rather than becoming two
top-level folders, because they are both tables.

This deliberately differs from the lower-case hyphenated convention used
elsewhere in the repository. Inside a SQL project, follow the SQL project
convention: a developer opening the solution in Visual Studio or Azure Data
Studio sees the layout they expect, and the ERP project's history stays
readable. The explicit `Build` items mean the convention is for people, not
for the toolchain.

**No `ProjectReference` between the two projects.** The warehouse is loaded by
ADF, not by querying the ERP database, so a reference would couple two things
that must deploy independently (DW-008). If one ever becomes necessary, that
is a signal something is reading across databases and should be reviewed, not
plumbed.

### Target platforms

`DSP` sets the target platform and **is validated at build and deploy time** —
a project using something the target does not support fails to build. That
makes `DSP` a compatibility gate, not just metadata.

| Project | Platform | DSP |
|---|---|---|
| `operational-erp` — default | SQL Server 2022 | `Sql160DatabaseSchemaProvider` |
| `operational-erp` — real source | SQL Server 2019 | `Sql150DatabaseSchemaProvider` |
| `operational-erp` — migration target | Azure SQL Database | `SqlAzureV12DatabaseSchemaProvider` |
| `data-warehouse` | Azure SQL Database | `SqlAzureV12DatabaseSchemaProvider` |

`DSP` is overridable from the command line. Build `operational-erp` **twice**
in CI — once against the source platform, once against `SqlAzureV12`. The
second build is a free, repeatable compatibility assessment serving MIG-002
and OD03, and unlike a one-off report it stays enforced. It does not see
runtime or instance-level dependencies (Agent jobs, linked servers, filesystem
access), which still need the full assessment.

## Alternatives considered

| Option | Why not |
|---|---|
| Warehouse under `data-engineering/` | Puts SQL projects in two trees, so "where does SQL live" has two answers. The adjacency to the ADF pipelines is cosmetic: ADF artifacts are JSON published from a portal and are not part of any MSBuild, so nothing is actually built together. |
| One project for both schemas | Rejected in ADR-0004: different grains, different indexing, and the warehouse must deploy without touching the operational database. |
| Keep the ERP project at the root of `database/` | Asymmetric, and mixes one project's folders with a sibling project's directory at the same level. Confusing to read and to path-filter in CI. |
| Rename the folders to lower-case hyphenated, matching the rest of the repository | Tried, then reverted. It is consistent with the repository and inconsistent with every other SSDT project a developer has seen, and it rewrites the history of 39 files for a cosmetic gain. The SDK does not care either way, so the tie-breaker is the reader — and the reader of a SQL project expects `Tables/` and `StoredProcedures/`. |

## Consequences

**The existing project moved**, from the root of `database/` into
`database/operational-erp/`, as 39 git renames. Its internal folder names are
unchanged, so all 37 `Build`/`PostDeploy` paths kept their original relative
form and no SQL file content changed.

**`rcd_erp.sln` became `database/rcd.sln`**, and its project type GUID was
corrected from the classic SSDT value to the SDK-style
`{42EA0DBD-9CF1-443E-919E-BE9C484E4577}`. The `<ProjectGuid>` is unchanged.

**`PostDeployment/MigrationScripts/` must not become a second deployment
system.** SSDT is state-based: the dacpac computes the diff. That folder holds
pre- and post-deployment scripts for data movement the schema compare cannot
infer — which is what `Script.PostDeployment.sql` already is. A parallel
migration-based mechanism alongside the dacpac would give two sources of truth
for the schema.

**The two projects are now symmetric.** The warehouse has its own `Security/`
and `Storage/`, so the read-only API principal (API-003) and the fact-table
partition functions each have an obvious home, and a reviewer moving between
the two projects does not have to relearn the layout.

**The project does not currently build** — see
[../../../database/operational-erp/README.md](../../../database/operational-erp/README.md).
That is a pre-existing break, not a consequence of this move: at the previous
commit the build failed with six errors, and after the move it fails with one.

## Validation

`dotnet build database/rcd.sln` builds both projects on Linux with no
Windows-only tooling; the `SqlAzureV12` build of `operational-erp` either
succeeds or reports a specific, actionable list of unsupported features; and
the warehouse deploys to Development without the ERP project being deployed.
