-- marketing.campaigns -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_campaigns_owner_employee_id]
    ON [marketing].[campaigns] ([owner_employee_id]);
GO
