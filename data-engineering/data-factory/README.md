# Azure Data Factory — WS06

Orchestration and ingestion (PLAN.md section 11.1).

| Path | Contents |
|---|---|
| `linked-services/` | Connections — ERP SQL, warehouse, storage, S3, Key Vault |
| `datasets/` | Dataset definitions |
| `pipelines/` | Pipelines, including the Development refresh (DEV-007) |
| `triggers/` | Schedules and event triggers |
| `integration-runtimes/` | Managed VNet and any self-hosted IR |

## ⚠ Folder names and ADF Git integration

**ADF chooses its own folder names.** When a factory is connected to a Git
repository it writes `linkedService/`, `dataset/`, `pipeline/`, `trigger/`,
`dataflow/`, `managedVirtualNetwork/` and `integrationRuntime/` — camel case,
singular. It will not use the plural hyphenated names above.

So one of two things has to happen before authoring starts:

1. **Use ADF Git integration** and let it own this directory. The folder names
   become ADF's, and the names here are replaced. This is the normal path and
   what OPS-005 assumes.
2. **Keep these names** and treat the directory as hand-maintained ARM
   fragments, publishing by some other mechanism. That means giving up portal
   authoring, which is most of ADF's value.

Resolve this when WS06 starts. Do not author in the portal against this layout
and expect the names to survive.

## Authoring and deployment

ADF is configured against this repository with a collaboration branch;
publishing produces an ARM template that CI deploys to the Production factory
(OPS-005). The Development factory is the authoring factory.

**The Production factory is never authored in directly.** A change made in the
Production portal is invisible to this repository and will be overwritten by
the next publish.

Two factories, one per environment (ING-005). Everything environment-specific
is a parameter: no connection string, server name, bucket name or path is
hardcoded in a pipeline.

## Connections

Every linked service authenticates with a **Managed Identity** where the
target supports it (SEC-002), and reads any remaining secret from Key Vault
(SEC-003). No connection string in a linked service definition.

**Amazon S3 does not support Managed Identity.** Its credentials live in Key
Vault with rotation (SEC-005), and the linked service references the vault.

Production database access is over a **managed private endpoint** — public
network access is disabled (DB-004), so the managed VNet is not optional.

## Pipeline conventions

PLAN.md section 11.1 requires error handling, retries, monitoring and
execution logging (ING-003).

- **Incremental by default.** Full extraction of a 100–500 GB database is not
  a daily operation. Use a watermark or change tracking; agree the mechanism
  with the source database team as part of OD10.
- **Idempotent.** A re-run after partial failure must produce the same result,
  not duplicate rows. That is a design requirement on the load procedure —
  retries do not provide it.
- **Retry transient failures only.** Azure SQL throttling and transient
  connection errors are worth retrying; a constraint violation or schema
  mismatch is not — retrying it wastes the window and hides the cause.
- **Fail loudly.** A pipeline that silently loads zero rows is worse than one
  that fails. Validate row counts and fail when they are implausible — see
  [../data-quality/](../data-quality/).
- **Log every execution:** run ID, pipeline, parameters, rows read, rows
  written, duration, outcome. `pipeline-failure-triage.md` in
  [../../docs/runbooks/](../../docs/runbooks/) will depend on it.

Monitoring is wired up in [../../monitoring/](../../monitoring/) (ING-004).
