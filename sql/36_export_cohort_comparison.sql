-- Read-only cohort export for Excel.
-- Expected: 6 rows and 12 columns.
-- Rates are fractions; changes remain percentage points.

SELECT
    followup_days,
    repeat_definition,
    paired_cohort_months,
    eligible_customers_2010,
    eligible_customers_2011,
    repeat_customers_2010,
    repeat_customers_2011,
    repeat_pct_2010 / 100.0 AS repeat_rate_2010,
    repeat_pct_2011 / 100.0 AS repeat_rate_2011,
    pooled_change_pp,
    month_standardized_repeat_pct_2011 / 100.0
        AS month_standardized_repeat_rate_2011,
    month_standardized_change_pp
FROM analytics.customer_cohort_comparison
ORDER BY followup_days,
    CASE repeat_definition
        WHEN 'Any subsequent invoice' THEN 1
        WHEN 'Later calendar day' THEN 2
        ELSE 3
    END;
