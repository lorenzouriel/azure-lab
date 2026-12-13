-- finance.rcd_card_transactions -- the decline-rate access path.
CREATE NONCLUSTERED INDEX [IX_card_customer]
    ON [finance].[rcd_card_transactions] ([customer_id], [posted_at])
    INCLUDE ([amount], [status], [merchant_category])
    ON [ps_month_dt2] ([posted_at]);
GO

CREATE NONCLUSTERED INDEX [IX_card_status_category]
    ON [finance].[rcd_card_transactions] ([status], [merchant_category])
    INCLUDE ([amount])
    ON [ps_month_dt2] ([posted_at]);
GO
