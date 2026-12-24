WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        positive_merchandise_value

    FROM core.purchase_orders

    WHERE customer_key IS NULL
      AND (
          (
              order_date >= DATE '2010-01-01'
              AND order_date < DATE '2010-12-01'
          )
          OR (
              order_date >= DATE '2011-01-01'
              AND order_date < DATE '2011-12-01'
          )
      )
)
SELECT
    period_year,
    COUNT(*) AS purchase_invoices,

    ROUND(AVG(positive_merchandise_value), 2)
        AS average_invoice_value,

    ROUND(
        (
            PERCENTILE_CONT(0.25) WITHIN GROUP (
                ORDER BY positive_merchandise_value
            )
        )::NUMERIC,
        2
    ) AS p25_invoice_value,

    ROUND(
        (
            PERCENTILE_CONT(0.50) WITHIN GROUP (
                ORDER BY positive_merchandise_value
            )
        )::NUMERIC,
        2
    ) AS median_invoice_value,

    ROUND(
        (
            PERCENTILE_CONT(0.75) WITHIN GROUP (
                ORDER BY positive_merchandise_value
            )
        )::NUMERIC,
        2
    ) AS p75_invoice_value,

    ROUND(
        (
            PERCENTILE_CONT(0.90) WITHIN GROUP (
                ORDER BY positive_merchandise_value
            )
        )::NUMERIC,
        2
    ) AS p90_invoice_value,

    ROUND(MAX(positive_merchandise_value), 2)
        AS maximum_invoice_value

FROM period_orders
GROUP BY period_year
ORDER BY period_year;
