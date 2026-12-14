-- RCD Cards issued to customers: who holds each card and whether it is usable.
CREATE TABLE [finance].[cards]
(
    [id]            INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]     UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_cards_public_id] DEFAULT NEWID(),
    [card_code]     CHAR(11)          MASKED WITH (FUNCTION = 'partial(0, "CARD-****", 2)') NOT NULL, -- 11 bytes
    [customer_id]   INT               NOT NULL, -- 4 bytes
    [issued_on]     DATE              NOT NULL, -- 3 bytes
    [card_status]   VARCHAR(10)       NOT NULL, -- ~6 bytes avg (10 bytes max)
    [status]        TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_cards_status] DEFAULT 1,
    [created_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_cards_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_cards_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_cards] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_cards_public_id] UNIQUE ([public_id]),
    CONSTRAINT [UQ_cards_card_code] UNIQUE ([card_code]),
    CONSTRAINT [FK_cards_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [CK_cards_card_status] CHECK ([card_status] IN ('active', 'blocked', 'cancelled')),
    CONSTRAINT [CK_cards_card_code] CHECK ([card_code] LIKE 'CARD-[0-9][0-9][0-9][0-9][0-9][0-9]')
);
-- Estimated row size: 4 + 16 + 11 + 4 + 3 + 6 + 1 + 7 + 7 = ~59 bytes
-- Plus row overhead (~12 bytes) = ~71 bytes per row
-- 1 million rows ≈ 68 MB (uncompressed, indexes not included)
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
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the card, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business code of the card, format CARD-NNNNNN, masked for unprivileged users. Unique. CHAR(11).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'card_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer who holds the card. Refers to master.customers.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the card was issued. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'issued_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card state: active, blocked or cancelled. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'card_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'cards',
    @level2type = N'Column', @level2name = N'updated_at';
GO
