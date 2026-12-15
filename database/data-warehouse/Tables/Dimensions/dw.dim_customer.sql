-- Customer dimension: one row per version of each customer.
-- SCD: Type 2 on segment, ltv_tier, country, state, city and preferred_channel.
--      Type 1 on signed_up_on and is_deleted.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Excluded: name, email, phone, cpf_or_cnpj (personal data, OD17) and
--           loyalty_points (changes on nearly every purchase).
-- Unknown member: customer_key -1, public_id all zeros, text 'Unknown',
--                 country 'ZZ', dates 1900-01-01.
CREATE TABLE [dw].[dim_customer]
(
    [customer_key]      INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [segment]           VARCHAR(10)       NOT NULL, -- ~3 bytes avg (10 bytes max)
    [ltv_tier]          VARCHAR(10)       NOT NULL, -- ~6 bytes avg (10 bytes max)
    [country]           CHAR(2)           NOT NULL, -- 2 bytes
    [state]             NVARCHAR(60)      NOT NULL, -- ~16 bytes avg (120 bytes max)
    [city]              NVARCHAR(80)      NOT NULL, -- ~26 bytes avg (160 bytes max)
    [preferred_channel] VARCHAR(20)       NOT NULL, -- ~7 bytes avg (20 bytes max)
    [signed_up_on]      DATE              NOT NULL, -- 3 bytes
    [is_deleted]        BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_customer_is_deleted] DEFAULT 0,
    [row_hash]          BINARY(32)        NOT NULL, -- 32 bytes
    [valid_from]        DATE              NOT NULL, -- 3 bytes
    [valid_to]          DATE              NOT NULL  -- 3 bytes
        CONSTRAINT [DF_dim_customer_valid_to] DEFAULT '9999-12-31',
    [is_current]        BIT               NOT NULL  -- packed with is_deleted
        CONSTRAINT [DF_dim_customer_is_current] DEFAULT 1,
    [loaded_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_customer_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_customer] PRIMARY KEY CLUSTERED ([customer_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_customer_valid_range] CHECK ([valid_to] >= [valid_from]),
    CONSTRAINT [CK_dim_customer_is_current] CHECK (
        ([is_current] = 1 AND [valid_to] =  '9999-12-31')
     OR ([is_current] = 0 AND [valid_to] <> '9999-12-31'))
);
-- Estimated row size: 4 + 16 + 3 + 6 + 2 + 16 + 26 + 7 + 3 + 1 + 32 + 3 + 3 + 7 = ~129 bytes
-- Plus row overhead (~21 bytes) = ~150 bytes per row
-- 1 million rows (all versions) ≈ 143 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer dimension, SCD Type 2: one row per version of each customer from master.customers. Business key is public_id. No personal data. Unknown member at customer_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key of this version, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'customer_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the customer in master.customers. Repeats across versions. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer segment. Type 2: a change opens a new version. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lifetime-value tier. Type 2. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'ltv_tier';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code. ZZ for the unknown member. Type 2. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or province. Type 2. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'state';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City. Type 2. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Channel the customer prefers to buy through. Type 2. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'preferred_channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the customer signed up. Type 1: a change is a correction and overwrites every version. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'signed_up_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the customer is soft-deleted in the ERP (status = 0). The rows stay, because facts point at them. Type 1. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the Type 2 columns, so the load detects a change by comparing one value. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day this version applies. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'valid_from';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day this version applies. 9999-12-31 while it is current. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'valid_to';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for the current version of the customer, 0 for history. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'is_current';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_customer',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
