# Data warehouse — batch 1: project and conformed dimensions

Delivers EP07-S02 (create the warehouse SQL project) and EP07-S03 (conformed
dimensions). Implements the dimension half of
[ADR-0006](architecture-decisions/0006-data-warehouse-model-and-storage.md).
Facts and junk dimensions are batch 2: see the
[warehouse README](../../database/data-warehouse/README.md). Partitioning
follows once row counts are known.

## Why dimensions can be built now

Row counts and the OD09 service tier decide partition granularity. That only
matters for the large columnstore facts. Dimensions are small rowstore tables
and depend on neither, so they are built first. That is also the order the
warehouse README requires: a dimension conformed after two facts already use
it has to be rebuilt.

## Decisions

- **One `dw` schema holds every table.** Tables keep their `dim_` and `fact_`
  prefixes.
- **`staging` holds the switch-in tables** for partition reloads.
- **`reporting` holds the views.** It is the only schema the API principal
  can read (API-003).

| Option | Why not |
|---|---|
| Separate `dim` and `fact` schemas | The prefixes would repeat what the schema already says |
| One schema per subject area, mirroring the ERP | Conformed dimensions belong to no single area |

**The project targets Azure SQL Database** (`SqlAzureV12DatabaseSchemaProvider`),
per EP07-S02. Deploying the dacpac to the lab's SQL Server container therefore
needs SqlPackage's `/p:AllowIncompatiblePlatform=true`.

## Files

| File | Contents |
|---|---|
| `database/data-warehouse/rcd_dw.sqlproj` | SDK-style, `EnableDefaultSqlItems=false` and ordered `Build` items, like `rcd_erp.sqlproj`. Added to `database/rcd.sln`. No `ProjectReference` to the ERP project. |
| `Security/dw.sql`, `Security/staging.sql`, `Security/reporting.sql` | The three schemas |
| `Tables/Dimensions/dw.dim_*.sql` | One file per dimension, in the ERP file layout: header comment with the SCD type, row-size estimate, and an `MS_Description` on the table and every column |
| `Indexes/dw.dim_*.indexes.sql` | Unique filtered index on the business key `WHERE is_current = 1` (Type 2), or a plain unique index (Type 1) |
| `PostDeployment/Script.PostDeployment.sql` | Unknown members at `-1`, `dim_date` from 2015-01-01 to 2035-12-31, and seed rows for `dim_plant` and `dim_currency`. Every insert is idempotent. |

## Columns every dimension has

| Column | Type | Meaning |
|---|---|---|
| `<entity>_key` | `INT IDENTITY` | Surrogate key and clustered primary key. `-1` is the unknown member, inserted with `IDENTITY_INSERT`. |
| `public_id` | `UNIQUEIDENTIFIER` | Business key: the ERP row's `public_id`. The load matches on it, and the APIs look rows up by it. |
| `is_deleted` | `BIT` | 1 when the ERP row is soft-deleted (`status = 0`). The row is never removed, because facts still point at it. |
| `row_hash` | `BINARY(32)` | SHA-256 of the tracked attributes, for cheap change detection in the load |
| `loaded_at` | `DATETIME2(3)` | When the load last wrote the row, in UTC |

SCD Type 2 dimensions also have:

| Column | Type | Meaning |
|---|---|---|
| `valid_from` | `DATE` | First day this version applies |
| `valid_to` | `DATE` | Last day it applies. `9999-12-31` while current. |
| `is_current` | `BIT` | 1 for the current version |

Versions are daily. Several changes to a row on the same day collapse into
one version.

**The ERP's internal `id` is never loaded** (ADR-0006). ERP rows point at
their parents by `id`, so each extract query joins every foreign key to its
parent to fetch the parent's `public_id`. A reference from one dimension to
another source entity is that entity's `public_id`, for example
`supplier_public_id`.

The seeded dimensions (`dim_date`, `dim_plant`, `dim_currency`) have no ERP
source, so they have no `public_id`. They keep only their key, their
attributes and `loaded_at`. Their business key is the value the ERP writes:
`full_date`, `plant_name` (matching `factory`) and `currency_code`.

## Dimensions

### SCD Type 2

**`dim_customer`** — from `master.customers`.

- Attributes: segment, ltv_tier, country, state, city, preferred_channel,
  signed_up_on.
- `loyalty_points` is excluded. It changes on nearly every purchase, so each
  change would create a new version.

**`dim_product`** — from `master.products` and `master.suppliers`.

- Attributes: sku, name, category, subcategory, brand, supplier_public_id,
  supplier_name, supplier_country, weight_kg, launched_on, is_active, cost,
  price, currency.
- **`cost` and `price` are tracked as Type 2.** `sales.order_items` has no
  cost column, so the version valid on the order date is the only source of
  historical unit cost. Margin reporting depends on it.

**`dim_employee`** — from `human_resources.employees`.

- Attributes: department, role, level, location, country, employment_type,
  manager_public_id (the manager's business key), hired_on.
- **Type 2:** department, role, level, location, country,
  manager_public_id.
- **Type 1:** employment_type, hired_on.
- `country` is Type 2 together with `location`. Someone who moves country
  must keep the old country on the old version.
- Name, email and salary are excluded, so reports identify employees by
  `public_id`. Loading names is an OD17 decision.

### SCD Type 1

| Dimension | Source | Attributes |
|---|---|---|
| `dim_supplier` | `master.suppliers` | name, country, rating, lead_time_days, payment_terms, category |
| `dim_store` | `master.stores` | name, region, country, city, store_type, opened_on, size_sqm. The manager is excluded: it is empty in the source. |
| `dim_warehouse` | `master.warehouses` | name, location, country, capacity_m3, warehouse_type, manager_public_id (nullable) |
| `dim_machine` | `manufacturing.machines` | machine_code, plant_name (flattened from `factory`), model, installed_on, is_active |
| `dim_account` | `finance.accounts` | account_code, name, account_type, is_active |
| `dim_card` | `finance.cards` | card_status, issued_on. The card code is excluded. Facts carry the cardholder as `customer_key`. |
| `dim_campaign` | `marketing.campaigns` | name, campaign_type, channel, starts_on, ends_on, budget, actual_spend, currency, target_segment, campaign_status, owner_public_id |

### Seeded

**`dim_date`** — generated.

- Key is `date_key INT` in `yyyymmdd` format.
- Attributes: full_date, year, half (`2026-H1`, the same format as
  `performance_reviews.period`), quarter, month, month_name, year_month
  (`yyyymm`), day_of_month, day_of_week, day_name, iso_week, is_weekend.

**`dim_plant`** — three rows:

| Plant | Country |
|---|---|
| São Paulo | BR |
| Manaus | BR |
| Monterrey | MX |

**`dim_currency`** — BRL, MXN, EUR, USD.

## Build order

1. Schemas.
2. Dimensions. None references another, so the order within them is free.
3. Indexes.

## Not in this batch

- Junk dimensions, which are designed with the facts that use them.
- Facts, partition functions and schemes, columnstore.
- Load procedures (EP07-S08), and the ADR on ADF data flows versus SQL
  procedures.
- Roles and the API principal (EP07-S10).
- Tests (`database/data-warehouse/Tests/`).

## Done when

- `dotnet build database/rcd.sln` builds both projects.
- Every dimension has a `-1` row after deployment.
- `dim_date` covers 2015–2035 with no gaps.
- Running the post-deployment script twice changes nothing.
