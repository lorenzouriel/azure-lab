-- Yield by factory -- the plant-floor report, straight out of the source
-- system's documentation.
CREATE VIEW [reporting].[plant_yield]
AS
SELECT
    r.[factory_location],
    CAST(DATEFROMPARTS(YEAR(r.[started_at]), MONTH(r.[started_at]), 1) AS DATE) AS [month],
    r.[shift],
    COUNT_BIG(*)            AS [runs],
    SUM(r.[planned_qty])    AS [planned_qty],
    SUM(r.[actual_qty])     AS [actual_qty],
    CAST(100.0 * SUM(r.[actual_qty]) / NULLIF(SUM(r.[planned_qty]), 0) AS DECIMAL(6, 2)) AS [yield_pct],
    SUM(CASE WHEN r.[status] = 'completed' THEN 1 ELSE 0 END) AS [completed_runs]
FROM [manufacturing].[production_runs] AS r
GROUP BY
    r.[factory_location],
    DATEFROMPARTS(YEAR(r.[started_at]), MONTH(r.[started_at]), 1),
    r.[shift];
GO
