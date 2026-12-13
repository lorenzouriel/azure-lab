-- Supplier master: companies that RCD Corp buys from.
CREATE TABLE [master].[suppliers]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_suppliers_public_id] DEFAULT NEWID(),
    [name]           NVARCHAR(100)     NOT NULL, -- ~24 bytes avg (200 bytes max)
    [country]        CHAR(2)           NOT NULL, -- 2 bytes
    [rating]         DECIMAL(2, 1)     NOT NULL, -- 5 bytes
    [lead_time_days] INT               NOT NULL, -- 4 bytes
    [payment_terms]  VARCHAR(10)       NOT NULL, -- ~6 bytes avg (10 bytes max)
    [category]       VARCHAR(30)       NOT NULL, -- ~11 bytes avg (30 bytes max)
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_suppliers_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_suppliers_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_suppliers_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_suppliers] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_suppliers_public_id] UNIQUE ([public_id]),
    CONSTRAINT [CK_suppliers_rating] CHECK ([rating] BETWEEN 1 AND 5)
);
-- Estimated row size: 4 + 16 + 24 + 2 + 5 + 4 + 6 + 11 + 1 + 7 + 7 = ~87 bytes
-- Plus row overhead (~16 bytes) = ~103 bytes per row
-- 1 million rows ≈ 98 MB (uncompressed, indexes not included)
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
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the supplier, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'public_id';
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

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'suppliers',
    @level2type = N'Column', @level2name = N'updated_at';
GO
