-- Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts. Partitioned monthly on posted_at.
CREATE TABLE [finance].[rcd_card_transactions]
(
    [id]                UNIQUEIDENTIFIER NOT NULL,                                                       -- 16 bytes
    [card_id]           CHAR(11)         MASKED WITH (FUNCTION = 'partial(0, "CARD-****", 2)') NOT NULL, -- 11 bytes
    [customer_id]       UNIQUEIDENTIFIER NOT NULL,                                                       -- 16 bytes
    [merchant_category] VARCHAR(16)      NOT NULL,                                                       -- ~9 bytes avg (16 bytes max)
    [amount]            DECIMAL(9, 2)    NOT NULL,                                                       -- 5 bytes
    [currency]          CHAR(3)          NOT NULL,                                                       -- 3 bytes
    [status]            VARCHAR(10)      NOT NULL,                                                       -- ~8 bytes avg (10 bytes max)
    [posted_at]         DATETIME2(3)     NOT NULL,                                                       -- 7 bytes
    CONSTRAINT [PK_rcd_card_transactions] PRIMARY KEY CLUSTERED ([posted_at], [id])
        ON [ps_month_dt2] ([posted_at]),
    CONSTRAINT [UQ_rcd_card_transactions_id] UNIQUE NONCLUSTERED ([id], [posted_at])
        ON [ps_month_dt2] ([posted_at]),
    CONSTRAINT [CK_rcd_card_transactions_status] CHECK ([status] IN ('approved', 'declined', 'pending')),
    CONSTRAINT [CK_rcd_card_transactions_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_rcd_card_transactions_amount] CHECK ([amount] BETWEEN 5 AND 8000),
    CONSTRAINT [CK_rcd_card_transactions_card_id] CHECK ([card_id] LIKE 'CARD-[0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT [FK_rcd_card_transactions_card] FOREIGN KEY ([card_id], [customer_id])
        REFERENCES [finance].[cards] ([card_id], [customer_id])
);
-- Estimated row size: 16 + 11 + 16 + 9 + 5 + 3 + 8 + 7 = ~75 bytes
-- Plus row overhead (~13 bytes) = ~88 bytes per row
-- 1 million rows ≈ 84 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchases on the co-branded RCD Card consumer credit product, including declined and pending attempts. Partitioned monthly on posted_at.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the card transaction. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card used, masked for unprivileged users. Refers to finance.cards together with customer_id (foreign key). CHAR(11).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'card_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Holder of the card. Must match finance.cards.customer_id for this card_id (composite foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'customer_id';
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
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of authorization; partitioning key. Settlement delay is not recorded. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'rcd_card_transactions',
    @level2type = N'Column', @level2name = N'posted_at';
GO
