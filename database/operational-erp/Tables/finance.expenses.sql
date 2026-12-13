-- Employee expense claims and their approval state.
CREATE TABLE [finance].[expenses]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [category]    VARCHAR(20)      NOT NULL, -- ~9 bytes avg (20 bytes max)
    [amount]      DECIMAL(9, 2)    NOT NULL, -- 5 bytes
    [currency]    CHAR(3)          NOT NULL, -- 3 bytes
    [department]  NVARCHAR(20)     NOT NULL, -- ~14 bytes avg (40 bytes max)
    [employee_id] INT              NOT NULL, --  4 bytes
    [approved_by] INT              NOT NULL, --  4 bytes
    [date]        DATE             NOT NULL, -- 3 bytes
    [description] NVARCHAR(60)     NOT NULL, -- ~32 bytes avg (120 bytes max)
    [status]      VARCHAR(10)      NOT NULL, -- ~8 bytes avg (10 bytes max)
    CONSTRAINT [PK_expenses] PRIMARY KEY ([date], [id]),
    CONSTRAINT [UQ_expenses_id] UNIQUE NONCLUSTERED ([id], [date]),
    CONSTRAINT [CK_expenses_category] CHECK ([category] IN (
        'travel', 'software', 'hardware', 'marketing', 'office_supplies',
        'consulting', 'training', 'meals', 'utilities', 'miscellaneous')),
    CONSTRAINT [CK_expenses_department] CHECK ([department] IN (
        'Engineering', 'Marketing', 'Sales', 'Finance', 'HR', 'Other')),
    CONSTRAINT [CK_expenses_status] CHECK ([status] IN ('approved', 'pending', 'rejected')),
    CONSTRAINT [CK_expenses_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_expenses_amount] CHECK ([amount] BETWEEN 10 AND 5000),
    CONSTRAINT [FK_expenses_employee_id] FOREIGN KEY ([employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [FK_expenses_approved_by] FOREIGN KEY ([approved_by])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 16 + 9 + 5 + 3 + 14 + 4 + 4 + 3 + 32 + 8 = ~98 bytes
-- Plus row overhead (~18 bytes) = ~116 bytes per row
-- 1 million rows ≈ 111 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee expense claims and their approval state.',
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
    @value = N'Employee who made the claim. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee recorded as approver. Refers to human_resources.employees.id (foreign key). Nothing prevents approving your own claim. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'approved_by';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar day of the expense. DATE.',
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
