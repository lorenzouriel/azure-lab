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

**This currently passes** — a clean build against `SqlAzureV12` reports zero
errors and zero warnings, so nothing in the schema as it stands is unsupported
by Azure SQL Database. That is a real result, not an assumption, and it is
worth re-checking on every change: run it as a separate required check in CI
so a compatibility failure is distinguishable from an ordinary build break.

It covers schema-level incompatibilities only. Runtime and instance-level
dependencies — Agent jobs, linked servers, server logins, filesystem access —
are invisible to it and are where most of the migration risk lives. See
[../../docs/deployment/README.md](../../docs/deployment/README.md).

## No data loader

There is no way to load a dataset into this database. The project previously
declared a `generator` schema with four objects — a seeded PRNG, an identifier
function, an initial load procedure and an incremental one — but none of those
files was ever committed, and none is in git history. They have now been
removed from the project entirely, along with the `rcd_loader` grant that
referenced the schema.

If a lab dataset is needed, it has to be written from scratch. That work is
tracked as DEV-008 — see
[../../data-engineering/synthetic-data/](../../data-engineering/synthetic-data/).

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
