-- manufacturing.quality_checks -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_quality_checks_production_run_id]
    ON [manufacturing].[quality_checks] ([production_run_id]);
GO

CREATE NONCLUSTERED INDEX [IX_quality_checks_inspector_id]
    ON [manufacturing].[quality_checks] ([inspector_id], [checked_at]);
GO
