-- Post-deployment script for rcd_erp.
PRINT '=== PostDeployment: start ===';
GO

DECLARE @descriptions TABLE (
    [schema_name] SYSNAME,
    [table_name]  SYSNAME,
    [column_name] SYSNAME NULL,
    [description] NVARCHAR(2000)
);

INSERT @descriptions ([schema_name], [table_name], [column_name], [description]) VALUES

(N'finance', N'transactions', NULL, N'General-ledger journal. Accounts are opaque ACC-NNNN strings with no chart of accounts behind them, and debits/credits do not balance: this is transaction volume, not a reconcilable ledger. Partitioned monthly on created_at.'),
(N'finance', N'transactions', N'id', N'Surrogate key from the source system (GUID). Not the clustered key -- see PK_transactions.'),
(N'finance', N'transactions', N'type', N'sale 70% | refund 10% | adjustment 8% | fee 7% | transfer 5%.'),
(N'finance', N'transactions', N'amount', N'Normal-clipped around 500, bounded 1-100,000. Always positive: direction lives in type, not sign.'),
(N'finance', N'transactions', N'from_account', N'ACC-1000 to ACC-9998. May equal to_account.'),
(N'finance', N'transactions', N'to_account', N'ACC-1000 to ACC-9998. May equal from_account.'),
(N'finance', N'transactions', N'created_at', N'Uniform instant across the window, any hour -- no business-hours shape. Partitioning key.'),
(N'finance', N'transactions', N'status', N'completed 92% | pending 6% | failed 2%.'),
(N'finance', N'transactions', N'reference', N'TXN-NNNNNN. Not unique and not a key.'),

(N'finance', N'expenses', NULL, N'Employee expense claims with an approval workflow. Partitioned monthly on [date]. Subject to the (disabled) row-level security policy security.expense_access_policy.'),
(N'finance', N'expenses', N'employee_id', N'The claimant. Points at the commerce platform''s employee master (Postgres); unenforceable here.'),
(N'finance', N'expenses', N'approved_by', N'The approver, drawn independently of employee_id -- so an employee can approve their own claim.'),
(N'finance', N'expenses', N'department', N'A reduced six-value list including a literal Other. Does NOT join to the commerce platform''s thirteen real departments.'),
(N'finance', N'expenses', N'date', N'Calendar day, no time component. Partitioning key.'),
(N'finance', N'expenses', N'description', N'Placeholder text (Expense item N). Carries no information.'),

(N'finance', N'rcd_card_transactions', NULL, N'The co-branded RCD Card consumer credit product. The only place failed payments exist: the commerce platform''s payments table is approved-only. Partitioned monthly on posted_at.'),
(N'finance', N'rcd_card_transactions', N'card_id', N'CARD-NNNNNN. NOT stable per customer -- redrawn per row, so cards-per-customer is meaningless. Masked.'),
(N'finance', N'rcd_card_transactions', N'customer_id', N'Points at the commerce platform''s customer master (Postgres); unenforceable here.'),
(N'finance', N'rcd_card_transactions', N'status', N'approved ~90% | declined ~7% | pending ~3%. Heavily skewed, which is what makes it worth a filtered statistic.'),
(N'finance', N'rcd_card_transactions', N'posted_at', N'Authorization instant. No settlement lag is modelled. Partitioning key.'),

(N'warehouse', N'stock_movements', NULL, N'Warehouse ledger: every physical movement of stock in and out. Does NOT reconcile with the commerce platform''s weekly inventory_snapshots, which are drawn independently. Partitioned monthly on created_at.'),
(N'warehouse', N'stock_movements', N'quantity', N'Always positive. Direction lives in movement_type -- use signed_quantity for arithmetic.'),
(N'warehouse', N'stock_movements', N'signed_quantity', N'Persisted computed column: quantity for inbound/return, negative otherwise. The column that sums to a net position.'),
(N'warehouse', N'stock_movements', N'extended_cost', N'Persisted computed column: quantity * unit_cost.'),
(N'warehouse', N'stock_movements', N'reference_id', N'A fresh GUID per row. Dangling by construction -- not a purchase order, order or return.'),
(N'warehouse', N'stock_movements', N'reason', N'Placeholder text (Auto movement N). Carries no information.'),

(N'manufacturing', N'production_runs', NULL, N'Plant-floor production runs across three factories: Sao Paulo 45%, Manaus 35%, Monterrey 20%. Partitioned monthly on started_at, so a run that finishes in the next month still sits in the month it began.'),
(N'manufacturing', N'production_runs', N'actual_qty', N'planned_qty * uniform(0.75, 1.05): most runs under-deliver, a few overshoot.'),
(N'manufacturing', N'production_runs', N'yield_pct', N'Persisted computed column: actual_qty / planned_qty. Can exceed 1.'),
(N'manufacturing', N'production_runs', N'status', N'Terminal state of the production-run state machine: completed, cancelled or scrapped.'),
(N'manufacturing', N'production_runs', N'completed_at', N'Set only for completed runs, 8-72 hours after started_at. NULL otherwise.'),
(N'manufacturing', N'production_runs', N'operator_id', N'Points at the commerce platform''s employee master (Postgres); unenforceable here.'),

(N'manufacturing', N'quality_checks', NULL, N'One to three checks per production run -- the only true parent/child relationship inside this database. Partitioned monthly on checked_at.'),
(N'manufacturing', N'quality_checks', N'checked_at', N'Copied verbatim from the parent run''s started_at, which is what makes the composite FK to (id, started_at) possible. Partitioning key.'),
(N'manufacturing', N'quality_checks', N'pass_rate', N'Beta(9,1) draw, median around 0.93.'),
(N'manufacturing', N'quality_checks', N'result', N'pass only at pass_rate >= 0.95, so a majority of checks fail despite high pass rates.'),
(N'manufacturing', N'quality_checks', N'defects_found', N'(1 - pass_rate) * the run''s actual_qty, so it scales with batch size and routinely exceeds sample_size.'),

(N'manufacturing', N'maintenance_events', NULL, N'Machine maintenance work orders. 60 machines across three factories. Partitioned monthly on started_at.'),
(N'manufacturing', N'maintenance_events', N'machine_id', N'MCH-<FAC>-NNN, where <FAC> is the factory name''s first three letters uppercased -- so Sao Paulo machines carry a non-ASCII MCH-SAO-NNN. Load with CODEPAGE 65001.'),
(N'manufacturing', N'maintenance_events', N'factory', N'Drawn independently of machine_id, so it can disagree with the machine''s own prefix. Not a reliable filter.'),
(N'manufacturing', N'maintenance_events', N'completed_at', N'started_at + downtime_h, always set: there are no open work orders in this dataset.'),

(N'human_resources', N'attendance', NULL, N'Daily clock-in records, weekdays only -- no weekend rows at all, and holidays appear as a status value rather than a gap. The largest table in the ERP. Partitioned monthly on [date]; capped upstream at 500 sampled employees.'),
(N'human_resources', N'attendance', N'date', N'Weekday calendar day. Partitioning key. A monthly partition holds 20-23 days, not 28-31.'),
(N'human_resources', N'attendance', N'check_in', N'Clock string at hour granularity (07:00:00), NOT a time, and drawn independently of hours_worked. NULL unless present or remote.'),
(N'human_resources', N'attendance', N'check_out', N'Clock string at hour granularity, NOT a time. NULL unless present or remote.'),
(N'human_resources', N'attendance', N'clocked_hours', N'Computed, not persisted: what the clock strings imply. Does not agree with hours_worked, by design -- use hours_worked for duration maths.'),
(N'human_resources', N'attendance', N'hours_worked', N'Normal-clipped: 8h around present/remote, 6h for late, exactly 0 for absent/holiday/sick_leave.'),
(N'human_resources', N'attendance', N'overtime_h', N'max(0, hours_worked - 8).'),

(N'human_resources', N'performance_reviews', NULL, N'Semi-annual reviews, and the lab''s deliberate counter-example: not partitioned and clustered on a random GUID, so it fragments on load. Fix it in docs/exercises/02.'),
(N'human_resources', N'performance_reviews', N'period', N'YYYY-H1 or YYYY-H2, drawn at random and NOT correlated with reviewed_at -- an H1 review can be dated in December.'),
(N'human_resources', N'performance_reviews', N'score', N'Normal-clipped around 3.5, bounded 1.0-5.0. Drawn independently of rating.'),
(N'human_resources', N'performance_reviews', N'rating', N'meets 60% | exceeds 20% | below 15% | needs_improvement 5%. Independent of score, so a 4.8 can carry below_expectations.'),
(N'human_resources', N'performance_reviews', N'reviewer_id', N'May equal employee_id: nothing prevents a self-review.');

DECLARE @schema SYSNAME, @table SYSNAME, @column SYSNAME, @description NVARCHAR(2000);
DECLARE @object_id INT, @minor_id INT, @exists BIT;

DECLARE descriptions CURSOR LOCAL FAST_FORWARD FOR
    SELECT [schema_name], [table_name], [column_name], [description] FROM @descriptions;

OPEN descriptions;
FETCH NEXT FROM descriptions INTO @schema, @table, @column, @description;

WHILE @@FETCH_STATUS = 0
BEGIN

    SET @object_id = OBJECT_ID(QUOTENAME(@schema) + N'.' + QUOTENAME(@table));
    SET @minor_id  = ISNULL(COLUMNPROPERTY(@object_id, @column, 'ColumnId'), 0);

    SET @exists = CASE WHEN EXISTS (
            SELECT 1
            FROM sys.extended_properties AS ep
            WHERE ep.[name]     = N'MS_Description'
              AND ep.[major_id] = @object_id
              AND ep.[minor_id] = @minor_id
        ) THEN 1 ELSE 0 END;

    IF @column IS NULL
    BEGIN
        IF @exists = 1
            EXEC sys.sp_updateextendedproperty N'MS_Description', @description,
                 N'Schema', @schema, N'Table', @table;
        ELSE
            EXEC sys.sp_addextendedproperty N'MS_Description', @description,
                 N'Schema', @schema, N'Table', @table;
    END
    ELSE
    BEGIN
        IF @exists = 1
            EXEC sys.sp_updateextendedproperty N'MS_Description', @description,
                 N'Schema', @schema, N'Table', @table, N'Column', @column;
        ELSE
            EXEC sys.sp_addextendedproperty N'MS_Description', @description,
                 N'Schema', @schema, N'Table', @table, N'Column', @column;
    END;

    FETCH NEXT FROM descriptions INTO @schema, @table, @column, @description;
END;

CLOSE descriptions;
DEALLOCATE descriptions;
GO

DECLARE @property_count INT;
SELECT @property_count = COUNT(*) FROM sys.extended_properties WHERE [name] = N'MS_Description';
PRINT '  extended properties: ' + CAST(@property_count AS VARCHAR(10));
GO

PRINT '=== PostDeployment: complete ===';
GO
