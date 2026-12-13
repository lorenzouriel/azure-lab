-- RCD Cards issued to customers: who holds each card and whether it is usable.
CREATE TABLE [finance].[cards]
(
    [card_id]       CHAR(11)         MASKED WITH (FUNCTION = 'partial(0, "CARD-****", 2)') NOT NULL, -- 11 bytes
    [customer_id]   UNIQUEIDENTIFIER NOT NULL,                                                       -- 16 bytes
    [issued_at]     DATE             NOT NULL,                                                       -- 3 bytes
    [status]        VARCHAR(10)      NOT NULL,                                                       -- ~6 bytes avg (10 bytes max)
    CONSTRAINT [PK_cards] PRIMARY KEY CLUSTERED ([card_id]),
    -- Target of the composite key on rcd_card_transactions.
    CONSTRAINT [UQ_cards_card_customer] UNIQUE NONCLUSTERED ([card_id], [customer_id]),
    CONSTRAINT [FK_cards_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [CK_cards_status] CHECK ([status] IN ('active', 'blocked', 'cancelled')),
    CONSTRAINT [CK_cards_card_id] CHECK ([card_id] LIKE 'CARD-[0-9][0-9][0-9][0-9][0-9][0-9]')
);
-- Estimated row size: 11 + 16 + 3 + 6 = ~36 bytes
-- Plus row overhead (~11 bytes) = ~47 bytes per row
-- 1 million rows ≈ 45 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'RCD Cards issued to customers: who holds each card and whether it is usable.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card code, format CARD-NNNNNN, masked for unprivileged users; primary key. CHAR(11).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'card_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who holds the card. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the card was issued. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'issued_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card state: active, blocked or cancelled. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'status';
GO
