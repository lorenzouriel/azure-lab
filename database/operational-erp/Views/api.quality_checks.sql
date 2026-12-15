-- Quality inspections of production runs, one to three per run.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- A row is also left out when its production run is soft deleted.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[quality_checks]
WITH SCHEMABINDING
AS
SELECT
    q.[public_id],
    pr.[public_id] AS [production_run_public_id],
    q.[check_type],
    q.[pass_rate],
    q.[defects_found],
    q.[sample_size],
    q.[result],
    q.[checked_at],
    q.[created_at],
    q.[updated_at]
FROM [manufacturing].[quality_checks] AS q
INNER JOIN [manufacturing].[production_runs] AS pr ON pr.[id] = q.[production_run_id]
WHERE q.[status] <> 0
  AND pr.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quality inspections of production runs, one to three per run. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the inspection. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run that was inspected. Public identifier from manufacturing.production_runs.public_id. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'production_run_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Inspection method: visual_inspection, functional_test, dimensional_check, stress_test or final_qa. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'check_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Fraction of the sample that passed, from 0 to 1. DECIMAL(5, 4).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'pass_rate';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Number of defects. Scales with the size of the run, so it can exceed sample_size. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'defects_found';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units inspected, from 10 to 99. SMALLINT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'sample_size';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outcome: pass when pass_rate is at least 0.95, otherwise fail. VARCHAR(4).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'result';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the inspection. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'checked_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'updated_at';
GO
