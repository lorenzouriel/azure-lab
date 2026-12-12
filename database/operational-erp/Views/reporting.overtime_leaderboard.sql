-- Overtime by employee and month.
CREATE VIEW [reporting].[overtime_leaderboard]
AS
SELECT
    a.[employee_id],
    CAST(DATEFROMPARTS(YEAR(a.[date]), MONTH(a.[date]), 1) AS DATE) AS [month],
    COUNT_BIG(*)                AS [days_recorded],
    SUM(a.[hours_worked])       AS [hours_worked],
    SUM(a.[overtime_h])         AS [overtime_h],
    SUM(CASE WHEN a.[status] = 'remote'     THEN 1 ELSE 0 END) AS [remote_days],
    SUM(CASE WHEN a.[status] = 'late'       THEN 1 ELSE 0 END) AS [late_days],
    SUM(CASE WHEN a.[status] = 'sick_leave' THEN 1 ELSE 0 END) AS [sick_days]
FROM [human_resources].[attendance] AS a
GROUP BY
    a.[employee_id],
    DATEFROMPARTS(YEAR(a.[date]), MONTH(a.[date]), 1);
GO
