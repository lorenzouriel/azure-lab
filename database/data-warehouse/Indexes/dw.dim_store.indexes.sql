-- dw.dim_store -- business-key lookup for the load. Facts join on
-- store_key, the clustered primary key, and need no index here.

-- One row per store, with its hash: the dimension load compares row_hash
-- to decide skip or overwrite, and the fact loads find store_key by
-- public_id. Unique: a store can appear only once.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_store_public_id]
    ON [dw].[dim_store] ([public_id])
    INCLUDE ([row_hash])
    WITH (DATA_COMPRESSION = PAGE);
GO
