-- dw.dim_customer -- business-key lookups for the load. Facts join on
-- customer_key, the clustered primary key, and need no index here.

-- The current version of each customer, with its hash: the dimension load
-- compares row_hash to decide skip, or close and open a new version.
-- Unique: a customer can have only one current version.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_customer_public_id_current]
    ON [dw].[dim_customer] ([public_id])
    INCLUDE ([row_hash])
    WHERE [is_current] = 1
    WITH (DATA_COMPRESSION = PAGE);
GO

-- The version valid on a date: the fact load finds the customer_key in force
-- on the event date (valid_from <= date AND valid_to >= date).
-- Unique: two versions of a customer cannot start on the same day.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_customer_public_id_valid_from]
    ON [dw].[dim_customer] ([public_id], [valid_from])
    INCLUDE ([valid_to])
    WITH (DATA_COMPRESSION = PAGE);
GO
