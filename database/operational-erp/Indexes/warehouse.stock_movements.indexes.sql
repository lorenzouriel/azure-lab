-- warehouse.stock_movements -- clustered on moved_at: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_stock_movements]
    ON [warehouse].[stock_movements] ([moved_at], [id]);
GO
