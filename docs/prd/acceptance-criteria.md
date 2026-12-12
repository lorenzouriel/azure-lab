# Acceptance criteria

From PLAN.md section 18, with the requirement IDs from
[requirements.md](requirements.md) and the evidence that satisfies each.

"Evidence" is the artifact a reviewer can read or re-run. A criterion with no
evidence is an opinion. Nothing below has been met.

## ERP migration

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| ERP application deployed successfully in Azure | APP-001, APP-002 | Deployment run, smoke test | ☐ |
| ERP database migrated successfully | MIG-003 | Migration log, row counts | ☐ |
| Database compatibility validated | MIG-002 | `SqlAzureV12` build + full assessment report in [../deployment/](../deployment/) | ☐ |
| Data integrity checks passed | MIG-003, MIG-004 | `database/operational-erp/Tests/` run output | ☐ |
| ERP business functionality validated | MIG-009 | `tests/end-to-end/` run output | ☐ |
| Production migration within the 4–8 hour window | MIG-006 | **Rehearsal timings**, not an estimate | ☐ |

## Development environment

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| Development environment operational | ENV-004 | Deployment run | ☐ |
| Separate VNet and resource group configured | ENV-001, ENV-002 | `what-if` output, `tests/integration/` | ☐ |
| Representative ERP dataset available | DEV-001, DEV-002 | Refresh history, integrity check | ☐ |
| Static masking validated | DEV-003 | Masking assertions in `database/operational-erp/Tests/` | ☐ |
| Unmasked Production data prevented from reaching Development | DEV-004, DEV-005 | `tests/security/` — must assert the **negative** | ☐ |
| Only authorized DBAs can initiate refreshes | DEV-006 | RBAC assignment + a denied attempt in the audit log | ☐ |

## Data warehouse

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| ERP data ingestion pipelines operational | ING-002, ING-003 | Pipeline run history | ☐ |
| Star schema implemented | DW-001 | `database/data-warehouse/` build | ☐ |
| Fact and dimension tables validated | DW-002, DW-003 | `database/data-warehouse/Tests/` | ☐ |
| Data quality checks operational | DW-007 | Failing check blocks a load — demonstrated | ☐ |
| Performance benchmarks completed | DW-009 | `tests/performance/` results, with volume and tier recorded | ☐ |

## APIs

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| REST endpoints operational | API-001 | `apis/tests/` | ☐ |
| GraphQL endpoints operational | API-002 | `apis/tests/` | ☐ |
| Read-only access enforced | API-003 | A write attempt rejected **by the database**, not the code | ☐ |
| Authentication and authorization validated | API-004 | `tests/security/` | ☐ |

## AI platform

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| Document ingestion operational | AI-001 | Pipeline run, extraction confidence recorded | ☐ |
| Embedding generation operational | AI-002 | Index population, model version recorded | ☐ |
| Search indexing operational | AI-003, AI-004 | Index statistics; hybrid vs semantic comparison | ☐ |
| RAG retrieval validated | AI-005 | `ai-engineering/evaluation/` precision and recall | ☐ |
| Document-level authorization tested | AI-006, AI-008 | Two identities, same question, **different answers** | ☐ |

## Reliability and security

| Criterion | Requirements | Evidence | Met |
|---|---|---|---|
| Production private connectivity validated | DB-004, NET-001 | `tests/integration/` — public endpoint refused | ☐ |
| Administrator VPN access operational | NET-005 | Connection log, MFA enforced | ☐ |
| Backup restoration tested | DR-004 | Restore test, with the date it was last run | ☐ |
| In-region RPO/RTO validated | HA-001, HA-002 | Failover test, **measured** recovery time | ☐ |
| Disaster recovery procedures documented and tested | DR-003 | Runbook with a last-executed date | ☐ |
| Monitoring and alerting operational | OBS-003, OBS-004 | Dashboards live; a test alert delivered | ☐ |

## Two criteria that need rewording before they can be signed off

**"In-region RPO/RTO requirements validated against agreed failure
scenarios."** The failure scenarios are not listed anywhere in the PRD.
Zero data loss and a 30-minute RTO mean different things for a single node
failure, an availability zone loss and a storage fault. Enumerate the
scenarios first, or this cannot be tested.

**PLAN.md section 9.3** asks the architecture to demonstrate "the 30-minute
RTO and zero-data-loss **regional** availability requirement", but section 9.1
scopes zero data loss to in-region failures and leaves regional RPO/RTO as TBD
(OD05). One of the two is wrong. Settle it with the business before designing
HA/DR.
