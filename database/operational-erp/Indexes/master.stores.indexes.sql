-- master.stores -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_stores_manager_employee_id]
    ON [master].[stores] ([manager_employee_id]);
GO
