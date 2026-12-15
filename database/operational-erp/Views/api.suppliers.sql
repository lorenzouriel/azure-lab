-- Supplier master: companies that RCD Corp buys from.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[suppliers]
WITH SCHEMABINDING
AS
SELECT
    s.[public_id],
    s.[name],
    s.[country],
    s.[rating],
    s.[lead_time_days],
    s.[payment_terms],
    s.[category],
    s.[created_at],
    s.[updated_at]
FROM [master].[suppliers] AS s
WHERE s.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier master: companies that RCD Corp buys from. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the supplier. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier company name. Not unique. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code of the supplier. CHAR(2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier rating from 1 to 5. DECIMAL(2, 1).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'rating';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Expected days between ordering and delivery. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'lead_time_days';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Agreed terms: net_30, net_60, net_90 or prepaid. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'payment_terms';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'What the supplier provides, such as electronics, components, packaging or logistics. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'updated_at';
GO
