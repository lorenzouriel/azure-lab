-- Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories.
CREATE TABLE [manufacturing].[production_runs]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_production_runs_public_id] DEFAULT NEWID(),
    [product_id]     INT               NOT NULL, -- 4 bytes
    [factory]        NVARCHAR(20)      NOT NULL, -- ~16 bytes avg (40 bytes max)
    [planned_qty]    INT               NOT NULL, -- 4 bytes
    [actual_qty]     INT               NOT NULL, -- 4 bytes
    [run_status]     VARCHAR(12)       NOT NULL, -- ~9 bytes avg (12 bytes max)
    [started_at]     DATETIME2(3)      NOT NULL, -- 7 bytes
    [completed_at]   DATETIME2(3)      NULL,     -- 7 bytes
    [operator_id]    INT               NOT NULL, -- 4 bytes
    [shift]          VARCHAR(10)       NOT NULL, -- ~7 bytes avg (10 bytes max)
    [yield_pct]      AS CAST([actual_qty] * 1.0 / NULLIF([planned_qty], 0) AS DECIMAL(6, 4)) PERSISTED, -- computed, stored, 5 bytes
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_production_runs_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_production_runs_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_production_runs_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_production_runs] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_production_runs_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_production_runs_product_id] FOREIGN KEY ([product_id])
        REFERENCES [master].[products] ([id]),
    CONSTRAINT [FK_production_runs_operator_id] FOREIGN KEY ([operator_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_production_runs_factory] CHECK ([factory] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_production_runs_run_status] CHECK ([run_status] IN ('completed', 'cancelled', 'scrapped')),
    CONSTRAINT [CK_production_runs_shift] CHECK ([shift] IN ('morning', 'afternoon', 'night')),
    CONSTRAINT [CK_production_runs_qty] CHECK ([planned_qty] > 0 AND [actual_qty] >= 0),
    CONSTRAINT [CK_production_runs_completed_at] CHECK (
        ([run_status] = 'completed' AND [completed_at] IS NOT NULL AND [completed_at] > [started_at])
     OR ([run_status] <> 'completed' AND [completed_at] IS NULL))
);
-- Estimated row size: 4 + 16 + 4 + 16 + 4 + 4 + 9 + 7 + 7 + 4 + 7 + 5 + 1 + 7 + 7 = ~102 bytes
-- Plus row overhead (~16 bytes) = ~118 bytes per row
-- 1 million rows ≈ 113 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Production runs on the plant floor in the Sao Paulo, Manaus and Monterrey factories.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the run, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product being made. Refers to master.products.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'product_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory: Sao Paulo, Manaus or Monterrey. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'factory';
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
    @value = N'Final state of the run: completed, cancelled or scrapped. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'run_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run started. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'started_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the run finished. Filled only when run_status is completed. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'completed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee operating the run. Refers to human_resources.employees.id (foreign key). INT.',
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

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'production_runs',
    @level2type = N'Column', @level2name = N'updated_at';
GO
