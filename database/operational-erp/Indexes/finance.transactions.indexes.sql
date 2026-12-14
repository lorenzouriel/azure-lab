-- finance.transactions -- clustered on recorded_at: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_transactions]
    ON [finance].[transactions] ([recorded_at], [id]);
GO
