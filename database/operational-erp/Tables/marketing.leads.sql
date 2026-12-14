-- Sales leads: interest from a customer, its source and its outcome.
CREATE TABLE [marketing].[leads]
(
    [id]                  INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]           UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_leads_public_id] DEFAULT NEWID(),
    [customer_id]         INT               NOT NULL, -- 4 bytes
    [source]              VARCHAR(30)       NOT NULL, -- ~10 bytes avg (30 bytes max)
    [campaign_id]         INT               NULL,     -- 4 bytes
    [lead_status]         VARCHAR(20)       NOT NULL, -- ~4 bytes avg (20 bytes max)
    [score]               INT               NOT NULL, -- 4 bytes
    [captured_at]         DATETIME2(3)      NOT NULL, -- 7 bytes
    [owner_employee_id]   INT               NULL,     -- 4 bytes
    [status]              TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_leads_status] DEFAULT 1,
    [created_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_leads_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]          DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_leads_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_leads] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_leads_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_leads_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_leads_campaign_id] FOREIGN KEY ([campaign_id])
        REFERENCES [marketing].[campaigns] ([id]),
    CONSTRAINT [FK_leads_owner_employee_id] FOREIGN KEY ([owner_employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_leads_score] CHECK ([score] BETWEEN 0 AND 100)
);
-- Estimated row size: 4 + 16 + 4 + 10 + 4 + 4 + 4 + 7 + 4 + 1 + 7 + 7 = ~72 bytes
-- Plus row overhead (~14 bytes) = ~86 bytes per row
-- 1 million rows ≈ 82 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Sales leads: interest from a customer, its source and its outcome.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the lead, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer behind the lead. Refers to master.customers.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'customer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Where the lead came from, such as paid_search, referral or event. VARCHAR(30).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'source';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign that produced the lead. Refers to marketing.campaigns.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'campaign_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lead outcome, such as won or lost. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'lead_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Qualification score from 0 to 100. INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'score';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the lead came in. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'captured_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee working the lead. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'owner_employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change to the lead, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'updated_at';
GO
