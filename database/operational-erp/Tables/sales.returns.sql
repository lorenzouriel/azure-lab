-- Product returns and refunds requested against orders.
CREATE TABLE [sales].[returns]
(
    [id]            UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_id]      UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [customer_id]   UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [product_sku]   VARCHAR(20)      NOT NULL, -- ~9 bytes avg (20 bytes max)
    [reason]        VARCHAR(30)      NOT NULL, -- ~13 bytes avg (30 bytes max)
    [quantity]      INT              NOT NULL, -- 4 bytes
    [status]        VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    [created_at]    DATETIME2(3)     NOT NULL, -- 7 bytes
    [refund_amount] DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]      CHAR(3)          NOT NULL, -- 3 bytes
    CONSTRAINT [PK_returns] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_returns_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_returns_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_returns_product_sku] FOREIGN KEY ([product_sku])
        REFERENCES [master].[products] ([sku]),
    CONSTRAINT [CK_returns_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_returns_quantity] CHECK ([quantity] > 0)
);
-- Estimated row size: 16 + 16 + 16 + 9 + 13 + 4 + 8 + 7 + 9 + 3 = ~101 bytes
-- Plus row overhead (~16 bytes) = ~117 bytes per row
-- 1 million rows ≈ 112 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product returns and refunds requested against orders.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the return. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being returned. Refers to sales.orders.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer returning. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product returned. Refers to master.products.sku (foreign key). VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'product_sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Why it was returned, such as defective, wrong_item or changed_mind. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units returned; greater than zero. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Return state: requested, approved, received, refunded or rejected. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the return was requested. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Value to refund, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'refund_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'currency';
GO
