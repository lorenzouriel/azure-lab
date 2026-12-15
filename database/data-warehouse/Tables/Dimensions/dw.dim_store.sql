-- Store dimension: one row per point of sale, physical or online.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept, so a
-- store that changes region moves its past sales with it.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Renamed: type -> store_type, so it stays clear next to other dimensions.
-- Excluded: manager_employee_id (empty in the source).
-- Unknown member: store_key -1, public_id all zeros, text 'Unknown',
--                 country 'ZZ', size_sqm 0, opened_on 1900-01-01.
CREATE TABLE [dw].[dim_store]
(
    [store_key]  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]  UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [name]       NVARCHAR(80)      NOT NULL, -- ~30 bytes avg (160 bytes max)
    [region]     NVARCHAR(60)      NOT NULL, -- ~15 bytes avg (120 bytes max)
    [country]    CHAR(2)           NOT NULL, -- 2 bytes
    [city]       NVARCHAR(60)      NOT NULL, -- ~24 bytes avg (120 bytes max)
    [store_type] VARCHAR(20)       NOT NULL, -- ~7 bytes avg (20 bytes max)
    [opened_on]  DATE              NOT NULL, -- 3 bytes
    [size_sqm]   INT               NOT NULL, -- 4 bytes
    [is_deleted] BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_store_is_deleted] DEFAULT 0,
    [row_hash]   BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_store_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_store] PRIMARY KEY CLUSTERED ([store_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 30 + 15 + 2 + 24 + 7 + 3 + 4 + 1 + 32 + 7 = ~145 bytes
-- Plus row overhead (~18 bytes) = ~163 bytes per row
-- 1,000 rows ≈ 0.2 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store dimension, SCD Type 1: one row per point of sale from master.stores, overwritten on change. Business key is public_id. Unknown member at store_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'store_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the store in master.stores. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store name. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or region of the store. Type 1: a change moves the store''s past sales with it. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'region';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. ZZ for the unknown member. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City of the store. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store format: flagship, standard, outlet, pop_up or online. The ERP column type. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'store_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the store opened. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'opened_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Floor area in square metres. 0 for the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'size_sqm';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the store is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips stores that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_store',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
