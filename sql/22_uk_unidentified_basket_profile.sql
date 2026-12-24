WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        positive_merchandise_value,
        merchandise_units,
        distinct_products

    FROM core.purchase_orders

    WHERE customer_key IS NULL
      AND country = 'United Kingdom'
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

    ROUND(AVG(merchandise_units), 2)
        AS average_units_per_invoice,

    ROUND(
        (
            PERCENTILE_CONT(0.50) WITHIN GROUP (
                ORDER BY merchandise_units
            )
        )::NUMERIC,
        2
    ) AS median_units_per_invoice,

    ROUND(AVG(distinct_products), 2)
        AS average_product_types_per_invoice,

    ROUND(
        SUM(positive_merchandise_value)
        / NULLIF(SUM(merchandise_units), 0),
        4
    ) AS value_per_recorded_unit

FROM period_orders
GROUP BY period_year
ORDER BY period_year;
