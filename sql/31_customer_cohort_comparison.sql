-- Retail Sales and Customer Strategy
-- 31: Pool customer counts and assess cohort-month composition.
-- Run the entire file once in the project's pgAdmin Query Tool.
-- Prerequisite: analytics.customer_cohort_repeat_performance (script 30).
-- Creates one reporting view; no underlying customer or invoice records change.
-- For a later rerun of the report, select only the final SELECT.
--
-- Both definitions retain the frozen April-August cohorts, full 90-day
-- observation eligibility, and cutoff from scripts 29-30.
-- Pooled rates = total repeat customers / total eligible customers.
-- Do not take an unweighted average of monthly percentages.
-- Sensitivity: reweight the 2011 monthly rates using the 2010 cohort-size
-- distribution, separately at each horizon and for each event definition.
-- This adjusts month composition only. It does NOT correct unequal prior
-- observed history, missing IDs, cancellation effects or other selection.
-- Descriptive contrasts are not causal acquisition or retention estimates.

BEGIN;

CREATE VIEW analytics.customer_cohort_comparison AS
WITH monthly_counts AS (
    SELECT
        EXTRACT(YEAR FROM m.cohort_month)::INTEGER AS cohort_year,
        EXTRACT(MONTH FROM m.cohort_month)::INTEGER AS month_number,
        m.followup_days,
        m.eligible_customers,
        d.repeat_definition,
        d.repeat_customers
    FROM analytics.customer_cohort_repeat_performance AS m
    CROSS JOIN LATERAL (
        VALUES
            ('Any subsequent invoice', m.repeat_customers),
            ('Later calendar day', m.later_day_repeat_customers)
    ) AS d(repeat_definition, repeat_customers)
),
paired_months AS (
    SELECT
        p.month_number,
        p.followup_days,
        p.repeat_definition,
        p.eligible_customers AS customers_2010,
        c.eligible_customers AS customers_2011,
        p.repeat_customers AS repeats_2010,
        c.repeat_customers AS repeats_2011
    FROM monthly_counts AS p
    JOIN monthly_counts AS c
      ON c.month_number = p.month_number
     AND c.followup_days = p.followup_days
     AND c.repeat_definition = p.repeat_definition
    WHERE p.cohort_year = 2010
      AND c.cohort_year = 2011
      AND p.month_number BETWEEN 4 AND 8
),
summary AS (
    SELECT
        followup_days,
        repeat_definition,
        COUNT(DISTINCT month_number) AS paired_cohort_months,
        SUM(customers_2010) AS eligible_customers_2010,
        SUM(customers_2011) AS eligible_customers_2011,
        SUM(repeats_2010) AS repeat_customers_2010,
        SUM(repeats_2011) AS repeat_customers_2011,
        100.0 * SUM(repeats_2010) / NULLIF(SUM(customers_2010), 0)
            AS repeat_pct_2010,
        100.0 * SUM(repeats_2011) / NULLIF(SUM(customers_2011), 0)
            AS repeat_pct_2011,
        SUM(
            100.0 * repeats_2011 / NULLIF(customers_2011, 0)
                * customers_2010
        ) / NULLIF(SUM(customers_2010), 0)
            AS month_standardized_repeat_pct_2011
    FROM paired_months
    GROUP BY followup_days, repeat_definition
)
SELECT
    followup_days,
    repeat_definition,
    paired_cohort_months,
    eligible_customers_2010,
    eligible_customers_2011,
    repeat_customers_2010,
    repeat_customers_2011,
    repeat_pct_2010,
    repeat_pct_2011,
    repeat_pct_2011 - repeat_pct_2010 AS pooled_change_pp,
    month_standardized_repeat_pct_2011,
    month_standardized_repeat_pct_2011 - repeat_pct_2010
        AS month_standardized_change_pp
FROM summary;

COMMENT ON VIEW analytics.customer_cohort_comparison IS
'Descriptive April-August 2010/2011 first-observed customer repeat-invoice comparisons at 30/60/90 elapsed days. Pooled rates use summed customer counts. Month-standardized 2011 rates use 2010 monthly cohort-size weights. Standardization addresses month composition only; unequal prior observation history and other selection remain. Same-day and later-day definitions are shown separately.';

COMMIT;

-- Expect six rows, each with paired_cohort_months = 5.
-- Stored eligible customer counts should be 1,164 (2010) and 533 (2011)
-- for EACH row. Do not add these repeated denominators across the six rows.
-- 90-day controls derived from script 30's shared output:
-- Any subsequent invoice: 481/1164 vs 251/533.
-- Later calendar day: 448/1164 vs 238/533.
-- Thus pooled 90-day changes round to +5.77 and +6.16 percentage points.
-- Month-standardized changes should round to +4.90 and +5.39 points.
-- The SQL has not been executed against the user's database by this assistant.

SELECT
    followup_days,
    repeat_definition,
    paired_cohort_months,
    ROUND(repeat_pct_2010, 2) AS repeat_pct_2010,
    ROUND(repeat_pct_2011, 2) AS repeat_pct_2011,
    ROUND(pooled_change_pp, 2) AS pooled_change_pp,
    ROUND(month_standardized_repeat_pct_2011, 2)
        AS month_standardized_repeat_pct_2011,
    ROUND(month_standardized_change_pp, 2)
        AS month_standardized_change_pp
FROM analytics.customer_cohort_comparison
ORDER BY followup_days,
    CASE repeat_definition
        WHEN 'Any subsequent invoice' THEN 1
        ELSE 2
    END;
