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
| `Indexes/` | Filtered unique indexes only |
| `Security/` | Schemas |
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

- **Soft delete** is `status = 0`. Nothing filters deleted rows for you.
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
- **Not enforced:** a return's `quantity` can exceed the quantity ordered.
- **Personal data is masked** for unprivileged users: customer and employee
  details and card codes. No database roles are defined yet.

## Not in the schema yet

Indexes on foreign keys, partitioning, views, database roles, row-level
security and stored procedures were removed in the redesign.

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
