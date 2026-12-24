-- Retail Sales and Customer Strategy
-- 32: A retrospective review list for continuing customers with lower
-- positive merchandise value in January-November 2011 versus 2010.
-- Run the whole file once in the project database's pgAdmin Query Tool.
-- Prerequisites: core.purchase_orders and core.invoice_lines_scoped.
-- Creates one reporting view. No source or prior analysis records change.
-- To rerun outputs only, select the two final SELECT statements.
--
-- Scope is the same 1,517 positive-value decliners identified previously.
-- It does not cover window-only, unidentified, growing or unchanged accounts.
-- Rank = historical positive-value decline magnitude, then customer key.
-- This is investigation triage, NOT predicted churn, recoverable value,
-- an optimal campaign ranking or proof of the cause of reduced activity.
-- Recency is frozen at 2011-11-30. No later records or CURRENT_DATE are used.
-- Cancellation context uses recorded January-November events per customer;
-- original purchases are not matched. Discounts and other adjustments excluded.
-- AOV comparisons use exact cross-products, not rounded display values.

BEGIN;

CREATE VIEW analytics.declining_customer_review AS
WITH purchase_metrics AS (
    SELECT
        customer_key,
        COUNT(*) FILTER (
            WHERE order_date >= DATE '2010-01-01'
              AND order_date < DATE '2010-12-01'
        ) AS purchase_invoices_2010,
        COUNT(*) FILTER (
            WHERE order_date >= DATE '2011-01-01'
              AND order_date < DATE '2011-12-01'
        ) AS purchase_invoices_2011,
        COALESCE(SUM(positive_merchandise_value) FILTER (
            WHERE order_date >= DATE '2010-01-01'
              AND order_date < DATE '2010-12-01'
        ), 0) AS positive_value_2010,
        COALESCE(SUM(positive_merchandise_value) FILTER (
            WHERE order_date >= DATE '2011-01-01'
              AND order_date < DATE '2011-12-01'
        ), 0) AS positive_value_2011,
        MAX(order_date) FILTER (
            WHERE order_date >= DATE '2011-01-01'
              AND order_date < DATE '2011-12-01'
        ) AS last_positive_purchase_date
    FROM core.purchase_orders
    WHERE customer_key IS NOT NULL
      AND (
            (order_date >= DATE '2010-01-01'
             AND order_date < DATE '2010-12-01')
         OR (order_date >= DATE '2011-01-01'
             AND order_date < DATE '2011-12-01')
      )
    GROUP BY customer_key
),
declining_customers AS (
    SELECT *
    FROM purchase_metrics
    WHERE purchase_invoices_2010 > 0
      AND purchase_invoices_2011 > 0
      AND positive_value_2011 < positive_value_2010
),
cancellation_metrics AS (
    SELECT
        l.customer_key,
        COALESCE(SUM(l.recorded_line_value) FILTER (
            WHERE l.invoice_timestamp >= TIMESTAMP '2010-01-01'
              AND l.invoice_timestamp < TIMESTAMP '2010-12-01'
        ), 0) AS cancellation_value_2010,
        COALESCE(SUM(l.recorded_line_value) FILTER (
            WHERE l.invoice_timestamp >= TIMESTAMP '2011-01-01'
              AND l.invoice_timestamp < TIMESTAMP '2011-12-01'
        ), 0) AS cancellation_value_2011
    FROM core.invoice_lines_scoped AS l
    JOIN declining_customers AS d
      ON l.customer_key = d.customer_key
    WHERE l.analysis_population = 'cancellation_marked_merchandise'
      AND (
            (l.invoice_timestamp >= TIMESTAMP '2010-01-01'
             AND l.invoice_timestamp < TIMESTAMP '2010-12-01')
         OR (l.invoice_timestamp >= TIMESTAMP '2011-01-01'
             AND l.invoice_timestamp < TIMESTAMP '2011-12-01')
      )
    GROUP BY l.customer_key
),
account_metrics AS (
    SELECT
        d.*,
        d.positive_value_2010 - d.positive_value_2011
            AS positive_value_decline,
        d.positive_value_2010 / NULLIF(d.purchase_invoices_2010, 0)
            AS average_invoice_value_2010,
        d.positive_value_2011 / NULLIF(d.purchase_invoices_2011, 0)
            AS average_invoice_value_2011,
        d.positive_value_2010 + COALESCE(c.cancellation_value_2010, 0)
            AS net_recorded_value_2010,
        d.positive_value_2011 + COALESCE(c.cancellation_value_2011, 0)
            AS net_recorded_value_2011,
        COALESCE(c.cancellation_value_2010, 0) AS cancellation_value_2010,
        COALESCE(c.cancellation_value_2011, 0) AS cancellation_value_2011,
        DATE '2011-11-30' AS review_as_of_date,
        DATE '2011-11-30' - d.last_positive_purchase_date
            AS days_since_last_positive_purchase,
        CASE
            WHEN d.purchase_invoices_2011 < d.purchase_invoices_2010
                THEN 'Fewer invoices'
            WHEN d.purchase_invoices_2011 > d.purchase_invoices_2010
                THEN 'More invoices'
            ELSE 'Same invoice count'
        END AS invoice_direction,
        CASE
            WHEN d.positive_value_2011 * d.purchase_invoices_2010
                < d.positive_value_2010 * d.purchase_invoices_2011
                THEN 'Lower average invoice value'
            WHEN d.positive_value_2011 * d.purchase_invoices_2010
                > d.positive_value_2010 * d.purchase_invoices_2011
                THEN 'Higher average invoice value'
            ELSE 'Same average invoice value'
        END AS average_value_direction
    FROM declining_customers AS d
    LEFT JOIN cancellation_metrics AS c
      ON d.customer_key = c.customer_key
),
review_metrics AS (
    SELECT
        a.*,
        a.net_recorded_value_2011 - a.net_recorded_value_2010
            AS net_recorded_value_change,
        CASE
            WHEN a.net_recorded_value_2011 >= a.net_recorded_value_2010
                THEN 'Review cancellation context first'
            WHEN a.invoice_direction = 'Fewer invoices'
             AND a.average_value_direction = 'Lower average invoice value'
                THEN 'Review frequency and invoice value'
            WHEN a.invoice_direction = 'Fewer invoices'
                THEN 'Review lower purchase frequency'
            ELSE 'Review lower average invoice value'
        END AS suggested_review_focus
    FROM account_metrics AS a
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY positive_value_decline DESC, customer_key
    ) AS review_rank,
    r.*,
    100.0 * SUM(positive_value_decline) OVER (
        ORDER BY positive_value_decline DESC, customer_key
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) / NULLIF(SUM(positive_value_decline) OVER (), 0)
        AS cumulative_decline_share_pct
FROM review_metrics AS r;

COMMENT ON VIEW analytics.declining_customer_review IS
'Retrospective investigation list for identified customers purchasing in both January-November 2010 and 2011 with lower positive merchandise value in 2011. Ranked by historical positive-value decline; recency frozen at 2011-11-30. Includes recorded-period cancellation context and rule-based review focus. Not a churn prediction, causal diagnosis, expected recovery estimate or validated treatment ranking; excludes window-only and unidentified accounts.';

COMMIT;

-- OUTPUT 1: Reconcile this account-level list to earlier verified results.
-- Expected: 1,517 customers; 1,817,718.31 summed positive-value decline;
-- 1,496 net decliners; 21 net increasers; zero net-unchanged customers.
-- Zero missing dates and zero negative recency values are expected.
SELECT
    COUNT(*) AS declining_customers,
    ROUND(SUM(positive_value_decline), 2) AS summed_positive_value_decline,
    COUNT(*) FILTER (WHERE net_recorded_value_change < 0)
        AS net_value_decliners,
    COUNT(*) FILTER (WHERE net_recorded_value_change > 0)
        AS net_value_increasers,
    COUNT(*) FILTER (WHERE net_recorded_value_change = 0)
        AS net_value_unchanged,
    COUNT(*) FILTER (WHERE last_positive_purchase_date IS NULL)
        AS missing_last_purchase_dates,
    COUNT(*) FILTER (WHERE days_since_last_positive_purchase < 0)
        AS negative_recency_records
FROM analytics.declining_customer_review;

-- OUTPUT 2: First 20 records for manual review; 20 is a display limit only.
-- The full view retains all 1,517 customers and the full metric detail.
-- Row 20's cumulative decline share should round to 24.18%.
-- Investigate recording issues, cancellation context and purchasing patterns
-- before choosing an intervention. Historical decline is not recoverable value.
SELECT
    review_rank,
    customer_key,
    ROUND(positive_value_decline, 2) AS positive_value_decline,
    purchase_invoices_2010,
    purchase_invoices_2011,
    ROUND(net_recorded_value_change, 2) AS net_recorded_value_change,
    days_since_last_positive_purchase,
    suggested_review_focus,
    ROUND(cumulative_decline_share_pct, 2) AS cumulative_decline_share_pct
FROM analytics.declining_customer_review
WHERE review_rank <= 20
ORDER BY review_rank;
