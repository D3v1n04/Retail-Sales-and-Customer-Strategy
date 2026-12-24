WITH period_lines AS (
    SELECT *
    FROM core.invoice_lines_scoped

    WHERE analysis_population = 'positive_merchandise'
      AND (
          (
              invoice_timestamp >= TIMESTAMP '2010-01-01'
              AND invoice_timestamp < TIMESTAMP '2010-12-01'
          )
          OR (
              invoice_timestamp >= TIMESTAMP '2011-01-01'
              AND invoice_timestamp < TIMESTAMP '2011-12-01'
          )
      )
),
patterns AS (
    SELECT
        EXTRACT(YEAR FROM invoice_timestamp)::INTEGER
            AS period_year,

        CASE
            WHEN customer_key IS NOT NULL THEN 'identified'
            ELSE 'unidentified'
        END AS customer_coverage,

        source_file,
        source_sheet,

        invoice,
        stock_code,
        description,
        quantity,
        invoice_date,
        price,
        customer_id,
        country,

        COUNT(*) AS copies,

        MIN(recorded_line_value) AS line_value

    FROM period_lines

    GROUP BY
        period_year,
        customer_coverage,
        source_file,
        source_sheet,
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
    period_year,
    customer_coverage,

    COUNT(*) FILTER (
        WHERE copies > 1
    ) AS repeated_patterns,

    SUM(copies - 1) AS additional_matching_lines,

    ROUND(
        SUM(copies * line_value),
        2
    ) AS baseline_positive_value,

    ROUND(
        SUM((copies - 1) * line_value),
        2
    ) AS value_of_additional_copies,

    ROUND(
        SUM(line_value),
        2
    ) AS one_copy_per_pattern_value

FROM patterns
GROUP BY period_year, customer_coverage
ORDER BY period_year, customer_coverage;
