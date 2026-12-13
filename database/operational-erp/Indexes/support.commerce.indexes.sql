-- support -- clustering and foreign-key support for the commerce tables.
CREATE CLUSTERED INDEX [CIX_tickets]
    ON [support].[tickets] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_tickets_customer_id]
    ON [support].[tickets] ([customer_id]);
GO

CREATE NONCLUSTERED INDEX [IX_tickets_agent_id]
    ON [support].[tickets] ([agent_id]);
GO
