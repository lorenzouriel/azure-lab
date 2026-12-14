-- Order headers from the commerce platform: who bought, where, and the totals.
CREATE TABLE [sales].[orders]
(
    [id]            INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]     UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_orders_public_id] DEFAULT NEWID(),
    [customer_id]   INT               NOT NULL, -- 4 bytes
    [store_id]      INT               NOT NULL, -- 4 bytes
    [channel]       VARCHAR(20)       NOT NULL, -- ~6 bytes avg (20 bytes max)
    [marketplace]   VARCHAR(30)       NULL,     -- ~5 bytes avg (30 bytes max)
    [order_status]  VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [subtotal]      DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [shipping]      DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [tax]           DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [total]         AS CAST([subtotal] + [shipping] + [tax] AS DECIMAL(19, 2)) PERSISTED NOT NULL, -- computed, stored, 9 bytes
    [currency]      CHAR(3)           NOT NULL, -- 3 bytes
    [promo_code]    VARCHAR(30)       NULL,     -- ~6 bytes avg (30 bytes max)
    [ordered_at]    DATETIME2(3)      NOT NULL, -- 7 bytes
    [status]        TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_orders_status] DEFAULT 1,
    [created_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_orders_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_orders_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_orders] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_orders_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_orders_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_orders_store_id] FOREIGN KEY ([store_id])
        REFERENCES [master].[stores] ([id]),
    CONSTRAINT [CK_orders_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD'))
);
-- Estimated row size: 4 + 16 + 4 + 4 + 6 + 5 + 9 + 9 + 9 + 9 + 9 + 3 + 6 + 7 + 1 + 7 + 7 = ~115 bytes
-- Plus row overhead (~19 bytes) = ~134 bytes per row
-- 1 million rows ≈ 128 MB (uncompressed, indexes not included)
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
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the order, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who ordered. Refers to master.customers.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store credited with the order. Refers to master.stores.id (foreign key). INT.',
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
    @level2type = N'Column', @level2name = N'order_status';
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
    @value = N'Amount of the order: subtotal plus shipping plus tax. Computed and stored. DECIMAL(19, 2).',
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
    @value = N'Date and time the customer placed the order. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'ordered_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'orders',
    @level2type = N'Column', @level2name = N'updated_at';
GO
