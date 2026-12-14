-- Product master, each product identified by its SKU code.
CREATE TABLE [master].[products]
(
    [id]          INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]   UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_products_public_id] DEFAULT NEWID(),
    [sku]         VARCHAR(20)      NOT NULL, -- ~9 bytes avg (20 bytes max)
    [name]        NVARCHAR(100)    NOT NULL, -- ~39 bytes avg (200 bytes max)
    [category]    NVARCHAR(30)     NOT NULL, -- ~19 bytes avg (60 bytes max)
    [subcategory] NVARCHAR(40)     NOT NULL, -- ~18 bytes avg (80 bytes max)
    [brand]       NVARCHAR(40)     NOT NULL, -- ~12 bytes avg (80 bytes max)
    [cost]        DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [price]       DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]    CHAR(3)          NOT NULL, -- 3 bytes
    [margin]      DECIMAL(6, 4)    NOT NULL, -- 5 bytes
    [supplier_id] INT              NOT NULL, -- 4 bytes
    [weight_kg]   DECIMAL(8, 2)    NOT NULL, -- 5 bytes
    [launched_on] DATE             NOT NULL, -- 3 bytes
    [is_active]   BIT              NOT NULL, -- 1 byte
    [status]      TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_products_status] DEFAULT 1,
    [created_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_products_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]  DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_products_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_products] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_products_public_id] UNIQUE ([public_id]),
    CONSTRAINT [UQ_products_sku] UNIQUE ([sku]),
    CONSTRAINT [FK_products_supplier_id] FOREIGN KEY ([supplier_id])
        REFERENCES [master].[suppliers] ([id]),
    CONSTRAINT [CK_products_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD'))
);
-- Estimated row size: 4 + 16 + 9 + 39 + 19 + 18 + 12 + 9 + 9 + 3 + 5 + 4 + 5 + 3 + 1 + 1 + 7 + 7 = ~171 bytes
-- Plus row overhead (~21 bytes) = ~192 bytes per row
-- 1 million rows ≈ 183 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product master, each product identified by its SKU code.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the product, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Stock keeping unit, format XXX-NNNNN: the business code of the product. Unique. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product category, such as Audio, Computing or Smart Home. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Finer grouping within the category. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'subcategory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Brand name. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'brand';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit cost to RCD Corp, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit list price, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'price';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Gross margin ratio, price minus cost divided by price. Stored as loaded, not computed by the database. DECIMAL(6, 4).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'margin';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier of the product. Refers to master.suppliers.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'supplier_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit weight in kilograms. DECIMAL(8, 2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'weight_kg';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the product was launched. DATE.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'launched_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the product is still sold, 0 if discontinued. BIT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. Separate from is_active, which says whether the product is still sold. TINYINT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'products',
    @level2type = N'Column', @level2name = N'updated_at';
GO
