-- master.warehouses -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_warehouses_manager_id]
    ON [master].[warehouses] ([manager_id]);
GO
