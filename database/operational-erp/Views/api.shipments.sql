-- Outbound shipments of customer orders from a warehouse.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- A row is also left out when its order is soft deleted.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[shipments]
WITH SCHEMABINDING
AS
SELECT
    sh.[public_id],
    o.[public_id] AS [order_public_id],
    w.[public_id] AS [warehouse_public_id],
    sh.[carrier],
    sh.[tracking_number],
    sh.[shipment_status],
    sh.[weight_kg],
    sh.[shipment_created_on],
    sh.[delivered_on],
    sh.[created_at],
    sh.[updated_at]
FROM [warehouse].[shipments] AS sh
INNER JOIN [sales].[orders] AS o ON o.[id] = sh.[order_id]
INNER JOIN [master].[warehouses] AS w ON w.[id] = sh.[warehouse_id]
WHERE sh.[status] <> 0
  AND o.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outbound shipments of customer orders from a warehouse. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the shipment. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being shipped. Public identifier from sales.orders.public_id. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'order_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse shipping it. Public identifier from master.warehouses.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'warehouse_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Delivery company, such as Correios, Loggi or DHL. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'carrier';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Carrier tracking code. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'tracking_number';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Delivery state, such as delivered, returned_to_sender or cancelled. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'shipment_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Parcel weight in kilograms. DECIMAL(8, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'weight_kg';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the shipment was created in the warehouse. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'shipment_created_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivered; NULL if not delivered. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'delivered_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'updated_at';
GO
