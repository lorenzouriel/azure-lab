# ERP operational database — WS03

The source ERP schema: SQL Server 2019 on-premises today, Azure SQL Database
after migration (PLAN.md sections 5.2 and 6).

This is the only working code in the repository. It predates the Azure work,
and its folder layout is unchanged from the original project.

| Path | Contents |
|---|---|
| `Tables/` | The nine ERP tables |
| `Indexes/` | Index definitions, one file per table |
| `Storage/` | Monthly partition functions and schemes |
| `Views/` | Four reporting views and two DMV-backed maintenance views |
| `Functions/` | The row-level security predicate |
| `StoredProcedures/` | Partition split, merge and compress |
| `Security/` | Schemas, database roles, the RLS policy |
| `PostDeployment/` | Post-deployment script — column and table descriptions |
| `Tests/` | Schema, constraint, masking and post-migration assertions |

## Building

```bash
dotnet build ../rcd.sln
```

### The build as an Azure compatibility gate (MIG-002, OD03)

`DSP` is overridable, and it is **validated at build time**. Building against
the migration target fails on anything Azure SQL Database does not support:

```bash
dotnet build ../rcd.sln \
  -p:DSP=Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider
```

Run this as a separate required check in CI so a compatibility failure is
distinguishable from an ordinary build break. It is the cheapest part of the
assessment and the only part that stays enforced.

It covers schema-level incompatibilities only. Runtime and instance-level
dependencies — Agent jobs, linked servers, server logins, filesystem access —
are invisible to it and are where most of the migration risk lives. See
[../../docs/deployment/README.md](../../docs/deployment/README.md).

## The missing data generator

`rcd_erp.sqlproj` references five files that were **never committed and are
not in git history**:

    Security/generator.sql
    Functions/generator.fn_rand.sql
    Functions/generator.fn_id.sql
    StoredProcedures/generator.usp_seed.sql
    StoredProcedures/generator.usp_tick.sql

Their `Build` items are commented out, so four of the five original errors are
gone. One remains: `Security/roles.sql` line 32 grants
`EXECUTE ON SCHEMA::[generator]`, and that schema no longer exists in the
model.

**Two ways to a green build**, both needing a decision rather than a guess:

1. Restore the generator files, if a copy exists outside this repository, and
   uncomment the `Build` items. This is the better outcome — the project
   comments describe a reproducible in-database generator whose seeding is
   exactly what DEV-008 needs, and whose definition cannot drift from the
   schema it fills.
2. Recreate `Security/generator.sql` as `CREATE SCHEMA [generator];` — every
   other schema file in `Security/` is that one line — which fixes the build
   but leaves no loader, since the four functions and procedures cannot be
   reconstructed.

Until then there is no way to load a lab dataset.

## Notes for the migration

The schema's own column descriptions in
`PostDeployment/Script.PostDeployment.sql` are unusually thorough and are the
authority on what each column means. Points that matter downstream:

- Most tables are **partitioned monthly** on their event timestamp.
- The only enforced parent/child relationship is
  `production_runs` → `quality_checks`, on a composite key
  `(id, started_at)`. Other identifier columns point at systems outside this
  database and are unenforceable here.
- **Row-level security** on `finance.expenses` is currently *disabled*. It
  depends on the session principal, so it must be re-tested with the Entra ID
  identities the migrated application connects as.
- The two `maintenance.*` views read DMVs, which is why the project carries a
  `Microsoft.SqlServer.Dacpacs.Master` package reference. DMV availability and
  permissions differ in Azure SQL Database.
- `manufacturing.maintenance_events.machine_id` contains non-ASCII values
  (`MCH-SÃO-NNN`). Anything bulk-loading this table needs `CODEPAGE 65001`.
