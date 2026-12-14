-- finance.rcd_card_transactions -- clustered on posted_at: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_rcd_card_transactions]
    ON [finance].[rcd_card_transactions] ([posted_at], [id]);
GO
