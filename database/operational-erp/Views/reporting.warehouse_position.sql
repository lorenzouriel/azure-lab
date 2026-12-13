-- Net stock position by SKU and warehouse, derived from the movement ledger.
CREATE VIEW [reporting].[warehouse_position]
AS
SELECT
    m.[warehouse_id],
    m.[product_sku],
    COUNT_BIG(*)                 AS [movements],
    SUM(m.[signed_quantity])     AS [net_quantity],
    SUM(m.[extended_cost])       AS [gross_cost],
    SUM(CASE WHEN m.[movement_type] = 'damage_write_off' THEN m.[quantity] ELSE 0 END) AS [written_off_qty],
    MIN(m.[created_at])          AS [first_movement_at],
    MAX(m.[created_at])          AS [last_movement_at]
FROM [warehouse].[stock_movements] AS m
GROUP BY
    m.[warehouse_id],
    m.[product_sku];
GO
