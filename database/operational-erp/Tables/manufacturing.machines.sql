-- Machine register: the equipment on the factory floor that maintenance work orders refer to.
CREATE TABLE [manufacturing].[machines]
(
    [machine_id]    NVARCHAR(12)     NOT NULL, -- ~22 bytes avg (24 bytes max)
    [factory]       NVARCHAR(20)     NOT NULL, -- ~16 bytes avg (40 bytes max)
    [model]         NVARCHAR(60)     NULL,     -- ~40 bytes assumed (120 bytes max)
    [installed_at]  DATE             NULL,     -- 3 bytes
    [is_active]     BIT              NOT NULL, -- 1 byte
    CONSTRAINT [PK_machines] PRIMARY KEY CLUSTERED ([machine_id]),
    CONSTRAINT [CK_machines_factory] CHECK ([factory] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_machines_machine_id] CHECK ([machine_id] LIKE N'MCH-___-[0-9][0-9][0-9]')
);
-- Estimated row size: 22 + 16 + 40 + 3 + 1 = ~82 bytes
-- Plus row overhead (~15 bytes) = ~97 bytes per row
-- 1 million rows ≈ 93 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine register: the equipment on the factory floor that maintenance work orders refer to.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Machine code, format MCH-FAC-NNN, where FAC is taken from the factory name; primary key. NVARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'machine_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Factory where the machine is installed: Sao Paulo, Manaus or Monterrey. Trust this over maintenance_events.factory. NVARCHAR(20).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'factory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Manufacturer model of the machine; NULL if unknown. NVARCHAR(60).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'model';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the machine was installed; NULL if unknown. DATE.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'installed_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the machine is in service, 0 if retired. BIT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'is_active';
GO
