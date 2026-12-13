-- marketing -- clustering and foreign-key support for the commerce tables.
CREATE NONCLUSTERED INDEX [IX_campaigns_owner_employee_id]
    ON [marketing].[campaigns] ([owner_employee_id]);
GO

CREATE CLUSTERED INDEX [CIX_leads]
    ON [marketing].[leads] ([created_at]);
GO

CREATE NONCLUSTERED INDEX [IX_leads_customer_id]
    ON [marketing].[leads] ([customer_id]);
GO

CREATE NONCLUSTERED INDEX [IX_leads_campaign_id]
    ON [marketing].[leads] ([campaign_id]);
GO

CREATE NONCLUSTERED INDEX [IX_leads_owner_employee_id]
    ON [marketing].[leads] ([owner_employee_id]);
GO
