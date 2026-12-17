-- Grain: one row per production run (manufacturing.production_runs).
-- Soft-deleted runs (status = 0) are not loaded.
-- Date: start_date_key is the date of started_at, the future partition key. A
-- night shift that ends the next day counts on the day it started.
-- Product and operator keys are the versions valid on the start date.
-- The plant comes from the ERP's factory text, mapped by plant_name.
-- Not loaded: yield_pct (a ratio). Yield is
-- SUM(actual_qty) * 1.0 / SUM(planned_qty), never an average of run yields.
-- actual_qty can be above 0 on cancelled and scrapped runs: multiply by
-- is_completed to count completed runs only.
-- run_duration_h is NULL unless the run completed: the ERP has no end time
-- for the others, and 0 would lower the average.
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_production_run]
(
    [start_date_key]           INT              NOT NULL, -- 4 bytes
    [product_key]              INT              NOT NULL, -- 4 bytes
    [plant_key]                INT              NOT NULL, -- 4 bytes
    [operator_employee_key]    INT              NOT NULL, -- 4 bytes
    [run_profile_key]          INT              NOT NULL, -- 4 bytes
    [production_run_public_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [planned_qty]              INT              NOT NULL, -- 4 bytes
    [actual_qty]               INT              NOT NULL, -- 4 bytes
    [is_completed]             TINYINT          NOT NULL, -- 1 byte
    [run_duration_h]           DECIMAL(9, 2)    NULL,     -- 5 bytes
    [loaded_at]                DATETIME2(3)     NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_production_run_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_production_run_start_date_key] FOREIGN KEY ([start_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_production_run_product_key] FOREIGN KEY ([product_key])
        REFERENCES [dw].[dim_product] ([product_key]),
    CONSTRAINT [FK_fact_production_run_plant_key] FOREIGN KEY ([plant_key])
        REFERENCES [dw].[dim_plant] ([plant_key]),
    CONSTRAINT [FK_fact_production_run_operator_employee_key] FOREIGN KEY ([operator_employee_key])
        REFERENCES [dw].[dim_employee] ([employee_key]),
    CONSTRAINT [FK_fact_production_run_run_profile_key] FOREIGN KEY ([run_profile_key])
        REFERENCES [dw].[dim_run_profile] ([run_profile_key])
);
-- Estimated row size: 4 + 4 + 4 + 4 + 4 + 16 + 4 + 4 + 1 + 5 + 7 = ~57 bytes
-- 1 million rows ≈ 54 MB before columnstore compression. The GUID
-- (~16 bytes) barely compresses; the rest compresses well.
GO

ALTER TABLE [dw].[fact_production_run] NOCHECK CONSTRAINT [FK_fact_production_run_start_date_key];
GO
ALTER TABLE [dw].[fact_production_run] NOCHECK CONSTRAINT [FK_fact_production_run_product_key];
GO
ALTER TABLE [dw].[fact_production_run] NOCHECK CONSTRAINT [FK_fact_production_run_plant_key];
GO
ALTER TABLE [dw].[fact_production_run] NOCHECK CONSTRAINT [FK_fact_production_run_operator_employee_key];
GO
ALTER TABLE [dw].[fact_production_run] NOCHECK CONSTRAINT [FK_fact_production_run_run_profile_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Production run fact. Grain: one row per production run, cancelled and scrapped runs included. Yield is the sum of actual_qty over the sum of planned_qty, never an average of run yields.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the run started, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'start_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product made, as the version valid on the start date. Refers to dim_product. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'product_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory where the run took place. Refers to dim_plant. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'plant_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee operating the run, as the version valid on the start date. Refers to dim_employee. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'operator_employee_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run status and shift. Refers to dim_run_profile. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'run_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The run''s public_id in manufacturing.production_runs. Identifies the row: unique in the fact, checked by tests. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'production_run_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units planned for the run. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'planned_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units produced, above or below the plan, whatever the run status. Use SUM(actual_qty * is_completed) for completed runs only. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'actual_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the run completed, 0 when it was cancelled or scrapped. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'is_completed';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours from start to finish. NULL unless the run completed. DECIMAL(9,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'run_duration_h';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_production_run',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
