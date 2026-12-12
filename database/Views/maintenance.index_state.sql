-- Every index in the ERP with its size, usage and fragmentation -- the one
-- query to run before deciding anything about indexing.
CREATE VIEW [maintenance].[index_state]
AS
SELECT
    SCHEMA_NAME(t.[schema_id]) + '.' + t.[name]     AS [object_name],
    ISNULL(i.[name], '(heap)')                      AS [index_name],
    i.[index_id],
    i.[type_desc],
    i.[is_primary_key],
    i.[is_unique],
    i.[has_filter],
    i.[filter_definition],
    CASE WHEN ps.[name] IS NULL THEN 0 ELSE 1 END   AS [is_partitioned],
    ps.[name]                                       AS [partition_scheme],
    CAST(CASE WHEN i.[data_space_id] = base.[data_space_id] THEN 1 ELSE 0 END AS BIT)
                                                    AS [is_aligned_with_table],
    st.[partition_number],
    st.[avg_fragmentation_in_percent]               AS [fragmentation_pct],
    st.[page_count],
    st.[record_count],
    us.[user_seeks],
    us.[user_scans],
    us.[user_lookups],
    us.[user_updates],
    us.[last_user_seek],
    p.[data_compression_desc]
FROM sys.tables AS t
INNER JOIN sys.indexes AS i
    ON i.[object_id] = t.[object_id]
CROSS APPLY sys.dm_db_index_physical_stats(DB_ID(), t.[object_id], i.[index_id], NULL, 'LIMITED') AS st
INNER JOIN sys.partitions AS p
    ON p.[object_id] = i.[object_id] AND p.[index_id] = i.[index_id]
   AND p.[partition_number] = st.[partition_number]
LEFT JOIN sys.partition_schemes AS ps
    ON ps.[data_space_id] = i.[data_space_id]

CROSS APPLY (
    SELECT TOP (1) b.[data_space_id]
    FROM sys.indexes AS b
    WHERE b.[object_id] = t.[object_id]
      AND b.[index_id] IN (0, 1)
) AS base
LEFT JOIN sys.dm_db_index_usage_stats AS us
    ON us.[object_id] = i.[object_id]
   AND us.[index_id]  = i.[index_id]
   AND us.[database_id] = DB_ID()
WHERE t.[is_ms_shipped] = 0;
GO
