# ERP Data Platform

Migration of the RCD Corp ERP application and its SQL Server 2019 database to
Microsoft Azure, plus the data and AI platform built on top of it.

The requirements baseline is [PLAN.md](PLAN.md) — a PRD, not an architecture.
Every directory below maps to one or more of its workstreams (PLAN.md
section 17), and every "TBD" in the PRD is tracked as an open decision
(section 19) with an ADR in
[docs/architecture/architecture-decisions/](docs/architecture/architecture-decisions/).

**This repository is a scaffold.** The structure, conventions and decision
records are in place. The only working code is the ERP database project, which
predates the Azure work. Nothing here has been deployed to Azure.

## Repository map

| Path | Workstream | Contents |
|---|---|---|
| [docs/](docs/) | all | PRD, epics and stories, architecture, decisions, runbooks |
| [infrastructure/](infrastructure/) | WS01, WS04 | Infrastructure as Code, modules, environments, policy |
| [database/operational-erp/](database/operational-erp/) | WS03 | **Source** ERP OLTP schema (SQL project, working) |
| [database/data-warehouse/](database/data-warehouse/) | WS07 | Analytical star schema — facts, dimensions, CCI |
| [data-engineering/](data-engineering/) | WS05, WS06, WS08 | Data Factory, ingestion, transformations, quality, masking |
| [apis/](apis/) | WS09 | Read-only REST and GraphQL APIs |
| [ai-engineering/](ai-engineering/) | WS10 | RAG — document processing, embeddings, search, evaluation |
| [monitoring/](monitoring/) | WS11 | Dashboards, alerts, queries, Application Insights |
| [security/](security/) | WS04 | Access control, network rules, compliance artifacts |
| [tests/](tests/) | WS14 | Cross-cutting integration, performance, security, E2E |
| [.github/workflows/](.github/workflows/) | WS12 | CI/CD pipelines |

The ERP application has no directory: it is migrated, not built, so no
application source lives here. Its hosting is an
[infrastructure/](infrastructure/) module and its deployment a workflow.

Component-level tests live with their component —
`database/*/Tests/`, `data-engineering/tests/`, `apis/tests/`,
`ai-engineering/tests/`. Only tests that span components live in
[tests/](tests/).

## Environments

Two environments, one subscription, separate resource groups and VNets
(PLAN.md section 5.1). See
[docs/architecture/network-architecture.md](docs/architecture/network-architecture.md).

| | Production | Development |
|---|---|---|
| Region | Brazil South | International — **TBD (OD04)** |
| Data | Live ERP data | Masked, representative subset |
| Public DB access | Disabled | Restricted |
| Admin access | Point-to-Site VPN + MFA | Per-developer, least privilege |

Development and Production have independent identities, networking, access
controls and deployment permissions. Resource groups are a lifecycle boundary,
not a security boundary.

## Getting started

The ERP database project is the only buildable thing today:

```bash
dotnet build database/rcd.sln
```

To use the build as an Azure SQL Database compatibility gate (OD03, MIG-002):

```bash
dotnet build database/rcd.sln \
  -p:DSP=Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider
```

That second build fails on anything Azure SQL Database does not support. See
[database/operational-erp/README.md](database/operational-erp/README.md).

## Conventions

- **Resource naming and tagging:** [docs/architecture/overview.md](docs/architecture/overview.md)
- **Decisions:** one ADR per open decision, [docs/architecture/architecture-decisions/](docs/architecture/architecture-decisions/)
- **Requirement traceability:** [docs/prd/requirements.md](docs/prd/requirements.md)
- **Contributing:** [CONTRIBUTING.md](CONTRIBUTING.md)
- **No secrets in the repository.** Key Vault + Managed Identity only.
- **No production data in the repository.** No extracts, backups or datasets.

## Status

The PRD's next deliverable is the detailed Azure solution architecture. Most
directories are blocked until the high-priority open decisions are resolved —
OD01 (application hosting), OD02 (SQL tier), OD03 (compatibility), OD05/OD06
(HA and DR), OD07 (migration tooling), OD09 (warehouse sizing), OD15 (budget),
OD17 (security and compliance).

Decided so far:

- [ADR-0002](docs/architecture/architecture-decisions/0002-infrastructure-as-code-with-bicep.md) — **Bicep** for Infrastructure as Code. Resolves the IaC half of OD13.
- [ADR-0005](docs/architecture/architecture-decisions/0005-sql-project-layout.md) — SQL project layout and target platforms.

Still proposed, and nothing is built on it:

- [ADR-0003](docs/architecture/architecture-decisions/0003-cicd-with-github-actions.md) — GitHub Actions for CI/CD. The remaining half of OD13, and it depends on where the repository is hosted. If the organization runs Azure DevOps, that is likely the better answer.

See [docs/prd/workstreams.md](docs/prd/workstreams.md) for per-workstream
status, and [docs/epics/](docs/epics/) for the delivery breakdown — 15 epics
and 141 stories, every one traced to a requirement ID.

One story can start today with no Azure resource and no decision: the
compatibility assessment, [EP03-S01](docs/epics/EP03-erp-database-migration.md),
which is already partly done and passing.
