-- Card transaction profile: junk dimension holding each combination of
-- merchant category and transaction status. Used by fact_card_transaction.
-- Loaded on demand: the card load inserts a combination the first time it
-- meets it. No public_id (not an ERP row) and no SCD.
-- The status is also on the fact as 0/1 flags (is_approved, is_declined,
-- is_pending): this table is for filtering and grouping, the flags are for
-- arithmetic such as the decline rate.
-- Unknown member: card_txn_profile_key -1, both columns 'Unknown'.
CREATE TABLE [dw].[dim_card_txn_profile]
(
    [card_txn_profile_key]    INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [merchant_category]       VARCHAR(16)       NOT NULL, -- ~10 bytes avg (16 bytes max)
    [card_transaction_status] VARCHAR(10)       NOT NULL, -- ~8 bytes avg (10 bytes max)
    [loaded_at]               DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_card_txn_profile_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_card_txn_profile] PRIMARY KEY CLUSTERED ([card_txn_profile_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_card_txn_profile_combination]
        UNIQUE ([merchant_category], [card_transaction_status])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 10 + 8 + 7 = ~29 bytes
-- Plus row overhead (~13 bytes) = ~42 bytes per row
-- A few dozen combinations: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card transaction profile, a junk dimension: one row per combination of merchant_category and card_transaction_status that occurs in finance.rcd_card_transactions. Inserted on demand by the card load. Unknown member at card_txn_profile_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card_txn_profile';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by fact_card_transaction. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card_txn_profile',
    @level2type = N'Column', @level2name = N'card_txn_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Merchant category of the purchase. VARCHAR(16).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card_txn_profile',
    @level2type = N'Column', @level2name = N'merchant_category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Transaction status: approved, declined or pending. For filtering and grouping; the fact carries the same status as 0/1 flags for arithmetic. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card_txn_profile',
    @level2type = N'Column', @level2name = N'card_transaction_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was inserted, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card_txn_profile',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
