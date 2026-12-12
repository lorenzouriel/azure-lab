-- Plant-floor production runs across three factories: Sao Paulo (45%),
-- Manaus (35%) and Monterrey (20%).
CREATE TABLE [manufacturing].[production_runs]
(
    [id]               UNIQUEIDENTIFIER NOT NULL,
    [product_sku]      VARCHAR(20)      NOT NULL,
    [factory_location] NVARCHAR(20)     NOT NULL,
    [planned_qty]      INT              NOT NULL,
    [actual_qty]       INT              NOT NULL,
    [status]           VARCHAR(12)      NOT NULL,
    [started_at]       DATETIME2(3)     NOT NULL,
    [completed_at]     DATETIME2(3)     NULL,
    [operator_id]      UNIQUEIDENTIFIER NOT NULL,
    [shift]            VARCHAR(10)      NOT NULL,
    [yield_pct]        AS CAST([actual_qty] * 1.0 / NULLIF([planned_qty], 0) AS DECIMAL(6, 4)) PERSISTED,
    CONSTRAINT [PK_production_runs] PRIMARY KEY CLUSTERED ([started_at], [id])
        ON [ps_month_dt2] ([started_at]),

    CONSTRAINT [UQ_production_runs_id] UNIQUE NONCLUSTERED ([id], [started_at])
        ON [ps_month_dt2] ([started_at]),
    CONSTRAINT [CK_production_runs_factory] CHECK ([factory_location] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_production_runs_shift] CHECK ([shift] IN ('morning', 'afternoon', 'night')),
    CONSTRAINT [CK_production_runs_qty] CHECK ([planned_qty] > 0 AND [actual_qty] >= 0),

    CONSTRAINT [CK_production_runs_completed_at] CHECK (
        ([status] = 'completed' AND [completed_at] IS NOT NULL AND [completed_at] > [started_at])
     OR ([status] <> 'completed' AND [completed_at] IS NULL))
);
GO
