# Reproducing the Retail Analysis

## Verification status

The existing workbook passed 25 controls after refresh. Export scripts
35–37 were executed in the project PostgreSQL database and their outputs
checked against the established reporting figures.

A separate, independent clean-database rebuild has not yet been completed.

The working workbook and data files are excluded from Git. These
instructions reproduce the reporting data; they do not automatically
rebuild the Excel workbook.

## Requirements

- Python 3.9 or newer.
- openpyxl 3.1.5, matching the recorded source export.
- PostgreSQL 16 or newer; script 03 uses pg_input_is_valid.
- pgAdmin.
- The existing Excel workbook when refreshing the presentation.

Source: UCI Online Retail II.
https://archive.ics.uci.edu/dataset/502/online+retail+ii

DOI: 10.24432/C5CG6D.
License: CC BY 4.0. Preserve source attribution.

## 1. Prepare the source export

Run setup from the project root in a fresh working copy:

    python3 -m venv .venv
    source .venv/bin/activate
    python -m pip install openpyxl==3.1.5
    mkdir -p data/raw data/processed

Place the original workbook at:

    data/raw/online_retail_II.xlsx

The exporter refuses to overwrite its CSV or audit file. In a fresh
clone, preserve the checked-in reference audit before generating a new one:

    mv -n docs/source_export_audit.json docs/source_export_audit_reference.json
    python scripts/export_workbook.py

If the reference destination already exists and the original audit remains,
resolve that conflict before running the exporter. For an existing working
project with an audited CSV, reuse it rather than repeating this step.

Expected exported records, excluding headers:

| Source worksheet | Records |
| --- | ---: |
| Year 2009-2010 | 525,461 |
| Year 2010-2011 | 541,910 |
| Total | 1,067,371 |

Inspect the generated audit. Confirm matching counts, zero Excel error
cells, unchanged source checksum, verified CSV counts, and status
COUNTS_MATCH_REVIEW_BEFORE_IMPORT.

Checksums and source metadata are recorded in the reference audit.

## 2. Create and load a fresh database

For a separate rebuild, create an empty database in pgAdmin. The existing
project database is named retail_sales_customer_strategy; a separate
rebuild can use a different name.

Record the server environment:

    SELECT current_database(), version();

Run sql/01_create_raw_table.sql once.

Import data/processed/invoice_lines_raw.csv into raw.invoice_lines using
pgAdmin's Import/Export Data dialog.

| Setting | Value |
| --- | --- |
| Format | CSV |
| Encoding | UTF8 |
| Header | On |
| Delimiter | Comma |
| Quote and escape | Double quote |
| NULL string | One literal backslash followed by N: \N |

Import these eleven columns in order:

    source_file, source_sheet, source_row, invoice, stock_code,
    description, quantity, invoice_date, price, customer_id, country

Exclude loaded_at so PostgreSQL supplies its default timestamp.

The NULL marker is two characters: backslash and N. Its doubled-backslash
representation in Python or JSON is encoding, not an additional literal
backslash in the CSV.

Run script 02 after import. Check the total and worksheet counts.

Expected missing customer IDs:
- Year 2009-2010: 107,927.
- Year 2010-2011: 135,080.

Expected missing descriptions:
- Year 2009-2010: 2,928.
- Year 2010-2011: 1,454.

## 3. Execute SQL with review gates

Run scripts in numeric order, inspecting results between stages.

| Scripts | Purpose and required review |
| --- | --- |
| 01–02 | Create raw table, import CSV, then validate the import. |
| 03 | Run format checks first. Resolve missing or invalid required values before executing timestamp casts. |
| 04–05 | Verify cross-sheet overlap before creating the dated source split. Within-sheet repeated lines remain retained. |
| 06–08 | Review transaction signs, unusual stock codes, and zero prices. |
| 09–10 | Create classification and analysis populations. Script 09's four reconciliation differences should be zero. |
| 11–12 | Validate invoice customer/country consistency and timestamp differences before creating purchase orders. |
| 13–14 | Create monthly purchase and merchandise reporting views. |
| 15–22 | Compare periods, customer coverage, concentration, distributions, and sensitivity. |
| 23–24 | Reconcile the driver decomposition and examine customer presence across windows. |
| 25–28 | Create customer-period reporting and investigate continuing-customer declines. |
| 29–31 | Create first-observed customer and cohort reporting views. |
| 32–33 | Create, reconcile, and select the full customer-review population. |
| 34 | Create monthly running totals and check annual reconciliation. |
| 35–37 | Select the explicit Excel reporting exports. |

Most object-creation statements use plain CREATE, so they are intended
to run once in a fresh database. Routine reporting uses the SELECT
queries rather than rerunning CREATE statements.

Do not run the entire directory as an unattended batch: import and
manual review gates occur between scripts.

## 4. Export reporting results

Execute each export independently. Saving the pgAdmin result grid as
CSV is a separate step; executing a SELECT does not create a file.

Use UTF-8, column headers, comma delimiters, and double-quote quoting.

| Script | CSV in data/processed | Rows | Columns |
| --- | --- | ---: | ---: |
| 33 | declining_customer_review.csv | 1,517 | 21 |
| 35 | monthly_performance_running_totals.csv | 22 | 13 |
| 36 | cohort_repeat_comparison.csv | 6 | 12 |
| 37 | customer_coverage_comparison.csv | 4 | 6 |

Preserve the query's column names, order, and numeric precision.

Scripts 35–37 save explicit export definitions matching the workbook.
The earlier display queries in scripts 16 and 31 are not substitutes
for these exports.

## 5. Preserve units and definitions

- Cohort repeat_rate fields and coverage positive_value_share are
  fractions intended for Excel percentage formatting.
- pooled_change_pp and month_standardized_change_pp are percentage
  points and remain numeric values.
- cumulative_decline_share_pct uses a 0–100 scale. A value of 24.18
  means 24.18%; do not apply standard percentage formatting directly.
- Keep customer identifiers as text.
- Preserve monetary precision and display two decimal places.
- Calculate average invoice value from total value divided by invoice
  count, rather than averaging monthly averages.
- YTD totals restart in January and must not be summed across months.

## 6. Reporting benchmarks

Comparison windows are January–November 2010 and January–November 2011.

| Metric | 2010 | 2011 |
| --- | ---: | ---: |
| Purchase invoices | 18,077 | 17,407 |
| Positive merchandise value | £8,628,418.42 | £8,878,008.02 |
| Signed cancellation value | −£221,407.48 | −£286,989.56 |
| Net recorded merchandise value | £8,407,010.94 | £8,591,018.46 |

Customer review:
- 1,517 declining continuing customers.
- £1,817,718.31 summed historical positive-value decline.
- 1,496 net-value decliners and 21 net-value increasers.

Cohort comparison:
- Six rows, each with five paired cohort months.
- Repeated eligible denominators of 1,164 and 533.
- These denominators must not be added across comparison rows.

For the existing workbook's refresh procedure and decision-model
checks, see [Excel refresh and validation](excel_refresh.md).

Recorded merchandise values are not audited revenue, payment, profit,
or estimates of recoverable sales. Intervention economics remain
illustrative assumptions rather than measured campaign results.
