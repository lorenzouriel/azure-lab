-- dw.dim_campaign -- business-key lookup for the load. Facts join on
-- campaign_key, the clustered primary key, and need no index here.

-- One row per campaign, with its hash: the dimension load compares row_hash
-- to decide skip or overwrite, and the fact loads find campaign_key by
-- public_id. Unique: a campaign can appear only once.
CREATE UNIQUE NONCLUSTERED INDEX [UX_dim_campaign_public_id]
    ON [dw].[dim_campaign] ([public_id])
    INCLUDE ([row_hash])
    WITH (DATA_COMPRESSION = PAGE);
GO
