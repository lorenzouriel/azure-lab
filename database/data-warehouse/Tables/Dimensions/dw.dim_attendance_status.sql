-- Attendance status: the six statuses of an attendance record and whether
-- each counts as a worked day. Used by fact_attendance.
-- Seeded by the post-deployment script. No public_id and no SCD.
-- counts_as_worked follows the ERP check on human_resources.attendance:
-- present, late and remote have hours; absent, sick_leave and holiday have 0.
-- A holiday is neither worked nor an absence, so an absence rate must leave
-- holidays out of its denominator.
-- The key is SMALLINT, not TINYINT: TINYINT cannot hold the unknown member's -1.
-- Unknown member: attendance_status_key -1, attendance_status 'Unknown',
--                 counts_as_worked 0.
CREATE TABLE [dw].[dim_attendance_status]
(
    [attendance_status_key] SMALLINT IDENTITY(1,1) NOT NULL, -- 2 bytes
    [attendance_status]     VARCHAR(12)            NOT NULL, -- ~7 bytes avg (12 bytes max)
    [counts_as_worked]      BIT                    NOT NULL, -- 1 byte
    [loaded_at]             DATETIME2(3)           NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_attendance_status_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_attendance_status] PRIMARY KEY CLUSTERED ([attendance_status_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_attendance_status_attendance_status] UNIQUE ([attendance_status])
        WITH (DATA_COMPRESSION = PAGE)
);
-- Estimated row size: 2 + 7 + 1 + 7 = ~17 bytes
-- Plus row overhead (~11 bytes) = ~28 bytes per row
-- 7 rows: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Attendance status: the six statuses of an attendance record and whether each counts as a worked day, seeded by the post-deployment script. Used by fact_attendance. Unknown member at attendance_status_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_attendance_status';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by fact_attendance. -1 is the unknown member. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_attendance_status',
    @level2type = N'Column', @level2name = N'attendance_status_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Attendance status, as in the ERP: present, absent, late, remote, holiday or sick_leave. VARCHAR(12).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_attendance_status',
    @level2type = N'Column', @level2name = N'attendance_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 for present, late and remote; 0 for absent, sick_leave and holiday. A holiday is neither worked nor an absence. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_attendance_status',
    @level2type = N'Column', @level2name = N'counts_as_worked';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_attendance_status',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
