# Data quality — WS06, WS07

Validation rules applied to ingested and loaded data (PLAN.md sections 10.3
and 11.1; DW-007).

Rules live here rather than inside each pipeline so that a rule is defined
once and the whole set can be reviewed together.

## Check categories

| Category | Example |
|---|---|
| Completeness | Row count within the expected range for the period; no missing days |
| Referential integrity | Every fact foreign key resolves to a dimension member |
| Uniqueness | No duplicate business key in a dimension; no duplicate fact at its declared grain |
| Validity | Amounts, dates and enumerations within permitted ranges |
| Freshness | Latest loaded period no older than the agreed latency (OD10) |
| Reconciliation | Warehouse aggregates match the source for the same period |

## Rules

**A failing check blocks the load.** Loading data known to be wrong and
flagging it afterwards means every downstream consumer — APIs, reports, the
RAG index — serves wrong answers until someone reads the flag.

**Reconciliation against the source is the check that matters most.** The
others verify internal consistency, which a systematically wrong pipeline can
satisfy perfectly. Comparing an aggregate to the ERP for the same period is
the only check that catches a load that is consistent and wrong.

**Thresholds are recorded with their reasoning.** "Row count within 20% of the
trailing average" needs the business reason for 20%, or the first seasonal peak
will trip it and the threshold will be widened until it never fires again.

**Watch for source data that is deliberately inconsistent.** Several ERP
columns disagree with each other by construction — `maintenance_events.factory`
versus `machine_id`, `expenses.department` versus the real department list.
See [../../docs/architecture/data-architecture.md](../../docs/architecture/data-architecture.md).
A quality rule that flags these as errors will fire forever; the right
response is a documented expectation, not a rule.

Results surface in [../../monitoring/](../../monitoring/) and are asserted in
[../../database/data-warehouse/Tests/](../../database/data-warehouse/Tests/).
