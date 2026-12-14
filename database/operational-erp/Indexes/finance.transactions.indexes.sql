-- finance.transactions -- clustered on recorded_at: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_transactions]
    ON [finance].[transactions] ([recorded_at], [id]);
GO

CREATE NONCLUSTERED INDEX [IX_transactions_from_account_id]
    ON [finance].[transactions] ([from_account_id], [recorded_at]);
GO

CREATE NONCLUSTERED INDEX [IX_transactions_to_account_id]
    ON [finance].[transactions] ([to_account_id], [recorded_at]);
GO
