# Data warehouse — entity relationship diagrams

The star schema from
[ADR-0006](../architecture/architecture-decisions/0006-data-warehouse-model-and-storage.md).
Dimension columns follow the batch 1 design in
[data-warehouse-dimensions.md](../architecture/data-warehouse-dimensions.md).
The stars show the phase 1 facts and junk dimensions as built in
`database/data-warehouse/Tables/`.

**No ERP `id` appears anywhere in the warehouse** (ADR-0006). Dimensions use
the ERP `public_id` as their business key. Facts carry the `public_id` of their
source row, except `fact_inventory_snapshot`, whose rows are calculated.

**The relationships are declared but not enforced.** The foreign keys on the
facts are disabled, and tests check them instead.

All tables are in the `dw` schema. Types are simplified for Mermaid: `int`
stands for `INT`, and `decimal` for any `DECIMAL` precision. Every fact also has
a `loaded_at` column, not shown.

"Partition key" marks the planned key: the facts are not partitioned yet.

Each diagram shows a dimension's key columns once, in the shared dimensions
section, and only its key in the stars after that.

## Contents

1. [Bus matrix](#bus-matrix) — every fact against every dimension
2. [Shared dimensions](#shared-dimensions) — the shared columns
3. [Sales](#sales)
4. [Inventory](#inventory)
5. [RCD Card](#rcd-card)
6. [Manufacturing](#manufacturing)
7. [Workforce](#workforce)

## Bus matrix

✓ marks a dimension the fact uses. A number counts the roles a role-playing
dimension takes in that fact: for example, `fact_gl_transaction` refers to
`dim_account` twice, as from-account and to-account.

| Fact | Phase | date | customer | product | supplier | store | warehouse | employee | plant | machine | account | card | campaign | currency |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `fact_sales_line` | 1 | ✓ | ✓ | ✓ | | ✓ | | | | | | | | 2 |
| `fact_stock_movement` | 1 | ✓ | | ✓ | | | ✓ | | | | | | | |
| `fact_inventory_snapshot` | 1 | ✓ | | ✓ | | | ✓ | | | | | | | ✓ |
| `fact_card_transaction` | 1 | ✓ | ✓ | | | | | | | | | ✓ | | ✓ |
| `fact_production_run` | 1 | ✓ | | ✓ | | | | ✓ | ✓ | | | | | |
| `fact_attendance` | 1 | ✓ | | | | | | ✓ | | | | | | |
| `fact_payment` | 2 | ✓ | ✓ | | | ✓ | | | | | | | | ✓ |
| `fact_invoice` | 2 | 2 | ✓ | | | ✓ | | | | | | | | ✓ |
| `fact_return` | 2 | ✓ | ✓ | ✓ | | ✓ | | | | | | | | ✓ |
| `fact_gl_transaction` | 2 | ✓ | | | | | | | | | 2 | | | ✓ |
| `fact_expense` | 2 | ✓ | | | | | | 2 | | | | | | ✓ |
| `fact_quality_check` | 2 | ✓ | | ✓ | | | | ✓ | ✓ | | | | | |
| `fact_maintenance_event` | 2 | 2 | | | | | | ✓ | ✓ | ✓ | | | | ✓ |
| `fact_performance_review` | 2 | ✓ | | | | | | 2 | | | | | | |
| `fact_lead` | 2 | ✓ | ✓ | | | | | ✓ | | | | | ✓ | |
| `fact_ticket` | 2 | 2 | ✓ | | | | | ✓ | | | | | | |
| `fact_shipment` | 2 | 2 | ✓ | | | ✓ | ✓ | | | | | | | |
| `fact_purchase_order` | 2 | 3 | | | ✓ | | ✓ | | | | | | | ✓ |

## Shared dimensions

Shared columns not repeated in each box:

- **Every dimension loaded from the ERP** has `is_deleted`, `row_hash` and
  `loaded_at`.
- **The three SCD Type 2 dimensions** also have `valid_from`, `valid_to` and
  `is_current`.

Every dimension has an unknown member at key `-1`.

```mermaid
erDiagram
    dim_date {
        int date_key PK "yyyymmdd"
        date full_date
        smallint year
        char half "2026-H1"
        tinyint quarter
        tinyint month
        varchar month_name
        int year_month "yyyymm"
        tinyint day_of_month
        tinyint day_of_week
        varchar day_name
        smallint iso_year
        tinyint iso_week
        bit is_weekend
    }
    dim_customer {
        int customer_key PK
        uniqueidentifier public_id "business key"
        varchar segment "SCD2"
        varchar ltv_tier "SCD2"
        char country "SCD2"
        nvarchar state "SCD2"
        nvarchar city "SCD2"
        varchar preferred_channel "SCD2"
        date signed_up_on
    }
    dim_product {
        int product_key PK
        uniqueidentifier public_id "business key"
        varchar sku
        nvarchar name
        nvarchar category "SCD2"
        nvarchar subcategory "SCD2"
        nvarchar brand "SCD2"
        uniqueidentifier supplier_public_id "SCD2"
        nvarchar supplier_name
        char supplier_country
        decimal cost "SCD2"
        decimal price "SCD2"
        char currency
        decimal weight_kg
        date launched_on
        bit is_active
    }
    dim_employee {
        int employee_key PK
        uniqueidentifier public_id "business key"
        nvarchar department "SCD2"
        nvarchar role "SCD2"
        varchar level "SCD2"
        nvarchar location "SCD2"
        uniqueidentifier manager_public_id "SCD2"
        char country "SCD2"
        varchar employment_type
        date hired_on
    }
    dim_supplier {
        int supplier_key PK
        uniqueidentifier public_id "business key"
        nvarchar name
        char country
        decimal rating
        int lead_time_days
        varchar payment_terms
        varchar category
    }
    dim_store {
        int store_key PK
        uniqueidentifier public_id "business key"
        nvarchar name
        nvarchar region
        char country
        nvarchar city
        varchar store_type
        date opened_on
        int size_sqm
    }
    dim_warehouse {
        int warehouse_key PK
        uniqueidentifier public_id "business key"
        nvarchar name
        nvarchar location
        char country
        int capacity_m3
        varchar warehouse_type
        uniqueidentifier manager_public_id "nullable"
    }
    dim_plant {
        int plant_key PK
        nvarchar plant_name "seeded"
        char country
    }
    dim_machine {
        int machine_key PK
        uniqueidentifier public_id "business key"
        nvarchar machine_code
        nvarchar plant_name
        nvarchar model
        date installed_on
        bit is_active
    }
    dim_account {
        int account_key PK
        uniqueidentifier public_id "business key"
        char account_code
        nvarchar name
        varchar account_type
        bit is_active
    }
    dim_card {
        int card_key PK
        uniqueidentifier public_id "business key"
        varchar card_status
        date issued_on
    }
    dim_campaign {
        int campaign_key PK
        uniqueidentifier public_id "business key"
        nvarchar name
        varchar campaign_type
        varchar channel
        date starts_on
        date ends_on
        decimal budget
        decimal actual_spend
        char currency
        varchar target_segment
        varchar campaign_status
        uniqueidentifier owner_public_id
    }
    dim_currency {
        smallint currency_key PK
        char currency_code "seeded"
        nvarchar name
    }
```

## Sales

**Grain:** one row per order item. Order shipping and tax are allocated to
lines in proportion to `net_amount`.

```mermaid
erDiagram
    dim_date        ||--o{ fact_sales_line : "order date"
    dim_customer    ||--o{ fact_sales_line : "bought by"
    dim_product     ||--o{ fact_sales_line : "product sold"
    dim_store       ||--o{ fact_sales_line : "sold at"
    dim_currency    ||--o{ fact_sales_line : "in currency"
    dim_currency    ||--o{ fact_sales_line : "cost currency"
    dim_order_profile ||--o{ fact_sales_line : "order profile"

    fact_sales_line {
        int order_date_key FK "partition key"
        int customer_key FK
        int product_key FK
        int store_key FK
        smallint currency_key FK
        smallint cost_currency_key FK "of cost_amount"
        int order_profile_key FK
        uniqueidentifier order_public_id "count distinct for orders"
        uniqueidentifier order_item_public_id "source row"
        int quantity
        decimal gross_amount
        decimal discount_amount
        decimal net_amount
        decimal allocated_shipping
        decimal allocated_tax
        decimal cost_amount "nullable, from dim_product version"
    }
    dim_order_profile {
        int order_profile_key PK "junk dimension"
        varchar channel
        varchar marketplace
        varchar order_status
        bit has_promo
    }
    dim_date { int date_key PK }
    dim_customer { int customer_key PK }
    dim_product { int product_key PK }
    dim_store { int store_key PK }
    dim_currency { smallint currency_key PK }
```

Margin is valid only where `cost_currency_key` equals `currency_key`.

## Inventory

`fact_stock_movement` has one row per stock movement.

`fact_inventory_snapshot` has one row per product × warehouse × day. It is
derived from the running sum of `signed_quantity`. If daily is too large it
becomes monthly.

```mermaid
erDiagram
    dim_date      ||--o{ fact_stock_movement : "moved on"
    dim_product   ||--o{ fact_stock_movement : "product"
    dim_warehouse ||--o{ fact_stock_movement : "at warehouse"
    dim_movement_type ||--o{ fact_stock_movement : "movement type"

    dim_date      ||--o{ fact_inventory_snapshot : "snapshot date"
    dim_product   ||--o{ fact_inventory_snapshot : "product"
    dim_warehouse ||--o{ fact_inventory_snapshot : "at warehouse"
    dim_currency  ||--o{ fact_inventory_snapshot : "value currency"

    fact_stock_movement {
        int movement_date_key FK "partition key"
        int product_key FK
        int warehouse_key FK
        smallint movement_type_key FK
        uniqueidentifier stock_movement_public_id "source row"
        int quantity "always positive"
        int signed_quantity "sums to net position"
        decimal extended_cost "currency not stated in the ERP"
    }
    fact_inventory_snapshot {
        int snapshot_date_key FK "partition key"
        int product_key FK
        int warehouse_key FK
        smallint value_currency_key FK
        int on_hand_qty "semi-additive"
        decimal on_hand_value "semi-additive, nullable"
    }
    dim_movement_type {
        smallint movement_type_key PK
        varchar movement_type
        smallint direction "+1 or -1, 0 if unknown"
    }
    dim_date { int date_key PK }
    dim_product { int product_key PK }
    dim_warehouse { int warehouse_key PK }
    dim_currency { smallint currency_key PK }
```

Snapshot measures are **semi-additive**: they sum across products and
warehouses, but never across dates. Take the closing value of a period
instead.

## RCD Card

**Grain:** one row per card transaction attempt, declines included, so the
decline rate is `SUM(is_declined) * 1.0 / COUNT(*)`. `amount` includes every
attempt: money spent is `SUM(amount * is_approved)`.

```mermaid
erDiagram
    dim_date     ||--o{ fact_card_transaction : "posted on"
    dim_card     ||--o{ fact_card_transaction : "card"
    dim_customer ||--o{ fact_card_transaction : "cardholder"
    dim_currency ||--o{ fact_card_transaction : "in currency"
    dim_card_txn_profile ||--o{ fact_card_transaction : "profile"

    fact_card_transaction {
        int posted_date_key FK "partition key"
        int card_key FK
        int customer_key FK "via the card"
        smallint currency_key FK
        int card_txn_profile_key FK
        uniqueidentifier card_transaction_public_id "source row"
        decimal amount
        tinyint is_approved
        tinyint is_declined
        tinyint is_pending
    }
    dim_card_txn_profile {
        int card_txn_profile_key PK "junk dimension"
        varchar merchant_category
        varchar card_transaction_status
    }
    dim_card { int card_key PK }
    dim_customer { int customer_key PK }
    dim_date { int date_key PK }
    dim_currency { smallint currency_key PK }
```

## Manufacturing

**Grain:** one row per production run. Plant yield is
`SUM(actual_qty) * 1.0 / SUM(planned_qty)`, never an average of `yield_pct`.

```mermaid
erDiagram
    dim_date     ||--o{ fact_production_run : "started on"
    dim_product  ||--o{ fact_production_run : "product made"
    dim_plant    ||--o{ fact_production_run : "at plant"
    dim_employee ||--o{ fact_production_run : "operator"
    dim_run_profile ||--o{ fact_production_run : "profile"

    fact_production_run {
        int start_date_key FK "partition key"
        int product_key FK
        int plant_key FK
        int operator_employee_key FK
        int run_profile_key FK
        uniqueidentifier production_run_public_id "source row"
        int planned_qty
        int actual_qty
        tinyint is_completed
        decimal run_duration_h "null unless completed"
    }
    dim_run_profile {
        int run_profile_key PK "junk dimension"
        varchar run_status
        varchar shift
    }
    dim_date { int date_key PK }
    dim_product { int product_key PK }
    dim_plant { int plant_key PK }
    dim_employee { int employee_key PK }
```

## Workforce

**Grain:** one row per employee per weekday. Weekends have no rows, and
holidays appear as a status.

```mermaid
erDiagram
    dim_date     ||--o{ fact_attendance : "worked on"
    dim_employee ||--o{ fact_attendance : "employee"
    dim_attendance_status ||--o{ fact_attendance : "status"

    fact_attendance {
        int work_date_key FK "partition key"
        int employee_key FK
        smallint attendance_status_key FK
        uniqueidentifier attendance_public_id "source row"
        decimal hours_worked "overtime included"
        decimal overtime_h
        tinyint is_worked "present, late or remote"
    }
    dim_attendance_status {
        smallint attendance_status_key PK
        varchar attendance_status
        bit counts_as_worked
    }
    dim_date { int date_key PK }
    dim_employee { int employee_key PK }
```
