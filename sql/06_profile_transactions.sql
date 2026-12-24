SELECT
    MIN(quantity_value) AS minimum_quantity,
    MAX(quantity_value) AS maximum_quantity,
    MIN(unit_price) AS minimum_unit_price,
    MAX(unit_price) AS maximum_unit_price
FROM core.invoice_lines_base;


WITH transaction_patterns AS (
    SELECT
        CASE
            WHEN quantity_value > 0 THEN 'positive'
            WHEN quantity_value = 0 THEN 'zero'
            WHEN quantity_value < 0 THEN 'negative'
            ELSE 'missing'
        END AS quantity_group,

        CASE
            WHEN unit_price::TEXT IN (
                'NaN', 'Infinity', '-Infinity'
            ) THEN 'nonfinite'
            WHEN unit_price > 0 THEN 'positive'
            WHEN unit_price = 0 THEN 'zero'
            WHEN unit_price < 0 THEN 'negative'
            ELSE 'missing'
        END AS price_group,

        CASE
            WHEN NULLIF(BTRIM(invoice), '') IS NULL
                THEN 'missing invoice'
            WHEN UPPER(LEFT(BTRIM(invoice), 1)) = 'C'
                THEN 'cancellation-marked'
            ELSE 'other invoice'
        END AS invoice_group

    FROM core.invoice_lines_base
)
SELECT
    quantity_group,
    price_group,
    invoice_group,
    COUNT(*) AS record_count
FROM transaction_patterns
GROUP BY
    quantity_group,
    price_group,
    invoice_group
ORDER BY record_count DESC;


SELECT
    source_sheet,
    source_row,
    invoice,
    invoice_timestamp,
    stock_code,
    description,
    quantity_value,
    unit_price,
    customer_id
FROM core.invoice_lines_base
WHERE unit_price < 0
   OR (
       quantity_value > 0
       AND unit_price > 0
       AND UPPER(LEFT(BTRIM(invoice), 1)) = 'C'
   )
ORDER BY unit_price, source_sheet, source_row;


SELECT
    source_sheet,
    source_row,
    invoice,
    invoice_timestamp,
    stock_code,
    description,
    quantity_value,
    unit_price,
    quantity_value * unit_price AS recorded_line_value,
    customer_id
FROM core.invoice_lines_base
WHERE quantity_value IN (-80995, 80995)
   OR unit_price = 38970
ORDER BY
    invoice_timestamp,
    invoice,
    source_sheet,
    source_row;
    