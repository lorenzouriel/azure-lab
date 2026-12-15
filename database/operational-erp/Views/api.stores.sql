-- Store master: physical and online points of sale.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[stores]
WITH SCHEMABINDING
AS
SELECT
    s.[public_id],
    s.[name],
    s.[region],
    s.[country],
    s.[city],
    s.[type],
    s.[opened_on],
    s.[size_sqm],
    s.[created_at],
    s.[updated_at]
FROM [master].[stores] AS s
WHERE s.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store master: physical and online points of sale. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the store. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store name. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or region of the store. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'region';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. CHAR(2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City of the store. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store format: flagship, standard, outlet, pop_up or online. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the store opened. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'opened_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Floor area in square metres. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'size_sqm';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'stores',
    @level2type = N'Column', @level2name = N'updated_at';
GO
