-- manufacturing.production_runs -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_production_runs_product_id]
    ON [manufacturing].[production_runs] ([product_id], [started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_production_runs_operator_id]
    ON [manufacturing].[production_runs] ([operator_id], [started_at]);
GO
