WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        country,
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
),
country_totals AS (
    SELECT
        period_year,
        COALESCE(country, '[missing]') AS country,

        COUNT(*) AS purchase_invoices,

        SUM(positive_merchandise_value) AS positive_value

    FROM period_orders
    GROUP BY
        period_year,
        COALESCE(country, '[missing]')
)
SELECT
    period_year,
    country,
    purchase_invoices,

    ROUND(positive_value, 2) AS positive_value,

    ROUND(
        positive_value / NULLIF(purchase_invoices, 0),
        2
    ) AS average_invoice_value,

    ROUND(
        100.0 * purchase_invoices
        / NULLIF(
            SUM(purchase_invoices) OVER (
                PARTITION BY period_year
            ),
            0
        ),
        2
    ) AS invoice_share_pct,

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

FROM country_totals
ORDER BY period_year, positive_value DESC, country;
