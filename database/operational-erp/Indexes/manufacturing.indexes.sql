-- manufacturing.* -- the plant-floor access paths.
CREATE NONCLUSTERED INDEX [IX_production_runs_factory_status]
    ON [manufacturing].[production_runs] ([factory_location], [status], [started_at])
    INCLUDE ([planned_qty], [actual_qty], [yield_pct])
    ON [ps_month_dt2] ([started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_production_runs_product_sku]
    ON [manufacturing].[production_runs] ([product_sku], [started_at])
    ON [ps_month_dt2] ([started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_production_runs_operator]
    ON [manufacturing].[production_runs] ([operator_id], [started_at])
    ON [ps_month_dt2] ([started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_quality_checks_run]
    ON [manufacturing].[quality_checks] ([production_run_id], [checked_at])
    INCLUDE ([result], [pass_rate], [defects_found])
    ON [ps_month_dt2] ([checked_at]);
GO

CREATE NONCLUSTERED INDEX [IX_quality_checks_inspector]
    ON [manufacturing].[quality_checks] ([inspector_id], [checked_at])
    ON [ps_month_dt2] ([checked_at]);
GO

CREATE NONCLUSTERED INDEX [IX_maintenance_machine]
    ON [manufacturing].[maintenance_events] ([machine_id], [started_at])
    INCLUDE ([type], [downtime_h], [cost])
    ON [ps_month_dt2] ([started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_maintenance_technician]
    ON [manufacturing].[maintenance_events] ([technician_id], [started_at])
    ON [ps_month_dt2] ([started_at]);
GO
