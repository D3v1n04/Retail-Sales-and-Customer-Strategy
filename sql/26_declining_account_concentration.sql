WITH declining_customers AS (
    SELECT
        p.customer_key,

        p.positive_value - c.positive_value
            AS decline_magnitude

    FROM analytics.customer_period_performance AS p

    JOIN analytics.customer_period_performance AS c
        ON c.customer_key = p.customer_key
       AND c.period_year = 2011

    WHERE p.period_year = 2010
      AND c.positive_value < p.positive_value
),
ranked AS (
    SELECT
        customer_key,
        decline_magnitude,

        ROW_NUMBER() OVER (
            ORDER BY decline_magnitude DESC, customer_key
        ) AS decline_rank,

        COUNT(*) OVER () AS declining_customer_count,

        SUM(decline_magnitude) OVER ()
            AS total_decline_magnitude,

        SUM(decline_magnitude) OVER (
            ORDER BY decline_magnitude DESC, customer_key
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_decline

    FROM declining_customers
)
SELECT
    decline_rank AS top_n_declining_customers,
    declining_customer_count,

    ROUND(
        100.0 * decline_rank
        / NULLIF(declining_customer_count, 0),
        2
    ) AS declining_customer_share_pct,

    ROUND(cumulative_decline, 2)
        AS cumulative_decline_gbp,

    ROUND(
        100.0 * cumulative_decline
        / NULLIF(total_decline_magnitude, 0),
        2
    ) AS share_of_decline_pct

FROM ranked
WHERE decline_rank IN (1, 5, 10, 20, 50, 100)
ORDER BY decline_rank;
