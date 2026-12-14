-- Customer invoices: the amount billed for an order, when it is due, and its billing status.
-- Updatable ledger table: changes are kept in finance.invoices_history and are tamper-evident.
CREATE TABLE [finance].[invoices]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_invoices_public_id] DEFAULT NEWID(),
    [order_id]       INT               NOT NULL, -- 4 bytes
    [amount]         DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]       CHAR(3)           NOT NULL, -- 3 bytes
    [issued_on]      DATE              NOT NULL, -- 3 bytes
    [due_on]         DATE              NOT NULL, -- 3 bytes
    [invoice_status] VARCHAR(20)       NOT NULL, -- ~4 bytes avg (20 bytes max)
    [payment_method] VARCHAR(20)       NOT NULL, -- ~7 bytes avg (20 bytes max)
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_invoices_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_invoices_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_invoices_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_invoices] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_invoices_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_invoices_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [CK_invoices_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_invoices_due_on] CHECK ([due_on] >= [issued_on])
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; finance.invoices_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [finance].[invoices_history]),
    LEDGER = ON (LEDGER_VIEW = [finance].[invoices_ledger])
);
-- Estimated row size: 4 + 16 + 4 + 9 + 3 + 3 + 3 + 4 + 7 + 1 + 7 + 7 = ~68 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~100 bytes
-- Plus row overhead (~14 bytes) = ~114 bytes per row
-- 1 million rows ≈ 109 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer invoices: the amount billed for an order, when it is due, and its billing status. Updatable ledger table: changes are kept in finance.invoices_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the invoice, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being billed; its customer is the one billed. Refers to sales.orders.id (foreign key). An order can have more than one invoice. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Amount billed, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the invoice was issued. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'issued_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment due date; never before issued_on. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'due_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Billing state: draft, sent, paid, overdue or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'invoice_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Expected payment method: boleto, credit_card, pix or rcd_card. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'payment_method';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'updated_at';
GO
