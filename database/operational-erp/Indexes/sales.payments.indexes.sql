-- sales.payments -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_payments_order_id]
    ON [sales].[payments] ([order_id]);
GO
