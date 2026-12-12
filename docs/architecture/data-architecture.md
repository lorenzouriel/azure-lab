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

The ERP holds nine tables across five schemas — `finance` (transactions,
expenses, RCD Card transactions), `warehouse` (stock movements),
`manufacturing` (production runs, quality checks, maintenance events) and
`human_resources` (attendance, performance reviews).

Facts worth knowing before designing the warehouse, from the schema's own
column descriptions in
`database/operational-erp/PostDeployment/Script.PostDeployment.sql`:

- **Most tables are already partitioned monthly** on their event timestamp,
  with partition functions in `operational-erp/Storage/pf_month_*.sql`. That
  pattern is a starting point for the fact tables, not a template to copy —
  analytical query patterns rarely match operational ones.
- **The only true parent/child relationship is production_runs →
  quality_checks**, via a composite FK on `(id, started_at)`. Everything else
  that looks like a foreign key points at systems outside this database and is
  unenforceable here. A conformed dimension cannot be derived from a join that
  does not exist.
- **Several columns are deliberately inconsistent** — `maintenance_events.factory`
  is drawn independently of `machine_id`, so the two disagree;
  `expenses.department` does not join to the real department list;
  `rcd_card_transactions.card_id` is redrawn per row. Treat the existing
  descriptions as the authority on what each column does and does not mean.
- **Persisted computed columns carry the real semantics** —
  `stock_movements.signed_quantity` is what sums to a net position, not
  `quantity`; `production_runs.yield_pct` can exceed 1.

## Warehouse design

Start from the questions, not the table list. The existing reporting views in
`operational-erp/Views/reporting.*` — plant yield, overtime leaderboard, card
decline rate, warehouse position — are a direct statement of what the business
already asks for. Check each candidate fact against one of them.

Design the conformed dimensions before the first fact table. Date, item,
employee, cost centre and plant are shared across business processes, and a
dimension conformed after two facts already use it has to be rebuilt.

Conventions, grain rules and SCD guidance:
[../../database/data-warehouse/README.md](../../database/data-warehouse/README.md).

## Blocked on

- **OD09** — sizing and storage architecture. PLAN.md section 10.2 says
  "Azure SQL-based analytical database", which is a family, not a product. The
  choice changes partitioning, columnstore behaviour and the cost model.
- **OD10** — ingestion frequency and latency. Determines whether extraction is
  nightly batch, intra-day incremental or change-tracking based, and therefore
  what the source database must expose.
