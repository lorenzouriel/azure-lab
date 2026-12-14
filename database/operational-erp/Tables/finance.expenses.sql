-- Employee expense claims and their approval state.
-- Updatable ledger table: changes are kept in finance.expenses_history and are tamper-evident.
CREATE TABLE [finance].[expenses]
(
    [id]               INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]        UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_expenses_public_id] DEFAULT NEWID(),
    [category]         VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [amount]           DECIMAL(9, 2)     NOT NULL, -- 5 bytes
    [currency]         CHAR(3)           NOT NULL, -- 3 bytes
    [department]       NVARCHAR(20)      NOT NULL, -- ~14 bytes avg (40 bytes max)
    [employee_id]      INT               NOT NULL, -- 4 bytes
    [approved_by_id]   INT               NOT NULL, -- 4 bytes
    [expense_on]       DATE              NOT NULL, -- 3 bytes
    [description]      NVARCHAR(60)      NOT NULL, -- ~32 bytes avg (120 bytes max)
    [expense_status]   VARCHAR(10)       NOT NULL, -- ~8 bytes avg (10 bytes max)
    [status]           TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_expenses_status] DEFAULT 1,
    [created_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_expenses_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_expenses_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_expenses] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_expenses_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_expenses_employee_id] FOREIGN KEY ([employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [FK_expenses_approved_by_id] FOREIGN KEY ([approved_by_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_expenses_category] CHECK ([category] IN (
        'travel', 'software', 'hardware', 'marketing', 'office_supplies',
        'consulting', 'training', 'meals', 'utilities', 'miscellaneous')),
    CONSTRAINT [CK_expenses_department] CHECK ([department] IN (
        'Engineering', 'Marketing', 'Sales', 'Finance', 'HR', 'Other')),
    CONSTRAINT [CK_expenses_expense_status] CHECK ([expense_status] IN ('approved', 'pending', 'rejected')),
    CONSTRAINT [CK_expenses_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_expenses_amount] CHECK ([amount] BETWEEN 10 AND 5000)
)
-- Updatable ledger table: every update and delete is kept in the history table
-- and can be verified for tampering; finance.expenses_ledger shows both.
-- It cannot be turned back into a normal table.
WITH (
    SYSTEM_VERSIONING = ON (HISTORY_TABLE = [finance].[expenses_history]),
    LEDGER = ON (LEDGER_VIEW = [finance].[expenses_ledger])
);
-- Estimated row size: 4 + 16 + 9 + 5 + 3 + 14 + 4 + 4 + 3 + 32 + 8 + 1 + 7 + 7 = ~117 bytes
-- Plus 4 ledger system columns (BIGINT, 8 bytes each) = ~149 bytes
-- Plus row overhead (~18 bytes) = ~167 bytes per row
-- 1 million rows ≈ 159 MB (uncompressed, indexes and history not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee expense claims and their approval state. Updatable ledger table: changes are kept in finance.expenses_history and are tamper-evident.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the claim, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'public_id';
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
    @level2type = N'Column', @level2name = N'approved_by_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar day of the expense. DATE.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'expense_on';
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
    @level2type = N'Column', @level2name = N'expense_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'finance',
    @level1type = N'Table',  @level1name = N'expenses',
    @level2type = N'Column', @level2name = N'updated_at';
GO
