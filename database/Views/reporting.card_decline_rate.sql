-- Decline rate on the RCD Card product, by month and merchant category.
CREATE VIEW [reporting].[card_decline_rate]
AS
SELECT
    CAST(DATEFROMPARTS(YEAR(t.[posted_at]), MONTH(t.[posted_at]), 1) AS DATE) AS [month],
    t.[merchant_category],
    COUNT_BIG(*)                                                      AS [attempts],
    SUM(CASE WHEN t.[status] = 'approved' THEN 1 ELSE 0 END)           AS [approved],
    SUM(CASE WHEN t.[status] = 'declined' THEN 1 ELSE 0 END)           AS [declined],
    SUM(CASE WHEN t.[status] = 'pending'  THEN 1 ELSE 0 END)           AS [pending],
    CAST(100.0 * SUM(CASE WHEN t.[status] = 'declined' THEN 1 ELSE 0 END)
         / NULLIF(COUNT_BIG(*), 0) AS DECIMAL(6, 2))                   AS [decline_pct],
    SUM(CASE WHEN t.[status] = 'approved' THEN t.[amount] ELSE 0 END)   AS [approved_amount]
FROM [finance].[rcd_card_transactions] AS t
GROUP BY
    DATEFROMPARTS(YEAR(t.[posted_at]), MONTH(t.[posted_at]), 1),
    t.[merchant_category];
GO
