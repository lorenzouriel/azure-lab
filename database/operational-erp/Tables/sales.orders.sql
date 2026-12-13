-- Order headers from the commerce platform: who bought, where, and the totals.
CREATE TABLE [sales].[orders]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [customer_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [store_id]    UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [channel]     VARCHAR(20)      NOT NULL, -- ~6 bytes avg (20 bytes max)
    [marketplace] VARCHAR(30)      NULL,     -- ~5 bytes avg (30 bytes max)
    [status]      VARCHAR(20)      NOT NULL, -- ~9 bytes avg (20 bytes max)
    [subtotal]    DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [shipping]    DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [tax]         DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [total]       DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]    CHAR(3)          NOT NULL, -- 3 bytes
    [promo_code]  VARCHAR(30)      NULL,     -- ~6 bytes avg (30 bytes max)
    [created_at]  DATETIME2(3)     NOT NULL, -- 7 bytes
    [date]        DATE             NOT NULL, -- 3 bytes
    CONSTRAINT [PK_orders] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_orders_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_orders_store_id] FOREIGN KEY ([store_id])
        REFERENCES [master].[stores] ([id]),
    CONSTRAINT [CK_orders_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_orders_date] CHECK ([date] = CAST([created_at] AS DATE))
);
-- Estimated row size: 16 + 16 + 16 + 6 + 5 + 9 + 9 + 9 + 9 + 9 + 3 + 6 + 7 + 3 = ~123 bytes
-- Plus row overhead (~18 bytes) = ~141 bytes per row
-- 1 million rows ≈ 134 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order headers from the commerce platform: who bought, where, and the totals.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who ordered. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store credited with the order. Refers to master.stores.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'store_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales channel: web, mobile_app, pos, marketplace or call_center. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketplace name for marketplace sales, such as Amazon or Shopee. May be NULL or the text None. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'marketplace';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order state, such as delivered, cancelled, refunded or lost. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Goods value before shipping and tax. It does not equal the sum of order_items.line_total in generated data. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'subtotal';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Shipping charge. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'shipping';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Tax charge. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'tax';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Amount of the order: subtotal plus shipping plus tax. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'total';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Promotion code applied. May be NULL or the text None. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'promo_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the order was placed. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar day of created_at, enforced by a check constraint. DATE.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'date';
GO
