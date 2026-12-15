-- dw.dim_product -- business-key lookups for the load. Facts join on
-- product_key, the clustered primary key, and need no index here.

-- The current version of each product, with its hash: the dimension load
-- compares row_hash to decide skip, or close and open a new version.
-- Unique: a product can have only one current version.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_product_public_id_current]
    ON [dw].[dim_product] ([public_id])
    INCLUDE ([row_hash])
    WHERE [is_current] = 1
    WITH (DATA_COMPRESSION = PAGE);
GO

-- The version valid on a date: the sales load finds the product_key and the
-- unit cost in force on the order date, without reading the table.
-- Unique: two versions of a product cannot start on the same day.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_product_public_id_valid_from]
    ON [dw].[dim_product] ([public_id], [valid_from])
    INCLUDE ([valid_to], [cost])
    WITH (DATA_COMPRESSION = PAGE);
GO
