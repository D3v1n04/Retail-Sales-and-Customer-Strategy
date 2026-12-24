WITH overlap_records AS (
    SELECT *
    FROM raw.invoice_lines
    WHERE invoice_date::TIMESTAMP >= TIMESTAMP '2010-12-01'
      AND invoice_date::TIMESTAMP <  TIMESTAMP '2010-12-10'
),
line_patterns AS (
    SELECT
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country,

        COUNT(*) FILTER (
            WHERE source_sheet = 'Year 2009-2010'
        ) AS copies_first_sheet,

        COUNT(*) FILTER (
            WHERE source_sheet = 'Year 2010-2011'
        ) AS copies_second_sheet

    FROM overlap_records
    GROUP BY
        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country
)
SELECT
    SUM(copies_first_sheet) AS first_sheet_overlap_rows,
    SUM(copies_second_sheet) AS second_sheet_overlap_rows,

    COUNT(*) FILTER (
        WHERE copies_first_sheet > 0
          AND copies_second_sheet > 0
    ) AS matching_line_patterns,

    SUM(
        LEAST(copies_first_sheet, copies_second_sheet)
    ) AS matching_copy_pairs

FROM line_patterns;
