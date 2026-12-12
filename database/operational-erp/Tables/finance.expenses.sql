-- Employee expense claims with an approval workflow.
CREATE TABLE [finance].[expenses]
(
    [id]          UNIQUEIDENTIFIER NOT NULL,
    [category]    VARCHAR(20)      NOT NULL,
    [amount]      DECIMAL(9, 2)    NOT NULL,
    [currency]    CHAR(3)          NOT NULL,
    [department]  NVARCHAR(20)     NOT NULL,
    [employee_id] UNIQUEIDENTIFIER NOT NULL,
    [approved_by] UNIQUEIDENTIFIER NOT NULL,
    [date]        DATE             NOT NULL,
    [description] NVARCHAR(60)     NOT NULL,
    [status]      VARCHAR(10)      NOT NULL,
    CONSTRAINT [PK_expenses] PRIMARY KEY CLUSTERED ([date], [id])
        ON [ps_month_date] ([date]),
    CONSTRAINT [UQ_expenses_id] UNIQUE NONCLUSTERED ([id], [date])
        ON [ps_month_date] ([date]),
    CONSTRAINT [CK_expenses_category] CHECK ([category] IN (
        'travel', 'software', 'hardware', 'marketing', 'office_supplies',
        'consulting', 'training', 'meals', 'utilities', 'miscellaneous')),
    CONSTRAINT [CK_expenses_department] CHECK ([department] IN (
        'Engineering', 'Marketing', 'Sales', 'Finance', 'HR', 'Other')),
    CONSTRAINT [CK_expenses_status] CHECK ([status] IN ('approved', 'pending', 'rejected')),
    CONSTRAINT [CK_expenses_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_expenses_amount] CHECK ([amount] BETWEEN 10 AND 5000)
);
GO
