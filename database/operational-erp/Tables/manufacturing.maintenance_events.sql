-- Maintenance work orders on factory machines.
CREATE TABLE [manufacturing].[maintenance_events]
(
    [id]                INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_maintenance_events_public_id] DEFAULT NEWID(),
    [machine_id]        INT               NOT NULL, -- 4 bytes
    [maintenance_type]  VARCHAR(12)       NOT NULL, -- ~10 bytes avg (12 bytes max)
    [description]       NVARCHAR(60)      NOT NULL, -- ~40 bytes avg (120 bytes max)
    [technician_id]     INT               NOT NULL, -- 4 bytes
    [started_at]        DATETIME2(3)      NOT NULL, -- 7 bytes
    [completed_at]      DATETIME2(3)      NOT NULL, -- 7 bytes
    [downtime_h]        DECIMAL(5, 1)     NOT NULL, -- 5 bytes
    [cost]              DECIMAL(10, 2)    NOT NULL, -- 9 bytes
    [currency]          CHAR(3)           NOT NULL, -- 3 bytes
    [status]            TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_maintenance_events_status] DEFAULT 1,
    [created_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_maintenance_events_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_maintenance_events_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_maintenance_events] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_maintenance_events_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_maintenance_events_machine_id] FOREIGN KEY ([machine_id])
        REFERENCES [manufacturing].[machines] ([id]),
    CONSTRAINT [FK_maintenance_events_technician_id] FOREIGN KEY ([technician_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_maintenance_events_maintenance_type] CHECK ([maintenance_type] IN ('preventive', 'corrective', 'emergency', 'calibration')),
    CONSTRAINT [CK_maintenance_events_downtime] CHECK ([downtime_h] BETWEEN 0.5 AND 72),
    CONSTRAINT [CK_maintenance_events_cost] CHECK ([cost] BETWEEN 50 AND 20000),
    CONSTRAINT [CK_maintenance_events_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_maintenance_events_completed_at] CHECK ([completed_at] >= [started_at])
);
-- Estimated row size: 4 + 16 + 4 + 10 + 40 + 4 + 7 + 7 + 5 + 9 + 3 + 1 + 7 + 7 = ~124 bytes
-- Plus row overhead (~14 bytes) = ~138 bytes per row
-- 1 million rows ≈ 132 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Maintenance work orders on factory machines.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the work order, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine that was maintained. Refers to manufacturing.machines.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'machine_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of maintenance: preventive, corrective, emergency or calibration. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'maintenance_type';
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
    @value = N'Employee who did the work. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'technician_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time work started. DATETIME2(3).',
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

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'maintenance_events',
    @level2type = N'Column', @level2name = N'updated_at';
GO
