-- Read-only customer-coverage export.
-- Expected: 4 rows and 6 columns.

WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        CASE WHEN customer_key IS NOT NULL
            THEN 'Identified' ELSE 'Unidentified'
        END AS customer_coverage,
        positive_merchandise_value
    FROM core.purchase_orders
    WHERE (order_date >= DATE '2010-01-01'
           AND order_date < DATE '2010-12-01')
       OR (order_date >= DATE '2011-01-01'
           AND order_date < DATE '2011-12-01')
),
segments AS (
    SELECT
        period_year,
        customer_coverage,
        COUNT(*) AS purchase_invoice_count,
        SUM(positive_merchandise_value)
            AS positive_merchandise_value
    FROM period_orders
    GROUP BY period_year, customer_coverage
)
SELECT
    period_year,
    customer_coverage,
    purchase_invoice_count,
    positive_merchandise_value,
    positive_merchandise_value / NULLIF(purchase_invoice_count, 0)
        AS average_purchase_invoice_value,
    positive_merchandise_value / NULLIF(
        SUM(positive_merchandise_value)
            OVER (PARTITION BY period_year), 0
    ) AS positive_value_share
FROM segments
ORDER BY period_year, customer_coverage;
