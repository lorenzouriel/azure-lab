-- Ledger accounts that money moves between in finance.transactions.
-- Updatable ledger table: changes are kept in finance.accounts_history and are tamper-evident.
CREATE TABLE [finance].[accounts]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_accounts_public_id] DEFAULT NEWID(),
    [account_code]   CHAR(8)           NOT NULL, -- 8 bytes
    [name]           NVARCHAR(80)      NOT NULL, -- ~40 bytes assumed (160 bytes max)
    [type]           VARCHAR(10)       NOT NULL, -- ~7 bytes avg (10 bytes max)
    [is_active]      BIT               NOT NULL, -- 1 byte
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_accounts_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_accounts_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_accounts_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_accounts] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_accounts_public_id] UNIQUE ([public_id]),
    CONSTRAINT [UQ_accounts_account_code] UNIQUE ([account_code]),
    CONSTRAINT [CK_accounts_type] CHECK ([type] IN ('asset', 'liability', 'equity', 'revenue', 'expense')),
    CONSTRAINT [CK_accounts_account_code] CHECK ([account_code] LIKE 'ACC-[0-9][0-9][0-9][0-9]')
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; finance.accounts_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [finance].[accounts_history]),
    LEDGER = ON (LEDGER_VIEW = [finance].[accounts_ledger])
);
-- Estimated row size: 4 + 16 + 8 + 40 + 7 + 1 + 1 + 7 + 7 = ~91 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~123 bytes
-- Plus row overhead (~14 bytes) = ~137 bytes per row
-- 1 million rows ≈ 131 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger accounts that money moves between in finance.transactions. Updatable ledger table: changes are kept in finance.accounts_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the account, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business code of the account, format ACC-NNNN. Unique. CHAR(8).',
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

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'accounts',
    @level2type = N'Column', @level2name = N'updated_at';
GO
