-- The general-ledger journal.
CREATE TABLE [finance].[transactions]
(
    [id]           UNIQUEIDENTIFIER NOT NULL,
    [type]         VARCHAR(12)      NOT NULL,
    [amount]       DECIMAL(19, 2)   NOT NULL,
    [currency]     CHAR(3)          NOT NULL,
    [from_account] CHAR(8)          NOT NULL,
    [to_account]   CHAR(8)          NOT NULL,
    [created_at]   DATETIME2(3)     NOT NULL,
    [status]       VARCHAR(10)      NOT NULL,
    [reference]    CHAR(10)         NOT NULL,
    CONSTRAINT [PK_transactions] PRIMARY KEY CLUSTERED ([created_at], [id])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [UQ_transactions_id] UNIQUE NONCLUSTERED ([id], [created_at])
        ON [ps_month_dt2] ([created_at]),
    CONSTRAINT [CK_transactions_type] CHECK ([type] IN ('sale', 'refund', 'adjustment', 'fee', 'transfer')),
    CONSTRAINT [CK_transactions_status] CHECK ([status] IN ('completed', 'pending', 'failed')),
    CONSTRAINT [CK_transactions_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),

    CONSTRAINT [CK_transactions_amount] CHECK ([amount] BETWEEN 1 AND 100000),
    CONSTRAINT [CK_transactions_accounts] CHECK ([from_account] LIKE 'ACC-[0-9][0-9][0-9][0-9]'
                                             AND [to_account]   LIKE 'ACC-[0-9][0-9][0-9][0-9]')
);
GO
