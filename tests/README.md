# Cross-component tests — WS14

Tests that span components. **Component-level tests live with their
component** (ADR-0004):

| Component tests | Path |
|---|---|
| ERP schema, constraints, masking assertions | [../database/operational-erp/Tests/](../database/operational-erp/Tests/) |
| Warehouse grain, keys, SCD, integrity | [../database/data-warehouse/Tests/](../database/data-warehouse/Tests/) |
| Pipelines and ingestion | [../data-engineering/tests/](../data-engineering/tests/) |
| API behaviour | [../apis/tests/](../apis/tests/) |
| AI components | [../ai-engineering/tests/](../ai-engineering/tests/) |

What is here:

| Path | Contents |
|---|---|
| [integration/](integration/) | Two or more deployed components together |
| [performance/](performance/) | Benchmarks for the database and the warehouse |
| [security/](security/) | Isolation, authorization and data-protection assertions |
| [end-to-end/](end-to-end/) | ERP business functionality after migration |

Together with the component suites, these are the "Verified by" column of
[../docs/prd/requirements.md](../docs/prd/requirements.md). A requirement with
nothing in that column is not verified, whatever the code does.

## integration/

Needs a deployed environment, and much of it needs network access from inside
the VNet — see the self-hosted runner note in ADR-0003.

- Private endpoint connectivity works (NET-001, APP-002).
- Application reconnects after a database failover without intervention
  (HA-004).
- Pipelines move data end to end between real services (ING-002).

## security/

The suite that asserts **negatives**, which is what makes it a security suite
rather than a functional one. A test confirming the private path works would
pass with public access accidentally left enabled.

- Public database endpoints are **refused** in Production (DB-004).
- There is **no** connectivity between the Production and Development VNets
  (NET-004).
- Development holds **no** credential or route that can reach Production
  (DEV-005).
- The API principal **cannot** write, even when asked directly at the database
  (API-003).
- Unauthenticated and under-privileged API callers are rejected (API-004).
- **Two identities, same question, different RAG answers** (AI-006). This is
  the only real proof of document-level access control, and it belongs here
  rather than in `ai-engineering/tests/` because it spans identity, index and
  retrieval.
- No classified column in Development retains a Production value (DEV-003),
  asserted against the loaded database and not only the extract.

## performance/

Benchmarks, not smoke tests. Required before Production deployment of the
warehouse (DW-009) and to size the database (DB-002).

- Representative analytical queries at realistic volumes, **including
  projected growth** (NFR-002) — not the Development subset.
- Columnstore effectiveness: segment elimination and compression on fact
  tables (DW-005, DW-006).
- Ingestion throughput against the agreed window (ING-009).
- API latency under concurrent load, and throttling behaviour (API-006).

**Record the numbers, the data volume and the service tier together.** A
benchmark result without its tier and volume cannot be compared to the next
one, which is the only thing a benchmark is for.

## end-to-end/

ERP business functionality after migration (MIG-009) — the acceptance criterion
that the application still does what it did. Needs the application, which needs
OD01.
