-- human_resources -- clustering and foreign-key support for the commerce tables.
CREATE NONCLUSTERED INDEX [IX_employees_manager_id]
    ON [human_resources].[employees] ([manager_id]);
GO
