-- Card dimension: one row per RCD Card issued to a customer.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept, so
-- card_status is the current status, also on past transactions. (The decline
-- rate uses each transaction's own status, held in the fact.)
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Excluded: card_code (masked personal data in the ERP) and the cardholder
-- (facts carry customer_key directly).
-- Unknown member: card_key -1, public_id all zeros, card_status 'unknown',
--                 issued_on 1900-01-01.
CREATE TABLE [dw].[dim_card]
(
    [card_key]    INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]   UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [card_status] VARCHAR(10)       NOT NULL, -- ~6 bytes avg (10 bytes max)
    [issued_on]   DATE              NOT NULL, -- 3 bytes
    [is_deleted]  BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_card_is_deleted] DEFAULT 0,
    [row_hash]    BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]   DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_card_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_card] PRIMARY KEY CLUSTERED ([card_key])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 16 + 6 + 3 + 1 + 32 + 7 = ~69 bytes
-- Plus row overhead (~14 bytes) = ~83 bytes per row
-- 1 million rows ≈ 79 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Card dimension, SCD Type 1: one row per RCD Card from finance.cards, overwritten on change. No card code. Business key is public_id. Unknown member at card_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'card_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the card in finance.cards. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Current card status: active, blocked or cancelled. unknown for the unknown member. Type 1: past transactions show the current status. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'card_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the card was issued. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'issued_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the card is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips cards that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_card',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
