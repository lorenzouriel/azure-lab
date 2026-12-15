-- Product dimension: one row per version of each product, with its supplier
-- flattened in.
-- SCD: Type 2 on category, subcategory, brand, supplier_public_id, cost,
--      price and currency.
--      Type 1 on sku, name, weight_kg, launched_on, is_active, is_deleted,
--      supplier_name and supplier_country.
-- cost and price are Type 2 because sales.order_items has no cost: the
-- version valid on the order date is the only source of historical cost.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Excluded: margin (a ratio; views compute it from cost and price).
-- Unknown member: product_key -1, public_id and supplier_public_id all zeros,
--                 sku 'UNKNOWN', text 'Unknown', country 'ZZ', currency 'XXX',
--                 amounts 0, dates 1900-01-01.
CREATE TABLE [dw].[dim_product]
(
    [product_key]        INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]          UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [sku]                VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [name]               NVARCHAR(100)     NOT NULL, -- ~39 bytes avg (200 bytes max)
    [category]           NVARCHAR(30)      NOT NULL, -- ~19 bytes avg (60 bytes max)
    [subcategory]        NVARCHAR(40)      NOT NULL, -- ~18 bytes avg (80 bytes max)
    [brand]              NVARCHAR(40)      NOT NULL, -- ~12 bytes avg (80 bytes max)
    [supplier_public_id] UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [supplier_name]      NVARCHAR(100)     NOT NULL, -- ~24 bytes avg (200 bytes max)
    [supplier_country]   CHAR(2)           NOT NULL, -- 2 bytes
    [cost]               DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [price]              DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]           CHAR(3)           NOT NULL, -- 3 bytes
    [weight_kg]          DECIMAL(8, 2)     NOT NULL, -- 5 bytes
    [launched_on]        DATE              NOT NULL, -- 3 bytes
    [is_active]          BIT               NOT NULL, -- 1 byte
    [is_deleted]         BIT               NOT NULL  -- packed with is_active
        CONSTRAINT [DF_dim_product_is_deleted] DEFAULT 0,
    [row_hash]           BINARY(32)        NOT NULL, -- 32 bytes
    [valid_from]         DATE              NOT NULL, -- 3 bytes
    [valid_to]           DATE              NOT NULL  -- 3 bytes
        CONSTRAINT [DF_dim_product_valid_to] DEFAULT '9999-12-31',
    [is_current]         BIT               NOT NULL  -- packed with is_active
        CONSTRAINT [DF_dim_product_is_current] DEFAULT 1,
    [loaded_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_product_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_product] PRIMARY KEY CLUSTERED ([product_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_product_valid_range] CHECK ([valid_to] >= [valid_from]),
    CONSTRAINT [CK_dim_product_is_current] CHECK (
        ([is_current] = 1 AND [valid_to] =  '9999-12-31')
     OR ([is_current] = 0 AND [valid_to] <> '9999-12-31'))
);
-- Estimated row size: 4 + 16 + 9 + 39 + 19 + 18 + 12 + 16 + 24 + 2 + 9 + 9 + 3 + 5 + 3 + 1 + 32 + 3 + 3 + 7 = ~234 bytes
-- Plus row overhead (~25 bytes) = ~259 bytes per row
-- 1 million rows (all versions) ≈ 247 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product dimension, SCD Type 2: one row per version of each product from master.products, with its supplier from master.suppliers flattened in. The source of historical cost and price for sales. Business key is public_id. Unknown member at product_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key of this version, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'product_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the product in master.products. Repeats across versions. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Stock-keeping unit code. UNKNOWN for the unknown member. Type 1. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product name. Type 1. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product category. Type 2: a change opens a new version. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product subcategory. Type 2. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'subcategory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Brand. Type 2. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'brand';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The supplier''s public_id in master.suppliers. Type 2: switching supplier opens a new version. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'supplier_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier name. Type 1: a rename overwrites every version with that supplier_public_id. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'supplier_name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier two-letter country code. ZZ for the unknown member. Type 1. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'supplier_country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit cost, in currency. Type 2: the sales load takes the cost of the version valid on the order date. DECIMAL(19,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'List price, in currency. Type 2. DECIMAL(19,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'price';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO 4217 currency of cost and price: BRL, MXN, EUR or USD. XXX for the unknown member. Type 2. CHAR(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Weight in kilograms. Type 1. DECIMAL(8,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'weight_kg';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the product launched. Type 1. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'launched_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 while the product is sold, 0 once discontinued. Type 1. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the product is soft-deleted in the ERP (status = 0). The rows stay, because facts point at them. Type 1. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the Type 2 columns, so the load detects a change by comparing one value. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day this version applies. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'valid_from';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day this version applies. 9999-12-31 while it is current. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'valid_to';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for the current version of the product, 0 for history. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'is_current';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_product',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
