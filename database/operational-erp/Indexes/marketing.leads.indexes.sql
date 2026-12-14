-- marketing.leads -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_leads_customer_id]
    ON [marketing].[leads] ([customer_id], [captured_at]);
GO

CREATE NONCLUSTERED INDEX [IX_leads_campaign_id]
    ON [marketing].[leads] ([campaign_id], [lead_status]);
GO

CREATE NONCLUSTERED INDEX [IX_leads_owner_employee_id]
    ON [marketing].[leads] ([owner_employee_id], [lead_status]);
GO
