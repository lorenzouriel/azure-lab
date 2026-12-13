-- Payments collected for orders. Generated data contains approved payments only.
CREATE TABLE [sales].[payments]
(
    [id]             UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [order_id]       UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [method]         VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    [installments]   INT              NOT NULL, -- 4 bytes
    [status]         VARCHAR(20)      NOT NULL, -- ~8 bytes avg (20 bytes max)
    [gateway]        VARCHAR(30)      NOT NULL, -- ~7 bytes avg (30 bytes max)
    [processing_fee] DECIMAL(19, 2)   NOT NULL, -- 9 bytes
    [authorized_at]  DATETIME2(3)     NOT NULL, -- 7 bytes
    [currency]       CHAR(3)          NOT NULL, -- 3 bytes
    CONSTRAINT [PK_payments] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_payments_order_id] FOREIGN KEY ([order_id])
        REFERENCES [sales].[orders] ([id]),
    CONSTRAINT [CK_payments_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_payments_installments] CHECK ([installments] >= 1)
);
-- Estimated row size: 16 + 16 + 8 + 4 + 8 + 7 + 9 + 7 + 3 = ~78 bytes
-- Plus row overhead (~16 bytes) = ~94 bytes per row
-- 1 million rows ≈ 90 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Payments collected for orders. Generated data contains approved payments only.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the payment. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'sales',
    @level1type = N'Table',  @level1name = N'payments',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Order that was paid. Refers to sales.orders.id (foreign key). UNIQUEIDENTIFIER.',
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
    @level2type = N'Column', @level2name = N'status';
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
