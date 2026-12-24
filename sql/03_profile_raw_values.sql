WITH prepared AS (
    SELECT
        source_sheet,
        NULLIF(BTRIM(quantity), '') AS quantity_text,
        NULLIF(BTRIM(price), '') AS price_text,
        NULLIF(BTRIM(invoice_date), '') AS invoice_date_text
    FROM raw.invoice_lines
)
SELECT
    source_sheet,
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE quantity_text IS NULL
    ) AS missing_quantity,

    COUNT(*) FILTER (
        WHERE quantity_text IS NOT NULL
          AND NOT pg_input_is_valid(quantity_text, 'integer')
    ) AS invalid_quantity_format,

    COUNT(*) FILTER (
        WHERE price_text IS NULL
    ) AS missing_price,

    COUNT(*) FILTER (
        WHERE price_text IS NOT NULL
          AND NOT pg_input_is_valid(price_text, 'numeric')
    ) AS invalid_price_format,

    COUNT(*) FILTER (
        WHERE invoice_date_text IS NULL
    ) AS missing_invoice_date,

    COUNT(*) FILTER (
        WHERE invoice_date_text IS NOT NULL
          AND NOT pg_input_is_valid(
              invoice_date_text,
              'timestamp without time zone'
          )
    ) AS invalid_invoice_date_format

FROM prepared
GROUP BY source_sheet
ORDER BY source_sheet;


WITH typed AS (
    SELECT
        source_sheet,
        BTRIM(invoice_date)::TIMESTAMP WITHOUT TIME ZONE
            AS invoice_timestamp
    FROM raw.invoice_lines
)
SELECT
    source_sheet,
    MIN(invoice_timestamp) AS first_invoice_timestamp,
    MAX(invoice_timestamp) AS last_invoice_timestamp,
    COUNT(DISTINCT invoice_timestamp::DATE)
        AS dates_with_records
FROM typed
GROUP BY source_sheet
ORDER BY source_sheet;
