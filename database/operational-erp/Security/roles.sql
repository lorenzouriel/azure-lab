-- Database roles for the ERP: one role per way the database is used.
-- Logins and users are environment-specific and are not created here.
CREATE ROLE [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[reporting] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[finance] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[warehouse] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[manufacturing] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[human_resources] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[master] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[sales] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[marketing] TO [rcd_reader];
GO
GRANT SELECT ON SCHEMA::[support] TO [rcd_reader];
GO

CREATE ROLE [rcd_analyst];
GO
GRANT SELECT ON SCHEMA::[reporting] TO [rcd_analyst];
GO

CREATE ROLE [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[finance] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[warehouse] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[manufacturing] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[human_resources] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[master] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[sales] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[marketing] TO [rcd_loader];
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::[support] TO [rcd_loader];
GO

CREATE ROLE [rcd_finance_admin];
GO
GRANT SELECT ON SCHEMA::[finance] TO [rcd_finance_admin];
GO

CREATE ROLE [rcd_maintenance];
GO
GRANT EXECUTE ON SCHEMA::[maintenance] TO [rcd_maintenance];
GO
GRANT SELECT  ON SCHEMA::[maintenance] TO [rcd_maintenance];
GO
