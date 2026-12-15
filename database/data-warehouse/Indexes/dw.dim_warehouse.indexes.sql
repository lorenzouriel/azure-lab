-- dw.dim_warehouse -- business-key lookup for the load. Facts join on
-- warehouse_key, the clustered primary key, and need no index here.

-- One row per warehouse, with its hash: the dimension load compares row_hash
-- to decide skip or overwrite, and the fact loads find warehouse_key by
-- public_id. Unique: a warehouse can appear only once.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_warehouse_public_id]
    ON [dw].[dim_warehouse] ([public_id])
    INCLUDE ([row_hash])
    WITH (DATA_COMPRESSION = PAGE);
GO
