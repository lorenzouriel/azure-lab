# Data architecture

PLAN.md sections 10 and 11.

## Flow

    ERP (Azure SQL)  ──ADF──>  warehouse (star schema)  ──>  REST / GraphQL APIs
    Amazon S3        ──ADF──>  landing storage          ──>  warehouse
    Documents        ──ADF──>  landing storage          ──>  AI indexing  ──>  RAG

Everything goes through Azure Data Factory (ING-001). Nothing reads the ERP
operational database directly except ADF — the APIs read the warehouse, the AI
platform reads the search index. Analytical queries against OLTP tables are how
a reporting feature takes production down.

| Component | Path |
|---|---|
| Source ERP schema | [../../database/operational-erp/](../../database/operational-erp/) |
| Analytical warehouse | [../../database/data-warehouse/](../../database/data-warehouse/) |
| Orchestration | [../../data-engineering/data-factory/](../../data-engineering/data-factory/) |
| Source-specific ingestion | [../../data-engineering/ingestion/](../../data-engineering/ingestion/) |
| Transformations | [../../data-engineering/transformations/](../../data-engineering/transformations/) |
| Quality rules | [../../data-engineering/data-quality/](../../data-engineering/data-quality/) |

## Structured and unstructured paths are separate

PLAN.md section 11.3 requires this, and it is the most important structural
decision in the data platform. The two share nothing past the orchestrator:

- **Structured** — ERP tables, extracted incrementally, loaded into the star
  schema. Correctness means row counts and referential integrity.
- **Unstructured** — documents, runbooks and operational descriptions, landed
  in storage, then extracted, chunked, embedded and indexed. Correctness means
  retrieval quality.

Do not let one pipeline serve both. The failure modes, schedules, validation
and consumers differ, and collapsing them produces a pipeline nobody can
reason about.

## Source model

The ERP holds 28 tables in eight schemas: `master`, `sales`, `finance`,
`warehouse`, `manufacturing`, `human_resources`, `marketing` and `support`.
See [../../database/operational-erp/README.md](../../database/operational-erp/README.md).
It was redesigned and no longer mirrors the on-premises source ERP.

Facts worth knowing before designing the warehouse, from the table and column
descriptions in `database/operational-erp/Tables/`:

- **Foreign keys are declared and enforced** on numeric `_id` columns.
- **Every table has an `INT IDENTITY` key and a `public_id` GUID.** The GUID
  is the only identifier exposed outside the system.
- **Order lines carry no customer or store, and no shipping or tax.** Those
  live on the order header.
- **There is no plant or department table.** `factory` and `department` are
  free text.
- **Statuses change after the event.** This applies to orders, payments,
  invoices and returns, and to the delivery and receipt dates of shipments
  and purchase orders. Movements, card transactions, ledger entries,
  attendance and quality checks are append-only.
- **Persisted computed columns carry the real semantics.**
  `stock_movements.signed_quantity` is what sums to a net position, not
  `quantity`. `production_runs.yield_pct` and `quality_checks.pass_rate` are
  per-row ratios that must not be averaged.
- **`finance.transactions` does not balance.** It measures volume and is not
  a ledger.
- **Money is in BRL, MXN, EUR and USD**, with no exchange-rate source.
- **Personal data is protected only by dynamic masking.** A copy does not
  keep the masking.
- **No partitioning, views or stored procedures exist in the ERP** since the
  redesign.

## Warehouse design

The model is in
[ADR-0006](architecture-decisions/0006-data-warehouse-model-and-storage.md)
(Proposed):

- conformed dimensions with surrogate keys and SCD Type 2 on customer,
  product and employee;
- phase 1 facts for sales, stock, inventory position, card transactions,
  production and attendance;
- ordered clustered columnstore on the large facts;
- partitioning on the event date, monthly or yearly by volume. Partitions
  are used to switch in reloads of facts that change, not for read speed.

Personal data is not loaded into the warehouse.

The dimension and fact list, grains, conventions and SCD guidance:
[../../database/data-warehouse/README.md](../../database/data-warehouse/README.md).

## Blocked on

- **OD09** — service tier and sizing. Columnstore needs DTU Standard S3 or
  above, DTU Premium, or any vCore tier. The partition granularity in
  ADR-0006 also waits on row counts per table from the source ERP.
- **OD10** — ingestion frequency and latency. ADR-0006 assumes nightly
  loads. This also decides whether extraction uses `updated_at` watermarks
  or change tracking, and therefore what the source database must expose.
