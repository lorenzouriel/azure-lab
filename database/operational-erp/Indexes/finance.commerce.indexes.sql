-- finance -- clustering and foreign-key support for the commerce tables.
CREATE CLUSTERED INDEX [CIX_invoices]
    ON [finance].[invoices] ([issued_at]);
GO

CREATE NONCLUSTERED INDEX [IX_invoices_order_id]
    ON [finance].[invoices] ([order_id]);
GO

CREATE NONCLUSTERED INDEX [IX_invoices_customer_id]
    ON [finance].[invoices] ([customer_id]);
GO
