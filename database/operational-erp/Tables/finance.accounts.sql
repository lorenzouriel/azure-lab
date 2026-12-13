-- Ledger accounts that money moves between in finance.transactions.
CREATE TABLE [finance].[accounts]
(
    [account_code]  CHAR(8)          NOT NULL, -- 8 bytes
    [name]          NVARCHAR(80)     NOT NULL, -- ~40 bytes assumed (160 bytes max)
    [type]          VARCHAR(10)      NOT NULL, -- ~7 bytes avg (10 bytes max)
    [is_active]     BIT              NOT NULL, -- 1 byte
    CONSTRAINT [PK_accounts] PRIMARY KEY CLUSTERED ([account_code]),
    CONSTRAINT [CK_accounts_type] CHECK ([type] IN ('asset', 'liability', 'equity', 'revenue', 'expense')),
    CONSTRAINT [CK_accounts_account_code] CHECK ([account_code] LIKE 'ACC-[0-9][0-9][0-9][0-9]')
);
-- Estimated row size: 8 + 40 + 7 + 1 = ~56 bytes
-- Plus row overhead (~13 bytes) = ~69 bytes per row
-- 1 million rows ≈ 66 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger accounts that money moves between in finance.transactions.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Account code, format ACC-NNNN; primary key. CHAR(8).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'account_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Descriptive name of the account. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Accounting class: asset, liability, equity, revenue or expense. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the account accepts new movements, 0 if closed. Not enforced on transactions. BIT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'is_active';
GO
