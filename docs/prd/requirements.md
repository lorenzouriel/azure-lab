# Requirements

PLAN.md is prose organized by topic. PLAN.md section 21 requires every
requirement to carry a unique ID, priority, implementation approach,
dependencies, owner and validation method. This file assigns the IDs and links
each to the workstream that delivers it, the path that implements it and the
test that proves it.

## ID scheme

    <AREA>-<NNN>

| Prefix | Area | PLAN.md |
|---|---|---|
| `ENV` | Environment strategy | 5.1, 7 |
| `DB` | Database platform | 5.2 |
| `APP` | Application platform | 5.3 |
| `MIG` | Database migration | 6 |
| `NET` | Networking | 8.1–8.3 |
| `SEC` | Identity, secrets, access control | 8.4, 13.5 |
| `HA` | High availability | 9.1, 9.2 |
| `DR` | Disaster recovery and backup | 9.3, 9.4 |
| `DEV` | Development data protection | 7.1, 7.2 |
| `DW` | Data warehouse | 10 |
| `ING` | Ingestion and integration | 11 |
| `API` | Data access APIs | 12 |
| `AI` | AI platform | 13 |
| `OBS` | Monitoring and observability | 14 |
| `OPS` | DevOps and automation | 15 |
| `NFR` | Non-functional | 16 |

IDs are permanent. A withdrawn requirement is marked `Withdrawn`, never reused
and never renumbered.

**Priority.** `MUST` — Production cannot go live without it. `SHOULD` —
required for project acceptance. `MAY` — defer if it affects the critical path.

**Status.** `Open` → `Designed` (an ADR records how) → `Built` → `Verified`
(a test or documented procedure proves it). Everything is `Open`: this
repository is a scaffold. **(TBD ODnn)** marks a requirement that cannot be
given an acceptance criterion until that open decision closes.

## Environment strategy

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| ENV-001 | One subscription; separate resource groups for Prod and Dev | MUST | WS01 | `infrastructure/environments/` | `tests/integration/` | Open |
| ENV-002 | Separate VNets with independent address spaces | MUST | WS01 | `infrastructure/modules/networking/` | `tests/integration/` | Open |
| ENV-003 | Production in Brazil South | MUST | WS01 | `infrastructure/environments/prod/brazil-south/` | | Open |
| ENV-004 | Development in an international region **(TBD OD04)** | MUST | WS05 | `infrastructure/environments/dev/region-tbd/` | | Open |
| ENV-005 | Independent identities, access control and deploy permissions per environment | MUST | WS04 | `security/access-control/` | `tests/security/` | Open |
| ENV-006 | Resource groups not relied on as a security boundary | MUST | WS04 | `security/access-control/` | | Open |

## Database platform

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| DB-001 | Target is Azure SQL Database (PaaS) | MUST | WS03 | `infrastructure/modules/sql-database/` | | Open |
| DB-002 | Service tier and compute model selected and sized **(TBD OD02)** | MUST | WS03 | ADR | `tests/performance/` | Open |
| DB-003 | Automated backups configured | MUST | WS13 | `infrastructure/modules/sql-database/` | `docs/runbooks/` | Open |
| DB-004 | Private connectivity only; public access disabled in Production | MUST | WS04 | `infrastructure/modules/private-endpoints/` | `tests/integration/` | Open |
| DB-005 | Performance diagnostics and monitoring enabled | MUST | WS11 | `monitoring/queries/` | | Open |

## Application platform

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| APP-001 | ERP application hosted in Azure **(TBD OD01)** | MUST | WS02 | `infrastructure/modules/` | `tests/end-to-end/` | Open |
| APP-002 | Private connectivity from application to Azure SQL Database | MUST | WS02 | `infrastructure/modules/private-endpoints/` | `tests/integration/` | Open |
| APP-003 | Application secrets in Key Vault, read via Managed Identity | MUST | WS04 | `infrastructure/modules/key-vault/` | | Open |
| APP-004 | Application monitoring via Application Insights | MUST | WS11 | `monitoring/application-insights/` | | Open |
| APP-005 | Separate Production and Development deployments | MUST | WS12 | `.github/workflows/` | | Open |

## Database migration

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| MIG-001 | Source database assessment completed | MUST | WS03 | `docs/deployment/` | | Open |
| MIG-002 | Unsupported SQL Server features identified | MUST | WS03 | `docs/deployment/` + `SqlAzureV12` build | CI check | Open |
| MIG-003 | Schema and data integrity preserved | MUST | WS03 | `database/operational-erp/PostDeployment/` | `database/operational-erp/Tests/` | Open |
| MIG-004 | All stored procedures, views and functions validated | MUST | WS03 | `database/operational-erp/` | `database/operational-erp/Tests/` | Open |
| MIG-005 | Migration method selected **(TBD OD07)** | MUST | WS03 | ADR | | Open |
| MIG-006 | Full rehearsal demonstrates cutover within 4–8 hours | MUST | WS03 | `docs/runbooks/` | Rehearsal timings | Open |
| MIG-007 | Rollback procedure defined and rehearsed | MUST | WS03 | `docs/runbooks/` | | Open |
| MIG-008 | Existing on-premises backup strategy stays operational until validation | MUST | WS03 | `docs/runbooks/` | | Open |
| MIG-009 | Post-migration application compatibility validated | MUST | WS03 | — | `tests/end-to-end/` | Open |

## Networking

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| NET-001 | Private Endpoints for database connectivity | MUST | WS01 | `infrastructure/modules/private-endpoints/` | `tests/integration/` | Open |
| NET-002 | Private DNS zones configured | MUST | WS01 | `infrastructure/modules/networking/` | | Open |
| NET-003 | NSGs applied where applicable | MUST | WS01 | `security/network-rules/` | | Open |
| NET-004 | No unrestricted connectivity between environments | MUST | WS01 | `security/network-rules/` | `tests/security/` | Open |
| NET-005 | Point-to-Site VPN for Production administrators, MFA enforced | MUST | WS04 | `infrastructure/modules/networking/` | `docs/runbooks/` | Open |
| NET-006 | Administrator connections and activity logged and audited | MUST | WS11 | `monitoring/queries/` | | Open |
| NET-007 | Temporary encrypted outbound migration connectivity, restricted and logged | MUST | WS03 | `security/network-rules/` | | Open |

## Identity and secrets

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| SEC-001 | Microsoft Entra ID as the identity provider | MUST | WS04 | `infrastructure/modules/identity/` | | Open |
| SEC-002 | Managed Identities wherever supported | MUST | WS04 | `infrastructure/modules/identity/` | | Open |
| SEC-003 | Azure Key Vault per environment | MUST | WS04 | `infrastructure/modules/key-vault/` | | Open |
| SEC-004 | RBAC with least privilege | MUST | WS04 | `security/access-control/` | `tests/security/` | Open |
| SEC-005 | Secret rotation and access auditing | SHOULD | WS04 | `security/policies/` | | Open |
| SEC-006 | No credential stored in the repository | MUST | WS12 | `.gitignore`, CI secret scan — **no workflow in the current list, see note** | CI secret scan | Open |
| SEC-007 | Detailed security and compliance requirements defined **(TBD OD17)** | MUST | WS04 | `security/compliance/` | | Open |

## High availability and disaster recovery

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| HA-001 | RPO of 0 for in-region database and server failures | MUST | WS13 | `infrastructure/modules/sql-database/` | Failover test | Open |
| HA-002 | RTO of 30 minutes within the primary region | MUST | WS13 | `infrastructure/modules/sql-database/` | Measured failover | Open |
| HA-003 | Zone redundancy evaluated and selected **(TBD OD06)** | MUST | WS13 | ADR | | Open |
| HA-004 | Application availability and connection recovery on failover | MUST | WS13 | — | `tests/integration/` | Open |
| DR-001 | Regional RPO and RTO targets agreed **(TBD OD05)** | MUST | WS13 | ADR | | Open |
| DR-002 | Failover groups or geo-replication selected | MUST | WS13 | `infrastructure/modules/sql-database/` | | Open |
| DR-003 | Regional failover procedure documented and tested | MUST | WS13 | `docs/runbooks/` | DR test | Open |
| DR-004 | Point-in-time restore available and tested | MUST | WS13 | `docs/runbooks/` | Restore test | Open |
| DR-005 | Backup retention and LTR policy defined **(TBD OD16)** | MUST | WS13 | ADR | | Open |

## Development data protection

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| DEV-001 | Representative subset, not a full copy | MUST | WS05 | `data-engineering/synthetic-data/` | `database/operational-erp/Tests/` | Open |
| DEV-002 | Referential integrity preserved in the subset | MUST | WS05 | `data-engineering/synthetic-data/` | `database/operational-erp/Tests/` | Open |
| DEV-003 | Static masking applied to sensitive data | MUST | WS05 | `data-engineering/data-masking/` | `database/operational-erp/Tests/` | Open |
| DEV-004 | Masking applied *before* transfer to the international region | MUST | WS05 | `data-engineering/data-masking/` | `tests/security/` | Open |
| DEV-005 | Unmasked Production data cannot reach Development | MUST | WS05 | `security/network-rules/` | `tests/security/` | Open |
| DEV-006 | Refresh on demand, initiated only by authorized DBAs | MUST | WS05 | `.github/workflows/`, `security/access-control/` | | Open |
| DEV-007 | Refresh logs integrity checks, history, failure handling and rollback | MUST | WS05 | `data-engineering/data-factory/pipelines/` | | Open |
| DEV-008 | Synthetic data generation supported | SHOULD | WS05 | `data-engineering/synthetic-data/` | | Open |

## Data warehouse

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| DW-001 | Star schema with fact and dimension tables | MUST | WS07 | `database/data-warehouse/` | `database/data-warehouse/Tests/` | Open |
| DW-002 | Surrogate keys on all dimensions | MUST | WS07 | `database/data-warehouse/Tables/Dimensions/` | `database/data-warehouse/Tests/` | Open |
| DW-003 | Declared grain for every fact table | MUST | WS07 | `database/data-warehouse/Tables/Facts/` | `database/data-warehouse/Tests/` | Open |
| DW-004 | Slowly Changing Dimensions where appropriate | SHOULD | WS07 | `database/data-warehouse/Tables/Dimensions/` | `database/data-warehouse/Tests/` | Open |
| DW-005 | Clustered Columnstore Indexes on fact tables | SHOULD | WS07 | `database/data-warehouse/Indexes/` | `tests/performance/` | Open |
| DW-006 | Partitioning strategy defined | SHOULD | WS07 | `database/data-warehouse/Security/` | `tests/performance/` | Open |
| DW-007 | Data quality validation and referential integrity | MUST | WS07 | `data-engineering/data-quality/` | `database/data-warehouse/Tests/` | Open |
| DW-008 | Separate Dev and Prod warehouse environments | MUST | WS07 | `.github/workflows/` | | Open |
| DW-009 | Performance benchmarks established before Production | MUST | WS14 | `tests/performance/` | Benchmark run | Open |
| DW-010 | Sizing and storage architecture decided **(TBD OD09)** | MUST | WS07 | ADR | | Open |

## Ingestion and integration

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| ING-001 | Azure Data Factory for orchestration and ingestion | MUST | WS06 | `data-engineering/data-factory/` | | Open |
| ING-002 | Incremental and scheduled extraction from the ERP database | MUST | WS06 | `data-engineering/ingestion/erp/` | `data-engineering/tests/` | Open |
| ING-003 | Error handling, retries and execution logging | MUST | WS06 | `data-engineering/data-factory/pipelines/` | | Open |
| ING-004 | Pipeline monitoring | MUST | WS11 | `monitoring/alerts/` | | Open |
| ING-005 | Dev and Prod data factories separated | MUST | WS06 | `.github/workflows/` | | Open |
| ING-006 | **Amazon S3 ingestion** — no directory in the current structure | MUST | WS08 | **TBD, see note below** | `data-engineering/tests/` | Open |
| ING-007 | Document, runbook and file ingestion | MUST | WS08 | `data-engineering/ingestion/documents/` | | Open |
| ING-008 | Structured and unstructured paths processed separately | MUST | WS08 | `data-engineering/ingestion/` | | Open |
| ING-009 | Ingestion frequency and latency targets agreed **(TBD OD10)** | MUST | WS06 | ADR | | Open |

> **ING-006 has no home.** PLAN.md section 11.2 requires ingestion from
> Amazon S3, but `data-engineering/ingestion/` provides `erp/`,
> `blob-storage/` and `documents/` — `blob-storage` is Azure Blob Storage, not
> S3. Either add `ingestion/s3/` or confirm that S3 has moved out of scope.
> This is the one PRD `MUST` the structure does not cover.

## Data access APIs

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| API-001 | Read-only REST endpoints | MUST | WS09 | `apis/rest/` | `apis/tests/` | Open |
| API-002 | Read-only GraphQL endpoints | MUST | WS09 | `apis/graphql/` | `apis/tests/` | Open |
| API-003 | Read-only enforced at the database principal, not only in code | MUST | WS09 | `database/data-warehouse/Security/` | `tests/security/` | Open |
| API-004 | Authentication and authorization | MUST | WS09 | `apis/authorization/` | `tests/security/` | Open |
| API-005 | Request validation | MUST | WS09 | `apis/shared/` | `apis/tests/` | Open |
| API-006 | Rate limiting and throttling | MUST | WS09 | `apis/shared/` | `tests/performance/` | Open |
| API-007 | API versioning | SHOULD | WS09 | `apis/shared/` | | Open |
| API-008 | Logging, monitoring and performance monitoring | MUST | WS11 | `monitoring/application-insights/` | | Open |
| API-009 | Implementation technology decided **(TBD OD11)** | MUST | WS09 | ADR | | Open |

## AI platform

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| AI-001 | Document ingestion and text extraction | MUST | WS10 | `ai-engineering/document-processing/` | `ai-engineering/tests/` | Open |
| AI-002 | Chunking and embedding generation | MUST | WS10 | `ai-engineering/chunking/`, `embeddings/` | `ai-engineering/tests/` | Open |
| AI-003 | Vector indexing | MUST | WS10 | `ai-engineering/search-indexes/` | | Open |
| AI-004 | Semantic search; hybrid search evaluated | MUST | WS10 | `ai-engineering/search-indexes/` | `ai-engineering/evaluation/` | Open |
| AI-005 | Retrieval, context construction and LLM response generation | MUST | WS10 | `ai-engineering/rag/`, `prompts/` | `ai-engineering/evaluation/` | Open |
| AI-006 | Document-level access control | MUST | WS10 | `ai-engineering/rag/` | `tests/security/` | Open |
| AI-007 | Audit logging of retrieval | MUST | WS11 | `monitoring/queries/` | | Open |
| AI-008 | Protection against unauthorized retrieval of ERP information | MUST | WS10 | `ai-engineering/rag/` | `tests/security/` | Open |
| AI-009 | Search and vector architecture decided **(TBD OD12)** | MUST | WS10 | ADR | | Open |

## Observability

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| OBS-001 | Azure Monitor, Application Insights and Log Analytics | MUST | WS11 | `infrastructure/modules/monitoring/` | | Open |
| OBS-002 | Centralized logs across infrastructure, database, APIs, ADF and AI | MUST | WS11 | `monitoring/queries/` | | Open |
| OBS-003 | Metrics and dashboards | MUST | WS11 | `monitoring/dashboards/` | | Open |
| OBS-004 | Configurable alerts and operational notifications | MUST | WS11 | `monitoring/alerts/` | | Open |
| OBS-005 | Coverage of both Production and Development | MUST | WS11 | `infrastructure/environments/` | | Open |
| OBS-006 | Retention and alert thresholds agreed **(TBD OD14)** | MUST | WS11 | ADR | | Open |

## DevOps

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| OPS-001 | All infrastructure defined as code in Bicep | MUST | WS12 | `infrastructure/` | `what-if` on PR | Open |
| OPS-002 | CI/CD pipelines | MUST | WS12 | `.github/workflows/` | | Open |
| OPS-003 | Environment-specific configuration, no environment-specific code | MUST | WS12 | `infrastructure/environments/` | | Open |
| OPS-004 | Automated database deployments | MUST | WS12 | `.github/workflows/database-*.yml` | | Open |
| OPS-005 | Automated Data Factory deployments | MUST | WS12 | `.github/workflows/data-engineering-*.yml` | | Open |
| OPS-006 | Application deployment automation | MUST | WS12 | `.github/workflows/` | | Open |
| OPS-007 | Deployment approvals for Production | MUST | WS12 | GitHub environments | | Open |
| OPS-008 | Automated testing in the pipeline | MUST | WS12 | `.github/workflows/`, `tests/` | | Open |
| OPS-009 | Rollback procedures | MUST | WS12 | `docs/runbooks/` | | Open |
| OPS-010 | IaC and CI/CD tooling decided | MUST | WS12 | ADR-0002 (Bicep, accepted); CI/CD **TBD** per ADR-0003 | | Designed |

## Non-functional

| ID | Requirement | Pri | WS | Implemented in | Verified by | Status |
|---|---|---|---|---|---|---|
| NFR-001 | Prefer managed Azure services over self-managed | MUST | all | ADRs | | Open |
| NFR-002 | Support future ERP data growth | SHOULD | WS14 | `tests/performance/` | | Open |
| NFR-003 | Development infrastructure cost optimized | SHOULD | WS05 | `infrastructure/environments/dev/` | Cost review | Open |
| NFR-004 | Infrastructure costs measured and controlled **(TBD OD15)** | MUST | WS01 | `infrastructure/policies/` | `docs/operations/` | Open |
