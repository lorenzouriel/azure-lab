-- manufacturing.maintenance_events -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_maintenance_events_machine_id]
    ON [manufacturing].[maintenance_events] ([machine_id], [started_at]);
GO

CREATE NONCLUSTERED INDEX [IX_maintenance_events_technician_id]
    ON [manufacturing].[maintenance_events] ([technician_id], [started_at]);
GO
