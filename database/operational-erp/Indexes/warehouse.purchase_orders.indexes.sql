-- warehouse.purchase_orders -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_purchase_orders_supplier_id]
    ON [warehouse].[purchase_orders] ([supplier_id], [ordered_on]);
GO

CREATE NONCLUSTERED INDEX [IX_purchase_orders_warehouse_id]
    ON [warehouse].[purchase_orders] ([warehouse_id], [expected_on]);
GO
