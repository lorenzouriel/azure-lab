-- Grain: one row per employee per weekday (human_resources.attendance).
-- Weekends have no rows; holidays appear as a status.
-- Soft-deleted records (status = 0) are not loaded.
-- Date: work_date_key is worked_on, the future partition key. The ERP stores
-- it as a DATE, so no time zone applies.
-- The employee key is the version valid on the work date.
-- is_worked copies counts_as_worked from dim_attendance_status: 1 for
-- present, late and remote. It is TINYINT because SUM does not accept BIT.
-- An absence rate leaves holidays out of its denominator.
-- sick_leave is health data about an employee: reporting views must not show
-- it per person.
-- Not loaded: check_in, check_out and clocked_hours. The ERP says to use
-- hours_worked for durations, and clocked_hours can disagree with it.
-- Storage: clustered columnstore, in Indexes/. Not partitioned yet (ADR-0006).
-- Foreign keys are declared but disabled: they document the star, the loads
-- use key -1 for missing members, and Tests/ checks the keys.
CREATE TABLE [dw].[fact_attendance]
(
    [work_date_key]         INT              NOT NULL, -- 4 bytes
    [employee_key]          INT              NOT NULL, -- 4 bytes
    [attendance_status_key] SMALLINT         NOT NULL, -- 2 bytes
    [attendance_public_id]  UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [hours_worked]          DECIMAL(5, 2)    NOT NULL, -- 5 bytes
    [overtime_h]            DECIMAL(5, 2)    NOT NULL, -- 5 bytes
    [is_worked]             TINYINT          NOT NULL, -- 1 byte
    [loaded_at]             DATETIME2(3)     NOT NULL  -- 7 bytes
        CONSTRAINT [DF_fact_attendance_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [FK_fact_attendance_work_date_key] FOREIGN KEY ([work_date_key])
        REFERENCES [dw].[dim_date] ([date_key]),
    CONSTRAINT [FK_fact_attendance_employee_key] FOREIGN KEY ([employee_key])
        REFERENCES [dw].[dim_employee] ([employee_key]),
    CONSTRAINT [FK_fact_attendance_attendance_status_key] FOREIGN KEY ([attendance_status_key])
        REFERENCES [dw].[dim_attendance_status] ([attendance_status_key])
);
-- Estimated row size: 4 + 4 + 2 + 16 + 5 + 5 + 1 + 7 = ~44 bytes
-- 1 million rows ≈ 42 MB before columnstore compression. The GUID
-- (~16 bytes) barely compresses; the rest compresses well.
GO

ALTER TABLE [dw].[fact_attendance] NOCHECK CONSTRAINT [FK_fact_attendance_work_date_key];
GO
ALTER TABLE [dw].[fact_attendance] NOCHECK CONSTRAINT [FK_fact_attendance_employee_key];
GO
ALTER TABLE [dw].[fact_attendance] NOCHECK CONSTRAINT [FK_fact_attendance_attendance_status_key];
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Attendance fact. Grain: one row per employee per weekday. Weekends have no rows and holidays appear as a status. Holds health data (sick leave): do not report it per person.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Working day, Monday to Friday, as yyyymmdd. Refers to dim_date. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'work_date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee version valid on the work date. Refers to dim_employee. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'employee_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Outcome of the day. Refers to dim_attendance_status. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'attendance_status_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The record''s public_id in human_resources.attendance. Identifies the row: unique in the fact, checked by tests. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'attendance_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours credited for the day, overtime included. 0 for absent, holiday and sick_leave. DECIMAL(5,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'hours_worked';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours beyond 8 in the day, already part of hours_worked: never add the two. DECIMAL(5,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'overtime_h';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for present, late and remote; 0 for absent, sick_leave and holiday. Sum it for days worked. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'is_worked';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load wrote the row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'fact_attendance',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
