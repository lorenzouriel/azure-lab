-- Store master: physical and online points of sale.
CREATE TABLE [master].[stores]
(
    [id]                  UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [name]                NVARCHAR(80)     NOT NULL, -- ~30 bytes avg (160 bytes max)
    [region]              NVARCHAR(60)     NOT NULL, -- ~15 bytes avg (120 bytes max)
    [country]             CHAR(2)          NOT NULL, -- 2 bytes
    [city]                NVARCHAR(60)     NOT NULL, -- ~24 bytes avg (120 bytes max)
    [type]                VARCHAR(20)      NOT NULL, -- ~7 bytes avg (20 bytes max)
    [opening_date]        DATE             NOT NULL, -- 3 bytes
    [size_sqm]            INT              NOT NULL, -- 4 bytes
    [manager_employee_id] UNIQUEIDENTIFIER NULL,     -- 16 bytes
    CONSTRAINT [PK_stores] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [FK_stores_manager_employee_id] FOREIGN KEY ([manager_employee_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 16 + 30 + 15 + 2 + 24 + 7 + 3 + 4 + 16 = ~117 bytes
-- Plus row overhead (~18 bytes) = ~135 bytes per row
-- 1 million rows ≈ 129 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store master: physical and online points of sale.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the store. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store name. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or region of the store. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'region';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. CHAR(2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City of the store. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store format: flagship, standard, outlet, pop_up or online. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the store opened. DATE.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'opening_date';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Floor area in square metres. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'size_sqm';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store manager. Refers to human_resources.employees.id (foreign key). Empty in generated data. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'manager_employee_id';
GO
