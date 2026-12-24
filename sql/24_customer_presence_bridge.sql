WITH customer_period AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        customer_key,

        COUNT(*) AS purchase_invoices,

        SUM(positive_merchandise_value)
            AS positive_value

    FROM core.purchase_orders

    WHERE customer_key IS NOT NULL
      AND order_date >= DATE '2010-01-01'
      AND order_date < DATE '2011-12-01'
      AND EXTRACT(MONTH FROM order_date) <= 11

    GROUP BY
        EXTRACT(YEAR FROM order_date)::INTEGER,
        customer_key
),
customer_comparison AS (
    SELECT
        COALESCE(p.customer_key, c.customer_key)
            AS customer_key,

        CASE
            WHEN p.customer_key IS NULL
                THEN '2011 window only'
            WHEN c.customer_key IS NULL
                THEN '2010 window only'
            ELSE 'Both windows'
        END AS customer_presence,

        COALESCE(p.purchase_invoices, 0)
            AS invoices_2010,

        COALESCE(c.purchase_invoices, 0)
            AS invoices_2011,

        COALESCE(p.positive_value, 0)
            AS value_2010,

        COALESCE(c.positive_value, 0)
            AS value_2011

    FROM (
        SELECT *
        FROM customer_period
        WHERE period_year = 2010
    ) AS p

    FULL OUTER JOIN (
        SELECT *
        FROM customer_period
        WHERE period_year = 2011
    ) AS c
        ON c.customer_key = p.customer_key
)
SELECT
    customer_presence,
    COUNT(*) AS customers,

    SUM(invoices_2010) AS purchase_invoices_2010,
    SUM(invoices_2011) AS purchase_invoices_2011,

    ROUND(SUM(value_2010), 2) AS positive_value_2010,
    ROUND(SUM(value_2011), 2) AS positive_value_2011,

    ROUND(
        SUM(value_2011) - SUM(value_2010),
        2
    ) AS value_change

FROM customer_comparison
GROUP BY customer_presence

ORDER BY
    CASE customer_presence
        WHEN 'Both windows' THEN 1
        WHEN '2010 window only' THEN 2
        ELSE 3
    END;
