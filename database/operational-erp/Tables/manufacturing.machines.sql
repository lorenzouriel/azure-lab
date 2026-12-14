-- Machine register: the equipment on the factory floor that maintenance work orders refer to.
CREATE TABLE [manufacturing].[machines]
(
    [id]             INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]      UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_machines_public_id] DEFAULT NEWID(),
    [machine_code]   NVARCHAR(12)      NOT NULL, -- ~22 bytes avg (24 bytes max)
    [factory]        NVARCHAR(20)      NOT NULL, -- ~16 bytes avg (40 bytes max)
    [model]          NVARCHAR(60)      NULL,     -- ~40 bytes assumed (120 bytes max)
    [installed_on]   DATE              NULL,     -- 3 bytes
    [is_active]      BIT               NOT NULL, -- 1 byte
    [status]         TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_machines_status] DEFAULT 1,
    [created_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_machines_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]     DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_machines_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_machines] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_machines_public_id] UNIQUE ([public_id]),
    CONSTRAINT [UQ_machines_machine_code] UNIQUE ([machine_code]),
    CONSTRAINT [CK_machines_factory] CHECK ([factory] IN (N'São Paulo', N'Manaus', N'Monterrey')),
    CONSTRAINT [CK_machines_machine_code] CHECK ([machine_code] LIKE N'MCH-___-[0-9][0-9][0-9]')
);
-- Estimated row size: 4 + 16 + 22 + 16 + 40 + 3 + 1 + 1 + 7 + 7 = ~117 bytes
-- Plus row overhead (~16 bytes) = ~133 bytes per row
-- 1 million rows ≈ 127 MB (uncompressed, indexes not included)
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
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the machine, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Business code of the machine, format MCH-FAC-NNN, where FAC is taken from the factory name. Unique. NVARCHAR(12).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'machine_code';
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
    @level2type = N'Column', @level2name = N'installed_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the machine is in service, 0 if retired. BIT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'manufacturing',
    @level1type = N'Table',  @level1name = N'machines',
    @level2type = N'Column', @level2name = N'updated_at';
GO
