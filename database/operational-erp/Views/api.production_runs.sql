-- Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[production_runs]
WITH SCHEMABINDING
AS
SELECT
    pr.[public_id],
    p.[public_id] AS [product_public_id],
    pr.[factory],
    pr.[planned_qty],
    pr.[actual_qty],
    pr.[run_status],
    pr.[started_at],
    pr.[completed_at],
    pr.[shift],
    pr.[yield_pct],
    pr.[created_at],
    pr.[updated_at]
FROM [manufacturing].[production_runs] AS pr
INNER JOIN [master].[products] AS p ON p.[id] = pr.[product_id]
WHERE pr.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the run. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product being made. Public identifier from master.products.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'product_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory: Sao Paulo, Manaus or Monterrey. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'factory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units planned for the run; greater than zero. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'planned_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units actually produced; may be above or below the plan. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'actual_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Final state of the run: completed, cancelled or scrapped. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'run_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run started. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'started_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run finished. Filled only when run_status is completed. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'completed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Work shift: morning, afternoon or night. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'shift';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ratio of actual_qty to planned_qty, where 1 means the plan was met; can exceed 1. DECIMAL(6, 4).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'yield_pct';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'updated_at';
GO
