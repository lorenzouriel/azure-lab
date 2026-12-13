-- sales -- clustering and foreign-key support for the commerce tables.
CREATE CLUSTERED INDEX [CIX_orders]
    ON [sales].[orders] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_orders_customer_id]
    ON [sales].[orders] ([customer_id]);
GO

CREATE NONCLUSTERED INDEX [IX_orders_store_id]
    ON [sales].[orders] ([store_id]);
GO

CREATE CLUSTERED INDEX [CIX_order_items]
    ON [sales].[order_items] ([order_id]);
GO

CREATE NONCLUSTERED INDEX [IX_order_items_product_id]
    ON [sales].[order_items] ([product_id]);
GO

CREATE CLUSTERED INDEX [CIX_payments]
    ON [sales].[payments] ([authorized_at]);
GO

CREATE NONCLUSTERED INDEX [IX_payments_order_id]
    ON [sales].[payments] ([order_id]);
GO

CREATE CLUSTERED INDEX [CIX_returns]
    ON [sales].[returns] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_returns_order_id]
    ON [sales].[returns] ([order_id]);
GO

CREATE NONCLUSTERED INDEX [IX_returns_customer_id]
    ON [sales].[returns] ([customer_id]);
GO

CREATE NONCLUSTERED INDEX [IX_returns_product_sku]
    ON [sales].[returns] ([product_sku]);
GO
