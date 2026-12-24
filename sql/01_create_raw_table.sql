BEGIN;

CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE raw.invoice_lines (
    source_file  TEXT NOT NULL,
    source_sheet TEXT NOT NULL,
    source_row   INTEGER NOT NULL CHECK (source_row >= 2),

    invoice      TEXT,
    stock_code   TEXT,
    description  TEXT,
    quantity     TEXT,
    invoice_date TEXT,
    price        TEXT,
    customer_id  TEXT,
    country      TEXT,

    loaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (source_file, source_sheet, source_row)
);

COMMENT ON TABLE raw.invoice_lines IS
    'Source invoice lines retained for profiling and reconciliation.';

COMMIT;


SELECT COUNT(*) AS imported_rows
FROM raw.invoice_lines;
