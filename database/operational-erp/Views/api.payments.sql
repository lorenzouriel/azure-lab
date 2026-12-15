-- Payments collected for orders. Generated data contains approved payments only.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- A row is also left out when its order is soft deleted.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[payments]
WITH SCHEMABINDING
AS
SELECT
    p.[public_id],
    o.[public_id] AS [order_public_id],
    p.[method],
    p.[installments],
    p.[payment_status],
    p.[gateway],
    p.[processing_fee],
    p.[authorized_at],
    p.[currency],
    p.[created_at],
    p.[updated_at]
FROM [sales].[payments] AS p
INNER JOIN [sales].[orders] AS o ON o.[id] = p.[order_id]
WHERE p.[status] <> 0
  AND o.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payments collected for orders. Generated data contains approved payments only. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the payment. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order that was paid. Public identifier from sales.orders.public_id. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'order_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment method, such as pix, boleto, credit_card, paypal or rcd_card. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'method';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Number of installments; at least 1. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'installments';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Authorization state of the payment. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'payment_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment provider that processed it. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'gateway';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Fee charged by the provider. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'processing_fee';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the payment was authorized. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'authorized_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'payments',
    @level2type = N'Column', @level2name = N'updated_at';
GO
