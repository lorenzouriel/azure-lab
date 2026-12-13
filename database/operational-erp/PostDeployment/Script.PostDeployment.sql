-- Post-deployment script for rcd_erp.
PRINT '=== PostDeployment: start ===';
GO

DECLARE @property_count INT;
SELECT @property_count = COUNT(*) FROM sys.extended_properties WHERE [name] = N'MS_Description';
PRINT '  extended properties: ' + CAST(@property_count AS VARCHAR(10));
GO

PRINT '=== PostDeployment: complete ===';
GO
