-- Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database. Partitioned monthly on created_at.
CREATE TABLE [warehouse].[stock_movements]
(
    [id]              UNIQUEIDENTIFIER NOT NULL,                                              -- 16 bytes
    [product_sku]     VARCHAR(20)      NOT NULL,                                              -- ~9 bytes avg (20 bytes max)
    [warehouse_id]    UNIQUEIDENTIFIER NOT NULL,                                              -- 16 bytes
    [movement_type]   VARCHAR(20)      NOT NULL,                                              -- ~8 bytes avg (20 bytes max)
    [quantity]        INT              NOT NULL,                                              -- 4 bytes
    [unit_cost]       DECIMAL(9, 2)    NOT NULL,                                              -- 5 bytes
    [reason]          NVARCHAR(60)     NOT NULL,                                              -- ~34 bytes avg (120 bytes max)
    [reference_id]    UNIQUEIDENTIFIER NOT NULL,                                              -- 16 bytes
    [created_at]      DATETIME2(3)     NOT NULL,                                              -- 7 bytes
    [signed_quantity] AS CASE [movement_type]                                                 -- computed, stored, 4 bytes
                             WHEN 'inbound'  THEN  [quantity]
                             WHEN 'return'   THEN  [quantity]
                             ELSE -[quantity]
                         END PERSISTED NOT NULL,
    [extended_cost]   AS CAST([quantity] * [unit_cost] AS DECIMAL(19, 2)) PERSISTED NOT NULL, -- computed, stored, 9 bytes
    CONSTRAINT [PK_stock_movements] PRIMARY KEY CLUSTERED ([created_at], [id])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [UQ_stock_movements_id] UNIQUE NONCLUSTERED ([id], [created_at])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [CK_stock_movements_type] CHECK ([movement_type] IN (
        'inbound', 'outbound', 'transfer', 'adjustment', 'return', 'damage_write_off')),
    CONSTRAINT [CK_stock_movements_quantity] CHECK ([quantity] > 0),
    CONSTRAINT [CK_stock_movements_unit_cost] CHECK ([unit_cost] > 0)
);
-- Estimated row size: 16 + 9 + 16 + 8 + 4 + 5 + 34 + 16 + 7 + 4 + 9 = ~128 bytes
-- Plus row overhead (~16 bytes) = ~144 bytes per row
-- 1 million rows ≈ 137 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database. Partitioned monthly on created_at.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the movement. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product moved. Refers to master.products.sku; not enforced by a foreign key. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'product_sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse where the movement happened. Refers to master.warehouses.id; not enforced by a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'warehouse_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: inbound, outbound, transfer, adjustment, return or damage_write_off. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'movement_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units moved. Always positive; use signed_quantity for stock arithmetic. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cost of one unit at the time of the movement. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'unit_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text reason. Generated data holds placeholders only. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Identifier of a source document. It points at no table in this database. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'reference_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the movement; partitioning key. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity with direction: positive for inbound and return, negative for every other type. Sum it to get net stock. Computed and stored. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'signed_quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Total cost of the movement, quantity times unit_cost. Computed and stored. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'extended_cost';
GO
