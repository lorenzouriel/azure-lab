-- Outbound shipments of customer orders from a warehouse.
-- Updatable ledger table: changes are kept in warehouse.shipments_history and are tamper-evident.
CREATE TABLE [warehouse].[shipments]
(
    [id]                  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]           UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_shipments_public_id] DEFAULT NEWID(),
    [order_id]            INT               NOT NULL, -- 4 bytes
    [warehouse_id]        INT               NOT NULL, -- 4 bytes
    [carrier]             VARCHAR(20)       NOT NULL, -- ~5 bytes avg (20 bytes max)
    [tracking_number]     VARCHAR(30)       NOT NULL, -- ~14 bytes avg (30 bytes max)
    [shipment_status]     VARCHAR(30)       NOT NULL, -- ~10 bytes avg (30 bytes max)
    [weight_kg]           DECIMAL(8, 2)     NOT NULL, -- 5 bytes
    [shipment_created_on] DATE              NOT NULL, -- 3 bytes
    [delivered_on]        DATE              NULL,     -- 3 bytes
    [status]              TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_shipments_status] DEFAULT 1,
    [created_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_shipments_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_shipments_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_shipments] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_shipments_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_shipments_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_shipments_warehouse_id] FOREIGN KEY ([warehouse_id])
        REFERENCES [master].[warehouses] ([id])
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; warehouse.shipments_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [warehouse].[shipments_history]),
    LEDGER = ON (LEDGER_VIEW = [warehouse].[shipments_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 4 + 5 + 14 + 10 + 5 + 3 + 3 + 1 + 7 + 7 = ~83 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~115 bytes
-- Plus row overhead (~16 bytes) = ~131 bytes per row
-- 1 million rows ≈ 125 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outbound shipments of customer orders from a warehouse. Updatable ledger table: changes are kept in warehouse.shipments_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the shipment, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being shipped. Refers to sales.orders.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse shipping it. Refers to master.warehouses.id (foreign key). INT.',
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
    @level2type = N'Column', @level2name = N'shipment_status';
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
    @value = N'Date the shipment was created in the warehouse. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'shipment_created_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivered; NULL if not delivered. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'delivered_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'shipments',
    @level2type = N'Column', @level2name = N'updated_at';
GO
