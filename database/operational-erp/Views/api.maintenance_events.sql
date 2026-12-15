-- Maintenance work orders on factory machines.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[maintenance_events]
WITH SCHEMABINDING
AS
SELECT
    me.[public_id],
    mc.[public_id] AS [machine_public_id],
    me.[maintenance_type],
    me.[description],
    me.[started_at],
    me.[completed_at],
    me.[downtime_h],
    me.[cost],
    me.[currency],
    me.[created_at],
    me.[updated_at]
FROM [manufacturing].[maintenance_events] AS me
INNER JOIN [manufacturing].[machines] AS mc ON mc.[id] = me.[machine_id]
WHERE me.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Maintenance work orders on factory machines. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the work order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine that was maintained. Public identifier from manufacturing.machines.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'machine_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of maintenance: preventive, corrective, emergency or calibration. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'maintenance_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text description of the work. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'description';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time work started. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'started_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time work ended; never before started_at. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'completed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours the machine was stopped, from 0.5 to 72. DECIMAL(5, 1).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'downtime_h';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cost of the maintenance, from 50 to 20000. DECIMAL(10, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code. Always BRL. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'updated_at';
GO
