-- Retail Sales and Customer Strategy
-- 29: Freeze first-observed customer and repeat-invoice definitions.
-- Run this entire file in the pgAdmin Query Tool for this project database.
-- Prerequisite: core.purchase_orders from script 12.
-- Creates one NEW view; source records and existing analysis views are unchanged.
-- If rerunning reports only, select the final SELECT rather than the CREATE.
--
-- Population: identified positive-merchandise purchase invoices.
-- Events are recorded invoice activity, not confirmed paid/completed purchases.
-- Observation end: 2011-12-01 00:00:00, exclusive.
-- First purchase means first OBSERVED in all available history before cutoff.
-- Primary repeat event: subsequent distinct invoice, including same-day invoices.
-- Sensitivity event: first invoice on a later calendar day.
-- Use timestamps and invoice keys to sequence ties deterministically.
-- No repeat rates are calculated in this setup script.

BEGIN;

CREATE VIEW analytics.customer_first_observed_purchase AS
WITH parameters AS (
    SELECT TIMESTAMP '2011-12-01 00:00:00' AS observation_end_exclusive
),
study_orders AS (
    SELECT
        p.customer_key,
        p.invoice_key,
        p.order_timestamp
    FROM core.purchase_orders AS p
    CROSS JOIN parameters AS par
    WHERE p.customer_key IS NOT NULL
      AND p.order_timestamp < par.observation_end_exclusive
),
sequenced_orders AS (
    SELECT
        customer_key,
        invoice_key,
        order_timestamp,
        ROW_NUMBER() OVER customer_sequence AS observed_invoice_number,
        LEAD(invoice_key) OVER customer_sequence
            AS next_positive_invoice_key,
        LEAD(order_timestamp) OVER customer_sequence
            AS next_positive_invoice_timestamp
    FROM study_orders
    WINDOW customer_sequence AS (
        PARTITION BY customer_key
        ORDER BY order_timestamp, invoice_key
    )
),
first_orders AS (
    SELECT
        customer_key,
        invoice_key AS first_positive_invoice_key,
        order_timestamp AS first_observed_purchase_timestamp,
        next_positive_invoice_key,
        next_positive_invoice_timestamp
    FROM sequenced_orders
    WHERE observed_invoice_number = 1
),
first_later_day_orders AS (
    -- Search ALL subsequent days. Merely dropping a same-day LEAD result
    -- would miss a third or later invoice on a subsequent date.
    SELECT
        o.customer_key,
        MIN(o.order_timestamp) AS first_later_day_purchase_timestamp
    FROM study_orders AS o
    JOIN first_orders AS f
      ON o.customer_key = f.customer_key
    WHERE o.order_timestamp::DATE
        > f.first_observed_purchase_timestamp::DATE
    GROUP BY o.customer_key
)
SELECT
    f.customer_key,
    f.first_positive_invoice_key,
    f.first_observed_purchase_timestamp,
    f.next_positive_invoice_key,
    f.next_positive_invoice_timestamp,
    d.first_later_day_purchase_timestamp,
    par.observation_end_exclusive
FROM first_orders AS f
LEFT JOIN first_later_day_orders AS d
  ON f.customer_key = d.customer_key
CROSS JOIN parameters AS par;

COMMENT ON VIEW analytics.customer_first_observed_purchase IS
'First observed identified positive-merchandise purchase invoice per customer before 2011-12-01 exclusive. Primary repeat event includes same-day distinct invoices; later-calendar-day repeat timestamp is retained separately. First observed is not proof of acquisition; these events do not establish paid/completed purchases.';

COMMIT;

-- Cohort eligibility report. Expect ten monthly rows: April-August in each year.
-- All customers in these cohorts should have complete 90-day follow-up
-- within the fixed observation window; check the two counts match per row.
-- Complete time coverage does not prove every real-world transaction was captured.
-- Later analysis will use repeat_timestamp <= first_timestamp + horizon,
-- conditional on first_timestamp + horizon < observation_end_exclusive.
-- First-observed history is longer in 2011; retain this comparability limitation.

SELECT
    DATE_TRUNC('month', first_observed_purchase_timestamp)::DATE
        AS cohort_month,
    COUNT(*) AS first_observed_customers,
    COUNT(*) FILTER (
        WHERE first_observed_purchase_timestamp + INTERVAL '90 days'
            < observation_end_exclusive
    ) AS fully_observed_90d_customers,
    COUNT(*) FILTER (
        WHERE next_positive_invoice_timestamp::DATE
            = first_observed_purchase_timestamp::DATE
    ) AS customers_with_same_day_second_invoice
FROM analytics.customer_first_observed_purchase
WHERE (
        first_observed_purchase_timestamp >= TIMESTAMP '2010-04-01'
    AND first_observed_purchase_timestamp < TIMESTAMP '2010-09-01'
)
OR (
        first_observed_purchase_timestamp >= TIMESTAMP '2011-04-01'
    AND first_observed_purchase_timestamp < TIMESTAMP '2011-09-01'
)
GROUP BY DATE_TRUNC('month', first_observed_purchase_timestamp)::DATE
ORDER BY cohort_month;
