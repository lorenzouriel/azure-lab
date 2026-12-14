-- finance.invoices -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_invoices_order_id]
    ON [finance].[invoices] ([order_id]);
GO
