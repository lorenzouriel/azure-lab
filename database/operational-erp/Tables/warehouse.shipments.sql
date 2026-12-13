-- Outbound shipments of customer orders from a warehouse.
CREATE TABLE [warehouse].[shipments]
(
    [id]              UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_id]        UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [warehouse_id]    UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [carrier]         VARCHAR(20)      NOT NULL, -- ~5 bytes avg (20 bytes max)
    [tracking_number] VARCHAR(30)      NOT NULL, -- ~14 bytes avg (30 bytes max)
    [status]          VARCHAR(30)      NOT NULL, -- ~10 bytes avg (30 bytes max)
    [weight_kg]       DECIMAL(8, 2)    NOT NULL, -- 5 bytes
    [created_at]      DATE             NOT NULL, -- 3 bytes
    [delivered_at]    DATE             NULL,     -- 3 bytes
    CONSTRAINT [PK_shipments] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_shipments_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_shipments_warehouse_id] FOREIGN KEY ([warehouse_id])
        REFERENCES [master].[warehouses] ([id])
);
-- Estimated row size: 16 + 16 + 16 + 5 + 14 + 10 + 5 + 3 + 3 = ~88 bytes
-- Plus row overhead (~16 bytes) = ~104 bytes per row
-- 1 million rows ≈ 99 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outbound shipments of customer orders from a warehouse.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the shipment. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being shipped. Refers to sales.orders.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse shipping it. Refers to master.warehouses.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'warehouse_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Delivery company, such as Correios, Loggi or DHL. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'carrier';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Carrier tracking code. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'tracking_number';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Delivery state, such as delivered, returned_to_sender or cancelled. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Parcel weight in kilograms. DECIMAL(8, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'weight_kg';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the shipment was created. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivered; NULL if not delivered. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'delivered_at';
GO
