-- finance.expenses -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_expenses_employee_id]
    ON [finance].[expenses] ([employee_id], [expense_on]);
GO

CREATE NONCLUSTERED INDEX [IX_expenses_approved_by_id]
    ON [finance].[expenses] ([approved_by_id], [expense_status]);
GO
