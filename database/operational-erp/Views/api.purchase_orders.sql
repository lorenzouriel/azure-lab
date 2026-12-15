-- Purchase orders placed with suppliers to restock a warehouse.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[purchase_orders]
WITH SCHEMABINDING
AS
SELECT
    po.[public_id],
    s.[public_id] AS [supplier_public_id],
    w.[public_id] AS [warehouse_public_id],
    po.[purchase_order_status],
    po.[total_amount],
    po.[currency],
    po.[ordered_on],
    po.[expected_on],
    po.[received_on],
    po.[notes],
    po.[created_at],
    po.[updated_at]
FROM [warehouse].[purchase_orders] AS po
INNER JOIN [master].[suppliers] AS s ON s.[id] = po.[supplier_id]
INNER JOIN [master].[warehouses] AS w ON w.[id] = po.[warehouse_id]
WHERE po.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchase orders placed with suppliers to restock a warehouse. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the purchase order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier ordered from. Public identifier from master.suppliers.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'supplier_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse receiving the goods. Public identifier from master.warehouses.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'warehouse_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order state: draft, submitted, approved, shipped, received or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'purchase_order_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Total value of the order. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'total_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the order was placed. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'ordered_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivery is expected. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'expected_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date goods arrived; NULL until received. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'received_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text notes. NVARCHAR(MAX).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'notes';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'updated_at';
GO
