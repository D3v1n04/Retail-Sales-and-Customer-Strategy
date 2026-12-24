WITH declining_customers AS (
    SELECT
        p.customer_key,
        p.positive_value AS positive_value_2010,
        c.positive_value AS positive_value_2011,

        p.positive_value - c.positive_value
            AS positive_value_decline

    FROM analytics.customer_period_performance AS p

    JOIN analytics.customer_period_performance AS c
        ON c.customer_key = p.customer_key
       AND c.period_year = 2011

    WHERE p.period_year = 2010
      AND c.positive_value < p.positive_value
),
cancellation_totals AS (
    SELECT
        customer_key,

        COALESCE(
            SUM(recorded_line_value) FILTER (
                WHERE invoice_timestamp >= TIMESTAMP '2010-01-01'
                  AND invoice_timestamp < TIMESTAMP '2010-12-01'
            ),
            0
        ) AS cancellation_value_2010,

        COALESCE(
            SUM(recorded_line_value) FILTER (
                WHERE invoice_timestamp >= TIMESTAMP '2011-01-01'
                  AND invoice_timestamp < TIMESTAMP '2011-12-01'
            ),
            0
        ) AS cancellation_value_2011

    FROM core.invoice_lines_scoped

    WHERE analysis_population =
        'cancellation_marked_merchandise'
      AND customer_key IS NOT NULL
      AND invoice_timestamp >= TIMESTAMP '2010-01-01'
      AND invoice_timestamp < TIMESTAMP '2011-12-01'
      AND EXTRACT(MONTH FROM invoice_timestamp) <= 11

    GROUP BY customer_key
),
comparison AS (
    SELECT
        d.*,

        d.positive_value_2010
            + COALESCE(c.cancellation_value_2010, 0)
            AS net_value_2010,

        d.positive_value_2011
            + COALESCE(c.cancellation_value_2011, 0)
            AS net_value_2011

    FROM declining_customers AS d

    LEFT JOIN cancellation_totals AS c
        ON c.customer_key = d.customer_key
),
labelled AS (
    SELECT
        *,

        CASE
            WHEN net_value_2011 < net_value_2010
                THEN 'Net recorded value decreased'
            WHEN net_value_2011 > net_value_2010
                THEN 'Net recorded value increased'
            ELSE 'Net recorded value unchanged'
        END AS net_change_group

    FROM comparison
)
SELECT
    net_change_group,
    COUNT(*) AS customers,

    ROUND(SUM(positive_value_decline), 2)
        AS positive_value_decline,

    ROUND(SUM(net_value_2010), 2)
        AS net_recorded_value_2010,

    ROUND(SUM(net_value_2011), 2)
        AS net_recorded_value_2011,

    ROUND(
        SUM(net_value_2011 - net_value_2010),
        2
    ) AS net_recorded_value_change

FROM labelled
GROUP BY net_change_group
ORDER BY net_change_group;
