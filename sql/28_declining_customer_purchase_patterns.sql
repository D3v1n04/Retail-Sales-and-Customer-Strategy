WITH changes AS (
    SELECT
        p.customer_key,

        p.purchase_invoices AS invoices_2010,
        c.purchase_invoices AS invoices_2011,

        p.positive_value - c.positive_value
            AS positive_value_decline,

        CASE
            WHEN c.purchase_invoices < p.purchase_invoices
                THEN 'Fewer invoices'
            WHEN c.purchase_invoices > p.purchase_invoices
                THEN 'More invoices'
            ELSE 'Same invoice count'
        END AS invoice_direction,

        CASE
            WHEN c.positive_value * p.purchase_invoices
               < p.positive_value * c.purchase_invoices
                THEN 'Lower average invoice value'

            WHEN c.positive_value * p.purchase_invoices
               > p.positive_value * c.purchase_invoices
                THEN 'Higher average invoice value'

            ELSE 'Same average invoice value'
        END AS average_value_direction

    FROM analytics.customer_period_performance AS p

    JOIN analytics.customer_period_performance AS c
        ON c.customer_key = p.customer_key
       AND c.period_year = 2011

    WHERE p.period_year = 2010
      AND c.positive_value < p.positive_value
)
SELECT
    invoice_direction,
    average_value_direction,

    COUNT(*) AS customers,

    SUM(invoices_2010) AS purchase_invoices_2010,
    SUM(invoices_2011) AS purchase_invoices_2011,

    ROUND(SUM(positive_value_decline), 2)
        AS positive_value_decline,

    ROUND(
        100.0 * SUM(positive_value_decline)
        / NULLIF(
            SUM(SUM(positive_value_decline)) OVER (),
            0
        ),
        2
    ) AS share_of_decline_pct

FROM changes
GROUP BY invoice_direction, average_value_direction
ORDER BY SUM(positive_value_decline) DESC;
