-- Grain: one row per stock movement (warehouse.stock_movements).
-- Soft-deleted movements (status = 0) are not loaded.
-- Date: movement_date_key is the date of moved_at, the future partition key.
-- The product key is the version valid on the movement date.
-- signed_quantity follows the ERP: inbound and return are positive, every
-- other type is negative. Transfers are only ever negative and the ERP does
-- not record their destination; adjustments are only ever negative too.
-- extended_cost has no currency key: the ERP does not state its currency.
-- Not loaded: reason (free text).
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_stock_movement]
(
    [movement_date_key]        INT              NOT NULL, -- 4 bytes
    [product_key]              INT              NOT NULL, -- 4 bytes
    [warehouse_key]            INT              NOT NULL, -- 4 bytes
    [movement_type_key]        SMALLINT         NOT NULL, -- 2 bytes
    [stock_movement_public_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [quantity]                 INT              NOT NULL, -- 4 bytes
    [signed_quantity]          INT              NOT NULL, -- 4 bytes
    [extended_cost]            DECIMAL(18, 2)   NOT NULL, -- 9 bytes
    [loaded_at]                DATETIME2(3)     NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_stock_movement_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_stock_movement_movement_date_key] FOREIGN KEY ([movement_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_stock_movement_product_key] FOREIGN KEY ([product_key])
        REFERENCES [dw].[dim_product] ([product_key]),
    CONSTRAINT [FK_fact_stock_movement_warehouse_key] FOREIGN KEY ([warehouse_key])
        REFERENCES [dw].[dim_warehouse] ([warehouse_key]),
    CONSTRAINT [FK_fact_stock_movement_movement_type_key] FOREIGN KEY ([movement_type_key])
        REFERENCES [dw].[dim_movement_type] ([movement_type_key])
);
-- Estimated row size: 4 + 4 + 4 + 2 + 16 + 4 + 4 + 9 + 7 = ~54 bytes
-- 1 million rows ≈ 51 MB before columnstore compression. The GUID
-- (~16 bytes) barely compresses; the rest compresses well.
GO

ALTER TABLE [dw].[fact_stock_movement] NOCHECK CONSTRAINT [FK_fact_stock_movement_movement_date_key];
GO
ALTER TABLE [dw].[fact_stock_movement] NOCHECK CONSTRAINT [FK_fact_stock_movement_product_key];
GO
ALTER TABLE [dw].[fact_stock_movement] NOCHECK CONSTRAINT [FK_fact_stock_movement_warehouse_key];
GO
ALTER TABLE [dw].[fact_stock_movement] NOCHECK CONSTRAINT [FK_fact_stock_movement_movement_type_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Stock movement fact. Grain: one row per movement of stock in or out of a warehouse. Transfers are only recorded as leaving, so net stock across warehouses can be understated.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date of the movement, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'movement_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product version valid on the movement date. Refers to dim_product. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'product_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse where the movement happened. Refers to dim_warehouse. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'warehouse_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement and its direction. Refers to dim_movement_type. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'movement_type_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The movement''s public_id in warehouse.stock_movements. Identifies the row: unique in the fact, checked by tests. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'stock_movement_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units moved, always positive. Sum it for units handled, not for stock. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units with direction: positive for inbound and return, negative for every other type. Sum it for the net stock change. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'signed_quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity times the unit cost at the time of the movement, always positive. The ERP does not state the currency. DECIMAL(18,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'extended_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_stock_movement',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
