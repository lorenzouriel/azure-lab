-- Add the next monthly boundary to both partition functions.
CREATE PROCEDURE [maintenance].[usp_split_next_month]
    @months_ahead INT = 1,
    @dry_run      BIT = 0
AS
BEGIN
    SET NOCOUNT, XACT_ABORT ON;

    DECLARE @log TABLE (
        [operation]                VARCHAR(10),
        [boundary_value]           NVARCHAR(40),
        [rows_in_split_partition]  BIGINT,
        [duration_ms]              INT,
        [note]                     NVARCHAR(200)
    );

    DECLARE @i INT = 0;

    WHILE @i < @months_ahead
    BEGIN

        DECLARE @highest DATE = (
            SELECT MAX(CAST(rv.[value] AS DATE))
            FROM sys.partition_functions AS pf
            INNER JOIN sys.partition_range_values AS rv ON rv.[function_id] = pf.[function_id]
            WHERE pf.[name] IN (N'pf_month_dt2', N'pf_month_date'));

        DECLARE @next DATE = DATEADD(MONTH, 1, @highest);

        IF @dry_run = 1
        BEGIN
            SELECT [action] = 'would split', [boundary] = @next;
            SET @i += 1;
            CONTINUE;
        END;

        DECLARE @started DATETIME2(3) = SYSUTCDATETIME();
        DECLARE @sql NVARCHAR(400);
        DECLARE @rows_moved BIGINT = (
            SELECT ISNULL(SUM(p.[rows]), 0)
            FROM sys.partitions AS p
            INNER JOIN sys.indexes AS i
                ON i.[object_id] = p.[object_id] AND i.[index_id] = p.[index_id]
            INNER JOIN sys.partition_schemes AS ps
                ON ps.[data_space_id] = i.[data_space_id]
            WHERE i.[index_id] = 1
              AND p.[partition_number] = $PARTITION.[pf_month_date](@next));

        SET @sql = N'ALTER PARTITION FUNCTION [pf_month_dt2]() SPLIT RANGE (''' +
                   CONVERT(NVARCHAR(10), @next, 23) + N''');';
        EXEC sys.sp_executesql @sql;

        SET @sql = N'ALTER PARTITION FUNCTION [pf_month_date]() SPLIT RANGE (''' +
                   CONVERT(NVARCHAR(10), @next, 23) + N''');';
        EXEC sys.sp_executesql @sql;

        INSERT @log ([operation], [boundary_value], [rows_in_split_partition], [duration_ms], [note])
        VALUES ('SPLIT', CONVERT(NVARCHAR(10), @next, 23), @rows_moved,
                DATEDIFF(MILLISECOND, @started, SYSUTCDATETIME()),
                CASE WHEN @rows_moved > 0
                     THEN N'split a POPULATED partition: every row above the new boundary was rewritten, fully logged'
                     ELSE N'metadata only -- the split partition was empty, which is how this should always look'
                END);

        SET @i += 1;
    END;

    SELECT * FROM @log ORDER BY [boundary_value];
END;
GO
