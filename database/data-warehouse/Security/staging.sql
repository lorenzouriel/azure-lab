-- Switch-in tables for partition reloads: a fact's affected months are rebuilt
-- here, then switched into the fact. Never read for reporting.
CREATE SCHEMA [staging];
GO
