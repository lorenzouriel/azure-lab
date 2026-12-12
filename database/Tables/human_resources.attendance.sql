-- Daily clock-in records -- the largest table in the ERP and the one every
-- partitioning, compression and columnstore exercise is built on.
CREATE TABLE [human_resources].[attendance]
(
    [id]              UNIQUEIDENTIFIER NOT NULL,
    [employee_id]     UNIQUEIDENTIFIER NOT NULL,
    [date]            DATE             NOT NULL,
    [check_in]        CHAR(8)          NULL,
    [check_out]       CHAR(8)          NULL,
    [status]          VARCHAR(12)      NOT NULL,
    [hours_worked]    DECIMAL(5, 2)    NOT NULL,
    [overtime_h]      DECIMAL(5, 2)    NOT NULL,

    [clocked_hours]   AS CASE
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
GO
