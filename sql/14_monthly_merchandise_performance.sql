CREATE VIEW analytics.monthly_merchandise_performance AS
WITH monthly_cancellations AS (
    SELECT
        DATE_TRUNC('month', invoice_timestamp)::DATE
            AS month,

        COUNT(*) AS cancellation_line_count,

        COUNT(DISTINCT invoice_key)
            AS cancellation_invoice_count,

        SUM(recorded_line_value)
            AS cancellation_merchandise_value

    FROM core.invoice_lines_scoped
    WHERE analysis_population =
        'cancellation_marked_merchandise'

    GROUP BY DATE_TRUNC('month', invoice_timestamp)::DATE
)
SELECT
    COALESCE(p.month, c.month) AS month,

    COALESCE(p.purchase_invoice_count, 0)
        AS purchase_invoice_count,

    COALESCE(p.positive_merchandise_value, 0)
        AS positive_merchandise_value,

    COALESCE(c.cancellation_line_count, 0)
        AS cancellation_line_count,

    COALESCE(c.cancellation_invoice_count, 0)
        AS cancellation_invoice_count,

    COALESCE(c.cancellation_merchandise_value, 0)
        AS cancellation_merchandise_value,

    COALESCE(p.positive_merchandise_value, 0)
        + COALESCE(c.cancellation_merchandise_value, 0)
        AS net_recorded_merchandise_value

FROM analytics.monthly_purchase_performance AS p

FULL OUTER JOIN monthly_cancellations AS c
    ON p.month = c.month;


SELECT
    month,
    ROUND(positive_merchandise_value, 2) AS positive_value,
    ROUND(cancellation_merchandise_value, 2)
        AS cancellation_value,
    ROUND(net_recorded_merchandise_value, 2) AS net_value,
    purchase_invoice_count
FROM analytics.monthly_merchandise_performance
ORDER BY month;
