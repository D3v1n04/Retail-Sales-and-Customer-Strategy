WITH invoice_profile AS (
    SELECT
        invoice_key,

        COUNT(*) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS positive_merchandise_lines,

        COUNT(DISTINCT customer_key)
            AS distinct_known_customers,

        COUNT(*) FILTER (
            WHERE customer_key IS NULL
        ) AS missing_customer_lines,

        COUNT(
            DISTINCT NULLIF(BTRIM(country), '')
        ) AS distinct_known_countries,

        COUNT(DISTINCT invoice_timestamp)
            AS distinct_timestamps

    FROM core.invoice_lines_scoped
    GROUP BY invoice_key
)
SELECT
    COUNT(*) AS purchase_invoices,

    COUNT(*) FILTER (
        WHERE distinct_known_customers > 1
    ) AS invoices_with_multiple_customers,

    COUNT(*) FILTER (
        WHERE distinct_known_customers = 0
    ) AS invoices_without_customer_id,

    COUNT(*) FILTER (
        WHERE distinct_known_customers > 0
          AND missing_customer_lines > 0
    ) AS invoices_with_mixed_customer_coverage,

    COUNT(*) FILTER (
        WHERE distinct_known_countries > 1
    ) AS invoices_with_multiple_countries,

    COUNT(*) FILTER (
        WHERE distinct_timestamps > 1
    ) AS invoices_with_multiple_timestamps

FROM invoice_profile
WHERE positive_merchandise_lines > 0;


WITH invoice_timing AS (
    SELECT
        invoice_key,

        COUNT(DISTINCT invoice_timestamp)
            AS all_line_timestamps,

        COUNT(DISTINCT invoice_timestamp) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS purchase_timestamps,

        COUNT(DISTINCT invoice_timestamp::DATE) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS purchase_dates,

        COUNT(
            DISTINCT DATE_TRUNC('month', invoice_timestamp)
        ) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS purchase_months,

        MIN(invoice_timestamp) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS first_purchase_timestamp,

        MAX(invoice_timestamp) FILTER (
            WHERE analysis_population = 'positive_merchandise'
        ) AS last_purchase_timestamp

    FROM core.invoice_lines_scoped
    GROUP BY invoice_key
)
SELECT
    COUNT(*) AS flagged_invoices,

    COUNT(*) FILTER (
        WHERE purchase_timestamps > 1
    ) AS multiple_purchase_timestamps,

    COUNT(*) FILTER (
        WHERE purchase_dates > 1
    ) AS multiple_purchase_dates,

    COUNT(*) FILTER (
        WHERE purchase_months > 1
    ) AS multiple_purchase_months,

    MAX(
        last_purchase_timestamp - first_purchase_timestamp
    ) AS longest_purchase_time_span

FROM invoice_timing
WHERE all_line_timestamps > 1
  AND first_purchase_timestamp IS NOT NULL;
