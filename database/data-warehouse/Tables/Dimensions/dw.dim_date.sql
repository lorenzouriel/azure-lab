-- Calendar dimension: one row per day. Seeded by the post-deployment script
-- (2015-01-01 to 2035-12-31), not loaded from the ERP.
-- SCD: none. The calendar does not change.
-- Unknown member: date_key -1, full_date 1900-01-01, text columns 'Unknown'.
CREATE TABLE [dw].[dim_date]
(
    [date_key]     INT          NOT NULL, -- 4 bytes
    [full_date]    DATE         NOT NULL, -- 3 bytes
    [year]         SMALLINT     NOT NULL, -- 2 bytes
    [half]         CHAR(7)      NOT NULL, -- 7 bytes
    [quarter]      TINYINT      NOT NULL, -- 1 byte
    [month]        TINYINT      NOT NULL, -- 1 byte
    [month_name]   VARCHAR(9)   NOT NULL, -- ~6 bytes avg (9 bytes max)
    [year_month]   INT          NOT NULL, -- 4 bytes
    [day_of_month] TINYINT      NOT NULL, -- 1 byte
    [day_of_week]  TINYINT      NOT NULL, -- 1 byte
    [day_name]     VARCHAR(9)   NOT NULL, -- ~7 bytes avg (9 bytes max)
    [iso_year]     SMALLINT     NOT NULL, -- 2 bytes
    [iso_week]     TINYINT      NOT NULL, -- 1 byte
    [is_weekend]   BIT          NOT NULL, -- 1 byte
    [loaded_at]    DATETIME2(3) NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_date_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_date] PRIMARY KEY CLUSTERED ([date_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_date_full_date] UNIQUE ([full_date])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_date_date_key] CHECK (
        [date_key] = -1
     OR [date_key] = YEAR([full_date]) * 10000 + MONTH([full_date]) * 100 + DAY([full_date])),
    CONSTRAINT [CK_dim_date_day_of_week] CHECK ([day_of_week] BETWEEN 1 AND 7)
);
-- Estimated row size: 4 + 3 + 2 + 7 + 1 + 1 + 6 + 4 + 1 + 1 + 7 + 2 + 1 + 1 + 7 = ~48 bytes
-- Plus row overhead (~13 bytes) = ~61 bytes per row
-- 7,671 rows (2015-2035) ≈ 0.5 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar dimension: one row per day from 2015-01-01 to 2035-12-31, seeded by the post-deployment script. Role-plays every date in the facts. Unknown member at date_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date as yyyymmdd, for example 20261214. Meaningful, not generated, so facts can be filtered and partitioned by date range without a join. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'date_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The calendar date. 1900-01-01 for the unknown member. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'full_date';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar year. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'year';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Half-year as yyyy-Hn, for example 2026-H1. Same format as human_resources.performance_reviews.period. CHAR(7).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'half';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Calendar quarter, 1 to 4. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'quarter';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Month number, 1 to 12. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'month';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Month name in English, for example December. VARCHAR(9).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'month_name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Year and month as yyyymm, for example 202612. Sorts and groups by month without a date function. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'year_month';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Day of the month, 1 to 31. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'day_of_month';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO day of the week: 1 = Monday to 7 = Sunday. Independent of the server''s DATEFIRST setting. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'day_of_week';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Day name in English, for example Monday. VARCHAR(9).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'day_name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO week-numbering year. Differs from year for days at the turn of the year, so group ISO weeks by iso_year and iso_week together. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'iso_year';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO week number, 1 to 53, within iso_year. TINYINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'iso_week';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for Saturday and Sunday. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'is_weekend';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_date',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
