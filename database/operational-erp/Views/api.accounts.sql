-- Ledger accounts that money moves between in finance.transactions.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[accounts]
WITH SCHEMABINDING
AS
SELECT
    a.[public_id],
    a.[account_code],
    a.[name],
    a.[type],
    a.[is_active],
    a.[created_at],
    a.[updated_at]
FROM [finance].[accounts] AS a
WHERE a.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger accounts that money moves between in finance.transactions. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the account. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business code of the account, format ACC-NNNN. Unique. CHAR(8).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'account_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Descriptive name of the account. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Accounting class: asset, liability, equity, revenue or expense. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the account accepts new movements, 0 if closed. Not enforced on transactions. BIT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'updated_at';
GO
