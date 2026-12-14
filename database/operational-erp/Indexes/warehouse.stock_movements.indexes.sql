-- warehouse.stock_movements -- clustered on moved_at: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_stock_movements]
    ON [warehouse].[stock_movements] ([moved_at], [id]);
GO

CREATE NONCLUSTERED INDEX [IX_stock_movements_product_id]
    ON [warehouse].[stock_movements] ([product_id], [warehouse_id], [moved_at])
    INCLUDE ([signed_quantity]);
GO

CREATE NONCLUSTERED INDEX [IX_stock_movements_warehouse_id]
    ON [warehouse].[stock_movements] ([warehouse_id], [moved_at]);
GO
