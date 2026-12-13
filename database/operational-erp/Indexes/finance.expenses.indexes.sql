-- finance.expenses -- claimant lookups and the row-level-security access
-- path.
CREATE NONCLUSTERED INDEX [IX_expenses_employee_id]
    ON [finance].[expenses] ([employee_id], [date])
    INCLUDE ([amount], [category], [status])
    ON [ps_month_date] ([date]);
GO

CREATE NONCLUSTERED INDEX [IX_expenses_approved_by]
    ON [finance].[expenses] ([approved_by], [date])
    ON [ps_month_date] ([date]);
GO

CREATE NONCLUSTERED INDEX [IX_expenses_department]
    ON [finance].[expenses] ([department], [status])
    INCLUDE ([amount])
    ON [ps_month_date] ([date]);
GO
