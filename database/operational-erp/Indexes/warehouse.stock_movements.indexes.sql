-- warehouse.stock_movements -- FK support plus the covering index for the
-- net-position query.
CREATE NONCLUSTERED INDEX [IX_stock_sku_warehouse]
    ON [warehouse].[stock_movements] ([product_sku], [warehouse_id], [created_at])
    INCLUDE ([quantity], [signed_quantity], [extended_cost], [movement_type])
    ON [ps_month_dt2] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_stock_warehouse_id]
    ON [warehouse].[stock_movements] ([warehouse_id], [created_at])
    ON [ps_month_dt2] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_stock_movement_type]
    ON [warehouse].[stock_movements] ([movement_type], [created_at])
    INCLUDE ([quantity], [unit_cost])
    ON [ps_month_dt2] ([created_at]);
GO
