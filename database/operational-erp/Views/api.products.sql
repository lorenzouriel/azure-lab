-- Product master, each product identified by its SKU code.
-- API view: active rows only (status <> 0), public identifiers instead of
-- internal ids, no masked columns and no employee references. Read-only.
-- Referenced records are still shown when they have been soft deleted.
-- SCHEMABINDING stops the tables changing under the view.
CREATE VIEW [api].[products]
WITH SCHEMABINDING
AS
SELECT
    p.[public_id],
    p.[sku],
    p.[name],
    p.[category],
    p.[subcategory],
    p.[brand],
    p.[cost],
    p.[price],
    p.[currency],
    p.[margin],
    s.[public_id] AS [supplier_public_id],
    p.[weight_kg],
    p.[launched_on],
    p.[is_active],
    p.[created_at],
    p.[updated_at]
FROM [master].[products] AS p
INNER JOIN [master].[suppliers] AS s ON s.[id] = p.[supplier_id]
WHERE p.[status] <> 0;
GO

------------------------------------------------------------
-- VIEW DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product master, each product identified by its SKU code. API view: active rows only, public identifiers only, read-only.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the product. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Stock keeping unit, format XXX-NNNNN: the business code of the product. Unique. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'sku';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product name. NVARCHAR(100).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'name';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Product category, such as Audio, Computing or Smart Home. NVARCHAR(30).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'category';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Finer grouping within the category. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'subcategory';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Brand name. NVARCHAR(40).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'brand';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit cost to RCD Corp, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'cost';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit list price, in the currency of the row. DECIMAL(19, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'price';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'ISO currency code: BRL, MXN, EUR or USD. CHAR(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'currency';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Gross margin ratio, price minus cost divided by price. Stored as loaded, not computed by the database. DECIMAL(6, 4).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'margin';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Supplier of the product. Public identifier from master.suppliers.public_id. The record may since have been soft deleted. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'supplier_public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Unit weight in kilograms. DECIMAL(8, 2).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'weight_kg';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the product was launched. DATE.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'launched_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'1 if the product is still sold, 0 if discontinued. BIT.',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'is_active';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'api',
    @level1type = N'View',   @level1name = N'products',
    @level2type = N'Column', @level2name = N'updated_at';
GO
