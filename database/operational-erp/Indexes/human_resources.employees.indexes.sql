-- human_resources.employees -- uniqueness among records that are not soft deleted.
CREATE UNIQUE NONCLUSTERED INDEX [UX_employees_email]
    ON [human_resources].[employees] ([email])
    WHERE [status] <> 0;
GO
