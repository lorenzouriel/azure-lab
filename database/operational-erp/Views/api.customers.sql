-- Customer master: people and companies that buy from RCD Corp. Contains personal data, masked for unprivileged users.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[customers]
WITH SCHEMABINDING
AS
SELECT
    c.[public_id],
    c.[segment],
    c.[country],
    c.[state],
    c.[city],
    c.[signed_up_on],
    c.[ltv_tier],
    c.[preferred_channel],
    c.[loyalty_points],
    c.[created_at],
    c.[updated_at]
FROM [master].[customers] AS c
WHERE c.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer master: people and companies that buy from RCD Corp. Contains personal data, masked for unprivileged users. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the customer. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Commercial segment: B2B, B2C or VIP. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code, such as BR, MX, PT or US. CHAR(2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or region of the customer. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'state';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City of the customer. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the customer registered. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'signed_up_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lifetime value tier: bronze, silver, gold or platinum. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'ltv_tier';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Channel the customer prefers: web, mobile_app, in_store, marketplace or phone. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'preferred_channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Current loyalty point balance; never negative. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'loyalty_points';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'customers',
    @level2type = N'Column', @level2name = N'updated_at';
GO
