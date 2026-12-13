-- One to three quality checks per production run: the only true
-- parent/child relationship inside the ERP.
CREATE TABLE [manufacturing].[quality_checks]
(
    [id]                UNIQUEIDENTIFIER NOT NULL,
    [production_run_id] UNIQUEIDENTIFIER NOT NULL,
    [inspector_id]      UNIQUEIDENTIFIER NOT NULL,
    [check_type]        VARCHAR(20)      NOT NULL,
    [pass_rate]         DECIMAL(5, 4)    NOT NULL,
    [defects_found]     INT              NOT NULL,
    [sample_size]       SMALLINT         NOT NULL,
    [result]            VARCHAR(4)       NOT NULL,
    [checked_at]        DATETIME2(3)     NOT NULL,
    CONSTRAINT [PK_quality_checks] PRIMARY KEY CLUSTERED ([checked_at], [id])
        ON [ps_month_dt2] ([checked_at]),
    CONSTRAINT [UQ_quality_checks_id] UNIQUE NONCLUSTERED ([id], [checked_at])
        ON [ps_month_dt2] ([checked_at]),
    CONSTRAINT [FK_quality_checks_run] FOREIGN KEY ([production_run_id], [checked_at])
        REFERENCES [manufacturing].[production_runs] ([id], [started_at]),
    CONSTRAINT [CK_quality_checks_type] CHECK ([check_type] IN (
        'visual_inspection', 'functional_test', 'dimensional_check', 'stress_test', 'final_qa')),
    CONSTRAINT [CK_quality_checks_result] CHECK ([result] IN ('pass', 'fail')),
    CONSTRAINT [CK_quality_checks_pass_rate] CHECK ([pass_rate] BETWEEN 0 AND 1),
    CONSTRAINT [CK_quality_checks_sample_size] CHECK ([sample_size] BETWEEN 10 AND 99),
    CONSTRAINT [CK_quality_checks_defects] CHECK ([defects_found] >= 0),

    CONSTRAINT [CK_quality_checks_result_matches_rate] CHECK (
        ([pass_rate] >= 0.95 AND [result] = 'pass') OR ([pass_rate] < 0.95 AND [result] = 'fail'))
);
GO
