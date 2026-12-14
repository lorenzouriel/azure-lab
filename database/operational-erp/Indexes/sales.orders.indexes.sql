-- sales.orders -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_orders_customer_id]
    ON [sales].[orders] ([customer_id], [ordered_at]);
GO

CREATE NONCLUSTERED INDEX [IX_orders_store_id]
    ON [sales].[orders] ([store_id]);
GO
