-- Quality inspections of production runs, one to three per run.
CREATE TABLE [manufacturing].[quality_checks]
(
    [id]                INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_quality_checks_public_id] DEFAULT NEWID(),
    [production_run_id] INT               NOT NULL, -- 4 bytes
    [inspector_id]      INT               NOT NULL, -- 4 bytes
    [check_type]        VARCHAR(20)       NOT NULL, -- ~14 bytes avg (20 bytes max)
    [pass_rate]         DECIMAL(5, 4)     NOT NULL, -- 5 bytes
    [defects_found]     INT               NOT NULL, -- 4 bytes
    [sample_size]       SMALLINT          NOT NULL, -- 2 bytes
    [result]            AS CAST(CASE WHEN [pass_rate] >= 0.95 THEN 'pass' ELSE 'fail' END AS VARCHAR(4)) PERSISTED NOT NULL, -- computed, stored, 4 bytes
    [checked_at]        DATETIME2(3)      NOT NULL, -- 7 bytes
    [status]            TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_quality_checks_status] DEFAULT 1,
    [created_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_quality_checks_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_quality_checks_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_quality_checks] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_quality_checks_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_quality_checks_run] FOREIGN KEY ([production_run_id])
        REFERENCES [manufacturing].[production_runs] ([id]),
    CONSTRAINT [FK_quality_checks_inspector_id] FOREIGN KEY ([inspector_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_quality_checks_type] CHECK ([check_type] IN (
        'visual_inspection', 'functional_test', 'dimensional_check', 'stress_test', 'final_qa')),
    CONSTRAINT [CK_quality_checks_pass_rate] CHECK ([pass_rate] BETWEEN 0 AND 1),
    CONSTRAINT [CK_quality_checks_sample_size] CHECK ([sample_size] BETWEEN 10 AND 99),
    CONSTRAINT [CK_quality_checks_defects] CHECK ([defects_found] >= 0)
);
-- Estimated row size: 4 + 16 + 4 + 4 + 14 + 5 + 4 + 2 + 4 + 7 + 1 + 7 + 7 = ~79 bytes
-- Plus row overhead (~14 bytes) = ~93 bytes per row
-- 1 million rows ≈ 89 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quality inspections of production runs, one to three per run.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the inspection, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run that was inspected. Refers to manufacturing.production_runs.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'production_run_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee who inspected. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'inspector_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Inspection method: visual_inspection, functional_test, dimensional_check, stress_test or final_qa. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'check_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Fraction of the sample that passed, from 0 to 1. DECIMAL(5, 4).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'pass_rate';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Number of defects. Scales with the size of the run, so it can exceed sample_size. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'defects_found';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units inspected, from 10 to 99. SMALLINT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'sample_size';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outcome: pass when pass_rate is at least 0.95, otherwise fail. Computed and stored. VARCHAR(4).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'result';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the inspection. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'checked_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'updated_at';
GO
