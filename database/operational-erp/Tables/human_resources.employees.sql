-- Employee master: staff and contractors, with their reporting line. Contains personal data, masked for unprivileged users.
CREATE TABLE [human_resources].[employees]
(
    [id]              INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]       UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_employees_public_id] DEFAULT NEWID(),
    [name]            NVARCHAR(100)    MASKED WITH (FUNCTION = 'partial(1, "***", 0)') NOT NULL, -- ~33 bytes avg (200 bytes max)
    [email]           NVARCHAR(120)    MASKED WITH (FUNCTION = 'email()') NOT NULL,              -- ~45 bytes avg (240 bytes max)
    [department]      NVARCHAR(30)     NOT NULL,                                                 -- ~18 bytes avg (60 bytes max)
    [role]            NVARCHAR(50)     NOT NULL,                                                 -- ~37 bytes avg (100 bytes max)
    [manager_id]      INT              NULL,                                                     --  4 bytes
    [hire_date]       DATE             NOT NULL,                                                 -- 3 bytes
    [salary]          DECIMAL(19, 2)   MASKED WITH (FUNCTION = 'default()') NOT NULL,            -- 9 bytes
    [location]        NVARCHAR(40)     NOT NULL,                                                 -- ~23 bytes avg (80 bytes max)
    [employment_type] VARCHAR(20)      NOT NULL,                                                 -- ~9 bytes avg (20 bytes max)
    [level]           VARCHAR(5)       NOT NULL,                                                 -- ~3 bytes avg (5 bytes max)
    [country]         CHAR(2)          NOT NULL,                                                 -- 2 bytes
    [status]          TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_employees_status] DEFAULT 1,
    [created_at]      DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_employees_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]      DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_employees_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_employees] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_employees_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_employees_manager_id] FOREIGN KEY ([manager_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 4 + 16 + 33 + 45 + 18 + 37 + 4 + 3 + 9 + 23 + 9 + 3 + 2 + 1 + 7 + 7 = ~221 bytes
-- Plus row overhead (~24 bytes) = ~245 bytes per row
-- 1 million rows ≈ 234 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee master: staff and contractors, with their reporting line. Contains personal data, masked for unprivileged users.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the employee, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Full name. Personal data, masked. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Work email. Unique among records that are not deleted. Personal data, masked. NVARCHAR(120).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'email';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Department the employee belongs to. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'department';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Job title. NVARCHAR(50).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'role';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Direct manager. Refers to human_resources.employees.id (foreign key); NULL at the top of the hierarchy. INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'manager_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the employee was hired. DATE.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'hire_date';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Salary amount, masked. The table does not record its currency or pay period. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'salary';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Work location. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Contract type: full_time, part_time or contractor. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'employment_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Seniority level code. VARCHAR(5).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'level';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code of employment. CHAR(2).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'employees',
    @level2type = N'Column', @level2name = N'updated_at';
GO
