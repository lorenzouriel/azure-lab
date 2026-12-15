-- Supplier dimension: one row per supplier. Used by the purchase-order fact.
-- (Sales reach supplier attributes through dim_product, which flattens them in.)
-- SCD: Type 1 on every column. Changes overwrite; no history is kept.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Unknown member: supplier_key -1, public_id all zeros, text 'Unknown',
--                 country 'ZZ', rating 0, lead_time_days 0.
CREATE TABLE [dw].[dim_supplier]
(
    [supplier_key]   INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [name]           NVARCHAR(100)     NOT NULL, -- ~24 bytes avg (200 bytes max)
    [country]        CHAR(2)           NOT NULL, -- 2 bytes
    [rating]         DECIMAL(2, 1)     NOT NULL, -- 5 bytes
    [lead_time_days] INT               NOT NULL, -- 4 bytes
    [payment_terms]  VARCHAR(10)       NOT NULL, -- ~6 bytes avg (10 bytes max)
    [category]       VARCHAR(30)       NOT NULL, -- ~11 bytes avg (30 bytes max)
    [is_deleted]     BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_supplier_is_deleted] DEFAULT 0,
    [row_hash]       BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]      DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_supplier_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_supplier] PRIMARY KEY CLUSTERED ([supplier_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 24 + 2 + 5 + 4 + 6 + 11 + 1 + 32 + 7 = ~112 bytes
-- Plus row overhead (~18 bytes) = ~130 bytes per row
-- 10,000 rows ≈ 1.2 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier dimension, SCD Type 1: one row per supplier from master.suppliers, overwritten on change. Used by the purchase-order fact. Business key is public_id. Unknown member at supplier_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'supplier_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the supplier in master.suppliers. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. ZZ for the unknown member. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Current supplier rating, 1.0 to 5.0. Type 1: past purchase orders show the current rating, not the rating when they were placed. 0 for the unknown member. DECIMAL(2,1).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'rating';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Usual lead time, in days, from order to delivery. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'lead_time_days';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment terms agreed with the supplier. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'payment_terms';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'What the supplier provides. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the supplier is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips suppliers that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_supplier',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
