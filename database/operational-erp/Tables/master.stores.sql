-- Store master: physical and online points of sale.
CREATE TABLE [master].[stores]
(
    [id]                  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]           UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_stores_public_id] DEFAULT NEWID(),
    [name]                NVARCHAR(80)     NOT NULL, -- ~30 bytes avg (160 bytes max)
    [region]              NVARCHAR(60)     NOT NULL, -- ~15 bytes avg (120 bytes max)
    [country]             CHAR(2)          NOT NULL, -- 2 bytes
    [city]                NVARCHAR(60)     NOT NULL, -- ~24 bytes avg (120 bytes max)
    [type]                VARCHAR(20)      NOT NULL, -- ~7 bytes avg (20 bytes max)
    [opening_date]        DATE             NOT NULL, -- 3 bytes
    [size_sqm]            INT              NOT NULL, -- 4 bytes
    [manager_employee_id] INT              NULL,     --  4 bytes
    [status]              TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_stores_status] DEFAULT 1,
    [created_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_stores_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_stores_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_stores] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_stores_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_stores_manager_employee_id] FOREIGN KEY ([manager_employee_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 4 + 16 + 30 + 15 + 2 + 24 + 7 + 3 + 4 + 4 + 1 + 7 + 7 = ~124 bytes
-- Plus row overhead (~18 bytes) = ~142 bytes per row
-- 1 million rows ≈ 135 MB (uncompressed, indexes not included)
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
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the store, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'public_id';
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
    @value = N'Store manager. Refers to human_resources.employees.id (foreign key). Empty in generated data. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'manager_employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'stores',
    @level2type = N'Column', @level2name = N'updated_at';
GO
