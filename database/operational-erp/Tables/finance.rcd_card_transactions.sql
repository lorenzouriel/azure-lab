-- Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts.
-- Updatable ledger table: changes are kept in finance.rcd_card_transactions_history and are tamper-evident.
CREATE TABLE [finance].[rcd_card_transactions]
(
    [id]                      INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]               UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_rcd_card_transactions_public_id] DEFAULT NEWID(),
    [card_id]                 INT               NOT NULL, -- 4 bytes
    [merchant_category]       VARCHAR(16)       NOT NULL, -- ~9 bytes avg (16 bytes max)
    [amount]                  DECIMAL(9, 2)     NOT NULL, -- 5 bytes
    [currency]                CHAR(3)           NOT NULL, -- 3 bytes
    [card_transaction_status] VARCHAR(10)       NOT NULL, -- ~8 bytes avg (10 bytes max)
    [posted_at]               DATETIME2(3)      NOT NULL, -- 7 bytes
    [status]                  TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_rcd_card_transactions_status] DEFAULT 1,
    [created_at]              DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_rcd_card_transactions_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]              DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_rcd_card_transactions_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_rcd_card_transactions] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [UQ_rcd_card_transactions_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_rcd_card_transactions_card_id] FOREIGN KEY ([card_id])
        REFERENCES [finance].[cards] ([id]),
    CONSTRAINT [CK_rcd_card_transactions_card_transaction_status] CHECK ([card_transaction_status] IN ('approved', 'declined', 'pending')),
    CONSTRAINT [CK_rcd_card_transactions_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_rcd_card_transactions_amount] CHECK ([amount] BETWEEN 5 AND 8000)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; finance.rcd_card_transactions_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [finance].[rcd_card_transactions_history]),
    LEDGER = ON (LEDGER_VIEW = [finance].[rcd_card_transactions_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 9 + 5 + 3 + 8 + 7 + 1 + 7 + 7 = ~71 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~103 bytes
-- Plus row overhead (~14 bytes) = ~117 bytes per row
-- 1 million rows ≈ 112 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts. Updatable ledger table: changes are kept in finance.rcd_card_transactions_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the card transaction, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card used; its holder is the customer. Refers to finance.cards.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'card_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Type of merchant, such as grocery, fuel, travel or online_retail. VARCHAR(16).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'merchant_category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchase value, between 5 and 8000. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code. Always BRL. CHAR(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Authorization outcome: approved, declined or pending. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'card_transaction_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of authorization. Settlement delay is not recorded. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'posted_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'updated_at';
GO
