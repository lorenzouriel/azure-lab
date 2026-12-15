-- dw.dim_card -- business-key lookup for the load. Facts join on
-- card_key, the clustered primary key, and need no index here.

-- One row per card, with its hash: the dimension load compares row_hash
-- to decide skip or overwrite, and the fact loads find card_key by
-- public_id. Unique: a card can appear only once.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_card_public_id]
    ON [dw].[dim_card] ([public_id])
    INCLUDE ([row_hash])
    WITH (DATA_COMPRESSION = PAGE);
GO
