-- warehouse -- clustering and foreign-key support for the commerce tables.
CREATE CLUSTERED INDEX [CIX_shipments]
    ON [warehouse].[shipments] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_shipments_order_id]
    ON [warehouse].[shipments] ([order_id]);
GO

CREATE NONCLUSTERED INDEX [IX_shipments_warehouse_id]
    ON [warehouse].[shipments] ([warehouse_id]);
GO

CREATE CLUSTERED INDEX [CIX_purchase_orders]
    ON [warehouse].[purchase_orders] ([ordered_at]);
GO

CREATE NONCLUSTERED INDEX [IX_purchase_orders_supplier_id]
    ON [warehouse].[purchase_orders] ([supplier_id]);
GO

CREATE NONCLUSTERED INDEX [IX_purchase_orders_warehouse_id]
    ON [warehouse].[purchase_orders] ([warehouse_id]);
GO
