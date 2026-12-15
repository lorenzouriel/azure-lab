-- Employee dimension: one row per version of each employee. Role-plays
-- operator, inspector, technician, approver, reviewer, agent and owner.
-- SCD: Type 2 on department, role, level, location, country and
--      manager_public_id.
--      Type 1 on employment_type, hired_on and is_deleted.
-- country is Type 2 with location: someone who moves country must keep the
-- old country on the old version.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Excluded: name, email, salary (personal data, OD17).
-- Unknown member: employee_key -1, public_id all zeros, text 'Unknown'
--                 (level 'UNK', as it is VARCHAR(5)), country 'ZZ',
--                 manager_public_id NULL, dates 1900-01-01.
CREATE TABLE [dw].[dim_employee]
(
    [employee_key]      INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [department]        NVARCHAR(30)      NOT NULL, -- ~20 bytes avg (60 bytes max)
    [role]              NVARCHAR(50)      NOT NULL, -- ~30 bytes avg (100 bytes max)
    [level]             VARCHAR(5)        NOT NULL, -- ~2 bytes avg (5 bytes max)
    [location]          NVARCHAR(40)      NOT NULL, -- ~20 bytes avg (80 bytes max)
    [country]           CHAR(2)           NOT NULL, -- 2 bytes
    [manager_public_id] UNIQUEIDENTIFIER  NULL,     -- 16 bytes
    [employment_type]   VARCHAR(20)       NOT NULL, -- ~9 bytes avg (20 bytes max)
    [hired_on]          DATE              NOT NULL, -- 3 bytes
    [is_deleted]        BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_employee_is_deleted] DEFAULT 0,
    [row_hash]          BINARY(32)        NOT NULL, -- 32 bytes
    [valid_from]        DATE              NOT NULL, -- 3 bytes
    [valid_to]          DATE              NOT NULL  -- 3 bytes
        CONSTRAINT [DF_dim_employee_valid_to] DEFAULT '9999-12-31',
    [is_current]        BIT               NOT NULL  -- packed with is_deleted
        CONSTRAINT [DF_dim_employee_is_current] DEFAULT 1,
    [loaded_at]         DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_employee_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_employee] PRIMARY KEY CLUSTERED ([employee_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_employee_valid_range] CHECK ([valid_to] >= [valid_from]),
    CONSTRAINT [CK_dim_employee_is_current] CHECK (
        ([is_current] = 1 AND [valid_to] =  '9999-12-31')
     OR ([is_current] = 0 AND [valid_to] <> '9999-12-31'))
);
-- Estimated row size: 4 + 16 + 20 + 30 + 2 + 20 + 2 + 16 + 9 + 3 + 1 + 32 + 3 + 3 + 7 = ~168 bytes
-- Plus row overhead (~23 bytes) = ~191 bytes per row
-- 100,000 rows (all versions) ≈ 18 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee dimension, SCD Type 2: one row per version of each employee from human_resources.employees. Role-plays operator, inspector, technician, approver, reviewer, agent and owner. Business key is public_id. No personal data. Unknown member at employee_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key of this version, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'employee_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the employee in human_resources.employees. Repeats across versions. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Department. Type 2: a change opens a new version. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'department';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Job role. Type 2. NVARCHAR(50).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'role';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Career level. Type 2. VARCHAR(5).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'level';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Work location. Type 2. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'location';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Two-letter country code of the work location. ZZ for the unknown member. Type 2, with location. CHAR(2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'country';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The manager''s public_id in human_resources.employees. NULL when the employee has no manager, which is different from unknown. An attribute, not a foreign key. Type 2. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'manager_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employment type, for example employee or contractor. Type 1. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'employment_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the employee was hired. Type 1. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'hired_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the employee is soft-deleted in the ERP (status = 0). The rows stay, because facts point at them. Type 1. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the Type 2 columns, so the load detects a change by comparing one value. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day this version applies. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'valid_from';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day this version applies. 9999-12-31 while it is current. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'valid_to';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for the current version of the employee, 0 for history. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'is_current';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_employee',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
