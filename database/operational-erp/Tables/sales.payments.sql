-- Payments collected for orders. Generated data contains approved payments only.
-- Updatable ledger table: changes are kept in sales.payments_history and are tamper-evident.
CREATE TABLE [sales].[payments]
(
    [id]               INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]        UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_payments_public_id] DEFAULT NEWID(),
    [order_id]         INT               NOT NULL, -- 4 bytes
    [method]           VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [installments]     INT               NOT NULL, -- 4 bytes
    [payment_status]   VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [gateway]          VARCHAR(30)       NOT NULL, -- ~7 bytes avg (30 bytes max)
    [processing_fee]   DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [authorized_at]    DATETIME2(3)      NOT NULL, -- 7 bytes
    [currency]         CHAR(3)           NOT NULL, -- 3 bytes
    [status]           TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_payments_status] DEFAULT 1,
    [created_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_payments_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_payments_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_payments] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_payments_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_payments_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [CK_payments_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_payments_installments] CHECK ([installments] >= 1)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; sales.payments_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [sales].[payments_history]),
    LEDGER = ON (LEDGER_VIEW = [sales].[payments_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 8 + 4 + 8 + 7 + 9 + 7 + 3 + 1 + 7 + 7 = ~85 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~117 bytes
-- Plus row overhead (~16 bytes) = ~133 bytes per row
-- 1 million rows ≈ 127 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payments collected for orders. Generated data contains approved payments only. Updatable ledger table: changes are kept in sales.payments_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the payment, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order that was paid. Refers to sales.orders.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment method, such as pix, boleto, credit_card, paypal or rcd_card. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'method';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Number of installments; at least 1. INT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'installments';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Authorization state of the payment. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'payment_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment provider that processed it. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'gateway';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Fee charged by the provider. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'processing_fee';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the payment was authorized. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'authorized_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'updated_at';
GO
