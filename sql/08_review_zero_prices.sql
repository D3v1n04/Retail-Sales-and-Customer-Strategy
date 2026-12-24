WITH zero_price_records AS (
    SELECT
        *,
        CASE
            WHEN quantity_value > 0 THEN 'positive'
            WHEN quantity_value < 0 THEN 'negative'
            WHEN quantity_value = 0 THEN 'zero'
            ELSE 'missing'
        END AS quantity_group
    FROM core.invoice_lines_base
    WHERE unit_price = 0
)
SELECT
    quantity_group,
    COUNT(*) AS record_count,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(description), '') IS NULL
    ) AS missing_descriptions,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(customer_id), '') IS NULL
    ) AS missing_customer_ids,

    MIN(quantity_value) AS minimum_quantity,
    MAX(quantity_value) AS maximum_quantity

FROM zero_price_records
GROUP BY quantity_group
ORDER BY quantity_group;
