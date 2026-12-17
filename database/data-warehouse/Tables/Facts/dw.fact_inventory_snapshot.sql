-- Grain: one row per product, warehouse and day: the stock at the end of the
-- day. Becomes one row per month end if daily is too large (ADR-0006).
-- Source: the running sum of signed_quantity in fact_stock_movement, added up
-- by product public_id, not product_key: a new product version must not
-- restart the balance.
-- A pair of product and warehouse gets rows from its first movement on, with
-- 0 when it has no stock, so days out of stock can be counted.
-- Semi-additive: sum across products and warehouses, never across dates.
-- on_hand_qty can be negative: the ERP has no opening balance and records
-- transfers only as leaving. Negative values are kept, not hidden.
-- on_hand_value uses the cost of the product version valid on the snapshot
-- date, in value_currency_key. NULL when the product is unknown.
-- No public_id: the row is calculated and has no single ERP source row.
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_inventory_snapshot]
(
    [snapshot_date_key]  INT            NOT NULL, -- 4 bytes
    [product_key]        INT            NOT NULL, -- 4 bytes
    [warehouse_key]      INT            NOT NULL, -- 4 bytes
    [value_currency_key] SMALLINT       NOT NULL, -- 2 bytes
    [on_hand_qty]        INT            NOT NULL, -- 4 bytes
    [on_hand_value]      DECIMAL(18, 2) NULL,     -- 9 bytes
    [loaded_at]          DATETIME2(3)   NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_inventory_snapshot_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_inventory_snapshot_snapshot_date_key] FOREIGN KEY ([snapshot_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_inventory_snapshot_product_key] FOREIGN KEY ([product_key])
        REFERENCES [dw].[dim_product] ([product_key]),
    CONSTRAINT [FK_fact_inventory_snapshot_warehouse_key] FOREIGN KEY ([warehouse_key])
        REFERENCES [dw].[dim_warehouse] ([warehouse_key]),
    CONSTRAINT [FK_fact_inventory_snapshot_value_currency_key] FOREIGN KEY ([value_currency_key])
        REFERENCES [dw].[dim_currency] ([currency_key])
);
-- Estimated row size: 4 + 4 + 4 + 2 + 4 + 9 + 7 = ~34 bytes
-- 1 million rows ≈ 32 MB before columnstore compression. No GUIDs, and the
-- values repeat from day to day, so it compresses well.
GO

ALTER TABLE [dw].[fact_inventory_snapshot] NOCHECK CONSTRAINT [FK_fact_inventory_snapshot_snapshot_date_key];
GO
ALTER TABLE [dw].[fact_inventory_snapshot] NOCHECK CONSTRAINT [FK_fact_inventory_snapshot_product_key];
GO
ALTER TABLE [dw].[fact_inventory_snapshot] NOCHECK CONSTRAINT [FK_fact_inventory_snapshot_warehouse_key];
GO
ALTER TABLE [dw].[fact_inventory_snapshot] NOCHECK CONSTRAINT [FK_fact_inventory_snapshot_value_currency_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Inventory snapshot fact. Grain: one row per product, warehouse and day, with the stock at the end of the day. Never sum it across dates.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Day the stock was measured, at the end of the day, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'snapshot_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product version valid on the snapshot date. Refers to dim_product. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'product_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse holding the stock. Refers to dim_warehouse. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'warehouse_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency of on_hand_value, from the product version. Never sum values across currencies. Refers to dim_currency. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'value_currency_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units in stock at the end of the day. Never sum it across dates. Can be negative: the ERP has no opening balance and records transfers only as leaving. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'on_hand_qty';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'on_hand_qty times the cost of the product version valid on the snapshot date, in value_currency_key. Never sum it across dates. NULL when the product is unknown. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'on_hand_value';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_inventory_snapshot',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
