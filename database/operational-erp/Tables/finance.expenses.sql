-- Employee expense claims and their approval state. Partitioned monthly on date. A row-level security policy by department exists but is disabled.
CREATE TABLE [finance].[expenses]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [category]    VARCHAR(20)      NOT NULL, -- ~9 bytes avg (20 bytes max)
    [amount]      DECIMAL(9, 2)    NOT NULL, -- 5 bytes
    [currency]    CHAR(3)          NOT NULL, -- 3 bytes
    [department]  NVARCHAR(20)     NOT NULL, -- ~14 bytes avg (40 bytes max)
    [employee_id] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [approved_by] UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [date]        DATE             NOT NULL, -- 3 bytes
    [description] NVARCHAR(60)     NOT NULL, -- ~32 bytes avg (120 bytes max)
    [status]      VARCHAR(10)      NOT NULL, -- ~8 bytes avg (10 bytes max)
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
-- Estimated row size: 16 + 9 + 5 + 3 + 14 + 16 + 16 + 3 + 32 + 8 = ~122 bytes
-- Plus row overhead (~18 bytes) = ~140 bytes per row
-- 1 million rows ≈ 134 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee expense claims and their approval state. Partitioned monthly on date. A row-level security policy by department exists but is disabled.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the claim. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Spending category: travel, software, hardware, marketing, office_supplies, consulting, training, meals, utilities or miscellaneous. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Claimed value, between 10 and 5000. DECIMAL(9, 2).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'amount';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code. Always BRL. CHAR(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Department charged: Engineering, Marketing, Sales, Finance, HR or Other. This shorter list does not match human_resources.employees.department. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'department';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee who made the claim. Refers to human_resources.employees.id; not enforced by a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee recorded as approver. Refers to human_resources.employees.id; not enforced. Nothing prevents approving your own claim. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'approved_by';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar day of the expense; partitioning key. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'date';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Free-text summary of the claim. Generated data holds placeholders only. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'description';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Approval state: approved, pending or rejected. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'status';
GO
