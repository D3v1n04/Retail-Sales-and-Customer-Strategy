CREATE SCHEMA IF NOT EXISTS analytics;

CREATE VIEW analytics.monthly_purchase_performance AS
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_timestamp)::DATE
            AS month,

        COUNT(*) AS purchase_invoice_count,

        SUM(positive_merchandise_value)
            AS positive_merchandise_value,

        COUNT(customer_key)
            AS identified_purchase_invoice_count,

        COUNT(DISTINCT customer_key)
            AS identified_customer_count,

        COALESCE(
            SUM(positive_merchandise_value) FILTER (
                WHERE customer_key IS NOT NULL
            ),
            0
        ) AS identified_merchandise_value

    FROM core.purchase_orders
    GROUP BY DATE_TRUNC('month', order_timestamp)::DATE
)
SELECT
    monthly.*,

    positive_merchandise_value
        / NULLIF(purchase_invoice_count, 0)
        AS average_purchase_invoice_value,

    100.0 * identified_purchase_invoice_count
        / NULLIF(purchase_invoice_count, 0)
        AS identified_invoice_pct,

    100.0 * identified_merchandise_value
        / NULLIF(positive_merchandise_value, 0)
        AS identified_value_pct

FROM monthly;
