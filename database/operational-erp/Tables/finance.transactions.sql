-- General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger. Updatable ledger table: changes are kept in finance.transactions_history and are tamper-evident.
CREATE TABLE [finance].[transactions]
(
    [id]                 INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]          UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_transactions_public_id] DEFAULT NEWID(),
    [transaction_type]   VARCHAR(12)       NOT NULL, -- ~5 bytes avg (12 bytes max)
    [amount]             DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]           CHAR(3)           NOT NULL, -- 3 bytes
    [from_account_id]    INT               NOT NULL, -- 4 bytes
    [to_account_id]      INT               NOT NULL, -- 4 bytes
    [recorded_at]        DATETIME2(3)      NOT NULL, -- 7 bytes
    [transaction_status] VARCHAR(10)       NOT NULL, -- ~9 bytes avg (10 bytes max)
    [reference]          CHAR(10)          NOT NULL, -- 10 bytes
    [status]             TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_transactions_status] DEFAULT 1,
    [created_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_transactions_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_transactions_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_transactions] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [UQ_transactions_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_transactions_from_account_id] FOREIGN KEY ([from_account_id])
        REFERENCES [finance].[accounts] ([id]),
    CONSTRAINT [FK_transactions_to_account_id] FOREIGN KEY ([to_account_id])
        REFERENCES [finance].[accounts] ([id]),
    CONSTRAINT [CK_transactions_transaction_type] CHECK ([transaction_type] IN ('sale', 'refund', 'adjustment', 'fee', 'transfer')),
    CONSTRAINT [CK_transactions_transaction_status] CHECK ([transaction_status] IN ('completed', 'pending', 'failed')),
    CONSTRAINT [CK_transactions_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_transactions_amount] CHECK ([amount] BETWEEN 1 AND 100000)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; finance.transactions_ledger shows both. It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [finance].[transactions_history]),
    LEDGER = ON (LEDGER_VIEW = [finance].[transactions_ledger])
);
-- Estimated row size: 4 + 16 + 5 + 9 + 3 + 4 + 4 + 7 + 9 + 10 + 1 + 7 + 7 = ~86 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~118 bytes
-- Plus row overhead (~15 bytes) = ~133 bytes per row
-- 1 million rows ≈ 127 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'General-ledger journal: money movements between accounts. Accounts are listed in finance.accounts, but debits and credits do not balance, so it shows transaction volume and is not a reconcilable ledger. Updatable ledger table: changes are kept in finance.transactions_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the transaction, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: sale, refund, adjustment, fee or transfer. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'transaction_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Transaction value in the currency of the row. Always positive; direction comes from transaction_type, not from the sign. DECIMAL(19, 2).',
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
    @value = N'Source account. Refers to finance.accounts.id (foreign key). May equal to_account_id. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'from_account_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Destination account. Refers to finance.accounts.id (foreign key). May equal from_account_id. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'to_account_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the transaction was recorded. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'recorded_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Processing state: completed, pending or failed. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'transaction_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Human-readable code, format TXN-NNNNNN. Not guaranteed unique, so do not use it as a key. CHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'reference';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'transactions',
    @level2type = N'Column', @level2name = N'updated_at';
GO
