-- Account dimension: one row per ledger account. Role-plays the from and to
-- accounts of the general-ledger fact.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Renamed: type -> account_type, so it stays clear next to other dimensions.
-- The ERP ledger does not balance, so reports on accounts show transaction
-- volume, not a trial balance.
-- Unknown member: account_key -1, public_id all zeros, account_code 'UNKNOWN',
--                 name and account_type 'Unknown', is_active 0.
CREATE TABLE [dw].[dim_account]
(
    [account_key]  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]    UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [account_code] CHAR(8)           NOT NULL, -- 8 bytes
    [name]         NVARCHAR(80)      NOT NULL, -- ~40 bytes avg (160 bytes max)
    [account_type] VARCHAR(10)       NOT NULL, -- ~7 bytes avg (10 bytes max)
    [is_active]    BIT               NOT NULL, -- 1 byte
    [is_deleted]   BIT               NOT NULL  -- packed with is_active
        CONSTRAINT [DF_dim_account_is_deleted] DEFAULT 0,
    [row_hash]     BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_account_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_account] PRIMARY KEY CLUSTERED ([account_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 8 + 40 + 7 + 1 + 32 + 7 = ~115 bytes
-- Plus row overhead (~15 bytes) = ~130 bytes per row
-- 1,000 rows ≈ 0.1 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Account dimension, SCD Type 1: one row per ledger account from finance.accounts, overwritten on change. Role-plays the from and to accounts of the general-ledger fact. Business key is public_id. Unknown member at account_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'account_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the account in finance.accounts. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Account code, ACC-NNNN. A readable attribute for reports, not the business key. UNKNOWN for the unknown member. CHAR(8).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'account_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Account name. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Account type: asset, liability, equity, revenue or expense. The ERP column type. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'account_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 while the account accepts postings, 0 once closed. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the account is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips accounts that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_account',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
