-- Retail Sales and Customer Strategy
-- 30: Repeat positive-merchandise invoice activity within 30, 60 and 90 days.
-- Run this ENTIRE file once in the pgAdmin Query Tool for the project database.
-- Prerequisite: analytics.customer_first_observed_purchase from script 29.
-- Creates a new reporting view. No source records are modified.
-- To rerun the output alone, select the final SELECT statement.
--
-- Frozen cohort definition: first OBSERVED identified purchase invoice in
-- April-August 2010 or April-August 2011, using all available prior history.
-- All three horizons use the SAME customers with full 90-day follow-up.
-- Cutoff is inherited from script 29: 2011-12-01 00:00:00 exclusive.
-- Horizon boundary: repeat timestamp <= first timestamp + horizon.
-- Primary: any subsequent distinct positive-merchandise invoice; same-day counts.
-- Sensitivity: first positive-merchandise invoice on a later calendar day.
-- Missing repeat timestamps count as no observed repeat within the horizon.
-- These events do not establish paid/completed purchases or causal retention.
-- First observed does not prove acquisition; prior history is longer in 2011.
-- Each customer contributes once per horizon, regardless of repeat invoice count.

BEGIN;

CREATE VIEW analytics.customer_cohort_repeat_performance AS
WITH cohort_customers AS (
    SELECT
        DATE_TRUNC('month', first_observed_purchase_timestamp)::DATE
            AS cohort_month,
        customer_key,
        first_observed_purchase_timestamp,
        next_positive_invoice_timestamp,
        first_later_day_purchase_timestamp
    FROM analytics.customer_first_observed_purchase
    WHERE (
        (
                first_observed_purchase_timestamp >= TIMESTAMP '2010-04-01'
            AND first_observed_purchase_timestamp < TIMESTAMP '2010-09-01'
        )
        OR (
                first_observed_purchase_timestamp >= TIMESTAMP '2011-04-01'
            AND first_observed_purchase_timestamp < TIMESTAMP '2011-09-01'
        )
    )
    AND first_observed_purchase_timestamp + INTERVAL '90 days'
        < observation_end_exclusive
),
horizons (followup_days) AS (
    VALUES (30), (60), (90)
),
cohort_counts AS (
    SELECT
        c.cohort_month,
        h.followup_days,
        COUNT(*) AS eligible_customers,
        COUNT(*) FILTER (
            WHERE c.next_positive_invoice_timestamp
                <= c.first_observed_purchase_timestamp
                    + h.followup_days * INTERVAL '1 day'
        ) AS repeat_customers,
        COUNT(*) FILTER (
            WHERE c.first_later_day_purchase_timestamp
                <= c.first_observed_purchase_timestamp
                    + h.followup_days * INTERVAL '1 day'
        ) AS later_day_repeat_customers
    FROM cohort_customers AS c
    CROSS JOIN horizons AS h
    GROUP BY c.cohort_month, h.followup_days
)
SELECT
    cohort_month,
    followup_days,
    eligible_customers,
    repeat_customers,
    100.0 * repeat_customers / NULLIF(eligible_customers, 0)
        AS repeat_pct,
    later_day_repeat_customers,
    100.0 * later_day_repeat_customers / NULLIF(eligible_customers, 0)
        AS later_day_repeat_pct,
    100.0 * (repeat_customers - later_day_repeat_customers)
        / NULLIF(eligible_customers, 0)
        AS same_day_definition_gap_pp
FROM cohort_counts;

COMMENT ON VIEW analytics.customer_cohort_repeat_performance IS
'Repeat positive-merchandise invoice activity within 30/60/90 elapsed days for April-August 2010/2011 first-observed identified-customer cohorts. Common fully observed 90-day population; cutoff inherited from customer_first_observed_purchase. Primary counts same-day distinct invoices; later-day sensitivity requires a subsequent calendar date. Rates are descriptive, not causal or confirmed completed-purchase retention. Prior observed history differs by year.';

COMMIT;

-- Expected output: 30 rows (10 cohort months x 3 horizons).
-- Expected per-month eligible customers, from script 29's verified output:
-- 2010 April-August: 294, 255, 267, 185, 163 (1,164 unique customers).
-- 2011 April-August: 106, 111, 108, 101, 107 (533 unique customers).
-- Do not add denominators across horizons: they are the same people.
-- Within each month, repeat counts should never decrease as follow-up increases.
-- Later-day repeat count must be <= primary repeat count <= eligible customers.
-- The gap measures primary repeat customers without a later-day repeat within
-- THAT horizon. It is not the percentage who ever had a same-day second invoice.
-- A same-day repeat customer may also have a later-day repeat and count in both.
-- Percentages and their difference are rounded only in this display query.
-- Do not average monthly percentages to obtain a pooled yearly rate; use counts.

SELECT
    cohort_month,
    followup_days,
    eligible_customers,
    repeat_customers,
    ROUND(repeat_pct, 2) AS repeat_pct,
    later_day_repeat_customers,
    ROUND(later_day_repeat_pct, 2) AS later_day_repeat_pct,
    ROUND(same_day_definition_gap_pp, 2) AS same_day_definition_gap_pp
FROM analytics.customer_cohort_repeat_performance
ORDER BY cohort_month, followup_days;
