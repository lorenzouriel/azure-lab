-- Customer master: people and companies that buy from RCD Corp. Contains personal data, masked for unprivileged users.
CREATE TABLE [master].[customers]
(
    [id]                INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_customers_public_id] DEFAULT NEWID(),
    [name]              NVARCHAR(100)     MASKED WITH (FUNCTION = 'partial(1, "***", 0)') NOT NULL, -- ~32 bytes avg (200 bytes max)
    [email]             NVARCHAR(120)     MASKED WITH (FUNCTION = 'email()') NOT NULL,              -- ~46 bytes avg (240 bytes max)
    [phone]             VARCHAR(30)       MASKED WITH (FUNCTION = 'default()') NOT NULL,            -- ~14 bytes avg (30 bytes max)
    [cpf_or_cnpj]       VARCHAR(18)       MASKED WITH (FUNCTION = 'partial(0, "***", 2)') NOT NULL, -- ~15 bytes avg (18 bytes max)
    [segment]           VARCHAR(10)       NOT NULL,                                                 -- ~3 bytes avg (10 bytes max)
    [country]           CHAR(2)           NOT NULL,                                                 -- 2 bytes
    [state]             NVARCHAR(60)      NOT NULL,                                                 -- ~16 bytes avg (120 bytes max)
    [city]              NVARCHAR(80)      NOT NULL,                                                 -- ~26 bytes avg (160 bytes max)
    [signed_up_on]      DATE              NOT NULL,                                                 -- 3 bytes
    [ltv_tier]          VARCHAR(10)       NOT NULL,                                                 -- ~6 bytes avg (10 bytes max)
    [preferred_channel] VARCHAR(20)       NOT NULL,                                                 -- ~7 bytes avg (20 bytes max)
    [loyalty_points]    INT               NOT NULL,                                                 -- 4 bytes
    [status]            TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_customers_status] DEFAULT 1,
    [created_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_customers_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_customers_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_customers] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_customers_public_id] UNIQUE ([public_id]),
    CONSTRAINT [CK_customers_loyalty_points] CHECK ([loyalty_points] >= 0)
);
-- Estimated row size: 4 + 16 + 32 + 46 + 14 + 15 + 3 + 2 + 16 + 26 + 3 + 6 + 7 + 4 + 1 + 7 + 7 = ~209 bytes
-- Plus row overhead (~29 bytes) = ~238 bytes per row
-- 1 million rows ≈ 227 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer master: people and companies that buy from RCD Corp. Contains personal data, masked for unprivileged users.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the customer, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Person or company name. Personal data, masked. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Contact email. Unique among records that are not deleted. Personal data, masked. NVARCHAR(120).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'email';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Contact phone number. Personal data, masked. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'phone';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Tax identifier: CPF for people or CNPJ for companies. Unique among records that are not deleted. Personal data, masked. VARCHAR(18).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'cpf_or_cnpj';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Commercial segment: B2B, B2C or VIP. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code, such as BR, MX, PT or US. CHAR(2).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'State or region of the customer. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'state';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'City of the customer. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'city';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the customer registered. DATE.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'signed_up_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lifetime value tier: bronze, silver, gold or platinum. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'ltv_tier';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Channel the customer prefers: web, mobile_app, in_store, marketplace or phone. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'preferred_channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Current loyalty point balance; never negative. INT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'loyalty_points';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'master',
    @level1type = N'Table',  @level1name = N'customers',
    @level2type = N'Column', @level2name = N'updated_at';
GO
