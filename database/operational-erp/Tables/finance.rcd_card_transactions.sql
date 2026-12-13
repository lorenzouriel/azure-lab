-- The co-branded "RCD Card" consumer credit product: customer-facing card
-- spend, declines included.
CREATE TABLE [finance].[rcd_card_transactions]
(
    [id]                UNIQUEIDENTIFIER NOT NULL,
    [card_id]           CHAR(11)         MASKED WITH (FUNCTION = 'partial(0, "CARD-****", 2)') NOT NULL,
    [customer_id]       UNIQUEIDENTIFIER NOT NULL,
    [merchant_category] VARCHAR(16)      NOT NULL,
    [amount]            DECIMAL(9, 2)    NOT NULL,
    [currency]          CHAR(3)          NOT NULL,
    [status]            VARCHAR(10)      NOT NULL,
    [posted_at]         DATETIME2(3)     NOT NULL,
    CONSTRAINT [PK_rcd_card_transactions] PRIMARY KEY CLUSTERED ([posted_at], [id])
        ON [ps_month_dt2] ([posted_at]),
    CONSTRAINT [UQ_rcd_card_transactions_id] UNIQUE NONCLUSTERED ([id], [posted_at])
        ON [ps_month_dt2] ([posted_at]),
    CONSTRAINT [CK_rcd_card_transactions_status] CHECK ([status] IN ('approved', 'declined', 'pending')),
    CONSTRAINT [CK_rcd_card_transactions_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_rcd_card_transactions_amount] CHECK ([amount] BETWEEN 5 AND 8000),
    CONSTRAINT [CK_rcd_card_transactions_card_id] CHECK ([card_id] LIKE 'CARD-[0-9][0-9][0-9][0-9][0-9][0-9]')
);
GO
