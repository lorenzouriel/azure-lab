# Deployment

How each artifact reaches an environment, and the ERP migration assessment.

| Document | Workstream | Status |
|---|---|---|
| `erp-migration-assessment.md` | WS03 | **Not written — start here** |
| `infrastructure-deployment.md` | WS01, WS12 | Not written |
| `database-deployment.md` | WS03, WS07 | Not written |
| `data-factory-deployment.md` | WS06 | Not written |
| `environment-promotion.md` | WS12 | Not written |

## The ERP migration assessment (MIG-001, MIG-002)

PLAN.md section 6.1 requires unsupported SQL Server features to be identified
before migration. This is the gate on all of WS03, needs no Azure resource,
and can run today against the existing instance — which makes it the
highest-value work available before the open decisions close.

**Part of it is already automated.** Building the ERP project against the
Azure SQL Database target platform fails on anything unsupported:

```bash
dotnet build database/rcd.sln \
  -p:DSP=Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider
```

That covers schema-level incompatibilities and stays enforced in CI. **As of
the current schema it passes with zero errors**, so the nine tables, their
indexes, the partition functions, the six views, the RLS predicate and the
three maintenance procedures are all accepted at the Azure SQL Database
schema level.

That is a genuinely useful early result, but do not over-read it: the build
does **not** see runtime or instance-level dependencies, which is where most
of the risk lives.
The assessment must separately cover:

- SQL Server Agent jobs, `xp_cmdshell` and other extended procedures, CLR
  assemblies, FILESTREAM, Service Broker, linked servers, database mail,
  server-level trace flags, and anything touching the filesystem.
- **Server-level logins.** Database roles in
  `database/operational-erp/Security/roles.sql` migrate with the database;
  server logins do not. Every principal needs a decision: Entra ID identity,
  contained database user, or retired.
- **Partition maintenance.** `operational-erp/Storage/pf_month_*.sql` and the
  three `maintenance.usp_*` procedures split, merge and compress partitions.
  Partitioning is supported, but the filegroup model behind the schemes is not
  the same — re-validate the procedures against the target rather than
  assuming they port.
- **Row-level security.** The expense policy depends on the session principal,
  so re-test it with the identities the migrated application actually connects
  as (Entra ID principals, not SQL logins).
- **DMV-backed diagnostic views.** `operational-erp/Views/maintenance.*` read
  `sys.dm_db_index_physical_stats` and `sys.dm_db_index_usage_stats`. DMV
  availability and required permissions differ in Azure SQL Database.

Record each finding with a disposition: remediate in the source before
migration, remediate in the target after, change the application, or accept.

## Migration sequence

PLAN.md section 6.2 lists nine steps and they are not optional: source
assessment, compatibility assessment, planning, Development migration,
rehearsal, performance and integrity validation, Production cutover,
post-migration validation, rollback procedures.

**A full rehearsal must demonstrate the cutover fits the 4–8 hour window
before the window is booked.** Measure it; do not estimate it. The source is
100–500 GB — a factor of five — and the rehearsal has to use the upper end.

Keep the on-premises backup chain running until the new environment is
validated (MIG-008). It is the rollback path, and it stops being that the
moment someone turns it off early.
