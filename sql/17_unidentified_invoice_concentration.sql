WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        invoice_key,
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
ranked AS (
    SELECT
        period_year,
        invoice_key,
        positive_merchandise_value,

        ROW_NUMBER() OVER (
            PARTITION BY period_year
            ORDER BY
                positive_merchandise_value DESC,
                invoice_key
        ) AS invoice_rank,

        COUNT(*) OVER (
            PARTITION BY period_year
        ) AS period_invoice_count,

        SUM(positive_merchandise_value) OVER (
            PARTITION BY period_year
        ) AS period_positive_value,

        SUM(positive_merchandise_value) OVER (
            PARTITION BY period_year
            ORDER BY
                positive_merchandise_value DESC,
                invoice_key
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_positive_value

    FROM period_orders
)
SELECT
    period_year,
    invoice_rank AS top_n_invoices,
    period_invoice_count AS all_unidentified_invoices,

    ROUND(
        100.0 * invoice_rank
        / NULLIF(period_invoice_count, 0),
        2
    ) AS invoice_share_pct,

    ROUND(cumulative_positive_value, 2)
        AS cumulative_positive_value,

    ROUND(
        100.0 * cumulative_positive_value
        / NULLIF(period_positive_value, 0),
        2
    ) AS cumulative_value_share_pct

FROM ranked
WHERE invoice_rank IN (1, 5, 10, 20, 50, 100)
ORDER BY period_year, invoice_rank;
