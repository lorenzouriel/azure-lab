-- Customer invoices: the amount billed for an order, when it is due, and its billing status.
CREATE TABLE [finance].[invoices]
(
    [id]             UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_id]       UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [customer_id]    UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [amount]         DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [currency]       CHAR(3)          NOT NULL, -- 3 bytes
    [issued_at]      DATE             NOT NULL, -- 3 bytes
    [due_at]         DATE             NOT NULL, -- 3 bytes
    [status]         VARCHAR(20)      NOT NULL, -- ~4 bytes avg (20 bytes max)
    [payment_method] VARCHAR(20)      NOT NULL, -- ~7 bytes avg (20 bytes max)
    CONSTRAINT [PK_invoices] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_invoices_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [FK_invoices_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [CK_invoices_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_invoices_due_at] CHECK ([due_at] >= [issued_at])
);
-- Estimated row size: 16 + 16 + 16 + 9 + 3 + 3 + 3 + 4 + 7 = ~77 bytes
-- Plus row overhead (~14 bytes) = ~91 bytes per row
-- 1 million rows ≈ 87 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer invoices: the amount billed for an order, when it is due, and its billing status.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the invoice. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being billed. Refers to sales.orders.id (foreign key). An order can have more than one invoice. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'order_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer being billed. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'customer_id';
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
    @level2type = N'Column', @level2name = N'issued_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment due date; never before issued_at. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'due_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Billing state: draft, sent, paid, overdue or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Expected payment method: boleto, credit_card, pix or rcd_card. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'payment_method';
GO
