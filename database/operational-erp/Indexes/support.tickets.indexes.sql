-- support.tickets -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_tickets_customer_id]
    ON [support].[tickets] ([customer_id], [opened_at]);
GO

CREATE NONCLUSTERED INDEX [IX_tickets_agent_id]
    ON [support].[tickets] ([agent_id], [ticket_status]);
GO
