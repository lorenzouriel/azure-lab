-- Warehouse master: sites that hold and ship stock.
CREATE TABLE [master].[warehouses]
(
    [id]          INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]   UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_warehouses_public_id] DEFAULT NEWID(),
    [name]        NVARCHAR(60)     NOT NULL, -- ~34 bytes avg (120 bytes max)
    [location]    NVARCHAR(40)     NOT NULL, -- ~14 bytes avg (80 bytes max)
    [country]     CHAR(2)          NOT NULL, -- 2 bytes
    [capacity_m3] INT              NOT NULL, -- 4 bytes
    [manager_id]  INT              NULL,     --  4 bytes
    [type]        VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    [status]      TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_warehouses_status] DEFAULT 1,
    [created_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_warehouses_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_warehouses_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_warehouses] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_warehouses_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_warehouses_manager_id] FOREIGN KEY ([manager_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 4 + 16 + 34 + 14 + 2 + 4 + 4 + 8 + 1 + 7 + 7 = ~101 bytes
-- Plus row overhead (~16 bytes) = ~117 bytes per row
-- 1 million rows ≈ 112 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse master: sites that hold and ship stock.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the warehouse, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse name. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City where the warehouse is. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. CHAR(2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Storage capacity in cubic metres. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'capacity_m3';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse manager. Refers to human_resources.employees.id (foreign key). Empty in generated data. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'manager_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse role: central, regional or dark_store. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'updated_at';
GO
