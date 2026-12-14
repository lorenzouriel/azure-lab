-- Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database.
-- Updatable ledger table: changes are kept in warehouse.stock_movements_history and are tamper-evident.
CREATE TABLE [warehouse].[stock_movements]
(
    [id]               INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]        UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_stock_movements_public_id] DEFAULT NEWID(),
    [product_id]       INT               NOT NULL, -- 4 bytes
    [warehouse_id]     INT               NOT NULL, -- 4 bytes
    [movement_type]    VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [quantity]         INT               NOT NULL, -- 4 bytes
    [unit_cost]        DECIMAL(9, 2)     NOT NULL, -- 5 bytes
    [reason]           NVARCHAR(60)      NOT NULL, -- ~34 bytes avg (120 bytes max)
    [moved_at]         DATETIME2(3)      NOT NULL, -- 7 bytes
    [signed_quantity]  AS CASE [movement_type]
                             WHEN 'inbound'  THEN  [quantity]
                             WHEN 'return'   THEN  [quantity]
                             ELSE -[quantity]
                         END PERSISTED NOT NULL, -- computed, stored, 4 bytes
    [extended_cost]    AS CAST([quantity] * [unit_cost] AS DECIMAL(19, 2)) PERSISTED NOT NULL, -- computed, stored, 9 bytes
    [status]           TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_stock_movements_status] DEFAULT 1,
    [created_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_stock_movements_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_stock_movements_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_stock_movements] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [UQ_stock_movements_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_stock_movements_product_id] FOREIGN KEY ([product_id])
        REFERENCES [master].[products] ([id]),
    CONSTRAINT [FK_stock_movements_warehouse_id] FOREIGN KEY ([warehouse_id])
        REFERENCES [master].[warehouses] ([id]),
    CONSTRAINT [CK_stock_movements_type] CHECK ([movement_type] IN (
        'inbound', 'outbound', 'transfer', 'adjustment', 'return', 'damage_write_off')),
    CONSTRAINT [CK_stock_movements_quantity] CHECK ([quantity] > 0),
    CONSTRAINT [CK_stock_movements_unit_cost] CHECK ([unit_cost] > 0)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; warehouse.stock_movements_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [warehouse].[stock_movements_history]),
    LEDGER = ON (LEDGER_VIEW = [warehouse].[stock_movements_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 4 + 8 + 4 + 5 + 34 + 7 + 4 + 9 + 1 + 7 + 7 = ~114 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~146 bytes
-- Plus row overhead (~14 bytes) = ~160 bytes per row
-- 1 million rows ≈ 153 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Ledger of every physical movement of stock in and out of a warehouse. It does not reconcile with inventory snapshots kept outside this database. Updatable ledger table: changes are kept in warehouse.stock_movements_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the movement, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product moved. Refers to master.products.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'product_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Warehouse where the movement happened. Refers to master.warehouses.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'warehouse_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement: inbound, outbound, transfer, adjustment, return or damage_write_off. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'movement_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units moved. Always positive; use signed_quantity for stock arithmetic. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Cost of one unit at the time of the movement. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'unit_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text reason. Generated data holds placeholders only. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the movement. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'moved_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Quantity with direction: positive for inbound and return, negative for every other type. Sum it to get net stock. Computed and stored. INT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'signed_quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Total cost of the movement, quantity times unit_cost. Computed and stored. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'extended_cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'warehouse',
    @level1type = N'Table',  @level1name = N'stock_movements',
    @level2type = N'Column', @level2name = N'updated_at';
GO
