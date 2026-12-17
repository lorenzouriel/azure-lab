-- Grain: one row per card transaction attempt (finance.rcd_card_transactions),
-- declined and pending attempts included.
-- Soft-deleted transactions (status = 0) are not loaded.
-- Date: posted_date_key is the date of posted_at (the authorization), the
-- future partition key.
-- The customer is the cardholder, found through finance.cards. The customer
-- key is the version valid on the posted date.
-- amount includes declined and pending attempts. Money spent is
-- SUM(amount * is_approved); decline rate is SUM(is_declined) * 1.0 / COUNT(*).
-- Exactly one of the three flags is 1. They are TINYINT because SUM does not
-- accept BIT.
-- Whether the ERP updates a pending row in place is not confirmed (ADR-0006,
-- open items). If it does, the load must re-read recent days.
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_card_transaction]
(
    [posted_date_key]            INT              NOT NULL, -- 4 bytes
    [card_key]                   INT              NOT NULL, -- 4 bytes
    [customer_key]               INT              NOT NULL, -- 4 bytes
    [currency_key]               SMALLINT         NOT NULL, -- 2 bytes
    [card_txn_profile_key]       INT              NOT NULL, -- 4 bytes
    [card_transaction_public_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [amount]                     DECIMAL(9, 2)    NOT NULL, -- 5 bytes
    [is_approved]                TINYINT          NOT NULL, -- 1 byte
    [is_declined]                TINYINT          NOT NULL, -- 1 byte
    [is_pending]                 TINYINT          NOT NULL, -- 1 byte
    [loaded_at]                  DATETIME2(3)     NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_card_transaction_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_card_transaction_posted_date_key] FOREIGN KEY ([posted_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_card_transaction_card_key] FOREIGN KEY ([card_key])
        REFERENCES [dw].[dim_card] ([card_key]),
    CONSTRAINT [FK_fact_card_transaction_customer_key] FOREIGN KEY ([customer_key])
        REFERENCES [dw].[dim_customer] ([customer_key]),
    CONSTRAINT [FK_fact_card_transaction_currency_key] FOREIGN KEY ([currency_key])
        REFERENCES [dw].[dim_currency] ([currency_key]),
    CONSTRAINT [FK_fact_card_transaction_card_txn_profile_key] FOREIGN KEY ([card_txn_profile_key])
        REFERENCES [dw].[dim_card_txn_profile] ([card_txn_profile_key])
);
-- Estimated row size: 4 + 4 + 4 + 2 + 4 + 16 + 5 + 1 + 1 + 1 + 7 = ~49 bytes
-- 1 million rows ≈ 47 MB before columnstore compression. The GUID
-- (~16 bytes) barely compresses; the rest compresses well.
GO

ALTER TABLE [dw].[fact_card_transaction] NOCHECK CONSTRAINT [FK_fact_card_transaction_posted_date_key];
GO
ALTER TABLE [dw].[fact_card_transaction] NOCHECK CONSTRAINT [FK_fact_card_transaction_card_key];
GO
ALTER TABLE [dw].[fact_card_transaction] NOCHECK CONSTRAINT [FK_fact_card_transaction_customer_key];
GO
ALTER TABLE [dw].[fact_card_transaction] NOCHECK CONSTRAINT [FK_fact_card_transaction_currency_key];
GO
ALTER TABLE [dw].[fact_card_transaction] NOCHECK CONSTRAINT [FK_fact_card_transaction_card_txn_profile_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'RCD Card transaction fact. Grain: one row per transaction attempt, declined and pending included. Multiply amount by is_approved to get money spent.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date of the authorization, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'posted_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card used. Refers to dim_card. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'card_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cardholder, as the customer version valid on the posted date. Refers to dim_customer. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'customer_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency of amount. Always BRL in the ERP today. Refers to dim_currency. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'currency_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Merchant category and transaction status. Refers to dim_card_txn_profile. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'card_txn_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The transaction''s public_id in finance.rcd_card_transactions. Identifies the row: unique in the fact, checked by tests. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'card_transaction_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Value of the attempted purchase, whatever its outcome. Use SUM(amount * is_approved) for money spent. DECIMAL(9,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the transaction was approved, otherwise 0. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'is_approved';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the transaction was declined, otherwise 0. Decline rate is SUM(is_declined) * 1.0 / COUNT(*). TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'is_declined';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 while the transaction is pending, otherwise 0. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'is_pending';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_card_transaction',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
