-- Row-level security predicate for finance.expenses.
CREATE FUNCTION [security].[fn_expense_access_predicate] (@department AS NVARCHAR(20))
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
    SELECT 1 AS [fn_access_result]
    WHERE IS_ROLEMEMBER('rcd_finance_admin') = 1
       OR IS_ROLEMEMBER('db_owner') = 1
       OR CAST(SESSION_CONTEXT(N'department') AS NVARCHAR(20)) = @department;
GO
