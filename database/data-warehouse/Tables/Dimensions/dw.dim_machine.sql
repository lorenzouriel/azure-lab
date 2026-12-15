-- Machine dimension: one row per machine on the factory floor.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- plant_name is flattened from factory, matching dim_plant.plant_name. The
-- dimension does not point at dim_plant: facts carry their own plant_key.
-- model is 'Not recorded' where the ERP has NULL. installed_on stays NULL:
-- a placeholder date would break machine-age calculations.
-- Unknown member: machine_key -1, public_id all zeros, machine_code 'UNKNOWN',
--                 plant_name and model 'Unknown', installed_on NULL, is_active 0.
CREATE TABLE [dw].[dim_machine]
(
    [machine_key]  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]    UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [machine_code] NVARCHAR(12)      NOT NULL, -- ~22 bytes avg (24 bytes max)
    [plant_name]   NVARCHAR(20)      NOT NULL, -- ~16 bytes avg (40 bytes max)
    [model]        NVARCHAR(60)      NOT NULL, -- ~30 bytes avg (120 bytes max)
    [installed_on] DATE              NULL,     -- 3 bytes
    [is_active]    BIT               NOT NULL, -- 1 byte
    [is_deleted]   BIT               NOT NULL  -- packed with is_active
        CONSTRAINT [DF_dim_machine_is_deleted] DEFAULT 0,
    [row_hash]     BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_machine_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_machine] PRIMARY KEY CLUSTERED ([machine_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 22 + 16 + 30 + 3 + 1 + 32 + 7 = ~131 bytes
-- Plus row overhead (~17 bytes) = ~148 bytes per row
-- 1,000 rows ≈ 0.1 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine dimension, SCD Type 1: one row per machine from manufacturing.machines, overwritten on change, with its plant name flattened in. Business key is public_id. Unknown member at machine_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'machine_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the machine in manufacturing.machines. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine code, MCH-<plant>-NNN. Can contain non-ASCII characters, for example MCH-SÃO-001. UNKNOWN for the unknown member. NVARCHAR(12).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'machine_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Plant the machine belongs to, flattened from the ERP column factory: São Paulo, Manaus or Monterrey. Matches dim_plant.plant_name. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'plant_name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine model. Not recorded where the ERP has none. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'model';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the machine was installed. NULL where the ERP has none, and for the unknown member. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'installed_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 while the machine is in service, 0 once retired. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the machine is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips machines that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_machine',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
