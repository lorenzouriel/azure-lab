-- Order lines: the products and quantities inside each order.
CREATE TABLE [sales].[order_items]
(
    [id]           UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_id]     UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [product_id]   INT              NOT NULL, -- 4 bytes
    [quantity]     INT              NOT NULL, -- 4 bytes
    [unit_price]   DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [discount_pct] DECIMAL(5, 2)    NOT NULL, -- 5 bytes
    [line_total]   DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    CONSTRAINT [PK_order_items] PRIMARY KEY ([id]),
    CONSTRAINT [FK_order_items_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_order_items_product_id] FOREIGN KEY ([product_id])
        REFERENCES [master].[products] ([id]),
    CONSTRAINT [CK_order_items_quantity] CHECK ([quantity] > 0),
    CONSTRAINT [CK_order_items_discount_pct] CHECK ([discount_pct] BETWEEN 0 AND 100)
);
-- Estimated row size: 16 + 16 + 4 + 4 + 9 + 5 + 9 = ~63 bytes
-- Plus row overhead (~7 bytes) = ~70 bytes per row
-- 1 million rows ≈ 67 MB (uncompressed, indexes not included)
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
    @value = N'Unique identifier of the line. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order the line belongs to. Refers to sales.orders.id (foreign key). UNIQUEIDENTIFIER.',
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
    @value = N'Line value: quantity times unit_price less the discount. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'order_items',
    @level2type = N'Column', @level2name = N'line_total';
GO
