# Workstreams WS01–WS14

From PLAN.md section 17. "Blocked on" lists the open decisions (PLAN.md
section 19) that must be resolved before the workstream can produce more than
a design document.

| ID | Workstream | Repository path | Blocked on | Status |
|---|---|---|---|---|
| WS01 | Azure Foundation | `infrastructure/` | OD15, OD17 | Not started |
| WS02 | ERP Application Migration | `infrastructure/`, `.github/workflows/` | **OD01** | Not started |
| WS03 | ERP Database Migration | `database/operational-erp/` | OD02, OD03, OD07 | Partly unblocked — see below |
| WS04 | Security | `security/`, `infrastructure/policies/` | OD17 | Not started |
| WS05 | Development Environment | `data-engineering/data-masking/`, `synthetic-data/` | OD04, OD08 | Not started |
| WS06 | Data Engineering | `data-engineering/data-factory/` | OD10 | Not started |
| WS07 | Data Warehouse | `database/data-warehouse/` | OD09 | Not started |
| WS08 | Data Integration | `data-engineering/ingestion/` | OD10 | Not started |
| WS09 | Data APIs | `apis/` | OD11 | Not started |
| WS10 | AI Engineering | `ai-engineering/` | OD12 | Not started |
| WS11 | Observability | `monitoring/` | OD14 | Not started |
| WS12 | DevOps | `.github/workflows/` | OD13 CI/CD half (ADR-0003 proposed) | Scaffolded |
| WS13 | Reliability | `infrastructure/modules/sql-database/`, `docs/runbooks/` | OD05, OD06, OD16 | Not started |
| WS14 | Performance | `tests/performance/` | OD02, OD09 | Not started |

## Sequencing

WS01 and WS04 come first: nothing else can be deployed without resource
groups, VNets, private endpoints, identities and Key Vault.

**WS03's assessment is the one thing that can start today.** It needs no Azure
resource, and its findings feed OD02, OD07 and the feasibility of the 4–8 hour
cutover window (PLAN.md section 6.2). Part of it is already automatable:
building `database/operational-erp/` against the Azure SQL Database target
platform fails on anything unsupported — see
[../../database/operational-erp/README.md](../../database/operational-erp/README.md).

WS06–WS08 depend on a migrated or at least reachable source database. WS09 and
WS10 depend on the warehouse and the document ingestion path existing.

WS02 has no directory of its own. The ERP application is migrated, not built,
so no application source lives in this repository — WS02 here is a hosting
module plus a deployment workflow, and both wait on OD01. The constraints any
hosting choice must satisfy are in
[../../infrastructure/README.md](../../infrastructure/README.md).

## Entry criteria for any workstream

1. Its blocking open decisions are resolved and recorded as accepted ADRs.
2. Its requirements have IDs in [requirements.md](requirements.md).
3. Its Development environment exists before its Production environment.
4. Its deployment path is automated (WS12) before it is used for Production.
