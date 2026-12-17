-- dw.fact_card_transaction -- the table's storage: a clustered columnstore,
-- ordered by posted date so that a date filter skips rowgroups (ADR-0006).
-- Load in batches of at least 102,400 rows: smaller ones land in the
-- delta store, uncompressed. Order is only kept within each load or rebuild.
-- No other indexes: add a B-tree only for a proven point lookup.
CREATE CLUSTERED COLUMNSTORE INDEX [CCI_fact_card_transaction]
    ON [dw].[fact_card_transaction]
    ORDER ([posted_date_key]);
GO
