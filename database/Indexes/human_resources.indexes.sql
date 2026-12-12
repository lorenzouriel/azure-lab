-- human_resources.* -- one index per table, for opposite reasons.
CREATE NONCLUSTERED INDEX [IX_attendance_employee_date]
    ON [human_resources].[attendance] ([employee_id], [date])
    INCLUDE ([status], [hours_worked], [overtime_h])
    ON [ps_month_date] ([date]);
GO

CREATE NONCLUSTERED INDEX [IX_attendance_status]
    ON [human_resources].[attendance] ([status], [date])
    WHERE [status] <> 'present'
    ON [ps_month_date] ([date]);
GO

CREATE NONCLUSTERED INDEX [IX_performance_reviews_employee]
    ON [human_resources].[performance_reviews] ([employee_id], [period])
    INCLUDE ([score], [rating], [reviewed_at]);
GO

CREATE NONCLUSTERED INDEX [IX_performance_reviews_reviewer]
    ON [human_resources].[performance_reviews] ([reviewer_id]);
GO
