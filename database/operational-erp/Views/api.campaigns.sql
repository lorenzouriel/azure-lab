-- Marketing campaigns with their period, budget and spend.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[campaigns]
WITH SCHEMABINDING
AS
SELECT
    cp.[public_id],
    cp.[name],
    cp.[type],
    cp.[channel],
    cp.[starts_on],
    cp.[ends_on],
    cp.[budget],
    cp.[actual_spend],
    cp.[currency],
    cp.[target_segment],
    cp.[campaign_status],
    cp.[created_at],
    cp.[updated_at]
FROM [marketing].[campaigns] AS cp
WHERE cp.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketing campaigns with their period, budget and spend. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the campaign. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign format, such as email, display, search_sem or influencer. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Platform used, such as email, google, instagram or tiktok. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day of the campaign. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'starts_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day of the campaign; never before starts_on. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'ends_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Planned spend. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'budget';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Money actually spent; can exceed budget. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'actual_spend';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Audience: B2B, B2C, VIP, new_customers or all. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'target_segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign state. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'campaign_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'updated_at';
GO
