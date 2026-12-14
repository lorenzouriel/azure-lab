-- Order lines: the products and quantities inside each order.
CREATE TABLE [sales].[order_items]
(
    [id]           INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]    UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_order_items_public_id] DEFAULT NEWID(),
    [order_id]     INT               NOT NULL, -- 4 bytes
    [product_id]   INT               NOT NULL, -- 4 bytes
    [quantity]     INT               NOT NULL, -- 4 bytes
    [unit_price]   DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [discount_pct] DECIMAL(5, 2)     NOT NULL, -- 5 bytes
    [line_total]   AS CAST([quantity] * [unit_price] * (1 - [discount_pct] / 100) AS DECIMAL(19, 2)) PERSISTED NOT NULL, -- computed, stored, 9 bytes
    [status]       TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_order_items_status] DEFAULT 1,
    [created_at]   DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_order_items_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]   DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_order_items_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_order_items] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [UQ_order_items_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_order_items_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_order_items_product_id] FOREIGN KEY ([product_id])
        REFERENCES [master].[products] ([id]),
    CONSTRAINT [CK_order_items_quantity] CHECK ([quantity] > 0),
    CONSTRAINT [CK_order_items_discount_pct] CHECK ([discount_pct] BETWEEN 0 AND 100)
);
-- Estimated row size: 4 + 16 + 4 + 4 + 4 + 9 + 5 + 9 + 1 + 7 + 7 = ~70 bytes
-- Plus row overhead (~8 bytes) = ~78 bytes per row
-- 1 million rows ≈ 74 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order lines: the products and quantities inside each order.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the order line, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order the line belongs to. Refers to sales.orders.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product sold. Refers to master.products.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'product_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units sold; greater than zero. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Price of one unit before discount. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'unit_price';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Discount percentage, from 0 to 100. DECIMAL(5, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'discount_pct';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Line value: quantity times unit_price less the discount. Computed and stored. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'line_total';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'updated_at';
GO
