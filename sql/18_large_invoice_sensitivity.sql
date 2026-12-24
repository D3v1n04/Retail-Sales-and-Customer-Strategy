WITH period_orders AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        invoice_key,
        customer_key,
        positive_merchandise_value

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
period_totals AS (
    SELECT
        period_year,
        SUM(positive_merchandise_value) AS positive_value
    FROM period_orders
    GROUP BY period_year
),
ranked AS (
    SELECT
        period_year,
        positive_merchandise_value,

        ROW_NUMBER() OVER (
            PARTITION BY period_year
            ORDER BY
                positive_merchandise_value DESC,
                invoice_key
        ) AS invoice_rank

    FROM period_orders
    WHERE customer_key IS NULL
),
scenarios AS (
    SELECT
        t.period_year,
        k.top_n,

        t.positive_value - COALESCE(
            SUM(r.positive_merchandise_value) FILTER (
                WHERE r.invoice_rank <= k.top_n
            ),
            0
        ) AS remaining_positive_value

    FROM period_totals AS t

    LEFT JOIN ranked AS r
        ON r.period_year = t.period_year

    CROSS JOIN (
        VALUES (0), (1), (5), (10), (20), (50), (100)
    ) AS k(top_n)

    GROUP BY
        t.period_year,
        k.top_n,
        t.positive_value
)
SELECT
    p.top_n AS unidentified_invoices_excluded_per_year,

    ROUND(p.remaining_positive_value, 2)
        AS remaining_value_2010,

    ROUND(c.remaining_positive_value, 2)
        AS remaining_value_2011,

    ROUND(
        c.remaining_positive_value - p.remaining_positive_value,
        2
    ) AS value_change,

    ROUND(
        100.0
        * (c.remaining_positive_value - p.remaining_positive_value)
        / NULLIF(p.remaining_positive_value, 0),
        2
    ) AS growth_pct

FROM scenarios AS p
JOIN scenarios AS c
    ON c.top_n = p.top_n

WHERE p.period_year = 2010
  AND c.period_year = 2011

ORDER BY p.top_n;
