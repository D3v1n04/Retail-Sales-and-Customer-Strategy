-- Retail Sales and Customer Strategy
-- 34: Monthly merchandise performance and year-to-date running totals.
-- Run this ENTIRE file once in the project database's pgAdmin Query Tool.
-- Prerequisite: analytics.monthly_merchandise_performance (script 14).
-- Creates a new reporting view. Original records and prior views are retained.
-- To rerun the controls only, select the final WITH annual_controls ... SELECT.
--
-- Scope: ALL merchandise activity in January-November 2010 and 2011,
-- including purchase invoices without customer IDs. This is NOT limited
-- to the 1,517 customers in the separate declining-customer review table.
-- December is excluded from BOTH years for comparable reporting windows.
-- There should be 22 monthly rows: 11 per year.
--
-- Running totals restart each January. Invoice counts are additive;
-- monthly distinct-customer counts would not be additive.
-- Cancellation values remain signed. Net recorded merchandise value is
-- positive merchandise value plus recorded-period cancellation deductions.
-- It is not profit, audited revenue, cash received, or matched-order returns.
-- YTD average invoice value = YTD positive value / YTD purchase invoices,
-- not an unweighted average of the monthly averages.
-- Preserve numeric precision in the view; round only the displayed controls.

BEGIN;

CREATE VIEW analytics.monthly_performance_running_totals AS
WITH comparable_months AS (
    SELECT
        EXTRACT(YEAR FROM m.month)::INTEGER AS period_year,
        m.month,
        EXTRACT(MONTH FROM m.month)::INTEGER AS month_number,
        m.purchase_invoice_count,
        m.positive_merchandise_value,
        m.cancellation_merchandise_value,
        m.net_recorded_merchandise_value
    FROM analytics.monthly_merchandise_performance AS m
    WHERE m.month >= DATE '2010-01-01'
      AND m.month < DATE '2011-12-01'
      AND EXTRACT(MONTH FROM m.month) BETWEEN 1 AND 11
),
running_totals AS (
    SELECT
        c.*,
        SUM(purchase_invoice_count) OVER year_to_date
            AS ytd_purchase_invoice_count,
        SUM(positive_merchandise_value) OVER year_to_date
            AS ytd_positive_merchandise_value,
        SUM(cancellation_merchandise_value) OVER year_to_date
            AS ytd_cancellation_merchandise_value,
        SUM(net_recorded_merchandise_value) OVER year_to_date
            AS ytd_net_recorded_merchandise_value
    FROM comparable_months AS c
    WINDOW year_to_date AS (
        PARTITION BY period_year
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )
)
SELECT
    period_year,
    month,
    month_number,
    purchase_invoice_count,
    positive_merchandise_value,
    cancellation_merchandise_value,
    net_recorded_merchandise_value,
    positive_merchandise_value / NULLIF(purchase_invoice_count, 0)
        AS average_purchase_invoice_value,
    ytd_purchase_invoice_count,
    ytd_positive_merchandise_value,
    ytd_cancellation_merchandise_value,
    ytd_net_recorded_merchandise_value,
    ytd_positive_merchandise_value / NULLIF(ytd_purchase_invoice_count, 0)
        AS ytd_average_purchase_invoice_value
FROM running_totals;

COMMENT ON VIEW analytics.monthly_performance_running_totals IS
'Monthly and January-reset YTD merchandise performance for comparable January-November windows in 2010 and 2011. Includes all purchase invoices regardless of customer identification, rather than only declining customers. Cancellations remain signed and use recorded periods. YTD average invoice value is calculated from cumulative positive value and cumulative invoice counts. Monthly and YTD figures must not be summed together; net recorded merchandise value is not audited revenue or profit.';

COMMIT;

-- CONTROL OUTPUT: expect two rows, each with 11 months and PASS.
-- identity_issues must be zero in BOTH rows.
-- Each November YTD endpoint must equal the sum of the year's monthly data.
-- Do not sum the YTD column itself: that would repeatedly count earlier months.
-- Expected full-period controls (GBP):
-- 2010: 18,077 invoices; positive 8,628,418.42;
--       cancellation -221,407.48; net 8,407,010.94.
-- 2011: 17,407 invoices; positive 8,878,008.02;
--       cancellation -286,989.56; net 8,591,018.46.

WITH annual_controls AS (
    SELECT
        period_year,
        COUNT(*) AS months_present,
        COUNT(DISTINCT month_number) AS distinct_months,
        SUM(purchase_invoice_count) AS purchase_invoices,
        SUM(positive_merchandise_value) AS positive_value,
        SUM(cancellation_merchandise_value) AS cancellation_value,
        SUM(net_recorded_merchandise_value) AS net_value,
        MAX(ytd_purchase_invoice_count) FILTER (WHERE month_number = 11)
            AS november_ytd_invoices,
        MAX(ytd_positive_merchandise_value) FILTER (WHERE month_number = 11)
            AS november_ytd_positive_value,
        MAX(ytd_cancellation_merchandise_value) FILTER (WHERE month_number = 11)
            AS november_ytd_cancellation_value,
        MAX(ytd_net_recorded_merchandise_value) FILTER (WHERE month_number = 11)
            AS november_ytd_net_value,
        COUNT(*) FILTER (
            WHERE net_recorded_merchandise_value
                IS DISTINCT FROM positive_merchandise_value
                    + cancellation_merchandise_value
               OR ytd_net_recorded_merchandise_value
                IS DISTINCT FROM ytd_positive_merchandise_value
                    + ytd_cancellation_merchandise_value
        ) AS identity_issues
    FROM analytics.monthly_performance_running_totals
    GROUP BY period_year
)
SELECT
    period_year,
    months_present,
    purchase_invoices,
    ROUND(positive_value, 2) AS positive_value,
    ROUND(cancellation_value, 2) AS cancellation_value,
    ROUND(net_value, 2) AS net_value,
    CASE
        WHEN months_present = 11
         AND distinct_months = 11
         AND purchase_invoices = november_ytd_invoices
         AND positive_value = november_ytd_positive_value
         AND cancellation_value = november_ytd_cancellation_value
         AND net_value = november_ytd_net_value
         AND identity_issues = 0
            THEN 'PASS'
        ELSE 'CHECK'
    END AS coverage_and_ytd_check,
    identity_issues
FROM annual_controls
ORDER BY period_year;

-- After the controls pass, the following READ-ONLY query can be run separately
-- to export the full 22-row, 13-column monthly table to Excel:
-- SELECT * FROM analytics.monthly_performance_running_totals ORDER BY month;
-- Suggested local CSV: data/processed/monthly_performance_running_totals.csv
