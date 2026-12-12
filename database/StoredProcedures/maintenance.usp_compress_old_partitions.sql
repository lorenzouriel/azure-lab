-- Page-compress every partition older than @keep_months, leaving the recent
-- ones uncompressed.
CREATE PROCEDURE [maintenance].[usp_compress_old_partitions]
    @keep_months INT = 3,
    @compression NVARCHAR(10) = N'PAGE',
    @online      BIT = 1,
    @dry_run     BIT = 0
AS
BEGIN
    SET NOCOUNT, XACT_ABORT ON;

    IF @compression NOT IN (N'NONE', N'ROW', N'PAGE')
        THROW 51030, '@compression must be NONE, ROW or PAGE.', 1;

    DECLARE @cutoff DATE = DATEADD(MONTH, -@keep_months, DATEFROMPARTS(YEAR(SYSUTCDATETIME()), MONTH(SYSUTCDATETIME()), 1));

    DECLARE @work TABLE (
        [object_name]      NVARCHAR(300),
        [index_name]       SYSNAME NULL,
        [index_id]         INT,
        [partition_number] INT,
        [rows]             BIGINT,
        [current_compression] NVARCHAR(60));

    INSERT @work
    SELECT
        SCHEMA_NAME(t.[schema_id]) + '.' + t.[name],
        i.[name],
        i.[index_id],
        p.[partition_number],
        p.[rows],
        p.[data_compression_desc]
    FROM sys.tables AS t
    INNER JOIN sys.indexes AS i ON i.[object_id] = t.[object_id]
    INNER JOIN sys.partitions AS p
        ON p.[object_id] = i.[object_id] AND p.[index_id] = i.[index_id]
    INNER JOIN sys.partition_schemes AS ps ON ps.[data_space_id] = i.[data_space_id]
    INNER JOIN sys.partition_functions AS pf ON pf.[function_id] = ps.[function_id]
    INNER JOIN sys.partition_range_values AS rv
        ON rv.[function_id] = pf.[function_id]
       AND rv.[boundary_id] = p.[partition_number]
    WHERE p.[rows] > 0
      AND p.[data_compression_desc] <> @compression
      AND i.[type] IN (1, 2)
      AND CAST(rv.[value] AS DATE) <= @cutoff;

    IF @dry_run = 1
    BEGIN
        SELECT * FROM @work ORDER BY [object_name], [index_id], [partition_number];
        RETURN;
    END;

    DECLARE @obj NVARCHAR(300), @idx SYSNAME, @part INT, @rows BIGINT, @sql NVARCHAR(600);
    DECLARE @started DATETIME2(3);
    DECLARE @done TABLE (
        [object_name]      NVARCHAR(300),
        [index_name]       SYSNAME,
        [partition_number] INT,
        [rows]             BIGINT,
        [duration_ms]      INT
    );

    DECLARE work CURSOR LOCAL FAST_FORWARD FOR
        SELECT [object_name], [index_name], [partition_number], [rows]
        FROM @work ORDER BY [object_name], [index_id], [partition_number];

    OPEN work;
    FETCH NEXT FROM work INTO @obj, @idx, @part, @rows;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @started = SYSUTCDATETIME();
        SET @sql = N'ALTER INDEX ' + QUOTENAME(@idx) + N' ON ' + @obj +
                   N' REBUILD PARTITION = ' + CAST(@part AS NVARCHAR(10)) +
                   N' WITH (DATA_COMPRESSION = ' + @compression +
                   CASE WHEN @online = 1 THEN N', ONLINE = ON' ELSE N'' END + N');';
        EXEC sys.sp_executesql @sql;

        INSERT @done ([object_name], [index_name], [partition_number], [rows], [duration_ms])
        VALUES (@obj, @idx, @part, @rows, DATEDIFF(MILLISECOND, @started, SYSUTCDATETIME()));

        FETCH NEXT FROM work INTO @obj, @idx, @part, @rows;
    END;

    CLOSE work;
    DEALLOCATE work;

    SELECT * FROM @done ORDER BY [object_name], [partition_number];
END;
GO
