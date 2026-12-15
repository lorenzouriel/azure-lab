-- Customer invoices: the amount billed for an order, when it is due, and its billing status.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- A row is also left out when its order is soft deleted.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[invoices]
WITH SCHEMABINDING
AS
SELECT
    i.[public_id],
    o.[public_id] AS [order_public_id],
    i.[amount],
    i.[currency],
    i.[issued_on],
    i.[due_on],
    i.[invoice_status],
    i.[payment_method],
    i.[created_at],
    i.[updated_at]
FROM [finance].[invoices] AS i
INNER JOIN [sales].[orders] AS o ON o.[id] = i.[order_id]
WHERE i.[status] <> 0
  AND o.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer invoices: the amount billed for an order, when it is due, and its billing status. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the invoice. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order being billed; its customer is the one billed. An order can have more than one invoice. Public identifier from sales.orders.public_id. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'order_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Amount billed, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the invoice was issued. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'issued_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payment due date; never before issued_on. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'due_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Billing state: draft, sent, paid, overdue or cancelled. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'invoice_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Expected payment method: boleto, credit_card, pix or rcd_card. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'payment_method';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'invoices',
    @level2type = N'Column', @level2name = N'updated_at';
GO
