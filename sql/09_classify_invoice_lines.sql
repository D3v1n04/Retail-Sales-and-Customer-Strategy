CREATE VIEW core.invoice_lines_classified AS
WITH normalized AS (
    SELECT
        b.*,

        NULLIF(UPPER(BTRIM(stock_code)), '')
            AS stock_code_key,

        NULLIF(UPPER(BTRIM(invoice)), '')
            AS invoice_key,

        NULLIF(BTRIM(customer_id), '')
            AS customer_key

    FROM core.invoice_lines_base AS b
)
SELECT
    n.*,

    CASE
        WHEN stock_code_key IN ('DOT', 'POST', 'C2')
            THEN 'delivery_charge'

        WHEN stock_code_key IN (
            'AMAZONFEE', 'BANK CHARGES', 'CRUK'
        )
            THEN 'fee_or_commission'

        WHEN stock_code_key = 'B'
            THEN 'bad_debt_adjustment'

        WHEN stock_code_key = 'M'
            THEN 'manual_entry'

        WHEN stock_code_key IN ('ADJUST', 'ADJUST2')
            THEN 'other_adjustment'

        WHEN stock_code_key = 'D'
            THEN 'discount'

        WHEN stock_code_key ~ '^GIFT_0001_[1-9]0$'
            THEN 'gift_voucher'

        WHEN stock_code_key = 'S'
            THEN 'sample'

        WHEN stock_code_key IN ('TEST001', 'TEST002')
            THEN 'test_record'

        -- Unusual codes with product descriptions reviewed.
        WHEN stock_code_key IN (
            'DCGSSGIRL', 'DCGSSBOY', 'DCGS0076',
            'DCGS0069', 'DCGS0004', 'DCGS0058',
            'DCGS0003', 'DCGS0070', 'DCGS0072',
            'DCGS0066N', 'DCGS0068', 'SP1002',
            'DCGS0037', 'DCGS0075', 'DCGS0041',
            'DCGS0044', 'DCGS0062', 'PADS'
        )
            THEN 'merchandise_candidate'

        -- Standard-looking codes remain candidates.
        WHEN stock_code_key ~ '^[0-9]{5}[A-Z]{0,2}$'
            THEN 'merchandise_candidate'

        ELSE 'unresolved_code'
    END AS item_category,

    COALESCE(LEFT(invoice_key, 1) = 'C', FALSE)
        AS is_cancellation_marked,

    unit_price = 0 AS is_zero_price,

    customer_key IS NOT NULL AS has_customer_id,

    quantity_value * unit_price AS recorded_line_value

FROM normalized AS n;


WITH base_totals AS (
    SELECT
        COUNT(*) AS records,
        SUM(quantity_value * unit_price) AS net_value,

        SUM(
            CASE WHEN quantity_value * unit_price > 0
                THEN quantity_value * unit_price
                ELSE 0
            END
        ) AS positive_value,

        SUM(
            CASE WHEN quantity_value * unit_price < 0
                THEN quantity_value * unit_price
                ELSE 0
            END
        ) AS negative_value

    FROM core.invoice_lines_base
),
classified_totals AS (
    SELECT
        COUNT(*) AS records,
        SUM(recorded_line_value) AS net_value,

        SUM(
            CASE WHEN recorded_line_value > 0
                THEN recorded_line_value
                ELSE 0
            END
        ) AS positive_value,

        SUM(
            CASE WHEN recorded_line_value < 0
                THEN recorded_line_value
                ELSE 0
            END
        ) AS negative_value

    FROM core.invoice_lines_classified
)
SELECT
    c.records - b.records AS record_count_difference,
    c.positive_value - b.positive_value
        AS positive_value_difference,
    c.negative_value - b.negative_value
        AS negative_value_difference,
    c.net_value - b.net_value AS net_value_difference
FROM base_totals AS b
CROSS JOIN classified_totals AS c;


SELECT
    stock_code,
    description,
    COUNT(*) AS record_count,

    COUNT(*) FILTER (
        WHERE unit_price <> 0
    ) AS nonzero_price_records,

    COUNT(*) FILTER (
        WHERE has_customer_id
    ) AS records_with_customer_id

FROM core.invoice_lines_classified
WHERE item_category = 'unresolved_code'
GROUP BY stock_code, description
ORDER BY record_count DESC, stock_code, description;
