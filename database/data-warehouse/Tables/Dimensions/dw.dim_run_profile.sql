-- Run profile: junk dimension holding each combination of production-run
-- status and shift. Used by fact_production_run.
-- Seeded by the post-deployment script with all nine combinations: the ERP
-- allows three statuses and three shifts. No public_id and no SCD.
-- Unknown member: run_profile_key -1, both columns 'Unknown'.
CREATE TABLE [dw].[dim_run_profile]
(
    [run_profile_key] INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [run_status]      VARCHAR(12)       NOT NULL, -- ~9 bytes avg (12 bytes max)
    [shift]           VARCHAR(10)       NOT NULL, -- ~7 bytes avg (10 bytes max)
    [loaded_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_run_profile_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_run_profile] PRIMARY KEY CLUSTERED ([run_profile_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_run_profile_combination] UNIQUE ([run_status], [shift])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 4 + 9 + 7 + 7 = ~27 bytes
-- Plus row overhead (~13 bytes) = ~40 bytes per row
-- 10 rows: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run profile, a junk dimension: the nine combinations of production-run status and shift, seeded by the post-deployment script. Used by fact_production_run. Unknown member at run_profile_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_run_profile';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by fact_production_run. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_run_profile',
    @level2type = N'Column', @level2name = N'run_profile_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Run status: completed, cancelled or scrapped. Cancelled and scrapped runs still have a planned quantity, so decide whether a yield includes them. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_run_profile',
    @level2type = N'Column', @level2name = N'run_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Shift: morning, afternoon or night. VARCHAR(10).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_run_profile',
    @level2type = N'Column', @level2name = N'shift';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_run_profile',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
