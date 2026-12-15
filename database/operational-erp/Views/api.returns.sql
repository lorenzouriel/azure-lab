-- Product returns and refunds requested against orders.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- A row is also left out when its order line or order is soft deleted.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[returns]
WITH SCHEMABINDING
AS
SELECT
    r.[public_id],
    oi.[public_id] AS [order_item_public_id],
    r.[reason],
    r.[quantity],
    r.[return_status],
    r.[requested_at],
    r.[refund_amount],
    r.[currency],
    r.[created_at],
    r.[updated_at]
FROM [sales].[returns] AS r
INNER JOIN [sales].[order_items] AS oi ON oi.[id] = r.[order_item_id]
INNER JOIN [sales].[orders] AS o ON o.[id] = oi.[order_id]
WHERE r.[status] <> 0
  AND oi.[status] <> 0
  AND o.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product returns and refunds requested against orders. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the return. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order line being returned; its order, product and customer follow from it. Public identifier from sales.order_items.public_id. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'order_item_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Why it was returned, such as defective, wrong_item or changed_mind. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units returned; greater than zero. Not checked against the quantity ordered. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Return state: requested, approved, received, refunded or rejected. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'return_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the customer requested the return. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'requested_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Value to refund, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'refund_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'returns',
    @level2type = N'Column', @level2name = N'updated_at';
GO
