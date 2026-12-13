-- General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger. Partitioned monthly on created_at.
CREATE TABLE [finance].[transactions]
(
    [id]           UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [type]         VARCHAR(12)      NOT NULL, -- ~5 bytes avg (12 bytes max)
    [amount]       DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]     CHAR(3)          NOT NULL, -- 3 bytes
    [from_account] CHAR(8)          NOT NULL, -- 8 bytes
    [to_account]   CHAR(8)          NOT NULL, -- 8 bytes
    [created_at]   DATETIME2(3)     NOT NULL, -- 7 bytes
    [status]       VARCHAR(10)      NOT NULL, -- ~9 bytes avg (10 bytes max)
    [reference]    CHAR(10)         NOT NULL, -- 10 bytes
    CONSTRAINT [PK_transactions] PRIMARY KEY CLUSTERED ([created_at], [id])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [UQ_transactions_id] UNIQUE NONCLUSTERED ([id], [created_at])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [CK_transactions_type] CHECK ([type] IN ('sale', 'refund', 'adjustment', 'fee', 'transfer')),
    CONSTRAINT [CK_transactions_status] CHECK ([status] IN ('completed', 'pending', 'failed')),
    CONSTRAINT [CK_transactions_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),

    CONSTRAINT [CK_transactions_amount] CHECK ([amount] BETWEEN 1 AND 100000),
    CONSTRAINT [CK_transactions_accounts] CHECK ([from_account] LIKE 'ACC-[0-9][0-9][0-9][0-9]'
                                             AND [to_account]   LIKE 'ACC-[0-9][0-9][0-9][0-9]'),
    CONSTRAINT [FK_transactions_from_account] FOREIGN KEY ([from_account])
        REFERENCES [finance].[accounts] ([account_code]),
    CONSTRAINT [FK_transactions_to_account] FOREIGN KEY ([to_account])
        REFERENCES [finance].[accounts] ([account_code])
);
-- Estimated row size: 16 + 5 + 9 + 3 + 8 + 8 + 7 + 9 + 10 = ~75 bytes
-- Plus row overhead (~14 bytes) = ~89 bytes per row
-- 1 million rows ≈ 85 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger. Partitioned monthly on created_at.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the transaction. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: sale, refund, adjustment, fee or transfer. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Transaction value in the currency of the row. Always positive; direction comes from type, not from the sign. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Source account. Refers to finance.accounts.account_code (foreign key). May equal to_account. CHAR(8).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'from_account';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Destination account. Refers to finance.accounts.account_code (foreign key). May equal from_account. CHAR(8).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'to_account';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the transaction was recorded; partitioning key. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Processing state: completed, pending or failed. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Human-readable code, format TXN-NNNNNN. Not guaranteed unique, so do not use it as a key. CHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'reference';
GO
