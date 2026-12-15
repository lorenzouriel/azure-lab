-- Sales leads: interest from a customer, its source and its outcome.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[leads]
WITH SCHEMABINDING
AS
SELECT
    l.[public_id],
    c.[public_id] AS [customer_public_id],
    l.[source],
    cp.[public_id] AS [campaign_public_id],
    l.[lead_status],
    l.[score],
    l.[captured_at],
    l.[created_at],
    l.[updated_at]
FROM [marketing].[leads] AS l
INNER JOIN [master].[customers] AS c ON c.[id] = l.[customer_id]
LEFT JOIN  [marketing].[campaigns] AS cp ON cp.[id] = l.[campaign_id]
WHERE l.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales leads: interest from a customer, its source and its outcome. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the lead. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer behind the lead. Public identifier from master.customers.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'customer_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Where the lead came from, such as paid_search, referral or event. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'source';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign that produced the lead. Public identifier from marketing.campaigns.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'campaign_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lead outcome, such as won or lost. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'lead_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Qualification score from 0 to 100. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'score';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the lead came in. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'captured_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change to the lead, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'leads',
    @level2type = N'Column', @level2name = N'updated_at';
GO
