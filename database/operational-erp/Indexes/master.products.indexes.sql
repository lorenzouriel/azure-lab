-- master.products -- foreign key support.
CREATE NONCLUSTERED INDEX [IX_products_supplier_id]
    ON [master].[products] ([supplier_id]);
GO
