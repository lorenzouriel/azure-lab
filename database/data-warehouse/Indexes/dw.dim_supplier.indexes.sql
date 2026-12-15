-- dw.dim_supplier -- business-key lookup for the load. Facts join on
-- supplier_key, the clustered primary key, and need no index here.

-- One row per supplier, with its hash: the dimension load compares row_hash
-- to decide skip or overwrite, and the fact loads find supplier_key by
-- public_id. Unique: a supplier can appear only once.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_supplier_public_id]
    ON [dw].[dim_supplier] ([public_id])
    INCLUDE ([row_hash])
    WITH (DATA_COMPRESSION = PAGE);
GO
