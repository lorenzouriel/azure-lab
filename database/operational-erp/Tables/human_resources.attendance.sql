-- One record per employee per weekday: presence, hours and overtime. Weekends have no rows and holidays appear as a status. Partitioned monthly on date.
CREATE TABLE [human_resources].[attendance]
(
    [id]              UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [employee_id]     UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [date]            DATE             NOT NULL, -- 3 bytes
    [check_in]        CHAR(8)          NULL,     -- 8 bytes
    [check_out]       CHAR(8)          NULL,     -- 8 bytes
    [status]          VARCHAR(12)      NOT NULL, -- ~7 bytes avg (12 bytes max)
    [hours_worked]    DECIMAL(5, 2)    NOT NULL, -- 5 bytes
    [overtime_h]      DECIMAL(5, 2)    NOT NULL, -- 5 bytes

    [clocked_hours]   AS CASE                    -- computed on read, not stored
                             WHEN [check_in] IS NULL OR [check_out] IS NULL THEN NULL
                             ELSE DATEDIFF(MINUTE,
                                           CONVERT(TIME(0), [check_in]),
                                           CONVERT(TIME(0), [check_out])) / 60.0
                         END,
    CONSTRAINT [PK_attendance] PRIMARY KEY CLUSTERED ([date], [employee_id])
        ON [ps_month_date] ([date]),
    CONSTRAINT [UQ_attendance_id] UNIQUE NONCLUSTERED ([id], [date])
        ON [ps_month_date] ([date]),
    CONSTRAINT [CK_attendance_status] CHECK ([status] IN (
        'present', 'absent', 'late', 'remote', 'holiday', 'sick_leave')),

    CONSTRAINT [CK_attendance_weekday] CHECK (((DATEDIFF(DAY, '1900-01-01', [date]) % 7) + 1) BETWEEN 1 AND 5),
    CONSTRAINT [CK_attendance_hours] CHECK ([hours_worked] BETWEEN 0 AND 12),
    CONSTRAINT [CK_attendance_overtime] CHECK ([overtime_h] BETWEEN 0 AND 4),

    CONSTRAINT [CK_attendance_hours_by_status] CHECK (
        ([status] IN ('present', 'remote') AND [hours_worked] > 0 AND [check_in] IS NOT NULL AND [check_out] IS NOT NULL)
     OR ([status] = 'late'                 AND [hours_worked] > 0 AND [check_in] IS NULL     AND [check_out] IS NULL)
     OR ([status] IN ('absent', 'holiday', 'sick_leave') AND [hours_worked] = 0))
);
-- Estimated row size: 16 + 16 + 3 + 8 + 8 + 7 + 5 + 5 = ~68 bytes
-- Plus row overhead (~12 bytes) = ~80 bytes per row
-- 1 million rows ≈ 76 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'One record per employee per weekday: presence, hours and overtime. Weekends have no rows and holidays appear as a status. Partitioned monthly on date.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unique identifier of the record. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee the record belongs to. Refers to human_resources.employees.id; not enforced by a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Working day, Monday to Friday; partitioning key. DATE.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'date';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Clock-in time stored as text, hour precision. Filled for present and remote days only. CHAR(8).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'check_in';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Clock-out time stored as text, hour precision. Filled for present and remote days only. CHAR(8).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'check_out';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Day outcome: present, absent, late, remote, holiday or sick_leave. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'attendance',
    @level2type = N'Column', @level2name = N'status';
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
    @value = N'Hours beyond 8 in the day, from 0 to 4. DECIMAL(5, 2).',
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
