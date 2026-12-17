-- Movement type: the six kinds of stock movement and the direction each
-- moves stock. Used by fact_stock_movement.
-- Seeded by the post-deployment script. No public_id (not an ERP row) and
-- no SCD.
-- direction mirrors warehouse.stock_movements.signed_quantity in the ERP:
-- inbound and return add (+1); outbound, transfer, adjustment and
-- damage_write_off subtract (-1). A transfer is recorded only as an outflow.
-- The key is SMALLINT, not TINYINT: TINYINT cannot hold the unknown member's -1.
-- Unknown member: movement_type_key -1, movement_type 'Unknown', direction 0.
CREATE TABLE [dw].[dim_movement_type]
(
    [movement_type_key] SMALLINT IDENTITY(1,1) NOT NULL, -- 2 bytes
    [movement_type]     VARCHAR(20)            NOT NULL, -- ~9 bytes avg (20 bytes max)
    [direction]         SMALLINT               NOT NULL, -- 2 bytes
    [loaded_at]         DATETIME2(3)           NOT NULL  -- 7 bytes
        CONSTRAINT [DF_dim_movement_type_loaded_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_dim_movement_type] PRIMARY KEY CLUSTERED ([movement_type_key])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ_dim_movement_type_movement_type] UNIQUE ([movement_type])
        WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [CK_dim_movement_type_direction] CHECK ([direction] IN (-1, 0, 1))
);
-- Estimated row size: 2 + 9 + 2 + 7 = ~20 bytes
-- Plus row overhead (~11 bytes) = ~31 bytes per row
-- 7 rows: under one page
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Movement type: the six kinds of stock movement and the direction each moves stock, seeded by the post-deployment script. Used by fact_stock_movement. Unknown member at movement_type_key -1.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_movement_type';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Surrogate key, used by fact_stock_movement. -1 is the unknown member. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_movement_type',
    @level2type = N'Column', @level2name = N'movement_type_key';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Kind of movement, as in the ERP: inbound, outbound, transfer, adjustment, return or damage_write_off. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_movement_type',
    @level2type = N'Column', @level2name = N'movement_type';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'+1 when the movement adds stock, -1 when it removes stock, 0 for the unknown member. Mirrors the sign of signed_quantity in the ERP. SMALLINT.',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_movement_type',
    @level2type = N'Column', @level2name = N'direction';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'When the row was written, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'dw',
    @level1type = N'Table',  @level1name = N'dim_movement_type',
    @level2type = N'Column', @level2name = N'loaded_at';
GO
