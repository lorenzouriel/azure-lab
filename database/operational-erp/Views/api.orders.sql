-- Orders for the APIs: active orders only (status <> 0), identified by public_id, with the customer and store as public identifiers. Read-only.
-- Soft-deleted orders are left out. The customer and store are still shown when
-- they have been soft deleted themselves, so an order never disappears because
-- of its parent. SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[orders]
WITH SCHEMABINDING
AS
SELECT
    o.[public_id],
    c.[public_id] AS [customer_public_id],
    s.[public_id] AS [store_public_id],
    o.[channel],
    o.[marketplace],
    o.[order_status],
    o.[subtotal],
    o.[shipping],
    o.[tax],
    o.[total],
    o.[currency],
    o.[promo_code],
    o.[ordered_at],
    o.[created_at],
    o.[updated_at]
FROM [sales].[orders] AS o
INNER JOIN [master].[customers] AS c ON c.[id] = o.[customer_id]
INNER JOIN [master].[stores]    AS s ON s.[id] = o.[store_id]
WHERE o.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Orders for the APIs: active orders only (status <> 0), identified by public_id, with the customer and store as public identifiers. Read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the customer who ordered (master.customers.public_id). The customer may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'customer_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the store credited with the order (master.stores.public_id). The store may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'store_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales channel: web, mobile_app, pos, marketplace or call_center. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketplace name for marketplace sales, such as Amazon or Shopee. May be NULL or the text None. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'marketplace';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order state, such as delivered, cancelled, refunded or lost. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'order_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Goods value before shipping and tax. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'subtotal';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Shipping charge. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'shipping';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Tax charge. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'tax';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Amount of the order: subtotal plus shipping plus tax. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'total';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Promotion code applied. May be NULL or the text None. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'promo_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the customer placed the order. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'ordered_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'orders',
    @level2type = N'Column', @level2name = N'updated_at';
GO
