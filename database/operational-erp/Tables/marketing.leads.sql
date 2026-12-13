-- Sales leads: interest from a customer, its source and its outcome.
CREATE TABLE [marketing].[leads]
(
    [id]                UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [customer_id]       UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [source]            VARCHAR(30)      NOT NULL, -- ~10 bytes avg (30 bytes max)
    [campaign_id]       UNIQUEIDENTIFIER NULL,     -- 16 bytes
    [status]            VARCHAR(20)      NOT NULL, -- ~4 bytes avg (20 bytes max)
    [score]             INT              NOT NULL, -- 4 bytes
    [created_at]        DATETIME2(3)     NOT NULL, -- 7 bytes
    [updated_at]        DATETIME2(3)     NOT NULL, -- 7 bytes
    [owner_employee_id] UNIQUEIDENTIFIER NULL,     -- 16 bytes
    CONSTRAINT [PK_leads] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [FK_leads_customer_id] FOREIGN KEY ([customer_id])
        REFERENCES [master].[customers] ([id]),
    CONSTRAINT [FK_leads_campaign_id] FOREIGN KEY ([campaign_id])
        REFERENCES [marketing].[campaigns] ([id]),
    CONSTRAINT [FK_leads_owner_employee_id] FOREIGN KEY ([owner_employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_leads_score] CHECK ([score] BETWEEN 0 AND 100)
);
-- Estimated row size: 16 + 16 + 10 + 16 + 4 + 4 + 7 + 7 + 16 = ~96 bytes
-- Plus row overhead (~14 bytes) = ~110 bytes per row
-- 1 million rows ≈ 105 MB (uncompressed, indexes not included)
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
    @value = N'Unique identifier of the lead. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer behind the lead. Refers to master.customers.id (foreign key). UNIQUEIDENTIFIER.',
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
    @value = N'Campaign that produced the lead. Refers to marketing.campaigns.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'campaign_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Lead outcome, such as won or lost. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'status';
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
    @value = N'Date and time the lead was created. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change to the lead. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'updated_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee working the lead. Refers to human_resources.employees.id (foreign key). UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'marketing',
    @level1type = N'Table',  @level1name = N'leads',
    @level2type = N'Column', @level2name = N'owner_employee_id';
GO
