-- dw.dim_employee -- business-key lookups for the load. Facts join on
-- employee_key, the clustered primary key, and need no index here.

-- The current version of each employee, with its hash: the dimension load
-- compares row_hash to decide skip, or close and open a new version.
-- Unique: an employee can have only one current version.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_employee_public_id_current]
    ON [dw].[dim_employee] ([public_id])
    INCLUDE ([row_hash])
    WHERE [is_current] = 1
    WITH (DATA_COMPRESSION = PAGE);
GO

-- The version valid on a date: the fact loads find the employee_key in force
-- on the event date, for every role the employee plays.
-- Unique: two versions of an employee cannot start on the same day.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_employee_public_id_valid_from]
    ON [dw].[dim_employee] ([public_id], [valid_from])
    INCLUDE ([valid_to])
    WITH (DATA_COMPRESSION = PAGE);
GO
