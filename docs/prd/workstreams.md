# Workstreams WS01–WS14

From PLAN.md section 17. "Blocked on" lists the open decisions (PLAN.md
section 19) that must be resolved before the workstream can produce more than
a design document.

| ID | Epic | Workstream | Repository path | Blocked on | Status |
|---|---|---|---|---|---|
| WS01 | [EP01](../epics/EP01-azure-foundation.md) | Azure Foundation | `infrastructure/` | OD15, OD17 | Not started |
| WS02 | [EP02](../epics/EP02-erp-application-migration.md) | ERP Application Migration | `infrastructure/`, `.github/workflows/` | **OD01** | Not started |
| WS03 | [EP03](../epics/EP03-erp-database-migration.md) | ERP Database Migration | `database/operational-erp/` | OD02, OD03, OD07 | Partly unblocked — see below |
| WS04 | [EP04](../epics/EP04-security.md) | Security | `security/`, `infrastructure/policies/` | OD17 | Not started |
| WS05 | [EP05](../epics/EP05-development-environment.md) | Development Environment | `data-engineering/data-masking/`, `synthetic-data/` | OD04, OD08 | Not started |
| WS06 | [EP06](../epics/EP06-data-engineering.md) | Data Engineering | `data-engineering/data-factory/` | OD10 | Not started |
| WS07 | [EP07](../epics/EP07-data-warehouse.md) | Data Warehouse | `database/data-warehouse/` | OD09 | Not started |
| WS08 | [EP08](../epics/EP08-data-integration.md) | Data Integration | `data-engineering/ingestion/` | OD10 | Not started |
| WS09 | [EP09](../epics/EP09-data-apis.md) | Data APIs | `apis/` | OD11 | Not started |
| WS10 | [EP10](../epics/EP10-ai-engineering.md) | AI Engineering | `ai-engineering/` | OD12 | Not started |
| WS11 | [EP11](../epics/EP11-observability.md) | Observability | `monitoring/` | OD14 | Not started |
| WS12 | [EP12](../epics/EP12-devops.md) | DevOps | `.github/workflows/` | OD13 CI/CD half (ADR-0003 proposed) | Scaffolded |
| WS13 | [EP13](../epics/EP13-reliability.md) | Reliability | `infrastructure/modules/sql-database/`, `docs/runbooks/` | OD05, OD06, OD16 | Not started |
| WS14 | [EP14](../epics/EP14-performance.md) | Performance | `tests/performance/` | OD02, OD09 | Not started |

Decisions the PRD defers are gathered in
[EP00](../epics/EP00-architecture-and-decisions.md), which is prerequisite to
most of the above.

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
