-- Order profile: junk dimension holding each combination of an order's
-- low-cardinality flags, so the sales fact carries one key instead of four
-- text columns.
-- Loaded on demand: the sales load inserts a combination the first time it
-- meets it. No public_id (not an ERP row) and no SCD (a combination never
-- changes).
-- marketplace is 'none' where the ERP has NULL: NULLs in a unique
-- combination break matching. promo_code is reduced to has_promo; the codes
-- themselves would multiply the combinations.
-- order_status is the status at the last reload of the order's month.
-- Unknown member: order_profile_key -1, text 'Unknown', has_promo 0.
CREATE TABLE [dw].[dim_order_profile]
(
    [order_profile_key] INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [channel]           VARCHAR(20)       NOT NULL, -- ~6 bytes avg (20 bytes max)
    [marketplace]       VARCHAR(30)       NOT NULL, -- ~6 bytes avg (30 bytes max)
    [order_status]      VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [has_promo]         BIT               NOT NULL, -- 1 byte
    [loaded_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_order_profile_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_order_profile] PRIMARY KEY CLUSTERED ([order_profile_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_order_profile_combination]
        UNIQUE ([channel], [marketplace], [order_status], [has_promo])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 6 + 6 + 9 + 1 + 7 = ~33 bytes
-- Plus row overhead (~13 bytes) = ~46 bytes per row
-- A few hundred combinations: a few pages
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order profile, a junk dimension: one row per combination of channel, marketplace, order_status and has_promo that occurs in sales.orders. Inserted on demand by the sales load. Unknown member at order_profile_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by fact_sales_line. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'order_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales channel of the order. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketplace the order came through. none where the ERP has NULL (not a marketplace order). VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'marketplace';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order status at the last reload of the order''s month. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'order_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the order used a promo code. The code itself is not kept. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'has_promo';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was inserted, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_order_profile',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
