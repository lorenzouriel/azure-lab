-- Every physical movement of stock in and out of a warehouse.
CREATE TABLE [warehouse].[stock_movements]
(
    [id]              UNIQUEIDENTIFIER NOT NULL,
    [product_sku]     VARCHAR(20)      NOT NULL,
    [warehouse_id]    UNIQUEIDENTIFIER NOT NULL,
    [movement_type]   VARCHAR(20)      NOT NULL,
    [quantity]        INT              NOT NULL,
    [unit_cost]       DECIMAL(9, 2)    NOT NULL,
    [reason]          NVARCHAR(60)     NOT NULL,
    [reference_id]    UNIQUEIDENTIFIER NOT NULL,
    [created_at]      DATETIME2(3)     NOT NULL,
    [signed_quantity] AS CASE [movement_type]
                             WHEN 'inbound'  THEN  [quantity]
                             WHEN 'return'   THEN  [quantity]
                             ELSE -[quantity]
                         END PERSISTED NOT NULL,
    [extended_cost]   AS CAST([quantity] * [unit_cost] AS DECIMAL(19, 2)) PERSISTED NOT NULL,
    CONSTRAINT [PK_stock_movements] PRIMARY KEY CLUSTERED ([created_at], [id])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [UQ_stock_movements_id] UNIQUE NONCLUSTERED ([id], [created_at])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [CK_stock_movements_type] CHECK ([movement_type] IN (
        'inbound', 'outbound', 'transfer', 'adjustment', 'return', 'damage_write_off')),
    CONSTRAINT [CK_stock_movements_quantity] CHECK ([quantity] > 0),
    CONSTRAINT [CK_stock_movements_unit_cost] CHECK ([unit_cost] > 0)
);
GO
