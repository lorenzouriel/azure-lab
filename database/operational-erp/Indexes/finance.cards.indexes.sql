-- finance.cards -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_cards_customer_id]
    ON [finance].[cards] ([customer_id]);
GO
