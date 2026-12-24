WITH period_totals AS (
    SELECT
        EXTRACT(YEAR FROM month)::INTEGER AS period_year,
        COUNT(*) AS months_present,

        SUM(positive_merchandise_value) AS positive_value,
        SUM(cancellation_merchandise_value)
            AS cancellation_value,
        SUM(net_recorded_merchandise_value) AS net_value,
        SUM(purchase_invoice_count) AS purchase_invoices

    FROM analytics.monthly_merchandise_performance

    WHERE (
        month >= DATE '2010-01-01'
        AND month < DATE '2010-12-01'
    )
    OR (
        month >= DATE '2011-01-01'
        AND month < DATE '2011-12-01'
    )

    GROUP BY EXTRACT(YEAR FROM month)::INTEGER
)
SELECT
    m.metric,
    m.unit,

    ROUND(m.value_2010, 2) AS jan_nov_2010,
    ROUND(m.value_2011, 2) AS jan_nov_2011,

    ROUND(m.value_2011 - m.value_2010, 2)
        AS absolute_change,

    ROUND(
        100.0 * (m.value_2011 - m.value_2010)
        / NULLIF(m.value_2010, 0),
        2
    ) AS change_pct

FROM period_totals AS y2010
CROSS JOIN period_totals AS y2011

CROSS JOIN LATERAL (
    VALUES
        (
            'Positive merchandise value', 'GBP',
            y2010.positive_value,
            y2011.positive_value
        ),
        (
            'Cancellation deduction magnitude', 'GBP',
            -y2010.cancellation_value,
            -y2011.cancellation_value
        ),
        (
            'Net recorded merchandise value', 'GBP',
            y2010.net_value,
            y2011.net_value
        ),
        (
            'Purchase invoices', 'count',
            y2010.purchase_invoices,
            y2011.purchase_invoices
        ),
        (
            'Average purchase invoice value', 'GBP',
            y2010.positive_value
                / NULLIF(y2010.purchase_invoices, 0),
            y2011.positive_value
                / NULLIF(y2011.purchase_invoices, 0)
        )
) AS m(metric, unit, value_2010, value_2011)

WHERE y2010.period_year = 2010
  AND y2011.period_year = 2011
  AND y2010.months_present = 11
  AND y2011.months_present = 11;
