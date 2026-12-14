-- One record per employee per weekday: presence, hours and overtime. Weekends have no rows and holidays appear as a status.
CREATE TABLE [human_resources].[attendance]
(
    [id]                INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]         UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_attendance_public_id] DEFAULT NEWID(),
    [employee_id]       INT               NOT NULL, -- 4 bytes
    [worked_on]         DATE              NOT NULL, -- 3 bytes
    [check_in]          TIME(0)           NULL,     -- 3 bytes
    [check_out]         TIME(0)           NULL,     -- 3 bytes
    [attendance_status] VARCHAR(12)       NOT NULL, -- ~7 bytes avg (12 bytes max)
    [hours_worked]      DECIMAL(5, 2)     NOT NULL, -- 5 bytes
    [overtime_h]        AS CAST(CASE WHEN [hours_worked] > 8 THEN [hours_worked] - 8 ELSE 0 END AS DECIMAL(5, 2)) PERSISTED NOT NULL, -- computed, stored, 5 bytes
    [clocked_hours]     AS DATEDIFF(MINUTE, [check_in], [check_out]) / 60.0, -- computed on read, not stored
    [status]            TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_attendance_status] DEFAULT 1,
    [created_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_attendance_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]        DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_attendance_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_attendance] PRIMARY KEY NONCLUSTERED ([id]),
    CONSTRAINT [UQ_attendance_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_attendance_employee_id] FOREIGN KEY ([employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_attendance_attendance_status] CHECK ([attendance_status] IN (
        'present', 'absent', 'late', 'remote', 'holiday', 'sick_leave')),
    CONSTRAINT [CK_attendance_weekday] CHECK (((DATEDIFF(DAY, '1900-01-01', [worked_on]) % 7) + 1) BETWEEN 1 AND 5),
    CONSTRAINT [CK_attendance_hours] CHECK ([hours_worked] BETWEEN 0 AND 12),
    CONSTRAINT [CK_attendance_hours_by_status] CHECK (
        ([attendance_status] IN ('present', 'remote', 'late') AND [hours_worked] > 0 AND [check_in] IS NOT NULL AND [check_out] IS NOT NULL)
     OR ([attendance_status] IN ('absent', 'holiday', 'sick_leave') AND [hours_worked] = 0))
);
-- Estimated row size: 4 + 16 + 4 + 3 + 3 + 3 + 8 + 5 + 5 + 1 + 7 + 7 = ~66 bytes
-- Plus row overhead (~12 bytes) = ~78 bytes per row
-- 1 million rows ≈ 74 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'One record per employee per weekday: presence, hours and overtime. Weekends have no rows and holidays appear as a status.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the record, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee the record belongs to. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Working day, Monday to Friday. One record per employee per day among records that are not deleted. DATE.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'worked_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Clock-in time. Filled for present, late and remote days. TIME(0).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'check_in';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Clock-out time. Filled for present, late and remote days. TIME(0).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'check_out';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Day outcome: present, absent, late, remote, holiday or sick_leave. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'attendance_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours credited for the day, from 0 to 12; zero for absent, holiday and sick_leave. Use this for duration maths. DECIMAL(5, 2).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'hours_worked';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Hours beyond 8 in the day. Computed and stored. DECIMAL(5, 2).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'overtime_h';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Duration implied by check_in and check_out. Computed on read, and does not have to agree with hours_worked.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'clocked_hours';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'updated_at';
GO
