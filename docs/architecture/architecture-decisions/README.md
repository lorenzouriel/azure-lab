# Architecture Decision Records

One file per decision. Numbered sequentially, never renumbered, never deleted —
a reversed decision gets a new ADR and the old one is marked
`Superseded by ADR-NNNN`.

Use [template.md](template.md). Keep an ADR short: context and consequences
are the valuable parts, and an ADR nobody reads has failed.

**Status.** `Proposed` — drafted, awaiting agreement; do not build on it.
`Accepted` — implementation may proceed. `Rejected` — declined, kept for the
reasoning. `Superseded` — replaced by a later ADR.

## Index

| ADR | Decision | Open decision | Status |
|---|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record decisions as ADRs | — | Accepted |
| [0002](0002-infrastructure-as-code-with-bicep.md) | Bicep for Infrastructure as Code | OD13 (IaC half) | Accepted |
| [0003](0003-cicd-with-github-actions.md) | GitHub Actions for CI/CD | OD13 | **Proposed** |
| [0004](0004-single-repository-layout.md) | One repository for the whole platform | — | Accepted |
| [0005](0005-sql-project-layout.md) | SQL project layout and target platforms | — | Accepted |
| [0006](0006-data-warehouse-model-and-storage.md) | Warehouse star schema, ordered columnstore, event-date partitioning | OD09 (partly) | **Proposed** |

This index is the authoritative status of each decision. PLAN.md section 19 is
the requirements baseline and is not edited as decisions close — read it for
what was originally open, and this table for where each one stands.

## Open decisions awaiting an ADR

From PLAN.md section 19. Each needs an ADR before the workstream depending on
it can start — see [../../prd/workstreams.md](../../prd/workstreams.md).

| ID | Open item | Priority | ADR |
|---|---|---|---|
| OD01 | ERP application technology and hosting service | High | — |
| OD02 | Azure SQL Database compute tier and sizing | High | — |
| OD03 | SQL Server compatibility assessment | High | — |
| OD04 | Development Azure region | Medium | — |
| OD05 | Regional disaster recovery RPO/RTO | High | — |
| OD06 | High-availability architecture | High | — |
| OD07 | Database migration tooling and method | High | — |
| OD08 | ERP data refresh and masking implementation | Medium | — |
| OD09 | Data Warehouse sizing and storage architecture | High | **Partly addressed** — storage design: 0006 (proposed). Service tier and sizing still open |
| OD10 | Data ingestion frequency and latency requirements | Medium | — |
| OD11 | API implementation technology | Medium | — |
| OD12 | AI search and vector architecture | Medium | — |
| OD13 | CI/CD and Infrastructure as Code tooling | Medium | **Partly resolved** — IaC: 0002 (accepted). CI/CD: 0003 (proposed) |
| OD14 | Monitoring retention and alert thresholds | Medium | — |
| OD15 | Cost estimates and monthly operating budget | High | — |
| OD16 | Backup retention and long-term retention policy | Medium | — |
| OD17 | Detailed security and compliance requirements | High | — |
