-- Campaign dimension: one row per marketing campaign. Used by the lead fact.
-- SCD: Type 1 on every column. Changes overwrite; no history is kept.
-- Business key: public_id. The ERP's internal id is not loaded (ADR-0006).
-- Renamed: type -> campaign_type, so it stays clear next to other dimensions.
-- budget and actual_spend are per-campaign amounts kept as attributes. Sum
-- them from this table directly: summed through a join to a fact, each
-- campaign is counted once per fact row.
-- Unknown member: campaign_key -1, public_id all zeros, text 'Unknown',
--                 dates 1900-01-01, amounts 0, currency 'XXX',
--                 owner_public_id NULL.
CREATE TABLE [dw].[dim_campaign]
(
    [campaign_key]    INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]       UNIQUEIDENTIFIER  NOT NULL, -- 16 bytes
    [name]            NVARCHAR(100)     NOT NULL, -- ~40 bytes avg (200 bytes max)
    [campaign_type]   VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [channel]         VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [starts_on]       DATE              NOT NULL, -- 3 bytes
    [ends_on]         DATE              NOT NULL, -- 3 bytes
    [budget]          DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [actual_spend]    DECIMAL(19, 2)    NOT NULL, -- 9 bytes
    [currency]        CHAR(3)           NOT NULL, -- 3 bytes
    [target_segment]  VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [campaign_status] VARCHAR(20)       NOT NULL, -- ~8 bytes avg (20 bytes max)
    [owner_public_id] UNIQUEIDENTIFIER  NULL,     -- 16 bytes
    [is_deleted]      BIT               NOT NULL  -- 1 byte
        CONSTRAINT [DF_dim_campaign_is_deleted] DEFAULT 0,
    [row_hash]        BINARY(32)        NOT NULL, -- 32 bytes
    [loaded_at]       DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_campaign_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_campaign] PRIMARY KEY CLUSTERED ([campaign_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_campaign_ends_on] CHECK ([ends_on] >= [starts_on])
);
-- Estimated row size: 4 + 16 + 40 + 8 + 8 + 3 + 3 + 9 + 9 + 3 + 8 + 8 + 16 + 1 + 32 + 7 = ~175 bytes
-- Plus row overhead (~20 bytes) = ~195 bytes per row
-- 10,000 rows ≈ 1.9 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign dimension, SCD Type 1: one row per campaign from marketing.campaigns, overwritten on change. Holds per-campaign budget and spend: sum them from this table, never through a fact. Business key is public_id. Unknown member at campaign_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by the facts. -1 is the unknown member. INT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'campaign_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business key: the public_id of the campaign in marketing.campaigns. All zeros for the unknown member. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Campaign name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of campaign. The ERP column type. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'campaign_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marketing channel the campaign runs on. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'channel';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'First day of the campaign. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'starts_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Last day of the campaign, on or after starts_on. DATE.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'ends_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Planned budget, in currency. Sum from this table, never through a fact. DECIMAL(19,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'budget';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Amount spent so far, in currency. Sum from this table, never through a fact. DECIMAL(19,2).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'actual_spend';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO 4217 currency of budget and actual_spend: BRL, MXN, EUR or USD. XXX for the unknown member. CHAR(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Customer segment the campaign targets. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'target_segment';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Current campaign state. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'campaign_status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'The owner''s public_id in human_resources.employees. NULL when the campaign has no owner. An attribute, not a foreign key. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'owner_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 when the campaign is soft-deleted in the ERP (status = 0). The row stays, because facts point at it. BIT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'is_deleted';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'SHA-256 of the attribute columns, so the load skips campaigns that have not changed. BINARY(32).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'row_hash';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the load last wrote this row, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_campaign',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
