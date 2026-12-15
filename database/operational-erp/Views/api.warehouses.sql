-- Warehouse master: sites that hold and ship stock.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[warehouses]
WITH SCHEMABINDING
AS
SELECT
    w.[public_id],
    w.[name],
    w.[location],
    w.[country],
    w.[capacity_m3],
    w.[type],
    w.[created_at],
    w.[updated_at]
FROM [master].[warehouses] AS w
WHERE w.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse master: sites that hold and ship stock. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the warehouse. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse name. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City where the warehouse is. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. CHAR(2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Storage capacity in cubic metres. INT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'capacity_m3';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse role: central, regional or dark_store. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'updated_at';
GO
