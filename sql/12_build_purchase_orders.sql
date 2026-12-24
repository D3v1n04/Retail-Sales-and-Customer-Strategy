CREATE VIEW core.purchase_orders AS
SELECT
    invoice_key,

    MIN(invoice_timestamp) AS order_timestamp,
    MIN(invoice_timestamp)::DATE AS order_date,
    MAX(invoice_timestamp) AS last_line_timestamp,

    -- Prior checks established at most one known
    -- customer and country per qualifying invoice.
    MAX(customer_key) AS customer_key,
    MAX(NULLIF(BTRIM(country), '')) AS country,

    COUNT(*) AS positive_merchandise_lines,

    COUNT(DISTINCT stock_code_key)
        AS distinct_products,

    SUM(quantity_value) AS merchandise_units,

    SUM(recorded_line_value)
        AS positive_merchandise_value

FROM core.invoice_lines_scoped
WHERE analysis_population = 'positive_merchandise'
GROUP BY invoice_key;
