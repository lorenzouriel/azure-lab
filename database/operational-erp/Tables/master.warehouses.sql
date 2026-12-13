-- Warehouse master: sites that hold and ship stock.
CREATE TABLE [master].[warehouses]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [name]        NVARCHAR(60)     NOT NULL, -- ~34 bytes avg (120 bytes max)
    [location]    NVARCHAR(40)     NOT NULL, -- ~14 bytes avg (80 bytes max)
    [country]     CHAR(2)          NOT NULL, -- 2 bytes
    [capacity_m3] INT              NOT NULL, -- 4 bytes
    [manager_id]  UNIQUEIDENTIFIER NULL,     -- 16 bytes
    [type]        VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    CONSTRAINT [PK_warehouses] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [FK_warehouses_manager_id] FOREIGN KEY ([manager_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 16 + 34 + 14 + 2 + 4 + 16 + 8 = ~94 bytes
-- Plus row overhead (~15 bytes) = ~109 bytes per row
-- 1 million rows ≈ 104 MB (uncompressed, indexes not included)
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
    @value = N'Unique identifier of the warehouse. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'warehouses',
    @level2type = N'Column', @level2name = N'id';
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
    @value = N'Warehouse manager. Refers to human_resources.employees.id (foreign key). Empty in generated data. UNIQUEIDENTIFIER.',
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
