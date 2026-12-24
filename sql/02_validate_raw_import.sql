SELECT
    source_sheet,
    COUNT(*) AS imported_records,
    MIN(source_row) AS first_source_row,
    MAX(source_row) AS last_source_row,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,
    COUNT(*) FILTER (
        WHERE description IS NULL
    ) AS missing_descriptions
FROM raw.invoice_lines
GROUP BY source_sheet
ORDER BY source_sheet;
