-- Where the rows actually are: one row per partition per index, with its
-- boundary, row count, pages and compression setting.
CREATE VIEW [maintenance].[partition_state]
AS
SELECT
    SCHEMA_NAME(t.[schema_id]) + '.' + t.[name]  AS [object_name],
    i.[name]                                    AS [index_name],
    i.[index_id],
    CASE i.[type] WHEN 0 THEN 'heap' WHEN 1 THEN 'clustered'
                  WHEN 2 THEN 'nonclustered' WHEN 5 THEN 'clustered columnstore'
                  WHEN 6 THEN 'nonclustered columnstore' ELSE CAST(i.[type] AS VARCHAR(10)) END AS [index_type],
    pf.[name]                                   AS [partition_function],
    ps.[name]                                   AS [partition_scheme],
    p.[partition_number],
    CAST(rv.[value] AS NVARCHAR(40))            AS [lower_boundary],
    CAST(LEAD(rv.[value]) OVER (
            PARTITION BY t.[object_id], i.[index_id]
            ORDER BY p.[partition_number]) AS NVARCHAR(40)) AS [upper_boundary_exclusive],
    p.[rows],
    au.[total_pages],
    au.[used_pages],
    p.[data_compression_desc],
    fg.[name]                                   AS [filegroup_name]
FROM sys.tables AS t
INNER JOIN sys.indexes AS i
    ON i.[object_id] = t.[object_id]
INNER JOIN sys.partitions AS p
    ON p.[object_id] = i.[object_id] AND p.[index_id] = i.[index_id]
LEFT JOIN sys.partition_schemes AS ps
    ON ps.[data_space_id] = i.[data_space_id]
LEFT JOIN sys.partition_functions AS pf
    ON pf.[function_id] = ps.[function_id]
LEFT JOIN sys.partition_range_values AS rv
    ON rv.[function_id] = pf.[function_id]
   AND rv.[boundary_id] = p.[partition_number] - 1
LEFT JOIN sys.destination_data_spaces AS dds
    ON dds.[partition_scheme_id] = ps.[data_space_id]
   AND dds.[destination_id] = p.[partition_number]
LEFT JOIN sys.filegroups AS fg
    ON fg.[data_space_id] = COALESCE(dds.[data_space_id], i.[data_space_id])
OUTER APPLY (

    SELECT SUM(a.[total_pages]) AS [total_pages],
           SUM(a.[used_pages])  AS [used_pages]
    FROM sys.allocation_units AS a
    WHERE a.[container_id] = p.[partition_id]
      AND a.[type] IN (1, 2, 3)
) AS au;
GO
