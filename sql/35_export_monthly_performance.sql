-- Read-only monthly reporting export.
-- Expected: 22 rows and 13 columns.

SELECT
    period_year,
    month,
    month_number,
    purchase_invoice_count,
    positive_merchandise_value,
    cancellation_merchandise_value,
    net_recorded_merchandise_value,
    average_purchase_invoice_value,
    ytd_purchase_invoice_count,
    ytd_positive_merchandise_value,
    ytd_cancellation_merchandise_value,
    ytd_net_recorded_merchandise_value,
    ytd_average_purchase_invoice_value
FROM analytics.monthly_performance_running_totals
ORDER BY month;
