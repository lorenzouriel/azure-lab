# Data warehouse — WS07

The analytical model built from ERP operational data (PLAN.md section 10).
The model, index strategy and partitioning are in
[ADR-0006](../../docs/architecture/architecture-decisions/0006-data-warehouse-model-and-storage.md)
(Proposed).

**Batch 1 is built:** the `rcd_dw` project, the `dw`, `staging` and
`reporting` schemas, the 13 conformed dimensions with their business-key
indexes, and the post-deployment script that seeds the unknown members,
the calendar and the seed rows. The design is in
[data-warehouse-dimensions.md](../../docs/architecture/data-warehouse-dimensions.md),
and the diagrams are in
[data-warehouse-erd.md](../../docs/diagrams/data-warehouse-erd.md).

**Batch 2, phase 1 is built:** the five junk dimensions, the six phase 1
facts and their ordered clustered columnstore indexes.

**Not built yet:**

- partition functions and schemes, which wait on row counts from the source
  ERP and on the OD09 service tier;
- the phase 2 facts;
- load procedures, reporting views, roles and tests.

The project builds, but it has not been deployed to a database yet, so the
post-deployment script is untested.

```bash
dotnet build ../rcd.sln              # builds rcd_erp and rcd_dw
```

A separate project from [../operational-erp/](../operational-erp/) per
ADR-0004, under the same `database/` tree and following the same SSDT folder
convention per ADR-0005.

| Path | Contents |
|---|---|
| `Tables/Dimensions/` | `dim_*` — conformed dimensions with surrogate keys |
| `Tables/Facts/` | `fact_*` — facts at a declared grain |
| `Indexes/` | Ordered clustered columnstore on large facts. Rowstore on dimensions and small facts. |
| `Views/` | Reporting and API-facing views, including ratios computed from additive parts |
| `Functions/` | Scalar and table-valued functions |
| `StoredProcedures/` | Load procedures, SCD handling, partition switch and sliding-window maintenance |
| `Security/` | Schemas, roles, the read-only principal the APIs connect as |
| `Storage/` | `pf_date_month`, `pf_date_year` and their schemes |
| `PostDeployment/` | Date dimension population, unknown members, seed rows |
| `Tests/` | Grain, surrogate key, integrity and SCD assertions |

Target platform is Azure SQL Database:
`<DSP>Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider</DSP>`.
Columnstore needs DTU Standard S3 or above, DTU Premium, or any vCore tier.
This applies in Development too.

## Model

The reasons behind every choice below are in ADR-0006.

### Conformed dimensions

| Dimension | Source | SCD |
|---|---|---|
| `dim_date` | generated, key `yyyymmdd` | — |
| `dim_customer` | `master.customers` | 2 on segment, ltv_tier, country, state, city, preferred_channel |
| `dim_product` | `master.products` + `master.suppliers` | 2 on category, subcategory, brand, supplier, cost, price, currency |
| `dim_supplier` | `master.suppliers` | 1 |
| `dim_store` | `master.stores` | 1 |
| `dim_warehouse` | `master.warehouses` | 1 |
| `dim_employee` | `human_resources.employees` | 2 on department, role, level, location, country, manager |
| `dim_plant` | distinct `factory` values | 1 |
| `dim_machine` | `manufacturing.machines` | 1 |
| `dim_account` | `finance.accounts` | 1 |
| `dim_card` | `finance.cards` | 1 |
| `dim_campaign` | `marketing.campaigns` | 1 |
| `dim_currency` | the four currency codes | — |

Junk dimensions hold combinations of low-cardinality flags and statuses:

| Junk dimension | Holds | Filled by |
|---|---|---|
| `dim_order_profile` | channel, marketplace, order status, promo flag | the sales load, on demand |
| `dim_card_txn_profile` | merchant category, transaction status | the card load, on demand |
| `dim_movement_type` | movement type and its direction | post-deployment script |
| `dim_run_profile` | run status, shift | post-deployment script |
| `dim_attendance_status` | status, and whether it counts as worked | post-deployment script |

`dim_employee` role-plays operator, inspector, technician, approver,
reviewer, agent and owner. `dim_date` role-plays every secondary date. The
roles are views over the one table, not copies of it.

### Facts

**The partitioning column is the provisional plan.** No fact is partitioned
yet; row counts decide it.

| Fact | Grain: one row per… | Storage | Partitioning | Phase |
|---|---|---|---|---|
| `fact_sales_line` | order item, with order shipping and tax allocated by `net_amount` | ordered CCI | monthly | 1 |
| `fact_stock_movement` | stock movement | ordered CCI | monthly | 1 |
| `fact_inventory_snapshot` | product × warehouse × day | ordered CCI | monthly | 1 |
| `fact_card_transaction` | card transaction attempt, declines included | ordered CCI | monthly | 1 |
| `fact_production_run` | production run | ordered CCI | yearly or none | 1 |
| `fact_attendance` | employee × weekday | ordered CCI | yearly or none | 1 |
| `fact_payment` | payment | ordered CCI | monthly | 2 |
| `fact_invoice` | invoice | ordered CCI | monthly | 2 |
| `fact_return` | return | ordered CCI | monthly | 2 |
| `fact_gl_transaction` | journal transaction (volume, not a balanced ledger) | ordered CCI | monthly | 2 |
| `fact_quality_check` | quality check | ordered CCI | yearly or none | 2 |
| `fact_expense` | expense claim | CCI or rowstore by volume | none | 2 |
| `fact_maintenance_event` | maintenance work order | rowstore, page | none | 2 |
| `fact_performance_review` | performance review | rowstore, page | none | 2 |
| `fact_lead` | lead | CCI or rowstore by volume | none | 2 |
| `fact_ticket` | support ticket | CCI or rowstore by volume | none | 2 |
| `fact_shipment` | shipment (accumulating snapshot) | rowstore, page | none | 2 |
| `fact_purchase_order` | purchase order (accumulating snapshot) | rowstore, page | none | 2 |

Phase 1 answers the questions the business already asks: sales, plant
yield, overtime, card decline rate and warehouse position.

### Not loaded

These are deliberately left out of the warehouse:

- personal data: customer name, email, phone and CPF/CNPJ; employee name,
  email and salary;
- the card code;
- free-text notes, subjects, comments and descriptions.

The ERP protects these only with dynamic masking, which a copy does not keep,
and the APIs read the warehouse. Loading any of them is an OD17 decision.

## Conventions

- `dim_<entity>`, `fact_<process>`. Lower case with underscores, matching the
  ERP project's existing object naming.
- **Every dimension has an integer surrogate key `<entity>_key`** (DW-002).
  The business key is the ERP row's `public_id`, kept as an attribute and
  never used as the foreign key.
- **The ERP's internal `id` is never loaded**, in dimensions or facts. It is
  the ERP's own key and must not leave it. References to other source
  entities use their `public_id` too, for example `supplier_public_id`.
- **Every dimension has an unknown member at key `-1`**, so a fact with a
  missing or late-arriving dimension value still loads. Facts are never
  silently dropped and foreign keys are never left null.
- **Every fact table declares its grain in a comment at the top of the file**
  (DW-003). One row per what? It is the most useful line in the file and the
  first thing a reviewer should check.
- **Facts store additive parts, never ratios.** Examples:
  - `planned_qty` and `actual_qty`, not `yield_pct`;
  - `sample_size` and `defects_found`, not `pass_rate`.

  Views compute ratios from the summed parts.
- **Every fact carries its source row's `public_id`**, so tests can check its
  grain and a row can be traced to the ERP. `fact_inventory_snapshot` has
  none, because its rows are calculated.
- **Foreign keys on facts are declared but disabled** (`NOCHECK`). They
  document the star; tests check the keys.
- **Every amount has a currency key beside it.** Never sum across currencies.
  `fact_stock_movement.extended_cost` has none, because the ERP does not state
  its currency.
- **0/1 flags on facts are `TINYINT`**, because `SUM` does not accept `BIT`.
- Date and time dimensions use meaningful integer keys (`yyyymmdd`), so
  partitioning and range queries work without a join.
- **The SCD type goes in each dimension's file header** (DW-004). The test
  for Type 2 is whether a historical fact must be reported against the
  attribute values current when it happened. For an employee's department,
  usually yes; for a corrected spelling, no.
- Index files are named `<schema>.<table>.indexes.sql`, as in the ERP project.

## Indexes and partitioning

**Columnstore.** Facts expected to pass about 1M rows get a clustered
columnstore ordered on `date_key`. Smaller facts and the accumulating
snapshots are rowstore with page compression. Dimensions are rowstore,
clustered on the surrogate key, with a unique filtered index on the business
key `WHERE is_current = 1`. Facts get nonclustered B-trees only for a proven
point lookup.

**Partitioning is for manageability.** Ordered columnstore already skips
rowgroups on a date filter. Partitions exist for three jobs:

- reloading facts that change, by switch;
- archive compression and dropping old data;
- per-partition maintenance.

The rule for each fact:

| Volume | Partitioning |
|---|---|
| Under ~10M rows total | None |
| ~1M–60M rows a year | Yearly |
| Several million rows a month, or rows that keep changing for weeks | Monthly |

**Design:**

- **Two functions**, `pf_date_month` and `pf_date_year`, both `RANGE RIGHT`
  on `date_key`. Their schemes map to `[PRIMARY]`.
- **The partition key is the date the event happened**, never one that
  changes later.
- **The end partitions are kept empty.** The unknown date `-1` falls in the
  leftmost one.
- **A monthly sliding-window procedure** maintains the range:
  - it adds boundaries about three periods ahead, splitting only empty
    partitions;
  - it archive-compresses, merges or drops partitions at the old end.

**Loading:**

- **Append-only facts** are inserted in batches of 102,400 rows or more.
- **Facts that change** (sales, payments, invoices, returns) rebuild their
  last N months in staging, run `TRUNCATE … WITH (PARTITIONS (…))` on the
  target, and switch the staging partitions in. They never run `UPDATE` or
  `DELETE` against a columnstore.
- **Touched partitions are then reorganized** with
  `COMPRESS_ALL_ROW_GROUPS = ON`.

**Benchmarks must be established before Production deployment** (DW-009),
against realistic volumes including projected growth (NFR-002), not against
a Development subset. See [../../tests/performance/](../../tests/performance/).

## Before building it

Read [../../docs/architecture/data-architecture.md](../../docs/architecture/data-architecture.md)
and the column descriptions in `../operational-erp/Tables/`. The source has
traps a dimensional design must handle:

- order lines carry no customer or store;
- `factory` and `department` are free text;
- statuses change after the event;
- there is no exchange-rate source;
- `finance.transactions` does not balance.

Open items that block acceptance of ADR-0006:

- row counts and monthly growth per table;
- the OD09 service tier;
- OD10 load frequency;
- an exchange-rate source;
- how long orders, payments, invoices and returns stay open;
- the time zone of the ERP's event timestamps;
- whether pending card transactions are updated in place;
- whether cancelled and scrapped runs count in plant yield.

## Security

`Security/` holds the schemas, the warehouse roles, and the **read-only
principal the APIs connect as** (API-003): `SELECT` on specific views and
nothing else — no table access, no write permission.
