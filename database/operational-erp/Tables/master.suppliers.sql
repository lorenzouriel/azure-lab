-- Supplier master: companies that RCD Corp buys from.
CREATE TABLE [master].[suppliers]
(
    [id]             UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [name]           NVARCHAR(100)    NOT NULL, -- ~24 bytes avg (200 bytes max)
    [country]        CHAR(2)          NOT NULL, -- 2 bytes
    [rating]         DECIMAL(2, 1)    NOT NULL, -- 5 bytes
    [lead_time_days] INT              NOT NULL, -- 4 bytes
    [payment_terms]  VARCHAR(10)      NOT NULL, -- ~6 bytes avg (10 bytes max)
    [category]       VARCHAR(30)      NOT NULL, -- ~11 bytes avg (30 bytes max)
    CONSTRAINT [PK_suppliers] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [CK_suppliers_rating] CHECK ([rating] BETWEEN 1 AND 5)
);
-- Estimated row size: 16 + 24 + 2 + 5 + 4 + 6 + 11 = ~68 bytes
-- Plus row overhead (~15 bytes) = ~83 bytes per row
-- 1 million rows ≈ 79 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier master: companies that RCD Corp buys from.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the supplier. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier company name. Not unique. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code of the supplier. CHAR(2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier rating from 1 to 5. DECIMAL(2, 1).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'rating';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Expected days between ordering and delivery. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'lead_time_days';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Agreed terms: net_30, net_60, net_90 or prepaid. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'payment_terms';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'What the supplier provides, such as electronics, components, packaging or logistics. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'category';
GO
