-- Warehouse dimension: one row per site that holds and ships stock.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Renamed: type -> warehouse_type, so it stays clear next to other dimensions.
-- Unknown member: warehouse_key -1, public_id all zeros, text 'Unknown',
--                 country 'ZZ', capacity_m3 0, manager_public_id NULL.
CREATE TABLE [dw].[dim_warehouse]
(
    [warehouse_key]     INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [name]              NVARCHAR(60)      NOT NULL, -- ~34 bytes avg (120 bytes max)
    [location]          NVARCHAR(40)      NOT NULL, -- ~14 bytes avg (80 bytes max)
    [country]           CHAR(2)           NOT NULL, -- 2 bytes
    [capacity_m3]       INT               NOT NULL, -- 4 bytes
    [warehouse_type]    VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [manager_public_id] UNIQUEIDENTIFIER  NULL,     -- 16 bytes
    [is_deleted]        BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_warehouse_is_deleted] DEFAULT 0,
    [row_hash]          BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_warehouse_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_warehouse] PRIMARY KEY CLUSTERED ([warehouse_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 34 + 14 + 2 + 4 + 8 + 16 + 1 + 32 + 7 = ~138 bytes
-- Plus row overhead (~18 bytes) = ~156 bytes per row
-- 1,000 rows ≈ 0.2 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse dimension, SCD Type 1: one row per site from master.warehouses, overwritten on change. Business key is public_id. Unknown member at warehouse_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'warehouse_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the warehouse in master.warehouses. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse name. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City or site of the warehouse. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. ZZ for the unknown member. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Storage capacity in cubic metres. 0 for the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'capacity_m3';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of warehouse. The ERP column type. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'warehouse_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The manager''s public_id in human_resources.employees. NULL when the warehouse has no manager. An attribute, not a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'manager_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the warehouse is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips warehouses that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_warehouse',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
