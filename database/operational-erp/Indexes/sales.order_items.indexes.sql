-- sales.order_items -- clustered on order_id: lines are read by order.
CREATE UNIQUE CLUSTERED INDEX [CIX_order_items]
    ON [sales].[order_items] ([order_id], [id]);
GO
