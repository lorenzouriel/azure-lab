-- Plant dimension: the three factories. Seeded by the post-deployment script.
-- The ERP has no plant table: factory is free text on
-- manufacturing.production_runs and manufacturing.machines, and the load
-- maps it to this table by plant_name.
-- SCD: Type 1.
-- Unknown member: plant_key -1, plant_name 'Unknown', country 'ZZ'.
CREATE TABLE [dw].[dim_plant]
(
    [plant_key]  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [plant_name] NVARCHAR(20)      NOT NULL, -- ~16 bytes avg (40 bytes max)
    [country]    CHAR(2)           NOT NULL, -- 2 bytes
    [loaded_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_plant_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_plant] PRIMARY KEY CLUSTERED ([plant_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_plant_plant_name] UNIQUE ([plant_name])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 2 + 7 = ~29 bytes
-- Plus row overhead (~11 bytes) = ~40 bytes per row
-- 4 rows: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Plant dimension: the São Paulo, Manaus and Monterrey factories, seeded by the post-deployment script. The ERP holds factory as free text; the load maps it here by plant_name. Unknown member at plant_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_plant';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_plant',
    @level2type = N'Column', @level2name = N'plant_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory name, exactly as the ERP writes it in factory: São Paulo, Manaus or Monterrey. Unknown for the unknown member. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_plant',
    @level2type = N'Column', @level2name = N'plant_name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code of the plant: BR or MX. ZZ for the unknown member. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_plant',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_plant',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
