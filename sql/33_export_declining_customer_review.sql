-- Retail Sales and Customer Strategy
-- 33: Export the full reconciled customer review table for Excel.
-- Read-only: safe to rerun; creates no database objects.
-- Prerequisite: analytics.declining_customer_review (script 32).
-- Run this whole file in the project database's pgAdmin Query Tool.
--
-- Expected: 1,517 DATA rows, one per customer, ordered by review_rank.
-- This SELECT intentionally has no top-20 filter and no LIMIT.
-- Export the result as UTF-8 CSV with column headers to the local project:
-- data/processed/declining_customer_review.csv
-- This SQL returns rows; the pgAdmin results export button writes the CSV.
-- No CSV has been generated on the user's computer by this script alone.
--
-- Retain the original numeric precision. In Excel, format currency to two
-- decimal places for display, without rounding each underlying value.
-- Import customer_key as text, dates as dates, counts as whole numbers,
-- and monetary/rate columns as numbers. CSV itself stores no Excel types.
-- Snapshot: November 30, 2011; comparisons: Jan-Nov 2010 versus Jan-Nov 2011.
-- Rates are already on a 0-100 scale; cumulative_decline_share_pct = 24.18
-- means 24.18%, not 2,418%. Do not apply a standard Excel percentage format
-- directly to that field unless dividing it by 100 in a separate column.

SELECT
    review_rank,
    customer_key,
    review_as_of_date,
    purchase_invoices_2010,
    purchase_invoices_2011,
    positive_value_2010,
    positive_value_2011,
    positive_value_decline,
    average_invoice_value_2010,
    average_invoice_value_2011,
    cancellation_value_2010,
    cancellation_value_2011,
    net_recorded_value_2010,
    net_recorded_value_2011,
    net_recorded_value_change,
    last_positive_purchase_date,
    days_since_last_positive_purchase,
    invoice_direction,
    average_value_direction,
    suggested_review_focus,
    cumulative_decline_share_pct
FROM analytics.declining_customer_review
ORDER BY review_rank;
