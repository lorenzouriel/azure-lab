-- master.customers -- uniqueness among records that are not soft deleted.
CREATE UNIQUE NONCLUSTERED INDEX [UX_customers_email]
    ON [master].[customers] ([email])
    WHERE [status] <> 0;
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_customers_cpf_or_cnpj]
    ON [master].[customers] ([cpf_or_cnpj])
    WHERE [status] <> 0;
GO
