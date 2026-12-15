-- Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[stock_movements]
WITH SCHEMABINDING
AS
SELECT
    m.[public_id],
    p.[public_id] AS [product_public_id],
    w.[public_id] AS [warehouse_public_id],
    m.[movement_type],
    m.[quantity],
    m.[unit_cost],
    m.[reason],
    m.[moved_at],
    m.[signed_quantity],
    m.[extended_cost],
    m.[created_at],
    m.[updated_at]
FROM [warehouse].[stock_movements] AS m
INNER JOIN [master].[products] AS p ON p.[id] = m.[product_id]
INNER JOIN [master].[warehouses] AS w ON w.[id] = m.[warehouse_id]
WHERE m.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the movement. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product moved. Public identifier from master.products.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'product_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse where the movement happened. Public identifier from master.warehouses.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'warehouse_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: inbound, outbound, transfer, adjustment, return or damage_write_off. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'movement_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units moved. Always positive; use signed_quantity for stock arithmetic. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cost of one unit at the time of the movement. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'unit_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text reason. Generated data holds placeholders only. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the movement. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'moved_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity with direction: positive for inbound and return, negative for every other type. Sum it to get net stock. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'signed_quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Total cost of the movement, quantity times unit_cost. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'extended_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'updated_at';
GO
