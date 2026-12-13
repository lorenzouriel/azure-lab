# Architecture overview

PLAN.md is a requirements baseline, explicitly *not* a technical architecture
(PLAN.md section 21). Its stated next deliverable is the detailed Azure
solution architecture. **That document does not exist yet** — this page holds
what is settled, and the per-domain pages hold the rest.

| Page | Domain | PLAN.md |
|---|---|---|
| [network-architecture.md](network-architecture.md) | VNets, private endpoints, VPN, environments | 5.1, 7.3, 8.1–8.3 |
| [security-architecture.md](security-architecture.md) | Identity, secrets, RBAC, data protection | 8.4, 13.5 |
| [data-architecture.md](data-architecture.md) | Warehouse, ingestion, quality | 10, 11 |
| [ai-architecture.md](ai-architecture.md) | RAG, search, document processing | 13 |
| [architecture-decisions/](architecture-decisions/) | ADRs, one per decision | 19 |

## What the architecture must still settle

Eight of the seventeen open decisions are high priority and each changes the
shape of the solution:

- **OD01** — ERP application technology and hosting service. Until it is
  known there is no hosting module and no application pipeline. The
  application is migrated, not built, so it has no source directory here —
  the constraints any hosting choice must meet are in
  [../../infrastructure/README.md](../../infrastructure/README.md).
- **OD02** — Azure SQL Database compute tier and sizing. Drives cost, which
  zone-redundancy options exist, and whether 100–500 GB fits a single database
  or needs Hyperscale.
- **OD03** — SQL Server 2019 compatibility assessment. The gate on all of
  WS03, and the one thing that can start today.
- **OD05 / OD06** — HA and DR architecture. The requirements most likely to
  force a tier change, and PLAN.md section 9.3 contradicts section 9.1 on
  whether zero data loss applies regionally — see
  [../prd/acceptance-criteria.md](../prd/acceptance-criteria.md).
- **OD07** — Migration tooling, constrained by a 4–8 hour window.
- **OD09** — Warehouse sizing and storage architecture.
- **OD15** — Cost estimates and operating budget.
- **OD17** — Security and compliance requirements. These must cover the
  masked Development data held in an international region (PLAN.md
  section 7.3), not only Production.

## Resource naming

    <type>-<workload>-<env>-<region>-<instance>

Lower case, hyphen separated. `workload` is one of `erp`, `dw`, `api`, `ai`,
`shared`. `env` is `prod` or `dev`. `region` is `brs` for Brazil South; the
Development code is set with OD04. Examples: `rg-erp-prod-brs-01`,
`sql-erp-prod-brs-01`, `adf-dw-prod-brs-01`.

| Resource | Type | | Resource | Type |
|---|---|---|---|---|
| Resource group | `rg` | | Azure SQL logical server | `sql` |
| Virtual network | `vnet` | | Azure SQL database | `sqldb` |
| Subnet | `snet` | | Failover group | `sqlfg` |
| Network security group | `nsg` | | Key Vault | `kv` |
| Private endpoint | `pe` | | Managed identity | `id` |
| Private DNS zone | `pdnsz` | | Storage account | `st` |
| VPN gateway | `vgw` | | Data Factory | `adf` |
| Log Analytics workspace | `log` | | Function App | `func` |
| Application Insights | `appi` | | AI Search service | `srch` |
| Action group | `ag` | | App Service plan | `asp` |

### Resources with constrained names

Storage accounts, Key Vaults and AI Search services need **globally unique**
names, and some types disallow hyphens or have short length limits. For those,
drop the hyphens — `sterpprodbrs01`, `kverpprodbrs01` — and where a collision
is possible append a short **deterministic** suffix derived from the
subscription and resource group. A random suffix changes on every redeployment
and makes the template non-idempotent. Record the suffix strategy in the IaC
module, not in each parameter file.

## Tags

Every resource carries these, enforced by Azure Policy
(`infrastructure/policies/`). PLAN.md section 16 requires costs to be
measured, which is impossible without consistent tags.

| Tag | Example | Purpose |
|---|---|---|
| `workload` | `erp` | Groups resources by system |
| `environment` | `prod` | Separates Prod from Dev in cost reports |
| `workstream` | `WS03` | Maps spend to the plan |
| `owner` | Team or DL | Accountability |
| `costCenter` | TBD | Chargeback — needed for OD15 |
| `dataClassification` | `confidential` / `masked` / `public` | Drives the controls that apply |
| `managedBy` | `bicep` | Flags resources created by hand |

`dataClassification` matters most for WS05: anything tagged `confidential` must
never be a source for a Development refresh without passing through masking.

## Database object naming

The ERP schema uses `schema.object` with `usp_` procedures, `fn_` functions and
`pf_` partition functions. Keep it. The warehouse adds `dim_` and `fact_` — see
[../../database/data-warehouse/README.md](../../database/data-warehouse/README.md).
