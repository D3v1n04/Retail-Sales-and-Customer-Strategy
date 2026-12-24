BEGIN;

CREATE SCHEMA IF NOT EXISTS core;

CREATE VIEW core.invoice_lines_base AS
WITH typed AS (
    SELECT
        r.*,
        BTRIM(quantity)::INTEGER AS quantity_value,
        BTRIM(price)::NUMERIC AS unit_price,
        BTRIM(invoice_date)::TIMESTAMP WITHOUT TIME ZONE
            AS invoice_timestamp
    FROM raw.invoice_lines AS r
)
SELECT *
FROM typed
WHERE (
    source_sheet = 'Year 2009-2010'
    AND invoice_timestamp < TIMESTAMP '2010-12-01'
)
OR (
    source_sheet = 'Year 2010-2011'
    AND invoice_timestamp >= TIMESTAMP '2010-12-01'
);

COMMENT ON VIEW core.invoice_lines_base IS
    'Resolves verified cross-sheet overlap: first sheet before
     2010-12-01, second sheet from that date onward.
     Within-sheet repeated lines are retained.
     Business eligibility rules have not yet been applied.';

COMMIT;


SELECT
    source_sheet,
    COUNT(*) AS retained_records
FROM core.invoice_lines_base
GROUP BY source_sheet
ORDER BY source_sheet;

SELECT COUNT(*) AS total_retained_records
FROM core.invoice_lines_base;