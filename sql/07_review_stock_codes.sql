WITH review_candidates AS (
    SELECT
        stock_code,
        description,
        quantity_value,
        unit_price
    FROM core.invoice_lines_base
    WHERE stock_code IS NULL
       OR BTRIM(stock_code) !~ '^[0-9]{5}[A-Za-z]{0,2}$'
)
SELECT
    stock_code,
    description,
    COUNT(*) AS record_count,
    SUM(quantity_value * unit_price)
        AS net_recorded_value
FROM review_candidates
GROUP BY
    stock_code,
    description
ORDER BY
    ABS(SUM(quantity_value * unit_price)) DESC,
    record_count DESC,
    stock_code;


SELECT
    QUOTE_NULLABLE(stock_code) AS original_code,
    LENGTH(stock_code) AS code_length,

    QUOTE_NULLABLE(description) AS original_description,
    LENGTH(description) AS description_length,

    COUNT(*) AS record_count,

    SUM(quantity_value * unit_price)
        AS net_recorded_value

FROM core.invoice_lines_base

WHERE stock_code ILIKE '%BANK%CHARGES%'
   OR UPPER(BTRIM(stock_code)) IN ('M', 'B')

GROUP BY
    stock_code,
    description

ORDER BY
    UPPER(BTRIM(stock_code)),
    stock_code,
    description;
