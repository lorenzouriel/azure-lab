-- master -- clustering and foreign-key support for the commerce tables.
CREATE NONCLUSTERED INDEX [IX_products_supplier_id]
    ON [master].[products] ([supplier_id]);
GO

CREATE NONCLUSTERED INDEX [IX_stores_manager_employee_id]
    ON [master].[stores] ([manager_employee_id]);
GO

CREATE NONCLUSTERED INDEX [IX_warehouses_manager_id]
    ON [master].[warehouses] ([manager_id]);
GO
