-- General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[transactions]
WITH SCHEMABINDING
AS
SELECT
    t.[public_id],
    t.[transaction_type],
    t.[amount],
    t.[currency],
    fa.[public_id] AS [from_account_public_id],
    ta.[public_id] AS [to_account_public_id],
    t.[recorded_at],
    t.[transaction_status],
    t.[reference],
    t.[created_at],
    t.[updated_at]
FROM [finance].[transactions] AS t
INNER JOIN [finance].[accounts] AS fa ON fa.[id] = t.[from_account_id]
INNER JOIN [finance].[accounts] AS ta ON ta.[id] = t.[to_account_id]
WHERE t.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the transaction. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: sale, refund, adjustment, fee or transfer. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'transaction_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Transaction value in the currency of the row. Always positive; direction comes from transaction_type, not from the sign. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Source account. May equal to_account_public_id. Public identifier from finance.accounts.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'from_account_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Destination account. May equal from_account_public_id. Public identifier from finance.accounts.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'to_account_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the transaction was recorded. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'recorded_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Processing state: completed, pending or failed. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'transaction_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Human-readable code, format TXN-NNNNNN. Not guaranteed unique, so do not use it as a key. CHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'reference';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'updated_at';
GO
