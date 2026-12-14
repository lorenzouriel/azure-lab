-- Product returns and refunds requested against orders.
-- Updatable ledger table: changes are kept in sales.returns_history and are tamper-evident.
CREATE TABLE [sales].[returns]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_returns_public_id] DEFAULT NEWID(),
    [order_item_id]  INT               NOT NULL, -- 4 bytes
    [reason]         VARCHAR(30)       NOT NULL, -- ~13 bytes avg (30 bytes max)
    [quantity]       INT               NOT NULL, -- 4 bytes
    [return_status]  VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [requested_at]   DATETIME2(3)      NOT NULL, -- 7 bytes
    [refund_amount]  DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]       CHAR(3)           NOT NULL, -- 3 bytes
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_returns_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_returns_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_returns_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_returns] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_returns_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_returns_order_item_id] FOREIGN KEY ([order_item_id])
        REFERENCES [sales].[order_items] ([id]),
    CONSTRAINT [CK_returns_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_returns_quantity] CHECK ([quantity] > 0)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; sales.returns_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [sales].[returns_history]),
    LEDGER = ON (LEDGER_VIEW = [sales].[returns_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 13 + 4 + 8 + 7 + 9 + 3 + 1 + 7 + 7 = ~83 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~115 bytes
-- Plus row overhead (~14 bytes) = ~129 bytes per row
-- 1 million rows ≈ 123 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product returns and refunds requested against orders. Updatable ledger table: changes are kept in sales.returns_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the return, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order line being returned; its order, product and customer follow from it. Refers to sales.order_items.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'order_item_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Why it was returned, such as defective, wrong_item or changed_mind. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'reason';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Units returned; greater than zero. Not checked against the quantity ordered. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'quantity';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Return state: requested, approved, received, refunded or rejected. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'return_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the customer requested the return. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'requested_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Value to refund, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'refund_amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'returns',
    @level2type = N'Column', @level2name = N'updated_at';
GO
