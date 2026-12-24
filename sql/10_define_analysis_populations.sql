CREATE VIEW core.invoice_lines_scoped AS
SELECT
    c.*,

    CASE
        WHEN item_category <> 'merchandise_candidate'
            THEN item_category

        WHEN unit_price::TEXT IN (
            'NaN', 'Infinity', '-Infinity'
        )
            THEN 'merchandise_exception'

        WHEN unit_price = 0
            THEN 'zero_price_merchandise'

        WHEN quantity_value > 0
         AND unit_price > 0
         AND invoice_key ~ '^[0-9]+$'
            THEN 'positive_merchandise'

        WHEN quantity_value < 0
         AND unit_price > 0
         AND invoice_key ~ '^C[0-9]+$'
            THEN 'cancellation_marked_merchandise'

        ELSE 'merchandise_exception'
    END AS analysis_population

FROM core.invoice_lines_classified AS c;
