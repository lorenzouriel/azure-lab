-- finance.transactions -- the real-time operational analytics table.
CREATE NONCLUSTERED INDEX [IX_transactions_exceptions]
    ON [finance].[transactions] ([status], [created_at])
    INCLUDE ([amount], [currency], [reference])
    WHERE [status] <> 'completed'
    ON [ps_month_dt2] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_transactions_reference]
    ON [finance].[transactions] ([reference])
    ON [ps_month_dt2] ([created_at]);
GO

CREATE NONCLUSTERED COLUMNSTORE INDEX [NCCI_transactions]
    ON [finance].[transactions] ([created_at], [type], [status], [currency], [amount])
    ON [ps_month_dt2] ([created_at]);
GO
