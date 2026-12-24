WITH period_totals AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::INTEGER AS period_year,
        COUNT(DISTINCT customer_key) AS customer_count,
        COUNT(*) AS purchase_invoices,
        SUM(positive_merchandise_value) AS positive_value

    FROM core.purchase_orders

    WHERE customer_key IS NOT NULL
      AND order_date >= DATE '2010-01-01'
      AND order_date < DATE '2011-12-01'
      AND EXTRACT(MONTH FROM order_date) <= 11

    GROUP BY EXTRACT(YEAR FROM order_date)::INTEGER
),
drivers AS (
    SELECT
        *,

        purchase_invoices::NUMERIC
            / NULLIF(customer_count, 0)
            AS invoices_per_customer,

        positive_value
            / NULLIF(purchase_invoices, 0)
            AS average_invoice_value

    FROM period_totals
),
paired AS (
    SELECT
        p.customer_count AS c0,
        c.customer_count AS c1,

        p.invoices_per_customer AS f0,
        c.invoices_per_customer AS f1,

        p.average_invoice_value AS a0,
        c.average_invoice_value AS a1,

        c.positive_value - p.positive_value
            AS observed_change

    FROM drivers AS p
    CROSS JOIN drivers AS c

    WHERE p.period_year = 2010
      AND c.period_year = 2011
),
effects AS (
    SELECT
        p.observed_change,
        e.driver_order,
        e.driver,
        e.contribution

    FROM paired AS p

    CROSS JOIN LATERAL (
        VALUES
            (
                1,
                'Purchasing customer count',
                (c1 - c0) * (
                    (f0 * a0 + f1 * a1) / 3
                    + (f1 * a0 + f0 * a1) / 6
                )
            ),
            (
                2,
                'Invoices per customer',
                (f1 - f0) * (
                    (c0 * a0 + c1 * a1) / 3
                    + (c1 * a0 + c0 * a1) / 6
                )
            ),
            (
                3,
                'Average invoice value',
                (a1 - a0) * (
                    (c0 * f0 + c1 * f1) / 3
                    + (c1 * f0 + c0 * f1) / 6
                )
            )
    ) AS e(driver_order, driver, contribution)
)
SELECT
    driver,
    ROUND(contribution, 2) AS contribution_gbp,
    ROUND(observed_change, 2) AS observed_total_change,

    ROUND(
        observed_change - SUM(contribution) OVER (),
        8
    ) AS reconciliation_difference

FROM effects
ORDER BY driver_order;
