-- dw.fact_inventory_snapshot -- the table's storage: a clustered columnstore,
-- ordered by snapshot date so that a date filter skips rowgroups (ADR-0006).
-- Nearly every query reads one day or a few closing days, so this fact gains
-- the most from the order.
-- Load in batches of at least 102,400 rows: smaller ones land in the
-- delta store, uncompressed. Order is only kept within each load or rebuild.
-- No other indexes: add a B-tree only for a proven point lookup.
CREATE CLUSTERED COLUMNSTORE INDEX [CCI_fact_inventory_snapshot]
    ON [dw].[fact_inventory_snapshot]
    ORDER ([snapshot_date_key]);
GO
