-- Retire the oldest monthly boundary from both partition functions.
CREATE PROCEDURE [maintenance].[usp_merge_oldest]
    @require_empty BIT = 1,
    @dry_run       BIT = 0
AS
BEGIN
    SET NOCOUNT, XACT_ABORT ON;

    DECLARE @oldest DATE = (
        SELECT MIN(CAST(rv.[value] AS DATE))
        FROM sys.partition_functions AS pf
        INNER JOIN sys.partition_range_values AS rv ON rv.[function_id] = pf.[function_id]
        WHERE pf.[name] IN (N'pf_month_dt2', N'pf_month_date'));

    DECLARE @rows_at_risk BIGINT = (
        SELECT ISNULL(SUM(p.[rows]), 0)
        FROM sys.partitions AS p
        INNER JOIN sys.indexes AS i
            ON i.[object_id] = p.[object_id] AND i.[index_id] = p.[index_id]
        INNER JOIN sys.partition_schemes AS ps ON ps.[data_space_id] = i.[data_space_id]
        WHERE i.[index_id] IN (0, 1)
          AND p.[partition_number] IN (1, 2));

    IF @dry_run = 1
    BEGIN
        SELECT [action] = 'would merge', [boundary] = @oldest, [rows_in_partitions_1_and_2] = @rows_at_risk;
        RETURN;
    END;

    IF @require_empty = 1 AND @rows_at_risk > 0
    BEGIN
        DECLARE @msg NVARCHAR(400) = FORMATMESSAGE(
            N'Refusing to merge boundary %s: partitions 1-2 still hold %I64d rows. Switch them out first, or pass @require_empty = 0 to merge anyway (every row will be rewritten, fully logged).',
            CONVERT(NVARCHAR(10), @oldest, 23), @rows_at_risk);
        THROW 51020, @msg, 1;
    END;

    DECLARE @started DATETIME2(3) = SYSUTCDATETIME();
    DECLARE @sql NVARCHAR(400);

    SET @sql = N'ALTER PARTITION FUNCTION [pf_month_dt2]() MERGE RANGE (''' +
               CONVERT(NVARCHAR(10), @oldest, 23) + N''');';
    EXEC sys.sp_executesql @sql;

    SET @sql = N'ALTER PARTITION FUNCTION [pf_month_date]() MERGE RANGE (''' +
               CONVERT(NVARCHAR(10), @oldest, 23) + N''');';
    EXEC sys.sp_executesql @sql;

    SELECT
        [operation]      = 'MERGE',
        [boundary_value] = CONVERT(NVARCHAR(10), @oldest, 23),
        [rows_rewritten] = @rows_at_risk,
        [duration_ms]    = DATEDIFF(MILLISECOND, @started, SYSUTCDATETIME()),
        [note]           = CASE WHEN @rows_at_risk > 0
                                THEN N'merged a POPULATED partition -- every row was rewritten, fully logged'
                                ELSE N'merged an empty partition -- metadata only' END;
END;
GO
