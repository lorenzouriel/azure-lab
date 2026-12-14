-- sales.order_items -- clustered on order_id: lines are read by order.
CREATE UNIQUE CLUSTERED INDEX [CIX_order_items]
    ON [sales].[order_items] ([order_id], [id]);
GO

CREATE NONCLUSTERED INDEX [IX_order_items_product_id]
    ON [sales].[order_items] ([product_id]);
GO
