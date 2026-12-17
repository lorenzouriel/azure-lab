# ERP operational database — WS03

The ERP database schema, targeting Azure SQL Database (PLAN.md sections 5.2
and 6).

The schema has been redesigned: it **no longer mirrors the on-premises source
ERP** and also holds the commerce platform's tables. Moving data from the
source therefore needs a mapping step, not a straight copy. PLAN.md's
migration section does not reflect this yet.

| Path | Contents |
|---|---|
| `Tables/` | 28 tables, one file each, with their column descriptions |
| `Indexes/` | One file per table: clustered, filtered unique and foreign key indexes |
| `Security/` | Schemas and database roles |
| `Views/` | 25 read-only `api` views, one file each |
| `PostDeployment/` | Post-deployment script — reports the description count |
| `Tests/` | Empty |

## Tables

| Schema | Tables |
|---|---|
| `master` | `customers`, `products`, `stores`, `suppliers`, `warehouses` |
| `sales` | `orders`, `order_items`, `payments`, `returns` |
| `finance` | `accounts`, `cards`, `expenses`, `invoices`, `rcd_card_transactions`, `transactions` |
| `warehouse` | `purchase_orders`, `shipments`, `stock_movements` |
| `manufacturing` | `machines`, `maintenance_events`, `production_runs`, `quality_checks` |
| `human_resources` | `attendance`, `employees`, `performance_reviews` |
| `marketing` | `campaigns`, `leads` |
| `support` | `tickets` |

The `maintenance`, `reporting` and `security` schemas exist and are empty.

## Indexes

Only rowstore clustered and nonclustered indexes. No partitioning.

- **Clustered:** every table is clustered on its primary key `id`, except five
  that are clustered on how they are read. Their primary key is nonclustered:

  | Table | Clustered on |
  |---|---|
  | `finance.transactions` | `recorded_at`, `id` |
  | `finance.rcd_card_transactions` | `posted_at`, `id` |
  | `warehouse.stock_movements` | `moved_at`, `id` |
  | `human_resources.attendance` | `worked_on`, `id` |
  | `sales.order_items` | `order_id`, `id` |

- **Unique:** `public_id` on every table, and the business codes (`sku`,
  `account_code`, `card_code`, `machine_code`).
- **Filtered unique** (`WHERE status <> 0`): customer `email` and
  `cpf_or_cnpj`, employee `email`, one attendance record per employee per day,
  one review per employee per period.
- **Foreign keys:** every foreign key column leads a nonclustered index, often
  with a second column for the usual filter or sort (for example
  `orders (customer_id, ordered_at)`).

## Ledger tables

Ten tables are **updatable ledger tables**: every update and delete is kept and
can be checked for tampering.

| Schema | Tables |
|---|---|
| `finance` | `accounts`, `expenses`, `invoices`, `rcd_card_transactions`, `transactions` |
| `sales` | `payments`, `returns` |
| `warehouse` | `purchase_orders`, `shipments`, `stock_movements` |

Each one gets, at deploy time:

| Object | What it is |
|---|---|
| `<table>_history` | Previous versions of changed and deleted rows. Read-only |
| `<table>_ledger` | View of every change: the table's columns plus `ledger_transaction_id`, `ledger_sequence_number` and `ledger_operation_type_desc` (an update is a DELETE plus an INSERT) |
| 4 hidden `BIGINT` columns | `ledger_start_transaction_id`, `ledger_end_transaction_id`, `ledger_start_sequence_number`, `ledger_end_sequence_number`, filled by SQL Server |

The history tables and views are not files in this project; SQL Server creates
them from the `WITH (SYSTEM_VERSIONING ..., LEDGER ...)` clause. The deployed
database therefore has 38 tables and 35 views: 10 ledger views and the 25 `api`
views.

Tables holding personal data (customers, employees, cards) are not ledger
tables: their history could not be erased for an LGPD request.

## API views

The `api` schema holds 25 read-only views, one for each table except the three
in `human_resources`. Each view has its table's name, for example `api.orders`.

- **Active rows only:** soft deleted rows (`status = 0`) are left out.
- **Public identifiers only:** `public_id` and `<name>_public_id` replace `id`
  and the foreign keys.
- **Left out:** masked columns and references to employees.
- **Rows that belong to a deleted parent are hidden:** `order_items`,
  `payments`, `invoices` and `shipments` with their order, `returns` with their
  order line or order, `quality_checks` with their production run.
- **Other references stay:** an order still shows its `customer_public_id`
  after the customer is soft deleted, but `api.customers` no longer returns
  that customer.

The views are schema-bound: a column they use cannot be changed or dropped
until the view is changed. Of the roles below, only `rcd_api_reader` can read
them.

## Roles

`Security/roles.sql` defines one role per kind of user. Users are created per
environment from Microsoft Entra ID and added to a role; no users or rights to
users live in this project.

| Role | For | Can | Cannot |
|---|---|---|---|
| `rcd_app` | ERP backend | Read, insert and update every business schema | `DELETE` anywhere: rows are soft deleted |
| `rcd_api_reader` | Read-only REST and GraphQL APIs | Read the `api` views | Write, or read any table directly |
| `rcd_etl_reader` | Data Factory loading the warehouse | Read every business schema, including ledger views | Write |
| `rcd_pii_reader` | Added on top of `rcd_app` | See the 8 masked columns unmasked | Read anything on its own |
| `rcd_auditor` | Audit and finance control | Read `finance`, `sales` and `warehouse` with their history and ledger views; verify the ledger (`VIEW LEDGER CONTENT`) | Write, or read other schemas |

`rcd_api_reader` can read the views without rights on the tables because every
schema is owned by `dbo`. Giving a schema another owner would break that.

Write and read limits are `DENY`, so they hold even if a user is also put in
another role such as `db_datareader`. Members of `db_owner` bypass every `DENY`
and every mask, so admin identities must stay out of the application's path.

Masked columns: customer `name`, `email`, `phone`, `cpf_or_cnpj`; employee
`name`, `email`, `salary`; card `card_code`.

## Conventions

Every table has:

| Column | Meaning |
|---|---|
| `id` | `INT IDENTITY` primary key. Internal: used by foreign keys, never exposed by the backend or APIs |
| `public_id` | Unique GUID. The only identifier shown outside the system |
| `status` | Record status, default 1: 1 = active, 0 = soft deleted. Higher values are for business rules |
| `created_at` | When the row was saved, UTC, filled by default |
| `updated_at` | When the row last changed, UTC. Filled on insert only — **the backend must set it on every update** |

Naming:

- A business state has its own name (`order_status`, `invoice_status`), so it
  never collides with the record `status`.
- A column ending in `_id` is a numeric foreign key. Business codes end in
  `_code` or keep their own name (`sku`, `account_code`, `card_code`,
  `machine_code`).
- Date and time columns end in `_at`, date-only columns in `_on`.

## Rules the backend needs to know

- **Soft delete** is `status = 0`. Only the `api` views filter deleted rows;
  queries on the tables must do it themselves.
- **Uniqueness ignores deleted rows** for customer `email` and `cpf_or_cnpj`,
  employee `email`, one attendance record per employee per day, and one review
  per employee per period. Restoring a deleted row fails if another row has
  since taken the value.
- **Filtered indexes** require `QUOTED_IDENTIFIER ON` when writing to those
  tables. `sqlcmd` needs the `-I` flag.
- **Computed columns cannot be written:** `orders.total`,
  `order_items.line_total`, `quality_checks.result`,
  `attendance.overtime_h` and `clocked_hours`, `production_runs.yield_pct`,
  and `stock_movements.signed_quantity` and `extended_cost`.
- **Ledger tables cannot be truncated**, their history cannot be edited or
  deleted, and they cannot be turned back into normal tables. Dropping a
  column keeps it hidden in the table and its history.
- **Not enforced:** a return's `quantity` can exceed the quantity ordered.
- **Personal data is masked** for every role except `rcd_pii_reader`.
  Masking changes only what a query returns: filters and joins still use the
  real values, so `WHERE salary > 10000` works on masked data. **Do not let
  callers filter or sort on masked columns**, or values can be guessed. The
  `api` views leave these columns out.
- **The backend's identity needs `rcd_pii_reader`** as well as `rcd_app` to
  read real customer and employee details.

## Not in the schema yet

Partitioning, row-level security and stored procedures were removed in the
redesign.

Ledger verification is not set up: `sp_verify_database_ledger` needs
`ALLOW_SNAPSHOT_ISOLATION ON` and digests stored where they cannot be changed,
such as immutable Azure Storage. Without them the history is kept, but
tampering cannot be proven.

## Building

```bash
dotnet build ../rcd.sln
```

### The build as an Azure compatibility gate (MIG-002, OD03)

`DSP` is overridable, and it is **validated at build time**. Building against
the migration target fails on anything Azure SQL Database does not support:

```bash
dotnet build ../rcd.sln \
  -p:DSP=Microsoft.Data.Tools.Schema.Sql.SqlAzureV12DatabaseSchemaProvider
```

It covers schema-level incompatibilities only. Runtime and instance-level
dependencies — Agent jobs, linked servers, server logins, filesystem access —
are invisible to it. See
[../../docs/deployment/README.md](../../docs/deployment/README.md).

The build resolves dependencies itself, so it does not catch a wrong order in
`rcd_erp.sqlproj`. Keep referenced tables listed before the tables that point
at them, so the files can also be run in order with `sqlcmd`.

## Loading data

This project has no data loader, and the `rcd-corp` generator does not match
this schema. Loading it needs an adapter that maps to numeric keys and the
renamed columns. A lab dataset is tracked as DEV-008 — see
[../../data-engineering/synthetic-data/](../../data-engineering/synthetic-data/).

`manufacturing.machines.machine_code` can contain non-ASCII characters
(`MCH-SÃO-NNN`), so bulk loads need `CODEPAGE 65001`.
