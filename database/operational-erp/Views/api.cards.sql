-- RCD Cards issued to customers: who holds each card and whether it is usable.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[cards]
WITH SCHEMABINDING
AS
SELECT
    k.[public_id],
    c.[public_id] AS [customer_public_id],
    k.[issued_on],
    k.[card_status],
    k.[created_at],
    k.[updated_at]
FROM [finance].[cards] AS k
INNER JOIN [master].[customers] AS c ON c.[id] = k.[customer_id]
WHERE k.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'RCD Cards issued to customers: who holds each card and whether it is usable. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the card. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who holds the card. Public identifier from master.customers.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'customer_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the card was issued. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'issued_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card state: active, blocked or cancelled. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'card_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'cards',
    @level2type = N'Column', @level2name = N'updated_at';
GO
