-- Customer support tickets with priority, sentiment, resolution and satisfaction.
CREATE TABLE [support].[tickets]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [customer_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [channel]     VARCHAR(20)      NOT NULL, -- ~5 bytes avg (20 bytes max)
    [category]    VARCHAR(30)      NOT NULL, -- ~13 bytes avg (30 bytes max)
    [subject]     NVARCHAR(200)    NOT NULL, -- ~49 bytes avg (400 bytes max)
    [status]      VARCHAR(20)      NOT NULL, -- ~6 bytes avg (20 bytes max)
    [priority]    VARCHAR(10)      NOT NULL, -- ~5 bytes avg (10 bytes max)
    [sentiment]   VARCHAR(10)      NOT NULL, -- ~8 bytes avg (10 bytes max)
    [created_at]  DATETIME2(3)     NOT NULL, -- 7 bytes
    [resolved_at] DATE             NULL,     -- 3 bytes
    [csat_score]  DECIMAL(2, 1)    NULL,     -- 5 bytes
    [agent_id]    UNIQUEIDENTIFIER NULL,     -- 16 bytes
    CONSTRAINT [PK_tickets] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_tickets_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_tickets_agent_id] FOREIGN KEY ([agent_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_tickets_csat_score] CHECK ([csat_score] BETWEEN 1 AND 5)
);
-- Estimated row size: 16 + 16 + 5 + 13 + 49 + 6 + 5 + 8 + 7 + 3 + 5 + 16 = ~149 bytes
-- Plus row overhead (~22 bytes) = ~171 bytes per row
-- 1 million rows ≈ 163 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer support tickets with priority, sentiment, resolution and satisfaction.',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the ticket. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who opened it. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Contact channel: app, chat, email, phone or social_media. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Problem area, such as billing, delivery_problem or product_defect. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Short title of the problem. NVARCHAR(200).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'subject';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ticket state, such as in_progress, escalated, resolved or closed. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Urgency: low, medium, high or critical. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'priority';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer tone: positive, neutral or negative. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'sentiment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the ticket was opened. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the ticket was resolved; NULL if not resolved. DATE.',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'resolved_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer satisfaction score from 1 to 5; NULL if not answered. DECIMAL(2, 1).',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'csat_score';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Support agent assigned. Refers to human_resources.employees.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'support',
    @level1type = N'Table',  @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'agent_id';
GO
