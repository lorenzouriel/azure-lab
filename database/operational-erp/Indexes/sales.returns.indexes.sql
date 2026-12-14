-- sales.returns -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_returns_order_item_id]
    ON [sales].[returns] ([order_item_id]);
GO
