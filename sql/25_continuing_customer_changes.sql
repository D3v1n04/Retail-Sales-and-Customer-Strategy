CREATE VIEW analytics.customer_period_performance AS
SELECT
    EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
    customer_key,

    COUNT(*) AS purchase_invoices,

    SUM(positive_merchandise_value) AS positive_value

FROM core.purchase_orders

WHERE customer_key IS NOT NULL
  AND order_date >= DATE '2010-01-01'
  AND order_date < DATE '2011-12-01'
  AND EXTRACT(MONTH FROM order_date) <= 11

GROUP BY
    EXTRACT(YEAR FROM order_date)::INTEGER,
    customer_key;


WITH continuing_customers AS (
    SELECT
        p.customer_key,

        p.purchase_invoices AS invoices_2010,
        c.purchase_invoices AS invoices_2011,

        p.positive_value AS value_2010,
        c.positive_value AS value_2011,

        CASE
            WHEN c.positive_value > p.positive_value
                THEN 'Value increased'
            WHEN c.positive_value < p.positive_value
                THEN 'Value decreased'
            ELSE 'Value unchanged'
        END AS change_group

    FROM analytics.customer_period_performance AS p

    JOIN analytics.customer_period_performance AS c
        ON c.customer_key = p.customer_key
       AND c.period_year = 2011

    WHERE p.period_year = 2010
)
SELECT
    change_group,
    COUNT(*) AS customers,

    SUM(invoices_2010) AS purchase_invoices_2010,
    SUM(invoices_2011) AS purchase_invoices_2011,

    ROUND(SUM(value_2010), 2) AS positive_value_2010,
    ROUND(SUM(value_2011), 2) AS positive_value_2011,

    ROUND(
        SUM(value_2011) - SUM(value_2010),
        2
    ) AS value_change

FROM continuing_customers
GROUP BY change_group
ORDER BY change_group;
