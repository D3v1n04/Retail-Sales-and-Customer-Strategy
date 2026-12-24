WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        customer_key,
        positive_merchandise_value,

        CASE
            WHEN customer_key IS NOT NULL THEN 'identified'
            ELSE 'unidentified'
        END AS customer_coverage

    FROM core.purchase_orders

    WHERE (
        order_date >= DATE '2010-01-01'
        AND order_date < DATE '2010-12-01'
    )
    OR (
        order_date >= DATE '2011-01-01'
        AND order_date < DATE '2011-12-01'
    )
),
segments AS (
    SELECT
        period_year,
        customer_coverage,
        COUNT(*) AS purchase_invoices,

        SUM(positive_merchandise_value)
            AS positive_value,

        CASE
            WHEN customer_coverage = 'identified'
                THEN COUNT(DISTINCT customer_key)
        END AS identified_customers

    FROM period_orders
    GROUP BY period_year, customer_coverage
)
SELECT
    period_year,
    customer_coverage,
    purchase_invoices,
    ROUND(positive_value, 2) AS positive_value,

    ROUND(
        positive_value / NULLIF(purchase_invoices, 0),
        2
    ) AS average_invoice_value,

    identified_customers,

    ROUND(
        100.0 * positive_value
        / NULLIF(
            SUM(positive_value) OVER (
                PARTITION BY period_year
            ),
            0
        ),
        2
    ) AS positive_value_share_pct

FROM segments
ORDER BY period_year, customer_coverage;
