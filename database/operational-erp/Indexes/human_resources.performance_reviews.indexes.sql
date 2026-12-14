-- human_resources.performance_reviews -- one review per employee per period, ignoring soft deletes.
CREATE UNIQUE NONCLUSTERED INDEX [UX_performance_reviews_employee_period]
    ON [human_resources].[performance_reviews] ([employee_id], [period])
    WHERE [status] <> 0;
GO

-- Unfiltered, so lookups and the foreign key check that include deleted rows can use it.
CREATE NONCLUSTERED INDEX [IX_performance_reviews_employee_id]
    ON [human_resources].[performance_reviews] ([employee_id], [period]);
GO

CREATE NONCLUSTERED INDEX [IX_performance_reviews_reviewer_id]
    ON [human_resources].[performance_reviews] ([reviewer_id], [period]);
GO
