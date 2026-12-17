-- dw.fact_production_run -- the table's storage: a clustered columnstore,
-- ordered by start date so that a date filter skips rowgroups (ADR-0006).
-- If the table stays under about 1 million rows, a page-compressed rowstore
-- is the better choice: review this once row counts are known.
-- Load in batches of at least 102,400 rows: smaller ones land in the
-- delta store, uncompressed. Order is only kept within each load or rebuild.
-- No other indexes: add a B-tree only for a proven point lookup.
CREATE CLUSTERED COLUMNSTORE INDEX [CCI_fact_production_run]
    ON [dw].[fact_production_run]
    ORDER ([start_date_key]);
GO
