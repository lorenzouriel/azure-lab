-- Maintenance work orders on factory machines. Partitioned monthly on started_at.
CREATE TABLE [manufacturing].[maintenance_events]
(
    [id]             UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [machine_id]     NVARCHAR(12)     NOT NULL, -- ~22 bytes avg (24 bytes max)
    [factory]        NVARCHAR(20)     NOT NULL, -- ~16 bytes avg (40 bytes max)
    [type]           VARCHAR(12)      NOT NULL, -- ~10 bytes avg (12 bytes max)
    [description]    NVARCHAR(60)     NOT NULL, -- ~40 bytes avg (120 bytes max)
    [technician_id]  UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [started_at]     DATETIME2(3)     NOT NULL, -- 7 bytes
    [completed_at]   DATETIME2(3)     NOT NULL, -- 7 bytes
    [downtime_h]     DECIMAL(5, 1)    NOT NULL, -- 5 bytes
    [cost]           DECIMAL(10, 2)   NOT NULL, -- 9 bytes
    [currency]       CHAR(3)          NOT NULL, -- 3 bytes
    CONSTRAINT [PK_maintenance_events] PRIMARY KEY CLUSTERED ([started_at], [id])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [UQ_maintenance_events_id] UNIQUE NONCLUSTERED ([id], [started_at])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [CK_maintenance_events_type] CHECK ([type] IN ('preventive', 'corrective', 'emergency', 'calibration')),
    CONSTRAINT [CK_maintenance_events_factory] CHECK ([factory] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_maintenance_events_machine_id] CHECK ([machine_id] LIKE N'MCH-___-[0-9][0-9][0-9]'),
    CONSTRAINT [CK_maintenance_events_downtime] CHECK ([downtime_h] BETWEEN 0.5 AND 72),
    CONSTRAINT [CK_maintenance_events_cost] CHECK ([cost] BETWEEN 50 AND 20000),
    CONSTRAINT [CK_maintenance_events_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_maintenance_events_completed_at] CHECK ([completed_at] >= [started_at]),
    CONSTRAINT [FK_maintenance_events_machine_id] FOREIGN KEY ([machine_id])
        REFERENCES [manufacturing].[machines] ([machine_id])
);
-- Estimated row size: 16 + 22 + 16 + 10 + 40 + 16 + 7 + 7 + 5 + 9 + 3 = ~151 bytes
-- Plus row overhead (~18 bytes) = ~169 bytes per row
-- 1 million rows ≈ 161 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Maintenance work orders on factory machines. Partitioned monthly on started_at.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the work order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine that was maintained. Refers to manufacturing.machines.machine_id (foreign key). NVARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'machine_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory recorded on the work order. May disagree with manufacturing.machines.factory, which is the value to trust. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'factory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of maintenance: preventive, corrective, emergency or calibration. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text description of the work. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'description';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee who did the work. Refers to human_resources.employees.id; not enforced by a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'technician_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time work started; partitioning key. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'started_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time work ended; never before started_at. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'completed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours the machine was stopped, from 0.5 to 72. DECIMAL(5, 1).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'downtime_h';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cost of the maintenance, from 50 to 20000. DECIMAL(10, 2).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code. Always BRL. CHAR(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'currency';
GO
