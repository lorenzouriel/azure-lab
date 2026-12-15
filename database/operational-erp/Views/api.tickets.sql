-- Customer support tickets with priority, sentiment, resolution and satisfaction.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[tickets]
WITH SCHEMABINDING
AS
SELECT
    tk.[public_id],
    c.[public_id] AS [customer_public_id],
    tk.[channel],
    tk.[category],
    tk.[subject],
    tk.[ticket_status],
    tk.[priority],
    tk.[sentiment],
    tk.[opened_at],
    tk.[resolved_on],
    tk.[csat_score],
    tk.[created_at],
    tk.[updated_at]
FROM [support].[tickets] AS tk
INNER JOIN [master].[customers] AS c ON c.[id] = tk.[customer_id]
WHERE tk.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer support tickets with priority, sentiment, resolution and satisfaction. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the ticket. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who opened it. Public identifier from master.customers.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'customer_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Contact channel: app, chat, email, phone or social_media. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Problem area, such as billing, delivery_problem or product_defect. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Short title of the problem. NVARCHAR(200).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'subject';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ticket state, such as in_progress, escalated, resolved or closed. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'ticket_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Urgency: low, medium, high or critical. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'priority';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer tone: positive, neutral or negative. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'sentiment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the ticket was opened. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'opened_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the ticket was resolved; NULL if not resolved. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'resolved_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer satisfaction score from 1 to 5; NULL if not answered. DECIMAL(2, 1).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'csat_score';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'tickets',
    @level2type = N'Column', @level2name = N'updated_at';
GO
