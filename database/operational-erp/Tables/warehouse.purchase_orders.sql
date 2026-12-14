-- Purchase orders placed with suppliers to restock a warehouse.
-- Updatable ledger table: changes are kept in warehouse.purchase_orders_history and are tamper-evident.
CREATE TABLE [warehouse].[purchase_orders]
(
    [id]                    INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]             UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_purchase_orders_public_id] DEFAULT NEWID(),
    [supplier_id]           INT               NOT NULL, -- 4 bytes
    [warehouse_id]          INT               NOT NULL, -- 4 bytes
    [purchase_order_status] VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [total_amount]          DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]              CHAR(3)           NOT NULL, -- 3 bytes
    [ordered_on]            DATE              NOT NULL, -- 3 bytes
    [expected_on]           DATE              NOT NULL, -- 3 bytes
    [received_on]           DATE              NULL,     -- 3 bytes
    [notes]                 NVARCHAR(MAX)     NULL,     -- ~0 bytes avg (MAX)
    [status]                TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_purchase_orders_status] DEFAULT 1,
    [created_at]            DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_purchase_orders_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]            DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_purchase_orders_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_purchase_orders] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_purchase_orders_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_purchase_orders_supplier_id] FOREIGN KEY ([supplier_id])
        REFERENCES [master].[suppliers] ([id]),
    CONSTRAINT [FK_purchase_orders_warehouse_id] FOREIGN KEY ([warehouse_id])
        REFERENCES [master].[warehouses] ([id]),
    CONSTRAINT [CK_purchase_orders_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD'))
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; warehouse.purchase_orders_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [warehouse].[purchase_orders_history]),
    LEDGER = ON (LEDGER_VIEW = [warehouse].[purchase_orders_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 4 + 8 + 9 + 3 + 3 + 3 + 3 + 0 + 1 + 7 + 7 = ~72 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~104 bytes
-- Plus row overhead (~14 bytes) = ~118 bytes per row
-- 1 million rows ≈ 113 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Purchase orders placed with suppliers to restock a warehouse. Updatable ledger table: changes are kept in warehouse.purchase_orders_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the purchase order, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier ordered from. Refers to master.suppliers.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'supplier_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse receiving the goods. Refers to master.warehouses.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'warehouse_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order state: draft, submitted, approved, shipped, received or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'purchase_order_status';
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
    @level2type = N'Column', @level2name = N'ordered_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date delivery is expected. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'expected_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date goods arrived; NULL until received. DATE.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'received_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text notes. NVARCHAR(MAX).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'notes';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'purchase_orders',
    @level2type = N'Column', @level2name = N'updated_at';
GO
