-- Marketing campaigns with their period, budget and spend.
CREATE TABLE [marketing].[campaigns]
(
    [id]                  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]           UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_campaigns_public_id] DEFAULT NEWID(),
    [name]                NVARCHAR(100)     NOT NULL, -- ~46 bytes avg (200 bytes max)
    [type]                VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [channel]             VARCHAR(20)       NOT NULL, -- ~7 bytes avg (20 bytes max)
    [starts_on]           DATE              NOT NULL, -- 3 bytes
    [ends_on]             DATE              NOT NULL, -- 3 bytes
    [budget]              DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [actual_spend]        DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]            CHAR(3)           NOT NULL, -- 3 bytes
    [target_segment]      VARCHAR(20)       NOT NULL, -- ~4 bytes avg (20 bytes max)
    [campaign_status]     VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [owner_employee_id]   INT               NULL,     -- 4 bytes
    [status]              TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_campaigns_status] DEFAULT 1,
    [created_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_campaigns_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_campaigns_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_campaigns] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_campaigns_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_campaigns_owner_employee_id] FOREIGN KEY ([owner_employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_campaigns_currency] CHECK ([currency] IN ('BRL', 'MXN', 'EUR', 'USD')),
    CONSTRAINT [CK_campaigns_ends_on] CHECK ([ends_on] >= [starts_on])
);
-- Estimated row size: 4 + 16 + 46 + 8 + 7 + 3 + 3 + 9 + 9 + 3 + 4 + 9 + 4 + 1 + 7 + 7 = ~140 bytes
-- Plus row overhead (~20 bytes) = ~160 bytes per row
-- 1 million rows ≈ 153 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketing campaigns with their period, budget and spend.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the campaign, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign format, such as email, display, search_sem or influencer. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Platform used, such as email, google, instagram or tiktok. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day of the campaign. DATE.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'starts_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day of the campaign; never before starts_on. DATE.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'ends_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Planned spend. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'budget';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Money actually spent; can exceed budget. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'actual_spend';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Audience: B2B, B2C, VIP, new_customers or all. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'target_segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign state. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'campaign_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee responsible. Refers to human_resources.employees.id (foreign key). Empty in generated data. INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'owner_employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'campaigns',
    @level2type = N'Column', @level2name = N'updated_at';
GO
