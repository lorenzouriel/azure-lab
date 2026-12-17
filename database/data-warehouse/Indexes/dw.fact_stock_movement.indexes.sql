-- dw.fact_stock_movement -- the table's storage: a clustered columnstore,
-- ordered by movement date so that a date filter skips rowgroups (ADR-0006).
-- Load in batches of at least 102,400 rows: smaller ones land in the
-- delta store, uncompressed. Order is only kept within each load or rebuild.
-- No other indexes: add a B-tree only for a proven point lookup.
CREATE CLUSTERED COLUMNSTORE INDEX [CCI_fact_stock_movement]
    ON [dw].[fact_stock_movement]
    ORDER ([movement_date_key]);
GO
