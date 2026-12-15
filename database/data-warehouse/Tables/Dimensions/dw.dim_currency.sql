-- Currency dimension: the four currencies the ERP accepts. Seeded by the
-- post-deployment script. The load maps the ERP's currency column to this
-- table by currency_code.
-- SCD: Type 1.
-- Unknown member: currency_key -1, currency_code 'XXX' (ISO 4217 "no currency").
CREATE TABLE [dw].[dim_currency]
(
    [currency_key]  SMALLINT IDENTITY(1,1) NOT NULL, -- 2 bytes
    [currency_code] CHAR(3)                NOT NULL, -- 3 bytes
    [name]          NVARCHAR(30)           NOT NULL, -- ~24 bytes avg (60 bytes max)
    [loaded_at]     DATETIME2(3)           NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_currency_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_currency] PRIMARY KEY CLUSTERED ([currency_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_currency_currency_code] UNIQUE ([currency_code])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 2 + 3 + 24 + 7 = ~36 bytes
-- Plus row overhead (~11 bytes) = ~47 bytes per row
-- 5 rows: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency dimension: BRL, MXN, EUR and USD, seeded by the post-deployment script. The load maps the ERP currency column here by currency_code. Unknown member at currency_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_currency';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_currency',
    @level2type = N'Column', @level2name = N'currency_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO 4217 currency code: BRL, MXN, EUR or USD. XXX for the unknown member. CHAR(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_currency',
    @level2type = N'Column', @level2name = N'currency_code';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Currency name in English, for example Brazilian real. Unknown for the unknown member. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_currency',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_currency',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
