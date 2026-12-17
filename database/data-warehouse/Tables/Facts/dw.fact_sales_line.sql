-- Grain: one row per order item (sales.order_items).
-- Order shipping and tax are allocated to the lines in proportion to
-- net_amount; the rounding remainder goes to the largest line, so the lines
-- add up to the order's shipping and tax.
-- Soft-deleted orders and items (status = 0) are not loaded.
-- Date: order_date_key is the order date, the future partition key.
-- Customer and product keys are the versions valid on the order date.
-- cost_amount uses the product version's cost, in cost_currency_key. Margin
-- is only valid where cost_currency_key = currency_key. NULL when the product
-- is unknown: 0 would overstate the margin.
-- Amounts are DECIMAL(18, 2): up to 18 digits fits 64 bits, which lets
-- columnstore push the sums down to the scan.
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_sales_line]
(
    [order_date_key]       INT              NOT NULL, -- 4 bytes
    [customer_key]         INT              NOT NULL, -- 4 bytes
    [product_key]          INT              NOT NULL, -- 4 bytes
    [store_key]            INT              NOT NULL, -- 4 bytes
    [currency_key]         SMALLINT         NOT NULL, -- 2 bytes
    [cost_currency_key]    SMALLINT         NOT NULL, -- 2 bytes
    [order_profile_key]    INT              NOT NULL, -- 4 bytes
    [order_public_id]      UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_item_public_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [quantity]             INT              NOT NULL, -- 4 bytes
    [gross_amount]         DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [discount_amount]      DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [net_amount]           DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [allocated_shipping]   DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [allocated_tax]        DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [cost_amount]          DECIMAL(18, 2)   NULL,     -- 9 bytes
    [loaded_at]            DATETIME2(3)     NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_sales_line_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_sales_line_order_date_key] FOREIGN KEY ([order_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_sales_line_customer_key] FOREIGN KEY ([customer_key])
        REFERENCES [dw].[dim_customer] ([customer_key]),
    CONSTRAINT [FK_fact_sales_line_product_key] FOREIGN KEY ([product_key])
        REFERENCES [dw].[dim_product] ([product_key]),
    CONSTRAINT [FK_fact_sales_line_store_key] FOREIGN KEY ([store_key])
        REFERENCES [dw].[dim_store] ([store_key]),
    CONSTRAINT [FK_fact_sales_line_currency_key] FOREIGN KEY ([currency_key])
        REFERENCES [dw].[dim_currency] ([currency_key]),
    CONSTRAINT [FK_fact_sales_line_cost_currency_key] FOREIGN KEY ([cost_currency_key])
        REFERENCES [dw].[dim_currency] ([currency_key]),
    CONSTRAINT [FK_fact_sales_line_order_profile_key] FOREIGN KEY ([order_profile_key])
        REFERENCES [dw].[dim_order_profile] ([order_profile_key])
);
-- Estimated row size: 4 + 4 + 4 + 4 + 2 + 2 + 4 + 16 + 16 + 4 + 9 + 9 + 9 + 9 + 9 + 9 + 7 = ~121 bytes
-- 1 million rows ≈ 115 MB before columnstore compression. The two GUIDs
-- (~32 bytes) barely compress; the rest compresses well.
GO

ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_order_date_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_customer_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_product_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_store_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_currency_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_cost_currency_key];
GO
ALTER TABLE [dw].[fact_sales_line] NOCHECK CONSTRAINT [FK_fact_sales_line_order_profile_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales fact. Grain: one row per order item. Order shipping and tax are allocated to the lines. Net sales follow the lines, not orders.subtotal, which does not match them in generated data.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the order was placed, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'order_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer version valid on the order date. Refers to dim_customer. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'customer_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product version valid on the order date. Refers to dim_product. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'product_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Store of the order. Refers to dim_store. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'store_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency of every amount except cost_amount. Never sum amounts across currencies. Refers to dim_currency. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'currency_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency of cost_amount, from the product version. Margin is only valid where it equals currency_key. Refers to dim_currency. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'cost_currency_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Channel, marketplace, order status and promo flag of the order. Refers to dim_order_profile. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'order_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The order''s public_id in sales.orders. Count distinct values for the number of orders. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'order_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The order item''s public_id in sales.order_items. Identifies the row: unique in the fact, checked by tests. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'order_item_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units sold. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity times unit price, before discount. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'gross_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Discount given: gross_amount minus net_amount. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'discount_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Line value after discount, before shipping and tax: order_items.line_total. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'net_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'This line''s share of the order shipping, in proportion to net_amount. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'allocated_shipping';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'This line''s share of the order tax, in proportion to net_amount. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'allocated_tax';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity times the unit cost of the product version valid on the order date, in cost_currency_key. NULL when the product is unknown. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'cost_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_sales_line',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
