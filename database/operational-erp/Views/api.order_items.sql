-- Order lines for the APIs: active lines of active orders only, identified by
-- public_id, with the order and product as public identifiers. Read-only.
-- A line is left out when it or its order is soft deleted, so api.order_items
-- never shows lines of an order that api.orders hides. The product is still
-- shown when it has been soft deleted itself. SCHEMABINDING stops the tables
-- changing under the view.
CREATE VIEW [api].[order_items]
WITH SCHEMABINDING
AS
SELECT
    oi.[public_id],
    o.[public_id] AS [order_public_id],
    p.[public_id] AS [product_public_id],
    oi.[quantity],
    oi.[unit_price],
    oi.[discount_pct],
    oi.[line_total],
    oi.[created_at],
    oi.[updated_at]
FROM [sales].[order_items] AS oi
INNER JOIN [sales].[orders]    AS o ON o.[id] = oi.[order_id]
INNER JOIN [master].[products] AS p ON p.[id] = oi.[product_id]
WHERE oi.[status] <> 0
  AND o.[status]  <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order lines for the APIs: active lines of active orders only, identified by public_id, with the order and product as public identifiers. Read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the order line. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the order the line belongs to (sales.orders.public_id). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'order_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the product sold (master.products.public_id). The product may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'product_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units sold; greater than zero. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Price of one unit before discount. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'unit_price';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Discount percentage, from 0 to 100. DECIMAL(5, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'discount_pct';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Line value: quantity times unit_price less the discount. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'line_total';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'updated_at';
GO
