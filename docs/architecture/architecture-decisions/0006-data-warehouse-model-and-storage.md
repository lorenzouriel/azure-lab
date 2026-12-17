# ADR-0006: Model the warehouse as a star schema on ordered columnstore, partitioned by event date

- **Status:** Proposed
- **Date:** 2026-12-13
- **Open decision:** OD09 (partly — the storage design; service tier and sizing stay open)
- **Requirements:** DW-001, DW-002, DW-003, DW-004, DW-005, DW-006
- **Deciders:** Project owner

## Context

PLAN.md section 10 asks for a star schema built from ERP data, with clustered
columnstore indexes and partitioning evaluated against workload and growth.
The source is the redesigned ERP schema in `database/operational-erp/`: 28
tables in eight schemas, one `INT IDENTITY` key per table, money in four
currencies.

Facts about the source that shape the model:

- **Order lines carry no customer or store.** Those live on `sales.orders`,
  and so do shipping and tax.
- **There is no plant or department table.** `factory` is free text on
  `production_runs` and `machines`; `department` is free text on `employees`
  and `expenses`.
- **Several tables change after the event.** `order_status`,
  `payment_status`, `invoice_status`, `return_status`, and the delivery and
  receipt dates of shipments and purchase orders are updated later. The
  movement, card, ledger, attendance and quality tables are append-only.
- **Ratios are stored per row.** `production_runs.yield_pct` and
  `quality_checks.pass_rate` cannot be averaged across rows.
- **Money is in BRL, MXN, EUR and USD**, and nothing in the ERP holds
  exchange rates.
- **Personal data is protected in the ERP only by dynamic masking**, which
  does not survive a copy. The APIs read the warehouse (API-003), not the ERP.
- **`finance.transactions` does not balance**: debits and credits are drawn
  independently, so it measures volume and is not a ledger.

Facts about the platform, from the SQL Server documentation:

- Columnstore indexes exist in Azure SQL Database only on DTU Standard S3
  and above, DTU Premium, and every vCore tier.
- Ordered clustered columnstore (`ORDER (column)`) is available in Azure SQL
  Database.
- A compressed rowgroup holds at most 1,048,576 rows. Bulk loads of at least
  102,400 rows go straight into compressed rowgroups. Smaller ones land in
  the delta store first.
- Azure SQL Database has a single `PRIMARY` filegroup, so partitioning gives
  no I/O placement. It is worth having only for partition elimination,
  partition switching and per-partition maintenance.

**Volumes are unknown.** The ERP is 100–500 GB in total, but there is no row
count per table, and the data generator has been removed. Every partition
granularity below is therefore provisional.

## Decision

### 1. Conformed dimensions first

Every dimension has:

- an `INT` surrogate key `<entity>_key`,
- an unknown member at `-1`,
- the ERP `public_id` as its business key.

**The ERP's internal `id` never leaves the ERP.** The ERP's own rule is that
`id` is used by foreign keys and never exposed. The warehouse feeds the APIs,
so it sits outside that boundary. Sequential ids would reveal volumes (how
many customers exist) and invite enumeration. `public_id` is the one
identifier used everywhere outside the ERP: warehouse, APIs and reports.

References from one dimension to another source entity use that entity's
`public_id` too: `supplier_public_id` on `dim_product`, `manager_public_id`
on `dim_employee`, `owner_public_id` on `dim_campaign`.

| Dimension | Source | SCD | Notes |
|---|---|---|---|
| `dim_date` | generated | — | Key is `yyyymmdd`. Role-plays issued, due, expected and delivered dates. |
| `dim_customer` | `master.customers` | 2 on segment, ltv_tier, country, state, city, preferred_channel | No name, email, phone or CPF/CNPJ |
| `dim_product` | `products` + `suppliers` | 2 on category, subcategory, brand, supplier, cost, price, currency; 1 otherwise | Supplier name and country flattened in. Cost and price are Type 2 because `order_items` has no cost: the version valid on the order date is the only source of historical cost. |
| `dim_supplier` | `master.suppliers` | 1 | For purchase orders |
| `dim_store` | `master.stores` | 1 | |
| `dim_warehouse` | `master.warehouses` | 1 | |
| `dim_employee` | `human_resources.employees` | 2 on department, role, level, location, country, manager | No salary, name or email. Role-plays operator, inspector, technician, approver, reviewer, agent, owner. |
| `dim_plant` | distinct `factory` values | 1 | Conformed across production, quality and maintenance |
| `dim_machine` | `manufacturing.machines` | 1 | Plant name flattened in from `factory`. It does not point at `dim_plant`: facts carry their own `plant_key`. |
| `dim_account` | `finance.accounts` | 1 | Role-plays from and to accounts |
| `dim_card` | `finance.cards` | 1 | No card code |
| `dim_campaign` | `marketing.campaigns` | 1 | |
| `dim_currency` | the four codes | — | |
| Junk dimensions | statuses and channels per process | — | For example, `dim_order_profile` holds channel, marketplace, order_status and has_promo. |

**Facts carry no ERP `id` either. They carry the source row's `public_id`**
as a degenerate key, so tests can check grain uniqueness and any row can be
traced back to the ERP. The cost is 16 random bytes per row that barely
compress in columnstore, about 1.6 GB per 100M rows. Two exceptions:

- `fact_sales_line` also carries `order_public_id`, to count orders and
  compute the average order value. It pays the cost twice.
- `fact_inventory_snapshot` carries none: its rows are calculated and have
  no single source row.

**Foreign keys on facts are declared but disabled** (`NOCHECK`). They
document the star for people and tools, and add no cost to loads. The
database does not enforce them, so the tests in Validation do.

### 2. Facts, each with a declared grain

**Phase 1** covers the questions the business already asks — sales, plant
yield, overtime, card decline rate and warehouse position:

| Fact | Grain: one row per… | Type |
|---|---|---|
| `fact_sales_line` | order item. Order shipping and tax are allocated to lines in proportion to `net_amount` (the ERP's `line_total`). | transaction |
| `fact_stock_movement` | stock movement, measured by `signed_quantity` | transaction |
| `fact_inventory_snapshot` | product × warehouse × day (monthly if daily is too large) | periodic snapshot |
| `fact_card_transaction` | card transaction attempt, declines included | transaction |
| `fact_production_run` | production run | transaction |
| `fact_attendance` | employee × weekday | transaction |

**Phase 2** adds these transaction facts:

- `fact_payment`
- `fact_return`
- `fact_invoice`
- `fact_gl_transaction` (volume only, not a balanced ledger)
- `fact_expense`
- `fact_quality_check`
- `fact_maintenance_event`
- `fact_performance_review`
- `fact_lead`
- `fact_ticket`

`fact_shipment` and `fact_purchase_order` are accumulating snapshots.

**Facts store additive parts, never ratios.** For example:

- `planned_qty` and `actual_qty`, not `yield_pct`
- `sample_size` and `defects_found`, not `pass_rate`
- attempt and decline flags, not a decline rate

Views compute each ratio from the summed parts. Unit prices and unit costs
are left out for the same reason: they are an amount divided by a quantity.

**Every amount has its currency beside it**, as a key to `dim_currency`.
Product cost is in the product's currency, which can differ from the order's,
so `fact_sales_line` has both `currency_key` and `cost_currency_key`. Margin is
valid only where the two match. The exception is
`fact_stock_movement.extended_cost`: the ERP does not state its currency.

### 3. Index strategy

- **Clustered columnstore, ordered on `date_key`**, on every fact expected
  to pass about 1M rows.
- **Rowstore with page compression** for smaller facts (performance reviews,
  maintenance) and for the two accumulating snapshots. Those two are updated
  in place as each shipment or order moves through its stages.
- **Nonclustered B-trees on columnstore facts** only for a proven point
  lookup, such as an API reading one order.
- **Grain uniqueness is asserted by tests** (DW-003), not by unique indexes
  that every load would pay for.
- **Dimensions** are rowstore, clustered on the surrogate key, with page
  compression. A unique filtered index on the business key
  `WHERE is_current = 1` serves the load's lookup.
- **Loads use batches of at least 102,400 rows.** No `UPDATE` or `DELETE`
  runs against a columnstore fact.
- **`fact_production_run` and `fact_attendance` are columnstore for now.**
  Either becomes rowstore if its row count stays under about 1M.

### 4. Partitioning

**Not built yet.** The phase 1 facts have a single partition. The design below
is applied once row counts and the service tier are known.

Partitioning is for manageability. Ordered columnstore already skips
rowgroups on a date filter, so partitioning adds little read speed. It
earns its cost in three places:

1. **Reloading facts that change, by partition switch.** This replaces
   updates.
2. **Ageing out history.** Old partitions get `COLUMNSTORE_ARCHIVE`
   compression, and the oldest are dropped.
3. **Per-partition maintenance.**

**Granularity follows volume and how long rows change:**

| Fact profile | Partitioning |
|---|---|
| Under ~10M rows total | None |
| ~1M–60M rows a year | Yearly |
| Several million rows a month, or rows changing for weeks after the event | Monthly |

The rule is driven by rowgroup fill: every partition has its own rowgroups,
so a small partition means half-empty, poorly compressed segments.

**Provisional assignment, until volumes are known:**

| Partitioning | Facts |
|---|---|
| Monthly | `fact_sales_line`, `fact_payment`, `fact_invoice`, `fact_return`, `fact_stock_movement`, `fact_inventory_snapshot`, `fact_card_transaction`, `fact_gl_transaction` |
| Yearly or none | `fact_attendance`, `fact_production_run`, `fact_quality_check` |
| None | everything else |

**Design:**

- **Two partition functions**, `pf_date_month` and `pf_date_year`, both
  `RANGE RIGHT` on the `INT` `date_key`, with boundaries on the first of the
  month or year. Facts of the same granularity share a function. Each
  function has one scheme, mapped to `[PRIMARY]`.
- **The partition key is the date the event happened** — order date, posted
  date, movement date, run start. Never a date that changes, such as
  delivery or resolution.
- **The unknown date `-1` falls in the leftmost partition.** The leftmost
  and rightmost partitions are otherwise kept empty.
- **A monthly sliding-window procedure** works only at the ends of the range:
  - it adds boundaries about three periods ahead, and only ever splits an
    empty partition, because splitting a populated columnstore partition
    moves its data;
  - it archive-compresses, merges or drops partitions at the old end.

**How each kind of fact is loaded:**

- **Append-only facts** (movements, card transactions, ledger, attendance,
  quality checks) are inserted in large batches.
- **Facts that change** (sales, payments, invoices, returns) reload the last
  N months on every run:
  1. rebuild those months in a staging table identical to the fact, with a
     check constraint on the partition range;
  2. clear the target partitions with
     `TRUNCATE TABLE … WITH (PARTITIONS (…))`;
  3. switch the staging partitions in.

  N is how long an order stays open (see open items).
- **After every load**, the touched partitions get
  `ALTER INDEX … REORGANIZE PARTITION = n WITH (COMPRESS_ALL_ROW_GROUPS = ON)`.

### 5. Out of the warehouse

These are not loaded:

- personal data: customer name, email, phone and CPF/CNPJ; employee name,
  email and salary;
- the card code;
- free text: `purchase_orders.notes`, `tickets.subject`, and the comments
  and descriptions on reviews, expenses and maintenance events.

## Alternatives considered

| Option | Why not |
|---|---|
| Monthly partitions on every fact | Small facts would produce partitions far below one full rowgroup, so compression and segment elimination get worse. It also means a dozen sliding windows to maintain, with no gain. |
| Daily partitions | 365 partitions a year, each a fraction of a rowgroup at any plausible volume |
| No partitioning anywhere, relying on ordered columnstore | Reads well, but facts that change would need `UPDATE` on columnstore, which leaves deleted bitmaps, delta-store rows and fragmentation. Partition switch is the clean way to rewrite a month. |
| Partition on the date a row was last updated or loaded | The partition a row lives in would change as it is updated, and queries filter by business date, not load date |
| A separate fact for the order header | Splits one business process across two tables of different grain. Allocating shipping and tax to lines keeps sales reporting on one table. |
| Rowstore B-tree facts with page compression | Several times larger, and no batch mode on the aggregate scans that dominate warehouse queries |
| Copy the masked columns and rely on masking in the warehouse | Masking is bypassed by anyone with `UNMASK` or a careless view. Data the warehouse does not hold cannot leak through the APIs. |
| Facts with no source identifier | Saves about 1.6 GB per 100M rows, and reloads would still work because they replace whole partitions. But a duplicated row could not be detected, nor any row traced to the ERP. |
| Enforced foreign keys on facts | Every load would pay to check every key, on tables the load has already resolved to a dimension row or `-1` |
| The ERP `id` as the dimensions' business key | Sequential integers reveal volumes and invite enumeration, and they break the ERP's rule that `id` is never exposed outside the system. `public_id` costs nothing extra in tables this small. |

## Consequences

- **The warehouse cannot run below DTU Standard S3**, in Development as well,
  because columnstore is unavailable there. This constrains OD02/OD09 sizing
  and the OD15 budget.
- **Extraction must resolve foreign keys to `public_id`.** ERP rows point at
  their parents by `id` (for example `orders.customer_id`). Each ADF source
  query therefore joins every foreign key to its parent to fetch the
  parent's `public_id`. These are joins on primary keys, so they are cheap,
  but there is one per foreign key on every extract.
- **A partition maintenance procedure is mandatory**, not optional. If it
  stops running, new data accumulates in the rightmost partition, and the
  next split has to move it.
- **The load must know which facts change.** For those, ADF stages whole
  months and switches them in, rather than issuing row-level merges.
- **Exchange rates have no source.** Until one is found, amounts are
  reported in their transaction currency only. Cross-currency totals are not
  possible.
- **SCD Type 2 on customer, product and employee** makes the load look up
  the version current at the event date. A fact loaded with a key that was
  current at load time, rather than at the event date, is a silent error.
  Tests must check for it.
- **Nothing in the database stops an orphan fact key.** The foreign keys are
  disabled, so a load bug shows up only when the tests run.
- **Sales and stock value use the cost known to the warehouse.** The ERP keeps
  no cost history, so events from before the first load get the cost as of
  that load.
- **Net sales will not match `orders.subtotal`** in generated data. The
  warehouse follows the order lines.
- **Net stock across warehouses can be understated.** The ERP records a
  transfer only as leaving and has no opening balance, so `on_hand_qty` can be
  negative.
- **`fact_attendance` holds health data** (`sick_leave`). Reporting views must
  not show it per person.
- **Downstream consumers lose the personal fields.** The APIs and RAG
  pipeline cannot serve them from the warehouse. If a use case needs them,
  it is an OD17 decision, not a schema change.
- **Revisit the partition granularity** once real row counts exist. The
  thresholds in section 4 are what decides it, not the provisional
  assignment.

## Open items before this is accepted

1. Row counts per table and monthly growth, from the source ERP.
2. OD09/OD02 — the warehouse service tier.
3. OD10 — load frequency. The design assumes nightly. Intra-day loads mean
   small batches, more delta-store work and more frequent reorganizes.
4. An exchange-rate source, or confirmation that single-currency reporting
   is acceptable.
5. How long an order, payment, invoice or return stays open, which sets the
   reload window N.
6. The time zone of `ordered_at`, `moved_at`, `posted_at` and `started_at`,
   which the ERP does not state. It decides the day, and so the partition, a
   row lands on.
7. Whether a pending card transaction is updated in place. This ADR treats card
   transactions as append-only; if pending rows change, the card fact joins
   the facts that reload recent months.
8. Whether cancelled and scrapped runs count in plant yield. The fact supports
   both.

## Validation

- **Benchmarks (DW-009)** at the measured volumes plus projected growth
  (NFR-002), comparing partitioned and unpartitioned versions of the largest
  fact on representative queries.
- **Rowgroup health after loads:** `sys.dm_db_column_store_row_group_physical_stats`
  should show compressed rowgroups near 1M rows, and deleted rows under 10%
  per partition.
- **Plans show elimination:** a date-filtered query should read only the
  matching partitions and skip rowgroups in the execution plan.
- **Tests in `database/data-warehouse/Tests/`** assert:
  - grain uniqueness per fact;
  - no null foreign keys;
  - exactly one of `is_approved`, `is_declined` and `is_pending` is 1 on each
    card transaction;
  - every fact key resolves to a dimension row, the unknown member included;
  - SCD Type 2 keys match the version valid at the event date.
