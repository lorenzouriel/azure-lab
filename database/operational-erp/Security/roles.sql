-- Database roles for the ERP: one role per kind of user.
-- Users are created per environment from Microsoft Entra ID (people, groups and
-- managed identities) and added to these roles. No logins, users or passwords
-- live in this project, and no rights are granted to users directly.
--
-- DENY wins over GRANT: it keeps a removed right removed even if a user is
-- later added to another role, such as db_datawriter.

------------------------------------------------------------
-- rcd_app: the ERP backend
------------------------------------------------------------
-- Reads and writes business data. Rows are removed only by soft delete
-- (status = 0), so DELETE is denied. Personal data stays masked unless the
-- backend's identity is also a member of rcd_pii_reader.
CREATE ROLE [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[master]          TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[sales]           TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[finance]         TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[warehouse]       TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[manufacturing]   TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[human_resources] TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[marketing]       TO [rcd_app];
GO
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[support]         TO [rcd_app];
GO
-- The stored procedures the backend calls.
GRANT EXECUTE ON SCHEMA::[app] TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[master]          TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[sales]           TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[finance]         TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[warehouse]       TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[manufacturing]   TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[human_resources] TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[marketing]       TO [rcd_app];
GO
DENY DELETE ON SCHEMA::[support]         TO [rcd_app];
GO

------------------------------------------------------------
-- rcd_api_reader: the read-only REST and GraphQL APIs (WS09)
------------------------------------------------------------
-- PLAN.md section 12: read-only access is enforced in the database, not only
-- in the API. The APIs read only the api views: active rows, public
-- identifiers, no masked columns, no human_resources data. The tables
-- themselves are denied; the views still read them, because every schema is
-- owned by dbo and SQL Server does not check rights on the tables a view
-- reads when they have the same owner.
CREATE ROLE [rcd_api_reader];
GO
GRANT SELECT ON SCHEMA::[api] TO [rcd_api_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[api] TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[master]          TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[sales]           TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[finance]         TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[warehouse]       TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[manufacturing]   TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[human_resources] TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[marketing]       TO [rcd_api_reader];
GO
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[support]         TO [rcd_api_reader];
GO

------------------------------------------------------------
-- rcd_etl_reader: Azure Data Factory loading the warehouse
------------------------------------------------------------
-- Reads every business schema, including the ledger views, for change-based
-- loads. Personal data stays masked, so it never reaches the warehouse
-- (PLAN.md section 7.1); the warehouse joins on id and public_id.
CREATE ROLE [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[master]          TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[sales]           TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[finance]         TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[warehouse]       TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[manufacturing]   TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[human_resources] TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[marketing]       TO [rcd_etl_reader];
GO
GRANT SELECT ON SCHEMA::[support]         TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[master]          TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[sales]           TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[finance]         TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[warehouse]       TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[manufacturing]   TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[human_resources] TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[marketing]       TO [rcd_etl_reader];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[support]         TO [rcd_etl_reader];
GO

------------------------------------------------------------
-- rcd_pii_reader: unmasked personal data
------------------------------------------------------------
-- Grants nothing to read on its own: it only removes the mask, column by
-- column, for a user who already reads these tables through another role.
-- Given to the ERP backend's identity; never to the APIs or Data Factory.
CREATE ROLE [rcd_pii_reader];
GO
GRANT UNMASK ON [master].[customers] ([name], [email], [phone], [cpf_or_cnpj]) TO [rcd_pii_reader];
GO
GRANT UNMASK ON [human_resources].[employees] ([name], [email], [salary]) TO [rcd_pii_reader];
GO
GRANT UNMASK ON [finance].[cards] ([card_code]) TO [rcd_pii_reader];
GO

------------------------------------------------------------
-- rcd_auditor: audit and finance control
------------------------------------------------------------
-- Reads the schemas that hold ledger tables, with their history tables and
-- ledger views, and can verify the ledger (sp_verify_database_ledger needs
-- VIEW LEDGER CONTENT). Personal data stays masked.
CREATE ROLE [rcd_auditor];
GO
GRANT SELECT ON SCHEMA::[finance]   TO [rcd_auditor];
GO
GRANT SELECT ON SCHEMA::[sales]     TO [rcd_auditor];
GO
GRANT SELECT ON SCHEMA::[warehouse] TO [rcd_auditor];
GO
GRANT VIEW LEDGER CONTENT TO [rcd_auditor];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[finance]   TO [rcd_auditor];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[sales]     TO [rcd_auditor];
GO
DENY INSERT, UPDATE, DELETE ON SCHEMA::[warehouse] TO [rcd_auditor];
GO
