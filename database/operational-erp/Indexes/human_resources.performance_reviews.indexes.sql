-- human_resources.performance_reviews -- one review per employee per period, ignoring soft deletes.
CREATE UNIQUE NONCLUSTERED INDEX [UX_performance_reviews_employee_period]
    ON [human_resources].[performance_reviews] ([employee_id], [period])
    WHERE [status] <> 0;
GO
