/*
Post-deployment script for rcd_dw. Runs after every deployment.

Seeds what the loads rely on:
  1. The unknown member, key -1, of every dimension.
  2. dim_date, 2015-01-01 to 2035-12-31.
  3. dim_plant, dim_currency, dim_movement_type, dim_run_profile and
     dim_attendance_status. The loads fill dim_order_profile and
     dim_card_txn_profile.

Every insert is guarded by NOT EXISTS, so running it again changes nothing.
Existing rows are never updated: to change a seed value, change it in a
migration script, not here.

São Paulo is non-ASCII: run with sqlcmd -f 65001 if not deploying with
SqlPackage.
*/
SET NOCOUNT ON;
GO

------------------------------------------------------------
-- 1. UNKNOWN MEMBERS (key -1)
-- Text 'Unknown', country 'ZZ', currency 'XXX', public_id all zeros,
-- dates 1900-01-01, amounts 0, row_hash all zeros.
------------------------------------------------------------

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_date] WHERE [date_key] = -1)
    INSERT INTO [dw].[dim_date]
        ([date_key], [full_date], [year], [half], [quarter], [month], [month_name],
         [year_month], [day_of_month], [day_of_week], [day_name], [iso_year],
         [iso_week], [is_weekend])
    VALUES
        (-1, '1900-01-01', 1900, 'Unknown', 1, 1, 'Unknown',
         190001, 1, 1, 'Unknown', 1900,
         1, 0);
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_plant] WHERE [plant_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_plant] ON;
    INSERT INTO [dw].[dim_plant] ([plant_key], [plant_name], [country])
    VALUES (-1, N'Unknown', 'ZZ');
    SET IDENTITY_INSERT [dw].[dim_plant] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_currency] WHERE [currency_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_currency] ON;
    INSERT INTO [dw].[dim_currency] ([currency_key], [currency_code], [name])
    VALUES (-1, 'XXX', N'Unknown');
    SET IDENTITY_INSERT [dw].[dim_currency] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_customer] WHERE [customer_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_customer] ON;
    INSERT INTO [dw].[dim_customer]
        ([customer_key], [public_id], [segment], [ltv_tier], [country], [state],
         [city], [preferred_channel], [signed_up_on], [is_deleted], [row_hash],
         [valid_from], [valid_to], [is_current])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', 'Unknown', 'Unknown', 'ZZ', N'Unknown',
         N'Unknown', 'Unknown', '1900-01-01', 0, CAST(0x00 AS BINARY(32)),
         '1900-01-01', '9999-12-31', 1);
    SET IDENTITY_INSERT [dw].[dim_customer] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_product] WHERE [product_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_product] ON;
    INSERT INTO [dw].[dim_product]
        ([product_key], [public_id], [sku], [name], [category], [subcategory], [brand],
         [supplier_public_id], [supplier_name], [supplier_country], [cost], [price],
         [currency], [weight_kg], [launched_on], [is_active], [is_deleted], [row_hash],
         [valid_from], [valid_to], [is_current])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', 'UNKNOWN', N'Unknown', N'Unknown', N'Unknown', N'Unknown',
         '00000000-0000-0000-0000-000000000000', N'Unknown', 'ZZ', 0, 0,
         'XXX', 0, '1900-01-01', 0, 0, CAST(0x00 AS BINARY(32)),
         '1900-01-01', '9999-12-31', 1);
    SET IDENTITY_INSERT [dw].[dim_product] OFF;
END
GO

-- level is VARCHAR(5), so the unknown member uses 'UNK' there.
IF NOT EXISTS (SELECT 1 FROM [dw].[dim_employee] WHERE [employee_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_employee] ON;
    INSERT INTO [dw].[dim_employee]
        ([employee_key], [public_id], [department], [role], [level], [location],
         [country], [manager_public_id], [employment_type], [hired_on], [is_deleted],
         [row_hash], [valid_from], [valid_to], [is_current])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'Unknown', N'Unknown', 'UNK', N'Unknown',
         'ZZ', NULL, 'Unknown', '1900-01-01', 0,
         CAST(0x00 AS BINARY(32)), '1900-01-01', '9999-12-31', 1);
    SET IDENTITY_INSERT [dw].[dim_employee] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_supplier] WHERE [supplier_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_supplier] ON;
    INSERT INTO [dw].[dim_supplier]
        ([supplier_key], [public_id], [name], [country], [rating], [lead_time_days],
         [payment_terms], [category], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'Unknown', 'ZZ', 0, 0,
         'Unknown', 'Unknown', 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_supplier] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_store] WHERE [store_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_store] ON;
    INSERT INTO [dw].[dim_store]
        ([store_key], [public_id], [name], [region], [country], [city], [store_type],
         [opened_on], [size_sqm], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'Unknown', N'Unknown', 'ZZ', N'Unknown', 'Unknown',
         '1900-01-01', 0, 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_store] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_warehouse] WHERE [warehouse_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_warehouse] ON;
    INSERT INTO [dw].[dim_warehouse]
        ([warehouse_key], [public_id], [name], [location], [country], [capacity_m3],
         [warehouse_type], [manager_public_id], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'Unknown', N'Unknown', 'ZZ', 0,
         'Unknown', NULL, 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_warehouse] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_machine] WHERE [machine_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_machine] ON;
    INSERT INTO [dw].[dim_machine]
        ([machine_key], [public_id], [machine_code], [plant_name], [model],
         [installed_on], [is_active], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'UNKNOWN', N'Unknown', N'Unknown',
         NULL, 0, 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_machine] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_account] WHERE [account_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_account] ON;
    INSERT INTO [dw].[dim_account]
        ([account_key], [public_id], [account_code], [name], [account_type],
         [is_active], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', 'UNKNOWN', N'Unknown', 'Unknown',
         0, 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_account] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_card] WHERE [card_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_card] ON;
    INSERT INTO [dw].[dim_card]
        ([card_key], [public_id], [card_status], [issued_on], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', 'unknown', '1900-01-01', 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_card] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_campaign] WHERE [campaign_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_campaign] ON;
    INSERT INTO [dw].[dim_campaign]
        ([campaign_key], [public_id], [name], [campaign_type], [channel], [starts_on],
         [ends_on], [budget], [actual_spend], [currency], [target_segment],
         [campaign_status], [owner_public_id], [is_deleted], [row_hash])
    VALUES
        (-1, '00000000-0000-0000-0000-000000000000', N'Unknown', 'Unknown', 'Unknown', '1900-01-01',
         '1900-01-01', 0, 0, 'XXX', 'Unknown',
         'Unknown', NULL, 0, CAST(0x00 AS BINARY(32)));
    SET IDENTITY_INSERT [dw].[dim_campaign] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_order_profile] WHERE [order_profile_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_order_profile] ON;
    INSERT INTO [dw].[dim_order_profile]
        ([order_profile_key], [channel], [marketplace], [order_status], [has_promo])
    VALUES (-1, 'Unknown', 'Unknown', 'Unknown', 0);
    SET IDENTITY_INSERT [dw].[dim_order_profile] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_movement_type] WHERE [movement_type_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_movement_type] ON;
    INSERT INTO [dw].[dim_movement_type]
        ([movement_type_key], [movement_type], [direction])
    VALUES (-1, 'Unknown', 0);
    SET IDENTITY_INSERT [dw].[dim_movement_type] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_card_txn_profile] WHERE [card_txn_profile_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_card_txn_profile] ON;
    INSERT INTO [dw].[dim_card_txn_profile]
        ([card_txn_profile_key], [merchant_category], [card_transaction_status])
    VALUES (-1, 'Unknown', 'Unknown');
    SET IDENTITY_INSERT [dw].[dim_card_txn_profile] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_run_profile] WHERE [run_profile_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_run_profile] ON;
    INSERT INTO [dw].[dim_run_profile]
        ([run_profile_key], [run_status], [shift])
    VALUES (-1, 'Unknown', 'Unknown');
    SET IDENTITY_INSERT [dw].[dim_run_profile] OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM [dw].[dim_attendance_status] WHERE [attendance_status_key] = -1)
BEGIN
    SET IDENTITY_INSERT [dw].[dim_attendance_status] ON;
    INSERT INTO [dw].[dim_attendance_status]
        ([attendance_status_key], [attendance_status], [counts_as_worked])
    VALUES (-1, 'Unknown', 0);
    SET IDENTITY_INSERT [dw].[dim_attendance_status] OFF;
END
GO

------------------------------------------------------------
-- 2. CALENDAR: dim_date, 2015-01-01 to 2035-12-31
-- Independent of server settings:
--   day_of_week counts from 1900-01-01, a Monday, so Monday = 1 whatever
--   DATEFIRST is; names use CHOOSE, not DATENAME, so the server language
--   does not matter; iso_year is the year of the week's Thursday.
------------------------------------------------------------

WITH [digits] AS (
    SELECT [n] FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS [d]([n])
),
[numbers] AS (
    SELECT [a].[n] + 10 * [b].[n] + 100 * [c].[n] + 1000 * [d].[n] AS [n]
    FROM [digits] AS [a]
    CROSS JOIN [digits] AS [b]
    CROSS JOIN [digits] AS [c]
    CROSS JOIN [digits] AS [d]
),
[dates] AS (
    SELECT DATEADD(DAY, [n], CAST('2015-01-01' AS DATE)) AS [d]
    FROM [numbers]
    WHERE [n] <= DATEDIFF(DAY, '2015-01-01', '2035-12-31')
),
[days] AS (
    SELECT [d],
           YEAR([d]) * 10000 + MONTH([d]) * 100 + DAY([d]) AS [date_key],
           (DATEDIFF(DAY, '1900-01-01', [d]) % 7) + 1      AS [dow]
    FROM [dates]
)
INSERT INTO [dw].[dim_date]
    ([date_key], [full_date], [year], [half], [quarter], [month], [month_name],
     [year_month], [day_of_month], [day_of_week], [day_name], [iso_year],
     [iso_week], [is_weekend])
SELECT
    [date_key],
    [d],
    YEAR([d]),
    CONCAT(YEAR([d]), '-H', CASE WHEN MONTH([d]) <= 6 THEN 1 ELSE 2 END),
    DATEPART(QUARTER, [d]),
    MONTH([d]),
    CHOOSE(MONTH([d]), 'January', 'February', 'March', 'April', 'May', 'June',
                       'July', 'August', 'September', 'October', 'November', 'December'),
    YEAR([d]) * 100 + MONTH([d]),
    DAY([d]),
    [dow],
    CHOOSE([dow], 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'),
    YEAR(DATEADD(DAY, 4 - [dow], [d])),
    DATEPART(ISO_WEEK, [d]),
    CASE WHEN [dow] >= 6 THEN 1 ELSE 0 END
FROM [days]
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_date] AS [x] WHERE [x].[date_key] = [days].[date_key]);
GO

------------------------------------------------------------
-- 3. SEED ROWS: plants, currencies, movement types, run profiles and
--    attendance statuses
-- Matched by their business key, so the IDENTITY keys never matter.
------------------------------------------------------------

INSERT INTO [dw].[dim_plant] ([plant_name], [country])
SELECT [s].[plant_name], [s].[country]
FROM (VALUES (N'São Paulo', 'BR'),
             (N'Manaus',    'BR'),
             (N'Monterrey', 'MX')) AS [s]([plant_name], [country])
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_plant] AS [p] WHERE [p].[plant_name] = [s].[plant_name]);
GO

INSERT INTO [dw].[dim_currency] ([currency_code], [name])
SELECT [s].[currency_code], [s].[name]
FROM (VALUES ('BRL', N'Brazilian real'),
             ('MXN', N'Mexican peso'),
             ('EUR', N'Euro'),
             ('USD', N'US dollar')) AS [s]([currency_code], [name])
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_currency] AS [c] WHERE [c].[currency_code] = [s].[currency_code]);
GO

-- direction mirrors signed_quantity in warehouse.stock_movements.
INSERT INTO [dw].[dim_movement_type] ([movement_type], [direction])
SELECT [s].[movement_type], [s].[direction]
FROM (VALUES ('inbound',           1),
             ('return',            1),
             ('outbound',         -1),
             ('transfer',         -1),
             ('adjustment',       -1),
             ('damage_write_off', -1)) AS [s]([movement_type], [direction])
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_movement_type] AS [m] WHERE [m].[movement_type] = [s].[movement_type]);
GO

-- All nine combinations the ERP allows.
INSERT INTO [dw].[dim_run_profile] ([run_status], [shift])
SELECT [r].[run_status], [h].[shift]
FROM (VALUES ('completed'), ('cancelled'), ('scrapped')) AS [r]([run_status])
CROSS JOIN (VALUES ('morning'), ('afternoon'), ('night')) AS [h]([shift])
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_run_profile] AS [p]
                  WHERE [p].[run_status] = [r].[run_status] AND [p].[shift] = [h].[shift]);
GO

-- counts_as_worked follows the hours check on human_resources.attendance.
INSERT INTO [dw].[dim_attendance_status] ([attendance_status], [counts_as_worked])
SELECT [s].[attendance_status], [s].[counts_as_worked]
FROM (VALUES ('present',    1),
             ('late',       1),
             ('remote',     1),
             ('absent',     0),
             ('sick_leave', 0),
             ('holiday',    0)) AS [s]([attendance_status], [counts_as_worked])
WHERE NOT EXISTS (SELECT 1 FROM [dw].[dim_attendance_status] AS [a] WHERE [a].[attendance_status] = [s].[attendance_status]);
GO

PRINT 'rcd_dw post-deployment: unknown members, calendar and seed rows in place.';
GO
