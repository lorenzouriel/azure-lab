-- human_resources.attendance -- clustered on worked_on: read by date range.
CREATE UNIQUE CLUSTERED INDEX [CIX_attendance]
    ON [human_resources].[attendance] ([worked_on], [id]);
GO

-- human_resources.attendance -- one record per employee per day, ignoring soft deletes.
CREATE UNIQUE NONCLUSTERED INDEX [UX_attendance_employee_day]
    ON [human_resources].[attendance] ([employee_id], [worked_on])
    WHERE [status] <> 0;
GO

-- Unfiltered, so lookups and the foreign key check that include deleted rows can use it.
CREATE NONCLUSTERED INDEX [IX_attendance_employee_id]
    ON [human_resources].[attendance] ([employee_id], [worked_on]);
GO
