-- Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories. Partitioned monthly on started_at, so a run stays in the month it began.
CREATE TABLE [manufacturing].[production_runs]
(
    [id]               UNIQUEIDENTIFIER NOT NULL,                                                         -- 16 bytes
    [product_sku]      VARCHAR(20)      NOT NULL,                                                         -- ~9 bytes avg (20 bytes max)
    [factory_location] NVARCHAR(20)     NOT NULL,                                                         -- ~16 bytes avg (40 bytes max)
    [planned_qty]      INT              NOT NULL,                                                         -- 4 bytes
    [actual_qty]       INT              NOT NULL,                                                         -- 4 bytes
    [status]           VARCHAR(12)      NOT NULL,                                                         -- ~9 bytes avg (12 bytes max)
    [started_at]       DATETIME2(3)     NOT NULL,                                                         -- 7 bytes
    [completed_at]     DATETIME2(3)     NULL,                                                             -- 7 bytes
    [operator_id]      UNIQUEIDENTIFIER NOT NULL,                                                         -- 16 bytes
    [shift]            VARCHAR(10)      NOT NULL,                                                         -- ~7 bytes avg (10 bytes max)
    [yield_pct]        AS CAST([actual_qty] * 1.0 / NULLIF([planned_qty], 0) AS DECIMAL(6, 4)) PERSISTED, -- computed, stored, 5 bytes
    CONSTRAINT [PK_production_runs] PRIMARY KEY CLUSTERED ([started_at], [id])
        ON [ps_month_dt2] ([started_at]),

    CONSTRAINT [UQ_production_runs_id] UNIQUE NONCLUSTERED ([id], [started_at])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [CK_production_runs_factory] CHECK ([factory_location] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_production_runs_shift] CHECK ([shift] IN ('morning', 'afternoon', 'night')),
    CONSTRAINT [CK_production_runs_qty] CHECK ([planned_qty] > 0 AND [actual_qty] >= 0),

    CONSTRAINT [CK_production_runs_completed_at] CHECK (
        ([status] = 'completed' AND [completed_at] IS NOT NULL AND [completed_at] > [started_at])
     OR ([status] <> 'completed' AND [completed_at] IS NULL))
);
-- Estimated row size: 16 + 9 + 16 + 4 + 4 + 9 + 7 + 7 + 16 + 7 + 5 = ~100 bytes
-- Plus row overhead (~18 bytes) = ~118 bytes per row
-- 1 million rows ≈ 113 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories. Partitioned monthly on started_at, so a run stays in the month it began.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the run. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product being made. Refers to master.products.sku; not enforced by a foreign key. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'product_sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory: Sao Paulo, Manaus or Monterrey. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'factory_location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units planned for the run; greater than zero. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'planned_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units actually produced; may be above or below the plan. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'actual_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Final state of the run: completed, cancelled or scrapped. No constraint restricts the values. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run started; partitioning key. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'started_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run finished. Filled only when status is completed. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'completed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee operating the run. Refers to human_resources.employees.id; not enforced by a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'operator_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Work shift: morning, afternoon or night. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'shift';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ratio of actual_qty to planned_qty, where 1 means the plan was met; can exceed 1. Computed and stored. DECIMAL(6, 4).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'yield_pct';
GO
