-- Machine register: the equipment on the factory floor that maintenance work orders refer to.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[machines]
WITH SCHEMABINDING
AS
SELECT
    mc.[public_id],
    mc.[machine_code],
    mc.[factory],
    mc.[model],
    mc.[installed_on],
    mc.[is_active],
    mc.[created_at],
    mc.[updated_at]
FROM [manufacturing].[machines] AS mc
WHERE mc.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine register: the equipment on the factory floor that maintenance work orders refer to. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the machine. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business code of the machine, format MCH-FAC-NNN, where FAC is taken from the factory name. Unique. NVARCHAR(12).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'machine_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory where the machine is installed: Sao Paulo, Manaus or Monterrey. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'factory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Manufacturer model of the machine; NULL if unknown. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'model';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the machine was installed; NULL if unknown. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'installed_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the machine is in service, 0 if retired. BIT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'machines',
    @level2type = N'Column', @level2name = N'updated_at';
GO
