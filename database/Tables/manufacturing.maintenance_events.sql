-- Machine maintenance work orders.
CREATE TABLE [manufacturing].[maintenance_events]
(
    [id]             UNIQUEIDENTIFIER NOT NULL,
    [machine_id]     NVARCHAR(12)     NOT NULL,
    [factory]        NVARCHAR(20)     NOT NULL,
    [type]           VARCHAR(12)      NOT NULL,
    [description]    NVARCHAR(60)     NOT NULL,
    [technician_id]  UNIQUEIDENTIFIER NOT NULL,
    [started_at]     DATETIME2(3)     NOT NULL,
    [completed_at]   DATETIME2(3)     NOT NULL,
    [downtime_h]     DECIMAL(5, 1)    NOT NULL,
    [cost]           DECIMAL(10, 2)   NOT NULL,
    [currency]       CHAR(3)          NOT NULL,
    CONSTRAINT [PK_maintenance_events] PRIMARY KEY CLUSTERED ([started_at], [id])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [UQ_maintenance_events_id] UNIQUE NONCLUSTERED ([id], [started_at])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [CK_maintenance_events_type] CHECK ([type] IN ('preventive', 'corrective', 'emergency', 'calibration')),
    CONSTRAINT [CK_maintenance_events_factory] CHECK ([factory] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_maintenance_events_machine_id] CHECK ([machine_id] LIKE N'MCH-___-[0-9][0-9][0-9]'),
    CONSTRAINT [CK_maintenance_events_downtime] CHECK ([downtime_h] BETWEEN 0.5 AND 72),
    CONSTRAINT [CK_maintenance_events_cost] CHECK ([cost] BETWEEN 50 AND 20000),
    CONSTRAINT [CK_maintenance_events_currency] CHECK ([currency] = 'BRL'),
    CONSTRAINT [CK_maintenance_events_completed_at] CHECK ([completed_at] >= [started_at])
);
GO
