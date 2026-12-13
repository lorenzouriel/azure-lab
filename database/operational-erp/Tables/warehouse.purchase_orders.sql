-- Purchase orders placed with suppliers to restock a warehouse.
CREATE TABLE [warehouse].[purchase_orders]
(
    [id]           UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [supplier_id]  UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [warehouse_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [status]       VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    [total_amount] DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]     CHAR(3)          NOT NULL, -- 3 bytes
    [ordered_at]   DATE             NOT NULL, -- 3 bytes
    [expected_at]  DATE             NOT NULL, -- 3 bytes
    [received_at]  DATE             NULL,     -- 3 bytes
    [notes]        NVARCHAR(MAX)    NULL,     -- ~0 bytes avg (MAX)
    CONSTRAINT [PK_purchase_orders] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_purchase_orders_supplier_id] FOREIGN KEY ([supplier_id])
        REFERENCES [master].[suppliers] ([id]),
    CONSTRAINT [FK_purchase_orders_warehouse_id] FOREIGN KEY ([warehouse_id])
        REFERENCES [master].[warehouses] ([id]),
    CONSTRAINT [CK_purchase_orders_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD'))
);
-- Estimated row size: 16 + 16 + 16 + 8 + 9 + 3 + 3 + 3 + 3 = ~77 bytes
-- Plus row overhead (~14 bytes) = ~91 bytes per row
-- 1 million rows ≈ 87 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchase orders placed with suppliers to restock a warehouse.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the purchase order. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier ordered from. Refers to master.suppliers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'supplier_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse receiving the goods. Refers to master.warehouses.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'warehouse_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order state: draft, submitted, approved, shipped, received or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Total value of the order. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'total_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the order was placed. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'ordered_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivery is expected. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'expected_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date goods arrived; NULL until received. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'received_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text notes. NVARCHAR(MAX).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'notes';
GO
