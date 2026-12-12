-- The security policy that binds security.fn_expense_access_predicate to
-- finance.expenses -- created disabled.
CREATE SECURITY POLICY [security].[expense_access_policy]
    ADD FILTER PREDICATE [security].[fn_expense_access_predicate]([department])
        ON [finance].[expenses]
    WITH (STATE = OFF);
GO
