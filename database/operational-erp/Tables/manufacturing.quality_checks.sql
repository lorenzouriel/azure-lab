-- Quality inspections of production runs, one to three per run.
CREATE TABLE [manufacturing].[quality_checks]
(
    [id]                UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [production_run_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [inspector_id]      INT              NOT NULL, --  4 bytes
    [check_type]        VARCHAR(20)      NOT NULL, -- ~14 bytes avg (20 bytes max)
    [pass_rate]         DECIMAL(5, 4)    NOT NULL, -- 5 bytes
    [defects_found]     INT              NOT NULL, -- 4 bytes
    [sample_size]       SMALLINT         NOT NULL, -- 2 bytes
    [result]            VARCHAR(4)       NOT NULL, -- ~4 bytes avg (4 bytes max)
    [checked_at]        DATETIME2(3)     NOT NULL, -- 7 bytes
    CONSTRAINT [PK_quality_checks] PRIMARY KEY ([checked_at], [id]),
    CONSTRAINT [UQ_quality_checks_id] UNIQUE NONCLUSTERED ([id], [checked_at]),
    CONSTRAINT [FK_quality_checks_run] FOREIGN KEY ([production_run_id], [checked_at])
        REFERENCES [manufacturing].[production_runs] ([id], [started_at]),
    CONSTRAINT [CK_quality_checks_type] CHECK ([check_type] IN (
        'visual_inspection', 'functional_test', 'dimensional_check', 'stress_test', 'final_qa')),
    CONSTRAINT [CK_quality_checks_result] CHECK ([result] IN ('pass', 'fail')),
    CONSTRAINT [CK_quality_checks_pass_rate] CHECK ([pass_rate] BETWEEN 0 AND 1),
    CONSTRAINT [CK_quality_checks_sample_size] CHECK ([sample_size] BETWEEN 10 AND 99),
    CONSTRAINT [CK_quality_checks_defects] CHECK ([defects_found] >= 0),

    CONSTRAINT [CK_quality_checks_result_matches_rate] CHECK (
        ([pass_rate] >= 0.95 AND [result] = 'pass') OR ([pass_rate] < 0.95 AND [result] = 'fail')),
    CONSTRAINT [FK_quality_checks_inspector_id] FOREIGN KEY ([inspector_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 16 + 16 + 4 + 14 + 5 + 4 + 2 + 4 + 7 = ~72 bytes
-- Plus row overhead (~14 bytes) = ~86 bytes per row
-- 1 million rows ≈ 82 MB (uncompressed, indexes not included)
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
    @value = N'Unique identifier of the inspection. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run that was inspected. Refers to manufacturing.production_runs.id (foreign key). UNIQUEIDENTIFIER.',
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
    @value = N'Outcome: pass when pass_rate is at least 0.95, otherwise fail. VARCHAR(4).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'result';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Copy of the run started_at, required by the composite foreign key. It is NOT the real inspection time. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'quality_checks',
    @level2type = N'Column', @level2name = N'checked_at';
GO
