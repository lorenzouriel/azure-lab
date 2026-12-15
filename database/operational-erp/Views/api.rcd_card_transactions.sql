-- Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[rcd_card_transactions]
WITH SCHEMABINDING
AS
SELECT
    t.[public_id],
    k.[public_id] AS [card_public_id],
    t.[merchant_category],
    t.[amount],
    t.[currency],
    t.[card_transaction_status],
    t.[posted_at],
    t.[created_at],
    t.[updated_at]
FROM [finance].[rcd_card_transactions] AS t
INNER JOIN [finance].[cards] AS k ON k.[id] = t.[card_id]
WHERE t.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the card transaction. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card used; its holder is the customer. Public identifier from finance.cards.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'card_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Type of merchant, such as grocery, fuel, travel or online_retail. VARCHAR(16).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'merchant_category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchase value, between 5 and 8000. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code. Always BRL. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Authorization outcome: approved, declined or pending. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'card_transaction_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of authorization. Settlement delay is not recorded. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'posted_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'updated_at';
GO
